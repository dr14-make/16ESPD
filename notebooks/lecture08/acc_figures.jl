# julia +dyad-3.5.0 --project=. notebooks/lecture08/acc_figures.jl [03-acc-follow|03-acc-mode-switch]
module Lecture08ACCFigures
using Plots
import PlotlyBase, PlotlyKaleido
plotly()
include(joinpath(@__DIR__, "..", "..", "scripts", "handson08.jl"))
include(joinpath(@__DIR__, "..", "..", "scripts", "plotly_svg.jl"))

const OUT = normpath(@__DIR__, "..", "..", "slides", "decks", "lecture-08", "public", "figures")

# The two figures sit side by side on one slide, so they share size, fonts and row order:
# gap, then speeds, then acceleration.
const STYLE = (size = (620, 640), lw = 2, tickfontsize = 12, guidefontsize = 13,
               legendfontsize = 11, titlefontsize = 14, link = :x)

"First time the speed request is the smaller of the two requests, after the gap request led."
function handover_time(x)
    i = findfirst(x.gap_request .< x.speed_request)
    j = findnext(x.speed_request .<= x.gap_request, i)
    x.t[j]
end

function follow_figure(x)
    g = plot(x.t, [x.gap x.desired]; label = ["gap" "desired gap"], ylabel = "gap [m]",
             legend = :bottomright, title = "lead slows to 16 m/s and recovers")
    s = plot(x.t, [x.lead x.v x.set]; label = ["lead" "ego" "set"], ylabel = "speed [m/s]",
             legend = :bottomright, ylims = (15, 25))
    a = plot(x.t, [x.request x.measured]; label = ["requested" "measured"], legend = :topright,
             ylabel = "accel. [m/s²]", xlabel = "time [s]", ylims = (-4, 2.5))
    hline!(a, [-3.5, 2.0]; ls = :dash, color = :gray, label = "comfort limits")
    plot(g, s, a; layout = (3, 1), STYLE...)
end

function mode_switch_figure(x)
    th = handover_time(x)
    top = 3.0
    # The gap request grows without bound once the lead pulls away; draw it up to the panel edge.
    shown = map(v -> v > top ? NaN : v, x.gap_request)
    g = plot(x.t, [x.gap x.desired]; label = ["gap" "desired gap"], ylabel = "gap [m]",
             legend = :topleft, title = "lead pulls away to 26 m/s, set speed 24")
    s = plot(x.t, [x.lead x.v x.set]; label = ["lead" "ego" "set"], ylabel = "speed [m/s]",
             legend = :bottomright, ylims = (19, 27))
    a = plot(x.t, [x.speed_request shown x.request]; ylims = (-1, top + 0.5), legend = :topright,
             label = ["speed request" "gap request" "limited minimum"],
             ylabel = "accel. [m/s²]", xlabel = "time [s]")
    i = findlast(isfinite, shown)
    annotate!(a, x.t[i] + 1, top + 0.25, text("gap request off scale ↑", 11, :left))
    for p in (g, s, a)
        vline!(p, [th]; ls = :dash, color = :gray, label = false)
    end
    annotate!(s, th + 1, 19.6, text("speed mode from $(round(th; digits = 1)) s", 11, :left))
    println("handover at ", th, " s")
    plot(g, s, a; layout = (3, 1), STYLE...)
end

const FIGURES = Dict("03-acc-follow" => (:follow, follow_figure),
                     "03-acc-mode-switch" => (:switch, mode_switch_figure))
function main(names = sort(collect(keys(FIGURES))))
    mkpath(OUT)
    for name in names
        case, draw = FIGURES[name]
        run = acc_run(case)
        string(run.sol.retcode) == "Success" || error("$case: $(run.sol.retcode)")
        x = acc_trace(run)
        println(case, ": ", acc_checkpoint(x, case))
        println("wrote ", save_svg(draw(x), joinpath(OUT, name * ".svg")))
    end
end
end

if abspath(PROGRAM_FILE) == @__FILE__
    isempty(ARGS) ? Lecture08ACCFigures.main() : Lecture08ACCFigures.main(ARGS)
end
