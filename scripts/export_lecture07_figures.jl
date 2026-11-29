"""
Writes the Lecture 7 deck's radar and tracking figures into `slides/decks/lecture-07/public/figures/`.

    julia +dyad-3.5.0 --project=. scripts/export_lecture07_figures.jl [figure ...]

Each figure runs a `HandsOn07` reference analysis, so the deck shows what the hands-on builds:

- `03-radar-samples`: `RadarSceneTransient`, the 20 Hz radar range against the true gap over the
  whole run, a zoom on four seconds of it, and the range rate against the true gap rate;
- `08-tracker`: `RadarTrackingTransient`, the tracker's gap against the radar samples and the
  truth over two seconds, and the filter's own standard deviation √p11 as a sawtooth;
- `08-gain-settles`: `RadarTrackingTransient`, the radar update's gap gain k1 at each radar
  sample, settling to the fixed gain of an alpha-beta filter.

With no arguments it writes all three.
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
        title = "$TRUTH, $RADAR, " * colored("Kalman estimate at 100 Hz", BLUE))
    plot!(a, tc, at(run, m.scene.gap, tc); color = GRAY, lw = 3)
    scatter!(a, taken, at(run, m.radar.range, held); color = VERMILLION, markersize = 7,
        markerstrokewidth = 0)
    plot!(a, tc, at(run, m.tracker.gap, tc); color = BLUE, lw = 2.5, linetype = :steppost)

    b = plot(; xlims = (t0, t1), ylims = (0, 0.45), xlabel = "time [s]", ylabel = "σ [m]",
        title = colored("the filter's own σ of the gap, √p11", BLUE) * ", against " *
            colored("one radar sample's σ<sub>r</sub>", VERMILLION))
    plot!(b, ticks, sqrt.(at(run, m.tracker.p11, ticks .+ FILTER_PERIOD / 2)); color = BLUE,
        lw = 2.5, linetype = :steppost)
    hline!(b, [0.4]; color = VERMILLION, ls = :dash, lw = 2)
    return plot(a, b; layout = grid(2, 1; heights = [0.62, 0.38]), size = (1280, 760), STYLE...)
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

const FIGURES = Dict("03-radar-samples" => radar_samples, "08-tracker" => tracker,
    "08-gain-settles" => gain_settles)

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
