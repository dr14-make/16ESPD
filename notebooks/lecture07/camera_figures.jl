"""
Writes the Lecture 7 deck's camera-geometry figures into `slides/decks/lecture-07/public/figures/`.

    julia +dyad-3.5.0 --project=. notebooks/lecture07/camera_figures.jl

Each is the camera notebook's view at its default sliders, the Dyad camera block's camera
(f = 1100 px on 1280 × 720, 1.22 m high, level):

- `06-camera-view`: the synthetic road through that camera, the horizon, and a lane-line point
  20 m ahead landing on its pixel;
- `06-depth-error`: the range error of one pixel against distance, `d²/(f h)`;
- `06-bird-eye`: the camera image beside its inverse perspective map.
"""
module Lecture07CameraFigures

using Plots
import PlotlyBase, PlotlyKaleido
plotly()
include(joinpath(@__DIR__, "..", "..", "scripts", "plotly_svg.jl"))
include(joinpath(@__DIR__, "camera_geometry.jl"))
using .CameraGeometry

const OUT = normpath(@__DIR__, "..", "..", "slides", "decks", "lecture-07", "public", "figures")

# Okabe-Ito, as the deck's other Lecture 7 figures.
const BLUE = "#0072B2"
const VERMILLION = "#D55E00"
const ORANGE = "#E69F00"

const STYLE = (; grid = true, gridalpha = 0.25, legend = false, left_margin = 10Plots.mm,
    bottom_margin = 7Plots.mm, top_margin = 1Plots.mm, right_margin = 4Plots.mm,
    guidefontsize = 16, tickfontsize = 14, titlefontsize = 17)

# For a figure that fills part of a slide's width, so its text stays legible.
const PART = (; STYLE..., guidefontsize = 22, tickfontsize = 20, titlefontsize = 22)

const F, H = 1100.0, 1.22
const CAM = Camera(; f = F, width = 1280, height = 720, mount_height = H)
const IMAGE = render(SyntheticGround(), CAM; supersample = 3)

"""
    gray(x, y, Z; kw...)

A grayscale heatmap of `Z`, rows over `y`, on the image's own 0–1 scale.
"""
gray(x, y, Z; kw...) = heatmap(x, y, Z; c = :grays, clims = (0, 1), colorbar = false, kw...)

function image_panel(; title)
    p = gray(1:1280, 1:720, IMAGE; yflip = true, aspect_ratio = :equal, xlims = (0.5, 1280.5),
        ylims = (0.5, 720.5), xlabel = "u [px]", ylabel = "v [px]", title)
    hline!(p, [horizon_row(CAM)]; color = ORANGE, ls = :dash, lw = 3)
    return p
end

function camera_view()
    p = image_panel(; title = "Level camera, 1.22 m up: <span style=\"color:$ORANGE\">horizon</span>" *
                             " on the principal row")
    point = (20.0, -1.75, 0.0)
    u, v = project(CAM, point)
    plot!(p, [u, u], [horizon_row(CAM), v]; color = VERMILLION, lw = 3)
    scatter!(p, [u], [v]; color = VERMILLION, markersize = 10, markerstrokewidth = 0)
    annotate!(p, u + 18, (horizon_row(CAM) + v) / 2,
        text("Δv = f h / d = $(round(v - horizon_row(CAM); digits = 1)) px at 20 m",
            20, VERMILLION, :left))
    return plot(p; size = (1100, 720), PART...)
end

function depth_error()
    d = 2.0:0.5:100.0
    p = plot(d, distance_error.(d; f = F, h = H); color = BLUE, lw = 4, xlims = (0, 100),
        ylims = (0, 8), xlabel = "distance d [m]", ylabel = "range error for 1 px [m]",
        title = "Range error of 1 px: f = 1100 px, h = 1.22 m")
    marks = [10.0, 40.0, 80.0]
    errs = distance_error.(marks; f = F, h = H)
    scatter!(p, marks, errs; color = VERMILLION, markersize = 9, markerstrokewidth = 0)
    for (m, e) in zip(marks, errs)
        label = e < 1 ? "$(round(Int, 100e)) cm at $(Int(m)) m" : "$(round(e; digits = 1)) m at $(Int(m)) m"
        # Labels sit above left of their dot, except where that would leave the axes.
        right = m < 20
        annotate!(p, m + (right ? 1 : -2), e + (right ? 1.0 : 0.5),
            text(label, 20, VERMILLION, right ? :left : :right))
    end
    return plot(p; size = (1000, 640), PART...)
end

function bird_eye()
    cells = BevGrid(; x_min = 4.0, x_max = 28.0, y_min = -6.0, y_max = 6.0, scale = 20.0)
    bev = inverse_perspective_map(IMAGE, CAM, cells)
    xs, ys = bev_axes(cells)
    a = image_panel(; title = "Camera image")
    b = gray(reverse(ys), reverse(xs), reverse(bev); xflip = true, aspect_ratio = :equal,
        xlims = (-6, 6), ylims = (4, 28), xticks = -4:4:4, xlabel = "y, left [m]",
        ylabel = "x, ahead [m]", title = "Bird's-eye view")
    return plot(a, b; layout = grid(1, 2; widths = [0.64, 0.36]), size = (1000, 460), PART...)
end

const FIGURES = Dict("06-camera-view" => camera_view, "06-depth-error" => depth_error,
    "06-bird-eye" => bird_eye)

function main(names = collect(keys(FIGURES)))
    mkpath(OUT)
    for name in names
        path = save_svg(FIGURES[name](), joinpath(OUT, name * ".svg"))
        println("wrote ", path, " (", round(Int, filesize(path) / 1024), " KiB)")
    end
end

end # module

isinteractive() || Lecture07CameraFigures.main(isempty(ARGS) ? collect(keys(Lecture07CameraFigures.FIGURES)) : ARGS)
