# julia +dyad-3.5.0 --project=. notebooks/lecture08/acc_figures.jl [03-acc-follow|03-acc-mode-switch]
module Lecture08ACCFigures
using Plots
import PlotlyBase, PlotlyKaleido
plotly()
include(joinpath(@__DIR__, "..", "..", "scripts", "handson08.jl"))
include(joinpath(@__DIR__, "..", "..", "scripts", "plotly_svg.jl"))

const OUT = normpath(@__DIR__, "..", "..", "slides", "decks", "lecture-08", "public", "figures")
const FIGURES = Dict("03-acc-follow" => (:follow, acc_follow_plot),
                     "03-acc-mode-switch" => (:switch, acc_mode_plot))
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
