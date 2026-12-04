"""
Writes the Lecture 7 deck's surround-view figure into `slides/decks/lecture-07/public/figures/`.

    julia +dyad-3.5.0 --project=. notebooks/lecture07/surround_figures.jl

`06-surround-view`: the four camera images of the synthetic road around the car, their stitched
top view at the calibrated poses, and the same stitch with the left mirror camera pitched 2° off
its calibration. It is the surround-view notebook at its default sliders, and at one slider moved.
"""
module Lecture07SurroundFigures

using Plots
import PlotlyBase, PlotlyKaleido
plotly()
include(joinpath(@__DIR__, "..", "..", "scripts", "plotly_svg.jl"))
include(joinpath(@__DIR__, "surround_view.jl"))
using .CameraGeometry, .SurroundView

const OUT = normpath(@__DIR__, "..", "..", "slides", "decks", "lecture-07", "public", "figures")

# Okabe-Ito, as the deck's other Lecture 7 figures.
const BLUE = "#0072B2"
const VERMILLION = "#D55E00"

const STYLE = (; legend = false, left_margin = 2Plots.mm, bottom_margin = 6Plots.mm,
    top_margin = 2Plots.mm, right_margin = 2Plots.mm, guidefontsize = 16, tickfontsize = 14,
    titlefontsize = 18)

gray(x, y, Z; kw...) = heatmap(x, y, Z; c = :grays, clims = (0, 1), colorbar = false, kw...)

function view_panel(image, name)
    rows, cols = size(image)
    return gray(1:2:cols, 1:2:rows, image[1:2:end, 1:2:end]; yflip = true,
        aspect_ratio = :equal, xlims = (0.5, cols + 0.5), ylims = (0.5, rows + 0.5),
        ticks = false, framestyle = :none, title = name)
end

function top_panel(s::Stitch; title)
    xs, ys = bev_axes(s.grid)
    p = gray(reverse(ys), reverse(xs), reverse(s.image); xflip = true, aspect_ratio = :equal,
        xlims = extrema(ys), ylims = extrema(xs), xlabel = "y, left [m]",
        ylabel = "x, ahead [m]", title)
    x0, x1, y0, y1 = CAR_FOOTPRINT
    plot!(p, Shape([y0, y1, y1, y0], [x0, x0, x1, x1]); color = BLUE, linewidth = 0)
    return p
end

function surround_view()
    rig = surround_rig()
    scene, cells = surround_scene(), surround_grid()
    images = render_views(scene, rig; supersample = 3)
    calibrated = stitch(images, rig, cells)
    bumped = merge(rig, (; left = with_pose_error(rig.left; pitch = deg2rad(2))))
    torn = stitch(render_views(scene, bumped; supersample = 3), rig, cells)
    views = [view_panel(img, String(name))
             for (name, img) in zip(keys(rig), images)]
    e(s) = round(seam_error(s); digits = 3)
    a = top_panel(calibrated; title = "Stitched, seam error $(e(calibrated))")
    b = top_panel(torn; title = "<span style=\"color:$VERMILLION\">Left camera 2° off</span>, " *
                                "$(e(torn))")
    return plot(views..., a, b;
        layout = @layout([grid(2, 2){0.4w} a{0.3w} b{0.3w}]), size = (1600, 640), STYLE...)
end

const FIGURES = Dict("06-surround-view" => surround_view)

function main(names = collect(keys(FIGURES)))
    mkpath(OUT)
    for name in names
        path = save_svg(FIGURES[name](), joinpath(OUT, name * ".svg"))
        println("wrote ", path, " (", round(Int, filesize(path) / 1024), " KiB)")
    end
end

end # module

isinteractive() || Lecture07SurroundFigures.main(isempty(ARGS) ? collect(keys(Lecture07SurroundFigures.FIGURES)) : ARGS)
