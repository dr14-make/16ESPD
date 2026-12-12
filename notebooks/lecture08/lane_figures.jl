module Lecture08LaneFigures
using Plots
import PlotlyBase, PlotlyKaleido
plotly()
include(joinpath(@__DIR__, "..", "..", "scripts", "handson08_lane.jl"))
include(joinpath(@__DIR__, "..", "..", "scripts", "plotly_svg.jl"))

function draw(traces)
    p = plot(xlabel = "Distance along road (m)", ylabel = "Chassis-center offset (m)",
             xlims = (0, 1400), ylims = (-1.6, 1.6), size = (920, 400), legend = :topright)
    plot!(p, Shape([0, 1400, 1400, 0], [-0.5, -0.5, 0.5, 0.5]); color = :green, alpha = 0.1, label = "±0.5 m band")
    for (a, b) in ((350, 400), (470, 570), (760, 860), (930, 980))
        plot!(p, Shape([a, b, b, a], [-1.6, -1.6, 1.6, 1.6]); color = :gray,
              linealpha = 0, fillalpha = 0.08, label = a == 350 ? "Transition" : false)
    end
    for s in (350, 400, 470, 570, 760, 860, 930, 980)
        plot!(p, [s,s], [-1.6,1.6]; color = :gray, linestyle = :dot, label = false)
    end
    for (s, label) in ((435, "Left"), (665, "Right"), (895, "Left"))
        annotate!(p, s, 1.45, text(label, 10))
    end
    colors = (short = "#0072B2", reference = "#009E73", long = "#D55E00")
    for (case, L) in pairs(lane_previews)
        z = traces[case]
        plot!(p, z.s, z.e; label = "$case: $L m", linewidth = 2, color = colors[case])
    end
    save_svg(p, normpath(@__DIR__, "..", "..", "slides", "decks", "lecture-08", "public", "figures", "09-lane-keeping.svg"))
end
main() = draw(map(L -> lane_trace(lane_run(L)), lane_previews))
end

if abspath(PROGRAM_FILE) == @__FILE__
    Lecture08LaneFigures.main()
end
