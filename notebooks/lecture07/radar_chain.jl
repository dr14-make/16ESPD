"""
An FMCW radar's processing chain, from the beat signal to an object list.

    beat = beat_signal(RADAR, targets; noise, rng)    # ADC samples, fast time × slow time
    rd   = range_doppler(RADAR, beat)                 # range FFT, then Doppler FFT
    det  = ca_cfar(rd.power)                          # cells clearly above their neighbors
    objs = cluster_detections(RADAR, rd, det.detected) # one object per group of cells

or all four steps at once with [`radar_objects`](@ref). Every step is a plain function of
arrays, so samples from a simulator or a recorded frame can enter at any point of the chain.

The FFT is a radix-2 Cooley–Tukey written out here: the chain needs nothing beyond the
standard library.
"""
module RadarChain

using Random: AbstractRNG, default_rng
using Statistics: mean

export Chirp, RADAR, Target, TARGETS, beat_signal, fft!, fft, range_spectrum,
    range_doppler_spectrum, range_doppler, ca_cfar,
    cluster_detections, radar_objects, range_axis, speed_axis, range_resolution,
    speed_resolution, max_range, max_speed

const C0 = 299_792_458.0

"""
    Chirp(; f0, slope, fs, n_samples, t_chirp, n_chirps)

One frame's chirp setting.

| Field | Meaning | Unit |
|---|---|---|
| `f0` | carrier frequency at the start of the chirp | Hz |
| `slope` | frequency ramp `S` | Hz/s |
| `fs` | complex (I/Q) ADC sample rate | Hz |
| `n_samples` | ADC samples per chirp, a power of 2 | – |
| `t_chirp` | chirp repetition period `T_c` | s |
| `n_chirps` | chirps per frame, a power of 2 | – |
"""
Base.@kwdef struct Chirp
    f0::Float64
    slope::Float64
    fs::Float64
    n_samples::Int
    t_chirp::Float64
    n_chirps::Int
end

"""
    RADAR

A long-range front radar after TI's 77 GHz example: 10 MHz/µs slope, 256 complex samples at
10 MHz (256 MHz swept while sampling), 256 chirps every 38 µs. That gives 0.59 m range cells to
150 m and 0.2 m/s speed cells to ±25.6 m/s (±92 km/h), a 9.7 ms frame.
"""
const RADAR = Chirp(; f0 = 77e9, slope = 10e6 / 1e-6, fs = 10e6, n_samples = 256,
    t_chirp = 38e-6, n_chirps = 256)

wavelength(r::Chirp) = C0 / r.f0
"Range cell `c/(2B)` with `B` the bandwidth swept while sampling, m."
range_resolution(r::Chirp) = C0 * r.fs / (2 * r.slope * r.n_samples)
"Speed cell `λ/(2 N T_c)`, m/s."
speed_resolution(r::Chirp) = wavelength(r) / (2 * r.n_chirps * r.t_chirp)
"Largest range whose beat tone the ADC still samples, m."
max_range(r::Chirp) = r.n_samples * range_resolution(r)
"Largest unambiguous radial speed `λ/(4 T_c)`, m/s; faster targets fold over."
max_speed(r::Chirp) = wavelength(r) / (4 * r.t_chirp)

"Range of each range bin, m."
range_axis(r::Chirp) = (0:(r.n_samples - 1)) .* range_resolution(r)
"Radial speed of each Doppler bin after centering, m/s, from `-max_speed` upward."
speed_axis(r::Chirp) = ((0:(r.n_chirps - 1)) .- r.n_chirps ÷ 2) .* speed_resolution(r)

"""
    Target(range, speed, rcs)

A point reflector: `range` in m at the middle of the frame, radial `speed` in m/s (positive
moving away, negative closing), radar cross-section `rcs` in m².
"""
struct Target
    range::Float64
    speed::Float64
    rcs::Float64
end

"""
    TARGETS

The scene ahead of a car driving at 20 m/s: the lead car 40 m ahead and closing at 3 m/s, a car
overtaking it at the same range and pulling away at 6 m/s, a pedestrian at 60 m walking along
the road, and a stopped car at 75 m, closing at our own speed. Two cars at one range, separated
only by speed; a weak reflector that noise can hide; a stationary object.
"""
const TARGETS = [
    Target(40.0, -3.0, 10.0),
    Target(40.0, 6.0, 10.0),
    Target(60.0, -1.5, 0.5),
    Target(75.0, -20.0, 10.0),
]

# Echo amplitude falls as 1/R² (power as 1/R⁴); a 1 m² reflector at this range has amplitude 1.
const REFERENCE_RANGE = 10.0

amplitude(t::Target) = sqrt(t.rcs) * (REFERENCE_RANGE / t.range)^2

"""
    beat_signal(r::Chirp, targets; noise = 0.0, rng = default_rng()) -> Matrix{ComplexF64}

The mixer's complex beat samples for one frame, `n_samples × n_chirps` (fast time down, slow
time across), with white complex Gaussian noise of standard deviation `noise` per sample.

Each target moves during the frame, so its range, and with it the beat tone's frequency and
phase, is recomputed for every chirp; the Doppler shift also enters the fast-time tone, which
[`cluster_detections`](@ref) corrects.
"""
function beat_signal(r::Chirp, targets; noise = 0.0, rng::AbstractRNG = default_rng())
    N, M = r.n_samples, r.n_chirps
    x = noise .* randn(rng, ComplexF64, N, M)
    for t in targets, m in 1:M
        R = t.range + t.speed * ((m - 1) - M / 2) * r.t_chirp
        f_beat = 2 * (r.slope * R + r.f0 * t.speed) / C0
        phase0 = 4π * r.f0 * R / C0
        a = amplitude(t)
        for n in 1:N
            x[n, m] += a * cis(2π * f_beat * (n - 1) / r.fs + phase0)
        end
    end
    return x
end

"""
    fft!(x::AbstractVector{ComplexF64}) -> x

In-place radix-2 decimation-in-time FFT, `X[k] = Σ x[n] e^{-2πi(k-1)(n-1)/N}`. The length must be
a power of 2.
"""
function fft!(x::AbstractVector{ComplexF64})
    N = length(x)
    ispow2(N) || throw(ArgumentError("FFT length $N is not a power of 2"))
    j = 1
    for i in 1:(N - 1)
        i < j && ((x[i], x[j]) = (x[j], x[i]))
        k = N >> 1
        while k < j
            j -= k
            k >>= 1
        end
        j += k
    end
    len = 2
    while len <= N
        w_step = cis(-2π / len)
        half = len >> 1
        for start in 1:len:N
            w = one(ComplexF64)
            for k in 0:(half - 1)
                a = x[start + k]
                b = w * x[start + k + half]
                x[start + k] = a + b
                x[start + k + half] = a - b
                w *= w_step
            end
        end
        len <<= 1
    end
    return x
end

fft(x::AbstractVector) = fft!(ComplexF64.(x))

hann(n) = [0.5 - 0.5 * cos(2π * (k - 1) / n) for k in 1:n]

"""
    range_spectrum(r::Chirp, beat) -> Matrix{ComplexF64}

The range FFT alone: a Hann-windowed FFT down each chirp, `n_samples × n_chirps`, rows along
[`range_axis`](@ref). Each target is a stripe at its range, across all chirps.
"""
function range_spectrum(r::Chirp, beat::AbstractMatrix)
    N, M = size(beat)
    (N, M) == (r.n_samples, r.n_chirps) ||
        throw(DimensionMismatch("beat is $N×$M, the chirp setting $(r.n_samples)×$(r.n_chirps)"))
    X = ComplexF64.(beat) .* hann(N)
    for m in 1:M
        fft!(view(X, :, m))
    end
    return X
end

"""
    range_doppler_spectrum(r::Chirp, beat) -> Matrix{ComplexF64}

The complex range–Doppler spectrum: [`range_spectrum`](@ref), then a Hann-windowed FFT across
the chirps for each range bin, centered so zero speed sits in the middle column. Linear in
`beat`, so the spectra of separate targets and of noise add.
"""
function range_doppler_spectrum(r::Chirp, beat::AbstractMatrix)
    X = range_spectrum(r, beat) .* hann(r.n_chirps)'
    for n in 1:r.n_samples
        fft!(view(X, n, :))
    end
    return circshift(X, (0, r.n_chirps ÷ 2))
end

"""
    range_doppler(r::Chirp, beat) -> (; power, power_db)

The range–Doppler map of one frame, `|X|²` of [`range_doppler_spectrum`](@ref),
`n_samples × n_chirps`, rows along [`range_axis`](@ref) and columns along [`speed_axis`](@ref).
The windows keep a strong target's sidelobes out of its neighbors' cells.
"""
function range_doppler(r::Chirp, beat::AbstractMatrix)
    power = abs2.(range_doppler_spectrum(r, beat))
    return (; power, power_db = 10 .* log10.(power .+ eps()))
end

"""
    ca_cfar(power; guard = (2, 2), train = (8, 4), pfa = 1e-6) -> (; detected, threshold)

Two-dimensional cell-averaging CFAR. For each cell the noise level is the mean power of the
training cells in a rectangle around it, leaving out a guard rectangle around the cell itself;
the cell is detected when its power exceeds `α` times that mean, with
`α = K (pfa^(-1/K) - 1)` for `K` training cells, which holds the false-alarm probability at
`pfa` on exponentially distributed noise power. `guard` and `train` are half-widths in cells
along (range, Doppler). The Doppler axis wraps around; along range, cells near the edge use the
training cells that exist. `threshold` is the threshold power per cell.
"""
function ca_cfar(power::AbstractMatrix; guard = (2, 2), train = (8, 4), pfa = 1e-6)
    N, M = size(power)
    gr, gd = guard
    wr, wd = guard .+ train
    detected = falses(N, M)
    threshold = similar(power, Float64)
    for m in 1:M, n in 1:N
        total = 0.0
        count = 0
        for dm in -wd:wd, dn in -wr:wr
            abs(dn) <= gr && abs(dm) <= gd && continue
            nn = n + dn
            1 <= nn <= N || continue
            total += power[nn, mod1(m + dm, M)]
            count += 1
        end
        α = count * (pfa^(-1 / count) - 1)
        threshold[n, m] = α * total / count
        detected[n, m] = power[n, m] > threshold[n, m]
    end
    return (; detected, threshold)
end

"""
    cluster_detections(r::Chirp, rd, detected) -> Vector{NamedTuple}

Group detected cells that touch (8-neighborhood, Doppler wrapping around) into one object each,
and report it at its strongest cell. Each object is `(; range, speed, power_db, cells)`: range in
m with the Doppler shift's share of the beat tone removed, radial speed in m/s, peak power in
dB, and the number of cells in the group. The list is sorted by range.
"""
function cluster_detections(r::Chirp, rd, detected::AbstractMatrix{Bool})
    N, M = size(detected)
    label = zeros(Int, N, M)
    peaks = Tuple{Int, Int, Int}[]
    for start in CartesianIndices(detected)
        (detected[start] && label[start] == 0) || continue
        id = length(peaks) + 1
        label[start] = id
        stack = [Tuple(start)]
        best, count = Tuple(start), 0
        while !isempty(stack)
            n, m = pop!(stack)
            count += 1
            rd.power[n, m] > rd.power[best...] && (best = (n, m))
            for dm in -1:1, dn in -1:1
                nn, mm = n + dn, mod1(m + dm, M)
                1 <= nn <= N || continue
                if detected[nn, mm] && label[nn, mm] == 0
                    label[nn, mm] = id
                    push!(stack, (nn, mm))
                end
            end
        end
        push!(peaks, (best..., count))
    end
    speeds = speed_axis(r)
    objects = map(peaks) do (n, m, count)
        speed = speeds[m]
        doppler_share = r.f0 * speed / r.slope
        (; range = range_axis(r)[n] - doppler_share, speed, power_db = rd.power_db[n, m],
            cells = count)
    end
    return sort!(objects; by = o -> o.range)
end

"""
    radar_objects(r::Chirp, beat; guard, train, pfa) -> (; objects, rd, cfar)

The whole chain on one frame of beat samples: range–Doppler map, CFAR, clustering. Returns the
object list and the intermediate map and detections for plotting.
"""
function radar_objects(r::Chirp, beat::AbstractMatrix; guard = (2, 2), train = (8, 4),
        pfa = 1e-6)
    rd = range_doppler(r, beat)
    cfar = ca_cfar(rd.power; guard, train, pfa)
    return (; objects = cluster_detections(r, rd, cfar.detected), rd, cfar)
end

end
