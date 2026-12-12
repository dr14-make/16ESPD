"""
Five point-mass cars in a column, each behind a first-order drive lag and its own ACC, and the
leader taps the brake.

Car 1 is the leader; it follows a scripted acceleration. Every follower `i` measures only the car
in front: the gap `d = x[i-1] - x[i] - length` and the gap rate `ḋ = v[i-1] - v[i]`, and asks for

    a_req = k1 (d - d_des) + k2 ḋ,    d_des = d0 + h v,

the gap law of the Lecture 8 deck (slide `gap-law`). `h = 0` is a constant distance. The drive
delivers the request through a first-order lag, `τ ȧ = a_req - a`.

The plots and the deck figures (`string_figures.jl`) both read a [`PlatoonRun`](@ref).
"""
module StringStability

using Plots

export Platoon, BrakeTap, PlatoonRun, simulate, gap_errors, peak_errors, amplification,
    string_gain, stable_time_gap, constant_distance, gap_error_plot, speed_plot, column_figure

"""
    Platoon(; n = 5, tau = 0.5, k1 = 0.2, k2 = 0.5, h = 1.8, d0 = 2.0, v0 = 25.0, length = 4.5)

A column of `n` cars at `v0` (m/s) with the drive lag `tau` (s), the gains `k1` (1/s²) and `k2`
(1/s), the time gap `h` (s) and the standstill distance `d0` (m). Every car starts at its desired
gap and at rest in the follow.
"""
Base.@kwdef struct Platoon
    n::Int = 5
    tau::Float64 = 0.5
    k1::Float64 = 0.2
    k2::Float64 = 0.5
    h::Float64 = 1.8
    d0::Float64 = 2.0
    v0::Float64 = 25.0
    length::Float64 = 4.5
end

"""
    BrakeTap(; start = 2.0, duration = 2.0, decel = 3.0)

The leader brakes at `decel` (m/s²) for `duration` seconds from `start`, then drives on at the
lower speed.
"""
Base.@kwdef struct BrakeTap
    start::Float64 = 2.0
    duration::Float64 = 2.0
    decel::Float64 = 3.0
end

(b::BrakeTap)(t) = b.start <= t < b.start + b.duration ? -b.decel : 0.0

"""
One simulated column: time `t`, and per car (columns) the position `x`, speed `v` and delivered
acceleration `a`. [`gap_errors`](@ref) derives each follower's gap error.
"""
struct PlatoonRun
    platoon::Platoon
    t::Vector{Float64}
    x::Matrix{Float64}
    v::Matrix{Float64}
    a::Matrix{Float64}
end

desired_gap(p::Platoon, v) = p.d0 + p.h * v

"""
    constant_distance(p::Platoon)

The column with `p`'s drive and gains that holds, at every speed, the gap `p` has at `p.v0`.
"""
constant_distance(p::Platoon) = Platoon(; n = p.n, tau = p.tau, k1 = p.k1, k2 = p.k2, h = 0.0,
    d0 = desired_gap(p, p.v0), v0 = p.v0, length = p.length)

function derivative(p::Platoon, a_lead, x, v, a)
    dx, dv, da = similar(x), similar(v), similar(a)
    dx .= v
    dv .= a
    da[1] = 0.0
    dv[1] = a_lead
    for i in 2:p.n
        gap = x[i - 1] - x[i] - p.length
        request = p.k1 * (gap - desired_gap(p, v[i])) + p.k2 * (v[i - 1] - v[i])
        da[i] = (request - a[i]) / p.tau
    end
    return dx, dv, da
end

"""
    simulate(p::Platoon = Platoon(); leader = BrakeTap(), duration = 60.0, dt = 0.01)

Integrate the column with classic fourth-order Runge–Kutta at the fixed step `dt`. The leader's
acceleration is held at its value at the start of each step, so a script whose switching times lie
on multiples of `dt` is followed exactly.
"""
function simulate(p::Platoon = Platoon(); leader = BrakeTap(), duration = 60.0, dt = 0.01)
    steps = round(Int, duration / dt)
    t = collect(range(0.0, step = dt, length = steps + 1))
    X, V, A = zeros(steps + 1, p.n), zeros(steps + 1, p.n), zeros(steps + 1, p.n)
    x = [-(i - 1) * (desired_gap(p, p.v0) + p.length) for i in 1:p.n]
    v = fill(p.v0, p.n)
    a = zeros(p.n)
    a[1] = leader(0.0)
    X[1, :], V[1, :], A[1, :] = x, v, a
    for k in 1:steps
        a_lead = leader(t[k])
        k1x, k1v, k1a = derivative(p, a_lead, x, v, a)
        k2x, k2v, k2a = derivative(p, a_lead, x .+ dt / 2 .* k1x, v .+ dt / 2 .* k1v,
            a .+ dt / 2 .* k1a)
        k3x, k3v, k3a = derivative(p, a_lead, x .+ dt / 2 .* k2x, v .+ dt / 2 .* k2v,
            a .+ dt / 2 .* k2a)
        k4x, k4v, k4a = derivative(p, a_lead, x .+ dt .* k3x, v .+ dt .* k3v, a .+ dt .* k3a)
        x = x .+ dt / 6 .* (k1x .+ 2k2x .+ 2k3x .+ k4x)
        v = v .+ dt / 6 .* (k1v .+ 2k2v .+ 2k3v .+ k4v)
        a = a .+ dt / 6 .* (k1a .+ 2k2a .+ 2k3a .+ k4a)
        # The leader's acceleration is its script, not a lagged state.
        a[1] = leader(t[k + 1])
        X[k + 1, :], V[k + 1, :], A[k + 1, :] = x, v, a
    end
    return PlatoonRun(p, t, X, V, A)
end

"""
    gap_errors(run)

Each follower's gap error `d - d_des` (m) against time, one column per follower (cars 2 to n).
Negative is closer than desired.
"""
function gap_errors(run::PlatoonRun)
    p = run.platoon
    gaps = run.x[:, 1:(end - 1)] .- run.x[:, 2:end] .- p.length
    return gaps .- desired_gap.(Ref(p), run.v[:, 2:end])
end

"Each follower's largest gap error magnitude (m), cars 2 to n."
peak_errors(run::PlatoonRun) = vec(maximum(abs, gap_errors(run); dims = 1))

"""
    amplification(run)

The last follower's peak gap error over the first follower's: above 1 the column amplifies the
brake tap, below 1 it absorbs it.
"""
function amplification(run::PlatoonRun)
    peaks = peak_errors(run)
    return peaks[end] / peaks[1]
end

"""
    string_gain(p::Platoon; ω = 10 .^ range(-3, 1.5; length = 2000))

The largest magnitude over `ω` of the transfer from one car's acceleration to the next one's,

    Γ(s) = (k2 s + k1) / (τ s³ + s² + (k2 + k1 h) s + k1),

which is also the transfer from one follower's gap error to the next one's. The column is string
stable when this is at most 1.
"""
function string_gain(p::Platoon; ω = 10 .^ range(-3, 1.5; length = 2000))
    Γ(s) = (p.k2 * s + p.k1) / (p.tau * s^3 + s^2 + (p.k2 + p.k1 * p.h) * s + p.k1)
    return maximum(w -> abs(Γ(im * w)), ω)
end

"""
    stable_time_gap(p::Platoon)

The smallest time gap that keeps `|Γ(jω)| ≤ 1` at low frequency, from `k1 h² + 2 k2 h ≥ 2`.
With `k2 + k1 h ≤ 1/(2τ)` it is also enough at every frequency.
"""
stable_time_gap(p::Platoon) = (-p.k2 + sqrt(p.k2^2 + 2p.k1)) / p.k1

# Okabe-Ito, one color per follower, as the Lecture 7 figures.
const FOLLOWER_COLORS = ["#0072B2", "#009E73", "#E69F00", "#D55E00", "#CC79A7", "#56B4E9"]

# A line every 0.05 s is smooth on a slide; every integration step makes an SVG of megabytes.
drawn_samples(run::PlatoonRun) = 1:max(1, round(Int, 0.05 / (run.t[2] - run.t[1]))):length(run.t)

"""
    gap_error_plot(run; title = "", window = (0, 40), kw...)

Each follower's gap error against time, car 2 first, and its peak as a dot.
"""
function gap_error_plot(run::PlatoonRun; title = "", window = (0, 40), kw...)
    e = gap_errors(run)
    p = plot(; merge((xlabel = "time [s]", ylabel = "gap error d − d_des [m]", title,
        xlims = window, legend = :bottomright), kw)...)
    hline!(p, [0.0]; color = "#555555", lw = 1, label = "")
    drawn = drawn_samples(run)
    for j in axes(e, 2)
        color = FOLLOWER_COLORS[mod1(j, length(FOLLOWER_COLORS))]
        plot!(p, run.t[drawn], e[drawn, j]; color, lw = 3, label = "car $(j + 1)")
        k = argmax(abs.(e[:, j]))
        scatter!(p, [run.t[k]], [e[k, j]]; color, markersize = 7, markerstrokewidth = 0,
            label = "")
    end
    return p
end

"""
    speed_plot(run; title = "", window = (0, 40), kw...)

Every car's speed in km/h against time, the leader in gray.
"""
function speed_plot(run::PlatoonRun; title = "", window = (0, 40), kw...)
    p = plot(; merge((xlabel = "time [s]", ylabel = "speed [km/h]", title, xlims = window,
        legend = :bottomright), kw)...)
    drawn = drawn_samples(run)
    plot!(p, run.t[drawn], 3.6 .* run.v[drawn, 1]; color = "#555555", lw = 3, ls = :dash,
        label = "leader")
    for j in 2:size(run.v, 2)
        color = FOLLOWER_COLORS[mod1(j - 1, length(FOLLOWER_COLORS))]
        plot!(p, run.t[drawn], 3.6 .* run.v[drawn, j]; color, lw = 3, label = "car $j")
    end
    return p
end

number(x) = isinteger(x) ? string(Int(x)) : string(x)

policy(p::Platoon) = p.h == 0 ? "Constant distance $(number(round(p.d0; digits = 1))) m" :
    "Constant time gap $(number(p.d0)) m + $(number(p.h)) s · v"

"""
    column_figure(run; kw...)

Every car's speed above and each follower's gap error below, titled with the spacing policy and
the peaks: the deck's figure and the notebook's plot. `kw` styles the whole figure.
"""
function column_figure(run::PlatoonRun; kw...)
    peaks = round.(peak_errors(run); digits = 1)
    a = speed_plot(run; title = "$(policy(run.platoon)): speeds", ylims = (0, 110), xlabel = "")
    b = gap_error_plot(run; legend = false,
        title = "Gap errors, peaks " * join(number.(peaks), " → ") * " m")
    return plot(a, b; layout = grid(2, 1), kw...)
end

end # module
