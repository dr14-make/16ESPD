"""
Writes the Lecture 7 deck's radar theory figures and the interactive range–Doppler map's data,
all from one simulated scene, so every number on the radar slides agrees.

    julia +dyad-3.5.0 --project=. notebooks/lecture07/export_radar_theory_figures.jl [png-dir]

Into `slides/decks/lecture-07/public/`:

- `figures/03-beat-spectrum.svg`: the FFT of one chirp's beat samples, peaks read as range;
- `figures/03-rd-pipeline.svg`: raw beat samples → range FFT → Doppler FFT;
- `figures/03-chirp-settings.svg`: a long-range and a short-range chirp setting, what each
  resolves and reaches, and how two chirp periods together undo speed folding;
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

const LONG_RANGE = Chirp(; f0 = 76e9, slope = 4e12, fs = 10e6, n_samples = 256,
    t_chirp = 38e-6, n_chirps = 1)
const SHORT_RANGE = Chirp(; f0 = 77e9, slope = 60e12, fs = 10e6, n_samples = 256,
    t_chirp = 38e-6, n_chirps = 1)

"""
Two chirp settings over one scene: two reflectors 0.5 m apart at 15 m and a truck at 150 m. The
long, shallow chirp reaches the truck but merges the pair; the steep one splits the pair but its
ADC stops at 25 m, where the radar's IF filter cuts every farther echo. Right, one target
closing at 30 m/s seen with chirp periods of 38 and 45 µs: each Doppler spectrum repeats every
2 v_max, and only the true speed is a peak in both.
"""
function chirp_settings_plot()
    scene = [Target(15.0, 0.0, 1.0), Target(15.5, 0.0, 1.0), Target(150.0, 0.0, 300.0)]
    ramp = plot(; xlabel = "time [µs]", ylabel = "frequency [GHz]",
        title = "$(colored("long range", BLUE)) and $(colored("short range", VERMILLION))")
    spectra = map(((LONG_RANGE, BLUE, 200.0), (SHORT_RANGE, VERMILLION, 30.0))) do (r, color, xmax)
        t_ramp = r.n_samples / r.fs
        f(t) = (r.f0 + r.slope * t) / 1e9
        for k in 0:2
            t0 = k * r.t_chirp
            plot!(ramp, 1e6 .* [t0, t0 + t_ramp], [f(0), f(t_ramp)]; color, lw = 3)
        end
        reachable = filter(t -> t.range < max_range(r), scene)
        spectrum = db(abs2.(range_spectrum(r, beat_signal(r, reachable))[:, 1]))
        spectrum .-= maximum(spectrum)
        ranges = range_axis(r)
        shown = findall(<=(xmax), ranges)
        title = @sprintf("ΔR = %.2f m, reach %.0f m", range_resolution(r), max_range(r))
        plot(ranges[shown], spectrum[shown]; color, lw = 2, xlims = (0, xmax),
            ylims = (-60, 5), xlabel = "range [m]", ylabel = "dB", title)
    end
    plot!(ramp; ylims = (75.9, 78.7))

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

    l = @layout [a{0.3w} [b; c] d{0.36w}]
    return plot(ramp, spectra..., fold; layout = l, size = (1280, 470), STYLE...,
        legend = [false false false :bottomright])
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
        ("03-chirp-settings", chirp_settings_plot(), identity))
    path = save_svg(p, joinpath(DECK, "figures", "$name.svg"); edit)
    println("  $name.svg  $(filesize(path) ÷ 1000) kB")
    isempty(ARGS) || save_png(p, joinpath(ARGS[1], "$name.png"); edit)
end
write(joinpath(DECK, "radar", "rd-scene.json"), scene_json())
println("  rd-scene.json  $(filesize(joinpath(DECK, "radar", "rd-scene.json")) ÷ 1000) kB")
PlotlyKaleido.kill_kaleido()

end
