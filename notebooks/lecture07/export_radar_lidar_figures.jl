"""
Writes the Lecture 7 deck's radar and lidar processing-chain figures into
`slides/decks/lecture-07/public/figures/`.

    julia +dyad-3.5.0 --project=. notebooks/lecture07/export_radar_lidar_figures.jl

Runs `02-radar-lidar-chain.pluto.jl` top to bottom with its sliders at their defaults and saves
its two chain plots: `03-range-doppler-cfar.svg` (the range–Doppler map with its CFAR detections
and a range cut with the threshold) and `05-lidar-clustering.png` (a scan, its clusters after
ground removal, and their boxes). The lidar figure is a PNG: as SVG its 50 000 points are 14 MB.

With a directory as argument it also writes a PNG of each into it, for checking by eye.
"""
module RadarLidarFigures

using Plots
import PlotlyBase, PlotlyKaleido
plotly()
include(joinpath(@__DIR__, "..", "..", "scripts", "plotly_svg.jl"))

const OUT = joinpath(@__DIR__, "..", "..", "slides", "decks", "lecture-07", "public", "figures")

module Notebook end
Base.include(Notebook, joinpath(@__DIR__, "02-radar-lidar-chain.pluto.jl"))

function save_png(p, path)
    Plots.prepare_output(p)
    width, height = p[:size]
    PlotlyKaleido.is_running() || PlotlyKaleido.restart()
    PlotlyKaleido.savefig(path, Plots.plotlybase_syncplot(p); width, height, scale = 2,
        format = "png")
    filesize(path) > 0 || error("$(basename(path)) was written empty")
    return path
end

mkpath(OUT)
for (name, plot, save) in (("03-range-doppler-cfar.svg", :rd_plot, save_svg),
        ("05-lidar-clustering.png", :lidar_plot, save_png))
    p = Core.eval(Notebook, plot)
    path = Base.invokelatest(save, p, joinpath(OUT, name))
    println("  $name  $(filesize(path) ÷ 1000) kB")
    isempty(ARGS) || Base.invokelatest(save_png, p, joinpath(ARGS[1], splitext(name)[1] * ".png"))
end
PlotlyKaleido.kill_kaleido()

end
