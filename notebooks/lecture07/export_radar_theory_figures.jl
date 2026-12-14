"""
Writes the Lecture 7 deck's radar theory figures and the interactive range–Doppler map's data,
all from one simulated scene, so every number on the radar slides agrees.

    julia +dyad-3.5.0 --project=. notebooks/lecture07/export_radar_theory_figures.jl [png-dir]

Into `slides/decks/lecture-07/public/`:

- `figures/03-beat-spectrum.svg`: the FFT of one chirp's beat samples, peaks read as range;
- `figures/03-rd-pipeline.svg`: raw beat samples → range FFT → Doppler FFT;
- `figures/03-chirp-settings.svg`: long-, mid- and short-range chirp profiles, what each
  resolves and reaches, and how two chirp periods together undo speed folding;
- `figures/03-range-rcs.svg`: received power against range for a truck, a car and a
  pedestrian, and the reach where each crosses the detection threshold;
- `radar/rd-scene.json`: the scene's noise-free complex range–Doppler spectrum, which the deck's
  `RangeDopplerMap` adds noise to and runs CFAR on in the browser.

With a directory as argument it also writes a PNG of each figure into it, for checking by eye.
"""
module RadarTheoryFigures

using Plots, Random, Printf, Base64
import PlotlyBase, PlotlyKaleido
plotly()
include(joinpath(@__DIR__, "..", "..", "scripts", "plotly_svg.jl"))
include(joinpath(@__DIR__, "radar_chain.jl"))
using .RadarChain

const DECK = joinpath(@__DIR__, "..", "..", "slides", "decks", "lecture-07", "public")
const C0 = 299_792_458.0

const BLUE, VERMILLION, GREEN, GRAY = "#0072B2", "#D55E00", "#009E73", "#555555"
const STYLE = (; grid = true, gridalpha = 0.25, legend = false, guidefontsize = 15,
    tickfontsize = 13, titlefontsize = 16, left_margin = 8Plots.mm, bottom_margin = 8Plots.mm,
    top_margin = 2Plots.mm, right_margin = 3Plots.mm)
colored(text, color) = "<span style=\"color:$color\">$text</span>"

"""
The shared scene: TI's 77 GHz chirp (10 MHz/µs, 256 samples at 10 MHz, 38 µs period) with 64
chirps per frame, so 0.59 m range cells and 0.8 m/s speed cells to ±25.6 m/s. The radar stands
still: a car approaches, a pedestrian walks slowly towards it farther out, and a guardrail runs
along the road, a reflector every 0.75 m, all at zero speed.
"""
const SIM = Chirp(; f0 = 77e9, slope = 10e12, fs = 10e6, n_samples = 256, t_chirp = 38e-6,
    n_chirps = 64)
const CAR = Target(35.0, -10.0, 10.0)
const PEDESTRIAN = Target(60.0, -1.5, 0.5)
const GUARDRAIL = [Target(x, 0.0, 0.02) for x in 4.0:0.75:100.0]
const SCENE = [CAR; PEDESTRIAN; GUARDRAIL]
"Beat noise per sample at which CFAR still finds the pedestrian; it is lost from about 0.5."
const NOISE = 0.2
const SHOWN_RANGE = 100.0

db(x) = 10 .* log10.(x .+ eps())

beat_tone_mhz(r::Chirp, range) = 2 * r.slope * range / C0 / 1e6

function beat_spectrum_plot(beat)
    r = SIM
    ranges = range_axis(r)
    shown = findall(<=(SHOWN_RANGE), ranges)
    spectrum = db(abs2.(range_spectrum(r, beat)[shown, r.n_chirps ÷ 2]))
    ticks = 0:20:100
    labels = ["$(x) m<br>$(@sprintf("%.2f", beat_tone_mhz(r, x))) MHz" for x in ticks]
    p = plot(ranges[shown], spectrum; color = BLUE, lw = 2, xlims = (0, SHOWN_RANGE),
        xticks = (ticks, labels), ylabel = "power [dB]",
        xlabel = "range = c·f_b / (2S)", title = "FFT of one chirp's beat samples",
        size = (640, 360), STYLE..., bottom_margin = 14Plots.mm)
    n = argmin(abs.(ranges .- CAR.range))
    annotate!(p, CAR.range + 2, spectrum[n], text("car", 14, VERMILLION, :left))
    vline!(p, [PEDESTRIAN.range]; color = VERMILLION, lw = 1.5, linestyle = :dot)
    annotate!(p, PEDESTRIAN.range + 1.5, maximum(spectrum),
        text("pedestrian: under the noise<br>until the Doppler FFT", 13, VERMILLION, :left, :top))
    annotate!(p, 9, maximum(spectrum) - 4, text("guardrail", 14, GRAY, :left))
    return p
end

function pipeline_plot(beat)
    r = SIM
    ranges = range_axis(r)
    shown = findall(<=(SHOWN_RANGE), ranges)
    chirps = 1:r.n_chirps
    raw = permutedims(real.(beat))
    by_range = permutedims(db(abs2.(range_spectrum(r, beat)[shown, :])))
    rd = permutedims(db(abs2.(range_doppler_spectrum(r, beat)[shown, :])))
    common = (; colorbar = false, framestyle = :box)
    a = heatmap(1:r.n_samples, chirps, raw; c = :RdBu, clims = (-3, 3), common...,
        xlabel = "sample in chirp", ylabel = "chirp", title = "A · raw beat samples")
    b = heatmap(ranges[shown], chirps, by_range; c = :viridis, common...,
        clims = (maximum(by_range) - 60, maximum(by_range)),
        xlabel = "range [m]", ylabel = "chirp", title = "B · range FFT")
    c = heatmap(ranges[shown], speed_axis(r), rd; c = :viridis, common...,
        clims = (maximum(rd) - 60, maximum(rd)),
        xlabel = "range [m]", ylabel = "speed [m/s]", title = "C · Doppler FFT")
    return plot(a, b, c; layout = grid(1, 3), size = (1280, 380), STYLE...,
        left_margin = 12Plots.mm, top_margin = 6Plots.mm)
end

"Plotly arrows in paper coordinates between the pipeline's panel titles, clear of the y labels."
function pipeline_arrows!(figure)
    layout = figure.layout.fields
    xs = [layout[Symbol(k)][:domain] for k in (:xaxis1, :xaxis2, :xaxis3)]
    y = layout[:yaxis1][:domain][2] + 0.075
    layout[:annotations] = vcat(get(layout, :annotations, []), [
        Dict(:xref => "paper", :yref => "paper", :x => xs[k + 1][1] - 0.01, :y => y,
            :ax => xs[k][2] - 0.03, :ay => y, :axref => "paper", :ayref => "paper",
            :text => "", :showarrow => true, :arrowhead => 2, :arrowsize => 1.6,
            :arrowwidth => 3, :arrowcolor => "#16202c") for k in 1:2])
    return figure
end

"""
Three chirp profiles a radar alternates frame by frame, all sampled at 20 MHz complex, so the ADC
caps the beat at 20 MHz and the reach is `N·ΔR = fs·c/(2S)`: a shallow 300 MHz chirp (0.5 m
cells, 512 m of ADC reach; power, not the ADC, ends it near 300 m), a 1 GHz chirp (15 cm, 77 m),
and a steep 4 GHz chirp (3.7 cm, 38 m).
"""
const PROFILES = [
    (; name = "long", color = BLUE, idle = 8e-6,
        r = Chirp(; f0 = 76.0e9, slope = 300e6 / 51.2e-6, fs = 20e6, n_samples = 1024,
            t_chirp = 60e-6, n_chirps = 1)),
    (; name = "mid", color = GREEN, idle = 8e-6,
        r = Chirp(; f0 = 77.0e9, slope = 1e9 / 25.6e-6, fs = 20e6, n_samples = 512,
            t_chirp = 34e-6, n_chirps = 1)),
    (; name = "short", color = VERMILLION, idle = 8e-6,
        r = Chirp(; f0 = 77.0e9, slope = 4e9 / 51.2e-6, fs = 20e6, n_samples = 1024,
            t_chirp = 60e-6, n_chirps = 1)),
]

"""
The three profiles over one scene: two reflectors 0.4 m apart at 12 m and a truck at 150 m. Left,
frequency against time, one frame of each profile after the other. Middle, each profile's range
spectrum around the pair, with whether it reaches the truck: the IF filter cuts every echo whose
beat lies beyond the ADC. Right, one target closing at 30 m/s seen with chirp periods of 38 and
45 µs: each Doppler spectrum repeats every 2 v_max, and only the true speed is a peak in both.
"""
function chirp_settings_plot()
    pair = [Target(12.0, 0.0, 1.0), Target(12.4, 0.0, 1.0)]
    truck = Target(150.0, 0.0, 100.0)
    ramp = plot(; xlabel = "time [µs]", ylabel = "frequency [GHz]", ylims = (75.8, 81.6),
        title = "frames: " * join((colored(p.name, p.color) for p in PROFILES), ", "))
    t0 = 0.0
    for (k, p) in enumerate(PROFILES)
        r = p.r
        t_ramp = r.n_samples / r.fs
        for _ in 1:2
            plot!(ramp, 1e6 .* [t0, t0 + t_ramp], [r.f0, r.f0 + r.slope * t_ramp] ./ 1e9;
                color = p.color, lw = 3)
            t0 += t_ramp + p.idle
        end
        t0 += 20e-6
    end
    spectra = map(PROFILES) do p
        r = p.r
        reaches = truck.range < max_range(r)
        scene = reaches ? [pair; truck] : pair
        spectrum = db(abs2.(range_spectrum(r, beat_signal(r, scene))[:, 1]))
        ranges = range_axis(r)
        shown = findall(x -> 9 <= x <= 14.5, ranges)
        spectrum .-= maximum(spectrum[shown])
        title = @sprintf("%s: ΔR = %s, reach %.0f m", p.name,
            range_resolution(r) < 0.1 ? @sprintf("%.1f cm", 100range_resolution(r)) :
            @sprintf("%.2f m", range_resolution(r)), max_range(r))
        q = plot(ranges[shown], spectrum[shown]; color = p.color, lw = 2, xlims = (9, 14.5),
            ylims = (-40, 5), ylabel = "dB", title, titlefontsize = 13)
        annotate!(q, 9.1, 2, text(reaches ? "truck at 150 m: seen" : "truck at 150 m: cut",
            11, reaches ? p.color : GRAY, :left, :top))
        q
    end
    plot!(spectra[end]; xlabel = "range [m]")

    target = Target(40.0, -30.0, 10.0)
    fold = plot(; xlabel = "radial speed [m/s]", ylabel = "dB", xlims = (-80, 80),
        ylims = (-40, 5), title = "speed: two chirp periods")
    for (t_chirp, color) in ((38e-6, BLUE), (45e-6, GREEN))
        r = Chirp(; f0 = 77e9, slope = 10e12, fs = 10e6, n_samples = 256, t_chirp,
            n_chirps = 64)
        X = range_doppler_spectrum(r, beat_signal(r, [target]))
        n = argmax(vec(maximum(abs2.(X); dims = 2)))
        cut = db(abs2.(X[n, :]))
        cut .-= maximum(cut)
        span = 2 * max_speed(r)
        speeds = vcat((speed_axis(r) .+ k * span for k in -2:2)...)
        plot!(fold, speeds, repeat(cut, 5); color, lw = 2,
            label = @sprintf("T_c = %.0f µs, ±%.1f m/s", t_chirp * 1e6, max_speed(r)))
    end
    vline!(fold, [target.speed]; color = :black, lw = 1.5, linestyle = :dash, label = "")
    annotate!(fold, target.speed + 3, 3, text("true −30 m/s", 12, :black, :left))
    plot!(fold; legend = :bottomright, legendfontsize = 11)

    l = @layout [a{0.33w} [b; c; d] e{0.33w}]
    return plot(ramp, spectra..., fold; layout = l, size = (1280, 520), STYLE...,
        legend = [false false false false :bottomright])
end

"Typical radar cross-sections at 77 GHz, m²: round numbers; a real target swings by ±10 dB with aspect."
const RCS = [("truck", 100.0, VERMILLION), ("car", 10.0, BLUE), ("pedestrian", 0.5, GREEN)]
const CAR_REACH = 200.0

"""
Received power against range for the three targets, `P ∝ σ/R⁴`, in dB above a detection
threshold chosen so the car is lost at 200 m. Each line falls 40 dB per decade; where it crosses
the threshold is that target's reach, `R_max ∝ σ^¼`.
"""
function range_rcs_plot()
    R = 10 .^ range(1, 3; length = 200)
    p = plot(; xscale = :log10, xlims = (10, 1000), ylims = (-25, 85),
        xticks = ([10, 20, 50, 100, 200, 500, 1000], ["10", "20", "50", "100", "200", "500", "1000"]),
        xlabel = "range [m]", ylabel = "dB above the threshold",
        title = "received power ∝ σ / R⁴", size = (640, 420), STYLE...)
    # The plotly backend places annotations on a log axis at 10^x, so they take log10(x).
    lx = log10
    hline!(p, [0]; color = :black, lw = 2, linestyle = :dash, label = "")
    annotate!(p, lx(11), 3, text("detection threshold", 12, :black, :left, :bottom))
    for (name, σ, color) in RCS
        y = 10log10(σ / 10) .- 40 .* log10.(R ./ CAR_REACH)
        plot!(p, R, y; color, lw = 3, label = @sprintf("%s, %g m²", name, σ))
        reach = CAR_REACH * (σ / 10)^0.25
        scatter!(p, [reach], [0]; color, markersize = 7, markerstrokewidth = 0, label = "")
        annotate!(p, lx(reach), -4, text(@sprintf("%.0f m", reach), 13, color, :center, :top))
    end
    return plot!(p; legend = :topright, legendfontsize = 13)
end

"""
The interactive map's data: the noise-free complex range–Doppler spectrum up to
`SHOWN_RANGE`, as little-endian Float32 pairs (re, im) in base64, range-major; and the factor
by which beat noise of standard deviation σ per sample grows through the two windowed FFTs.
"""
function scene_json()
    r = SIM
    ranges = range_axis(r)
    shown = findall(<=(SHOWN_RANGE), ranges)
    X = range_doppler_spectrum(r, beat_signal(r, SCENE))[shown, :]
    values = Float32[]
    for n in axes(X, 1), m in axes(X, 2)
        push!(values, Float32(real(X[n, m])), Float32(imag(X[n, m])))
    end
    window_sq(n) = sum(abs2, 0.5 .- 0.5 .* cos.(2π .* (0:(n - 1)) ./ n))
    gain = sqrt(window_sq(r.n_samples) * window_sq(r.n_chirps))
    targets = [(; name = "car", range = CAR.range, speed = CAR.speed),
        (; name = "pedestrian", range = PEDESTRIAN.range, speed = PEDESTRIAN.speed),
        (; name = "guardrail", range = 15.0, speed = 0.0)]
    fmt(x) = @sprintf("%.6g", x)
    target_json = join(("{\"name\":\"$(t.name)\",\"range\":$(fmt(t.range)),\"speed\":$(fmt(t.speed))}"
                        for t in targets), ",")
    return """{
  "rangeStep": $(fmt(range_resolution(r))),
  "speedStep": $(fmt(speed_resolution(r))),
  "speedMin": $(fmt(first(speed_axis(r)))),
  "nRange": $(length(shown)),
  "nSpeed": $(r.n_chirps),
  "noiseGain": $(fmt(gain)),
  "noise": $(fmt(NOISE)),
  "targets": [$target_json],
  "spectrum": "$(base64encode(reinterpret(UInt8, htol.(values))))"
}
"""
end

function save_png(p, path; edit = identity)
    width, height = p[:size]
    figure = plotly_figure(p; edit)
    PlotlyKaleido.is_running() || PlotlyKaleido.restart()
    PlotlyKaleido.savefig(path, figure; width, height, scale = 2, format = "png")
    return path
end

beat = beat_signal(SIM, SCENE; noise = NOISE, rng = MersenneTwister(1))
mkpath(joinpath(DECK, "figures"))
mkpath(joinpath(DECK, "radar"))
for (name, p, edit) in (("03-beat-spectrum", beat_spectrum_plot(beat), identity),
        ("03-rd-pipeline", pipeline_plot(beat), pipeline_arrows!),
        ("03-chirp-settings", chirp_settings_plot(), identity),
        ("03-range-rcs", range_rcs_plot(), identity))
    path = save_svg(p, joinpath(DECK, "figures", "$name.svg"); edit)
    println("  $name.svg  $(filesize(path) ÷ 1000) kB")
    isempty(ARGS) || save_png(p, joinpath(ARGS[1], "$name.png"); edit)
end
write(joinpath(DECK, "radar", "rd-scene.json"), scene_json())
println("  rd-scene.json  $(filesize(joinpath(DECK, "radar", "rd-scene.json")) ÷ 1000) kB")
PlotlyKaleido.kill_kaleido()

end
