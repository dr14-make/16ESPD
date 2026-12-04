"""
Writes the Lecture 7 deck's lane-fit figure into `slides/decks/lecture-07/public/figures/`.

    julia +dyad-3.5.0 --project=. notebooks/lecture07/lane_figures.jl

`06-lane-fit`: the lane-detection notebook's view at its default sliders. The Dyad camera
block's camera (f = 1100 px on 1280 × 720, 1.22 m high, level) on a car 0.4 m left of the lane
center and turned 2° left; the synthetic road warped to a bird's-eye view, the fitted lines and
lane center, and the offset and heading read at a 15 m look-ahead. Drawn with the car heading
right, so the car's left is up, and stretched across the lane so the offset shows.
"""
module Lecture07LaneFigures

using Plots
import PlotlyBase, PlotlyKaleido
plotly()
include(joinpath(@__DIR__, "..", "..", "scripts", "plotly_svg.jl"))
include(joinpath(@__DIR__, "camera_geometry.jl"))
include(joinpath(@__DIR__, "lane_detection.jl"))
using .CameraGeometry, .LaneDetection

const OUT = normpath(@__DIR__, "..", "..", "slides", "decks", "lecture-07", "public", "figures")

# Okabe-Ito, as the deck's other Lecture 7 figures.
const BLUE = "#0072B2"
const VERMILLION = "#D55E00"
const ORANGE = "#E69F00"

const STYLE = (; grid = false, legend = false, left_margin = 10Plots.mm,
    bottom_margin = 7Plots.mm, top_margin = 6Plots.mm, right_margin = 4Plots.mm,
    guidefontsize = 24, tickfontsize = 22, titlefontsize = 24)

const OFFSET, HEADING, LOOKAHEAD = 0.4, deg2rad(2.0), 15.0

function lane_fit()
    cam = Camera(; f = 1100.0, width = 1280, height = 720, mount_height = 1.22)
    grid = BevGrid(; x_min = 4.0, x_max = 34.0, y_min = -4.0, y_max = 4.0, scale = 20.0)
    image = render(SyntheticGround(), camera_in_lane(cam, OFFSET, HEADING); supersample = 3)
    bev = inverse_perspective_map(image, cam, grid)
    fit = detect_lanes(bev, grid)
    state = lane_state(fit, LOOKAHEAD)
    center = lane_center(fit.left, fit.right)
    xs, ys = bev_axes(grid)

    off = round(state.offset; digits = 2)
    hd = round(rad2deg(state.heading); digits = 1)
    p = heatmap(reverse(xs), reverse(ys), permutedims(reverse(bev)); c = :grays,
        clims = (0, 1), colorbar = false, xlims = (-2, 34),
        ylims = (-4, 4), xlabel = "x, ahead [m]", ylabel = "y, left [m]",
        title = "At $(Int(LOOKAHEAD)) m: offset <span style=\"color:$ORANGE\">+$off m</span>," *
                " heading <span style=\"color:$ORANGE\">+$(hd)°</span>")
    x = range(grid.x_min, grid.x_max; length = 61)
    for line in (fit.left, fit.right)
        plot!(p, x, lateral.(Ref(line), x); color = VERMILLION, lw = 4)
    end
    plot!(p, x, lateral.(Ref(center), x); color = VERMILLION, lw = 3, ls = :dash)

    # The car, its axis out to the look-ahead, and the offset read there.
    plot!(p, [-1.5, 2.5, 2.5, -1.5, -1.5], [-0.9, -0.9, 0.9, 0.9, -0.9]; color = BLUE, lw = 3,
        fill = (0, 0.25, BLUE))
    plot!(p, [-1.5, grid.x_max], [0, 0]; color = BLUE, lw = 3, ls = :dot)
    plot!(p, [LOOKAHEAD, LOOKAHEAD], [-4, 4]; color = ORANGE, lw = 2)
    yc = lateral(center, LOOKAHEAD)
    plot!(p, [LOOKAHEAD, LOOKAHEAD], [yc, 0]; color = ORANGE, lw = 6)
    annotate!(p, LOOKAHEAD + 0.6, yc / 2, text("offset", 22, ORANGE, :left))
    return plot(p; size = (800, 380), STYLE...)
end

const FIGURES = Dict("06-lane-fit" => lane_fit)

function main(names = collect(keys(FIGURES)))
    mkpath(OUT)
    for name in names
        path = save_svg(FIGURES[name](), joinpath(OUT, name * ".svg"))
        println("wrote ", path, " (", round(Int, filesize(path) / 1024), " KiB)")
    end
end

end # module

isinteractive() || Lecture07LaneFigures.main(isempty(ARGS) ? collect(keys(Lecture07LaneFigures.FIGURES)) : ARGS)
