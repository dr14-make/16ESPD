"""
Writes the Lecture 7 deck's `05-scan-matching` figure from notebook `03-scan-matching.pluto.jl`.

    julia --project=. notebooks/lecture07/export_scan_matching_figure.jl

Runs the notebook top to bottom in a module of its own and saves its `scan_matching_figure` as
SVG into `slides/decks/lecture-07/public/figures/`.
"""
module ScanMatchingFigure

using Plots
import PlotlyBase, PlotlyKaleido
plotly()
include(joinpath(@__DIR__, "..", "..", "scripts", "plotly_svg.jl"))

const ROOT = normpath(@__DIR__, "..", "..")
const OUT = joinpath(ROOT, "slides", "decks", "lecture-07", "public", "figures")

function main()
    notebook = Core.eval(Main, :(module ScanMatchingNotebook end))
    Base.include(notebook, joinpath(@__DIR__, "03-scan-matching.pluto.jl"))
    mkpath(OUT)
    p = Core.eval(notebook, :scan_matching_figure)
    path = Base.invokelatest(save_svg, p, joinpath(OUT, "05-scan-matching.svg"))
    println("wrote $(relpath(path, ROOT))")
end

end # module

ScanMatchingFigure.main()
