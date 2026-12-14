"""
Writes the Lecture 8 deck's `06-brake-or-steer` figure from notebook `06-brake-or-steer.pluto.jl`.

    julia +dyad-3.5.0 --project=. notebooks/lecture08/export_brake_or_steer_figure.jl

Runs the notebook top to bottom in a module of its own and saves its `brake_or_steer_figure` as
SVG into `slides/decks/lecture-08/public/figures/`.
"""
module BrakeOrSteerFigure

using Plots
import PlotlyBase, PlotlyKaleido
plotly()
include(joinpath(@__DIR__, "..", "..", "scripts", "plotly_svg.jl"))

const ROOT = normpath(@__DIR__, "..", "..")
const OUT = joinpath(ROOT, "slides", "decks", "lecture-08", "public", "figures")

function main()
    notebook = Core.eval(Main, :(module BrakeOrSteerNotebook end))
    Base.include(notebook, joinpath(@__DIR__, "06-brake-or-steer.pluto.jl"))
    mkpath(OUT)
    p = Core.eval(notebook, :brake_or_steer_figure)
    path = Base.invokelatest(save_svg, p, joinpath(OUT, "06-brake-or-steer.svg"))
    println("wrote $(relpath(path, ROOT))")
end

end # module

BrakeOrSteerFigure.main()
