"""
Writes the Lecture 7 deck's radar and tracking figures into `slides/decks/lecture-07/public/figures/`.

    julia +dyad-3.5.0 --project=. scripts/export_lecture07_figures.jl [figure ...]

Each figure runs a `HandsOn07` reference analysis, so the deck shows what the hands-on builds:

- `07-radar-samples`: `RadarSceneTransient`, the 20 Hz radar range against the true gap over the
  whole run, a zoom on four seconds of it, and the range rate against the true gap rate;
- `07-raw-vs-belief`: `RadarTrackingTransient` while the lead car brakes, the radar samples, a
  10-sample moving average and the updated belief with its ±σ band against the true gap, and the
  gap rate from two differenced samples against the belief's;
- `07-tracker`: `RadarTrackingTransient`, the updated belief with its ±σ band against the radar
  samples and the truth over two seconds, and the belief's standard deviation √p11 as a sawtooth;
- `07-gain-settles`: `RadarTrackingTransient`, the radar update's gap gain k1 at each radar
  sample, settling to the fixed gain of an alpha-beta filter;
- `07-camera-error-vs-gap`: `CameraSceneTransient`, the camera's and the radar's range errors
  against the true gap;
- `07-camera-gain-doppler`: `RadarCameraTrackingTransient` and
  `RadarCameraRangeRateTrackingTransient`, the camera's gap gain against the true gap without and
  with the radar's Doppler;
- `07-dropout-sigma`: `RadarCameraDropoutTrackingTransient`, √p11 and the camera's gain around
  the camera's dropout.

The last three fill the right half of a slide, so they are drawn narrower with larger text.

With no arguments it writes all seven.
"""
module Lecture07Figures

using Plots
import PlotlyBase, PlotlyKaleido
plotly()
include(joinpath(@__DIR__, "plotly_svg.jl"))
import VehicleSystemsComponents
using DyadInterface: symbolic_container

const ROOT = normpath(@__DIR__, "..")
const OUT = joinpath(ROOT, "slides", "decks", "lecture-07", "public", "figures")
const H07 = VehicleSystemsComponents.HandsOn07

# Okabe-Ito blue, vermillion and green: apart under every common color-vision deficiency.
const BLUE = "#0072B2"
const VERMILLION = "#D55E00"
const GREEN = "#009E73"
const GRAY = "#555555"

const STYLE = (; grid = true, gridalpha = 0.25, legend = false, left_margin = 10Plots.mm,
    bottom_margin = 7Plots.mm, top_margin = 1Plots.mm, right_margin = 4Plots.mm,
    guidefontsize = 16, tickfontsize = 14, titlefontsize = 17)

"`text` in `color`, for titles that name their curves instead of a legend covering them."
colored(text, color) = "<span style=\"color:$color\">$text</span>"

"The solution's values of `x` at the times `ts`."
at(run, x, ts) = run.sol(ts; idxs = x).u

const RADAR_PERIOD = 0.05
const FILTER_PERIOD = 0.01

"Radar sample times inside `(t0, t1)` and the times half a period later, where each is held."
function radar_ticks(t0, t1)
    taken = collect(ceil(t0 / RADAR_PERIOD) * RADAR_PERIOD:RADAR_PERIOD:t1)
    return taken, taken .+ RADAR_PERIOD / 2
end

const TRUTH = colored("true gap", GRAY)
const RADAR = colored("radar samples", VERMILLION)

function radar_samples()
    run = H07.RadarSceneTransient()
    m = symbolic_container(run)
    tc = 0.0:0.01:30.0
    taken, held = radar_ticks(0.0, 29.99)

    a = plot(; xlims = (0, 30), xlabel = "time [s]", ylabel = "gap [m]",
        title = "The lead car brakes, accelerates and pulls away: $TRUTH, $RADAR at 20 Hz")
    plot!(a, tc, at(run, m.scene.gap, tc); color = GRAY, lw = 3)
    scatter!(a, taken, at(run, m.radar.range, held); color = VERMILLION, markersize = 2.5,
        markerstrokewidth = 0)

    zt, zh = radar_ticks(12.0, 16.0)
    zc = 12.0:0.005:16.0
    b = plot(; xlims = (12, 16), xlabel = "time [s]", ylabel = "gap [m]",
        title = "Four seconds of it: each sample misses by σ<sub>r</sub> = 0.4 m")
    plot!(b, zc, at(run, m.scene.gap, zc); color = GRAY, lw = 3)
    scatter!(b, zt, at(run, m.radar.range, zh); color = VERMILLION, markersize = 6,
        markerstrokewidth = 0)

    c = plot(; xlims = (0, 30), xlabel = "time [s]", ylabel = "gap rate [m/s]",
        title = "Range rate from Doppler: " * colored("true", GRAY) * ", " *
            colored("radar, σ<sub>v</sub> = 0.1 m/s", BLUE))
    plot!(c, tc, at(run, m.scene.gap_rate, tc); color = GRAY, lw = 3)
    scatter!(c, taken, at(run, m.radar.range_rate, held); color = BLUE, markersize = 2.5,
        markerstrokewidth = 0)
    return plot(a, b, c; layout = (3, 1), size = (1280, 900), STYLE...)
end

function tracker()
    run = H07.RadarTrackingTransient()
    m = symbolic_container(run)
    t0, t1 = 12.0, 14.0
    taken, held = radar_ticks(t0, t1)
    ticks = collect(t0:FILTER_PERIOD:t1)
    tc = t0:0.002:t1

    a = plot(; xlims = (t0, t1), xlabel = "time [s]", ylabel = "gap [m]",
        title = "$TRUTH, $RADAR, " * colored("belief ± σ at 100 Hz", BLUE))
    plot!(a, tc, at(run, m.scene.gap, tc); color = GRAY, lw = 3)
    scatter!(a, taken, at(run, m.radar.range, held); color = VERMILLION, markersize = 7,
        markerstrokewidth = 0)
    belief_band!(a, run, m, ticks)

    b = plot(; xlims = (t0, t1), ylims = (0, 0.45), xlabel = "time [s]", ylabel = "σ [m]",
        title = colored("the belief's σ of the gap, √p11", BLUE) * ", against " *
            colored("one radar sample's σ<sub>r</sub>", VERMILLION))
    plot!(b, ticks, sqrt.(at(run, m.tracker.p11, ticks .+ FILTER_PERIOD / 2)); color = BLUE,
        lw = 2.5, linetype = :steppost)
    hline!(b, [0.4]; color = VERMILLION, ls = :dash, lw = 2)
    return plot(a, b; layout = grid(2, 1; heights = [0.62, 0.38]), size = (1280, 760), STYLE...)
end

"The updated belief at the filter ticks `t`: the gap, and the gap ± one σ (√p11) as a band."
function belief_band!(p, run, m, t)
    held = t .+ FILTER_PERIOD / 2
    gap = at(run, m.tracker.gap, held)
    σ = sqrt.(at(run, m.tracker.p11, held))
    plot!(p, t, gap .- σ; fillrange = gap .+ σ, color = BLUE, alpha = 0.25, lw = 0,
        linetype = :steppost)
    plot!(p, t, gap; color = BLUE, lw = 2.5, linetype = :steppost)
    return p
end

const MOVING_AVERAGE = 10

function raw_vs_belief()
    run = H07.RadarTrackingTransient()
    m = symbolic_container(run)
    t0, t1 = 6.0, 7.0
    taken, held = radar_ticks(t0 - MOVING_AVERAGE * RADAR_PERIOD, t1)
    z = at(run, m.radar.range, held)
    shown = taken .>= t0
    tc = t0:0.005:t1
    ticks = collect(t0:FILTER_PERIOD:t1)

    average = [sum(z[(k - MOVING_AVERAGE + 1):k]) / MOVING_AVERAGE for k in MOVING_AVERAGE:length(z)]
    average_t = taken[MOVING_AVERAGE:end]
    a = plot(; xlims = (t0, t1), xlabel = "time [s]", ylabel = "gap [m]",
        title = "Lead car braking: $TRUTH, $RADAR, " *
            colored("10-sample average", GREEN) * ", " * colored("belief ± σ", BLUE))
    plot!(a, tc, at(run, m.scene.gap, tc); color = GRAY, lw = 3)
    scatter!(a, taken[shown], z[shown]; color = VERMILLION, markersize = 6,
        markerstrokewidth = 0)
    keep = average_t .>= t0
    plot!(a, average_t[keep], average[keep]; color = GREEN, lw = 2.5, linetype = :steppost)
    belief_band!(a, run, m, ticks)

    differenced = diff(z) ./ RADAR_PERIOD
    b = plot(; xlims = (t0, t1), ylims = (-35, 25), xlabel = "time [s]", ylabel = "gap rate [m/s]",
        title = colored("true", GRAY) * ", " * colored("two samples differenced", VERMILLION) *
            ", " * colored("belief", BLUE))
    plot!(b, tc, at(run, m.scene.gap_rate, tc); color = GRAY, lw = 3)
    scatter!(b, taken[2:end][shown[2:end]], differenced[shown[2:end]]; color = VERMILLION,
        markersize = 6, markerstrokewidth = 0)
    plot!(b, ticks, at(run, m.tracker.gap_rate, ticks .+ FILTER_PERIOD / 2); color = BLUE,
        lw = 2.5, linetype = :steppost)
    return plot(a, b; layout = grid(2, 1; heights = [0.58, 0.42]), size = (1280, 780), STYLE...)
end

function gain_settles()
    run = H07.RadarTrackingTransient()
    m = symbolic_container(run)
    # The gain is nonzero only on the filter tick that applies a sample: the tick at the sample's
    # time, or the next one where the two clocks' tick times round apart.
    taken, _ = radar_ticks(0.0, 3.0)
    gain(t) = max.(at(run, m.tracker.radar_update.k1, t .+ FILTER_PERIOD / 2),
        at(run, m.tracker.radar_update.k1, t .+ 3FILTER_PERIOD / 2))
    k1 = gain(taken)
    steady = only(gain([22.0]))
    p = plot(; xlims = (0, 3), ylims = (0, 1.05), xlabel = "time [s]", ylabel = "k1 [–]",
        title = "The radar's gap gain at each sample settles to " *
            colored("α = $(round(steady; digits = 3))", VERMILLION))
    scatter!(p, taken, k1; color = BLUE, markersize = 7, markerstrokewidth = 0)
    hline!(p, [steady]; color = VERMILLION, ls = :dash, lw = 2)
    return plot(p; size = (1280, 520), STYLE...)
end

# A half-slide figure is shown at about half its drawn width, so its text is drawn larger.
const HALF = (; STYLE..., guidefontsize = 22, tickfontsize = 20, titlefontsize = 22,
    left_margin = 14Plots.mm, bottom_margin = 10Plots.mm)

const CAMERA_PERIOD = 1 / 30

"Each sensor sample's true gap and range error over the run."
function range_errors(run, sensor, period)
    m = symbolic_container(run)
    held = (2.0:period:(30.0 - period / 2)) .+ period / 2
    gap = at(run, m.scene.gap, at(run, sensor.sample_time, held))
    error = at(run, sensor.range, held) .- gap
    finite = isfinite.(error)
    return gap[finite], error[finite]
end

function camera_error_vs_gap()
    run = H07.CameraSceneTransient()
    m = symbolic_container(run)
    camera_gap, camera_error = range_errors(run, m.camera, CAMERA_PERIOD)
    radar_gap, radar_error = range_errors(run, m.radar, RADAR_PERIOD)
    p = plot(; xlims = (0, 105), ylims = (-12, 12), xlabel = "true gap [m]",
        ylabel = "range error [m]",
        title = "Range error: " * colored("camera", GREEN) * ", " * colored("radar", VERMILLION))
    scatter!(p, radar_gap, radar_error; color = VERMILLION, markersize = 3.5,
        markerstrokewidth = 0)
    scatter!(p, camera_gap, camera_error; color = GREEN, markersize = 3.5, markerstrokewidth = 0)
    return plot(p; size = (900, 680), HALF...)
end

"The camera's nonzero gap gains on the filter ticks and the true gap at each."
function camera_gains(run)
    m = symbolic_container(run)
    t = 2.0:FILTER_PERIOD:(30.0 - FILTER_PERIOD / 2)
    k1 = at(run, m.tracker.camera_k1, t .+ FILTER_PERIOD / 2)
    used = k1 .> 0
    return at(run, m.scene.gap, t)[used], k1[used]
end

function camera_gain_doppler()
    without_gap, without = camera_gains(H07.RadarCameraTrackingTransient())
    with_gap, with = camera_gains(H07.RadarCameraRangeRateTrackingTransient())
    p = plot(; xlims = (0, 105), ylims = (0, 0.4), xlabel = "true gap [m]",
        ylabel = "camera gain k1 [–]",
        title = "Camera gain: " * colored("without Doppler", BLUE) * ", " *
            colored("with Doppler", VERMILLION))
    scatter!(p, without_gap, without; color = BLUE, markersize = 3.5, markerstrokewidth = 0)
    scatter!(p, with_gap, with; color = VERMILLION, markersize = 3.5, markerstrokewidth = 0)
    return plot(p; size = (900, 680), HALF...)
end

"The camera's dropout window as a gray band from 0 to `top`."
dropout_band!(p, top) = plot!(p, [12.0, 14.5, 14.5, 12.0], [0, 0, top, top];
    seriestype = :shape, color = GRAY, alpha = 0.15, lw = 0)

function dropout_sigma()
    run = H07.RadarCameraDropoutTrackingTransient()
    m = symbolic_container(run)
    t = 10.0:FILTER_PERIOD:18.0
    held = t .+ FILTER_PERIOD / 2
    dropout = colored("camera dropout", GRAY)
    a = plot(; xlims = (10, 18), ylims = (0, 0.25), ylabel = "σ of the gap [m]",
        title = colored("the belief's σ, √p11", BLUE) * ", around the " * dropout)
    dropout_band!(a, 0.25)
    plot!(a, t, sqrt.(at(run, m.tracker.p11, held)); color = BLUE, lw = 3,
        linetype = :steppost)
    b = plot(; xlims = (10, 18), ylims = (0, 0.45), xlabel = "time [s]",
        ylabel = "camera gain [–]", title = colored("camera gain k1", GREEN))
    dropout_band!(b, 0.45)
    k1 = at(run, m.tracker.camera_k1, held)
    used = k1 .> 0
    scatter!(b, t[used], k1[used]; color = GREEN, markersize = 5, markerstrokewidth = 0)
    return plot(a, b; layout = (2, 1), size = (900, 760), HALF...)
end

const FIGURES = Dict("07-radar-samples" => radar_samples, "07-tracker" => tracker,
    "07-raw-vs-belief" => raw_vs_belief,
    "07-gain-settles" => gain_settles, "07-camera-error-vs-gap" => camera_error_vs_gap,
    "07-camera-gain-doppler" => camera_gain_doppler, "07-dropout-sigma" => dropout_sigma)

function main(wanted = String[])
    wanted = isempty(wanted) ? sort!(collect(keys(FIGURES))) : wanted
    unknown = setdiff(wanted, keys(FIGURES))
    isempty(unknown) || error("no such figure: $(join(sort!(unknown), ", "))")
    mkpath(OUT)
    for name in wanted
        path = save_svg(FIGURES[name](), joinpath(OUT, "$name.svg"))
        println("wrote $(relpath(path, ROOT))")
    end
end

end # module

Lecture07Figures.main(ARGS)
