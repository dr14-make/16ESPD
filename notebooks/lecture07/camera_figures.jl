"""
Writes the Lecture 7 deck's camera-geometry figures into `slides/decks/lecture-07/public/figures/`.

    julia +dyad-3.5.0 --project=. notebooks/lecture07/camera_figures.jl

Each is the camera notebook's view at its default sliders, the Dyad camera block's camera
(f = 1100 px on 1280 × 720, 1.22 m high, level):

- `06-camera-view`: the synthetic road through that camera, the horizon, and a lane-line point
  20 m ahead landing on its pixel;
- `06-depth-error`: the range error of one pixel against distance, `d²/(f h)`;
- `06-bird-eye`: the camera image beside its inverse perspective map;
- `06-calibration`: a checkerboard photographed in four poses by a camera with barrel distortion,
  its detected corners and the corners reprojected by a least-squares calibration fit to them.
"""
module Lecture07CameraFigures

using Plots, Random, LinearAlgebra
import PlotlyBase, PlotlyKaleido, ForwardDiff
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

# A calibration on synthetic photos: a board of 9 × 6 inner corners, 8 cm squares, seen in four
# poses by a camera with barrel distortion. The corners are found with 0.25 px of noise; the fit
# solves for f, the principal point, k1, k2 and every board pose at once, as Zhang's method does
# after its closed-form start. It starts here from the nominal values instead.
const BOARD = [(0.08 * i, 0.08 * j, 0.0) for j in 0:5 for i in 0:8]
const LENS = (; f = 1100.0, cx = 640.5, cy = 360.5, k1 = -0.28, k2 = 0.09)
const POSES = [  # Rodrigues rotation, then translation of the board's corner, camera frame (m)
    ([0.45, -0.40, 0.05], [-0.95, -0.55, 1.9]),
    ([-0.40, 0.50, -0.10], [0.25, -0.60, 1.9]),
    ([0.50, 0.45, 0.20], [-0.90, 0.00, 1.9]),
    ([-0.45, -0.50, -0.20], [0.30, 0.05, 2.0]),
]
const CORNER_NOISE = 0.25

function rodrigues(w)
    θ = sqrt(sum(abs2, w) + 1e-30)
    k = w ./ θ
    Kx = [0 -k[3] k[2]; k[3] 0 -k[1]; -k[2] k[1] 0]
    return I + sin(θ) * Kx + (1 - cos(θ)) * Kx * Kx
end

"Pixel of board point `p` for the lens `(f, cx, cy, k1, k2)` and the board pose `(w, t)`."
function lens_project(lens, w, t, p)
    X = rodrigues(w) * collect(p) .+ t
    x, y = X[1] / X[3], X[2] / X[3]
    r2 = x^2 + y^2
    g = 1 + lens[4] * r2 + lens[5] * r2^2
    return (lens[1] * g * x + lens[2], lens[1] * g * y + lens[3])
end

function pack(lens, poses)
    return vcat(collect(lens), (vcat(w, t) for (w, t) in poses)...)
end
unpack(θ) = (θ[1:5], [(θ[6 + 6k:8 + 6k], θ[9 + 6k:11 + 6k]) for k in 0:(length(POSES) - 1)])

function residuals(θ, seen)
    lens, poses = unpack(θ)
    out = eltype(θ)[]
    for (k, (w, t)) in enumerate(poses), (n, p) in enumerate(BOARD)
        u, v = lens_project(lens, w, t, p)
        push!(out, u - seen[k][n][1], v - seen[k][n][2])
    end
    return out
end

"Levenberg–Marquardt on the stacked reprojection residuals."
function calibrate(seen, θ)
    λ = 1e-3
    cost(θ) = sum(abs2, residuals(θ, seen))
    for _ in 1:200
        r = residuals(θ, seen)
        J = ForwardDiff.jacobian(x -> residuals(x, seen), θ)
        A, g = J' * J, J' * r
        step = -(A + λ * Diagonal(diag(A))) \ g
        if cost(θ + step) < cost(θ)
            θ, λ = θ + step, λ / 3
            norm(step) < 1e-10 * (1 + norm(θ)) && break
        else
            λ *= 5
        end
    end
    return θ
end

function calibration_fit()
    truth = pack([LENS.f, LENS.cx, LENS.cy, LENS.k1, LENS.k2], POSES)
    rng = MersenneTwister(7)
    clean = [[lens_project(truth[1:5], w, t, p) for p in BOARD] for (w, t) in POSES]
    seen = [[(u + CORNER_NOISE * randn(rng), v + CORNER_NOISE * randn(rng)) for (u, v) in view]
            for view in clean]
    start = pack([1000.0, 640.5, 360.5, 0.0, 0.0],
        [(w .+ 0.05, t .+ [0.05, -0.05, 0.1]) for (w, t) in POSES])
    θ = calibrate(seen, start)
    r = residuals(θ, seen)
    rms = sqrt(sum(abs2, r) / (length(r) ÷ 2))
    lens, poses = unpack(θ)
    fitted = [[lens_project(lens, w, t, p) for p in BOARD] for (w, t) in poses]
    return (; seen, fitted, lens, rms)
end

function calibration()
    fit = calibration_fit()
    colors = [BLUE, VERMILLION, "#009E73", ORANGE]
    a = plot(; yflip = true, aspect_ratio = :equal, xlims = (0.5, 1280.5), ylims = (0.5, 720.5),
        xlabel = "u [px]", ylabel = "v [px]",
        title = "Four photos of one board: corners found ●, reprojected ✕")
    for (k, (seen, fitted)) in enumerate(zip(fit.seen, fit.fitted))
        scatter!(a, first.(seen), last.(seen); color = colors[k], markersize = 7, markerstrokewidth = 0)
        scatter!(a, first.(fitted), last.(fitted); color = :black, marker = :xcross, markersize = 2.5)
    end
    k, n = 3, 1
    (us, vs), (uf, vf) = fit.seen[k][n], fit.fitted[k][n]
    b = plot(; yflip = true, aspect_ratio = :equal, xlims = (uf - 1, uf + 1), ylims = (vf - 1, vf + 1),
        xticks = (round(uf) - 1):1:(round(uf) + 1), yticks = (round(vf) - 1):1:(round(vf) + 1),
        gridalpha = 0.6, xlabel = "u [px]", ylabel = "v [px]",
        title = "One corner, ±1 px")
    scatter!(b, [us], [vs]; color = colors[k], markersize = 16, markerstrokewidth = 0)
    scatter!(b, [uf], [vf]; color = :black, marker = :xcross, markersize = 14)
    l = fit.lens
    println("calibration: f = $(round(l[1]; digits = 1)), c = ($(round(l[2]; digits = 1)), ",
        "$(round(l[3]; digits = 1))), k1 = $(round(l[4]; digits = 3)), k2 = $(round(l[5]; digits = 3)), ",
        "RMS reprojection $(round(fit.rms; digits = 3)) px")
    p = plot(a, b; layout = grid(1, 2; widths = [0.7, 0.3]), size = (1000, 400), PART...,
        titlefontsize = 18)
    return p
end

const FIGURES = Dict("06-camera-view" => camera_view, "06-depth-error" => depth_error,
    "06-bird-eye" => bird_eye, "06-calibration" => calibration)

function main(names = collect(keys(FIGURES)))
    mkpath(OUT)
    for name in names
        path = save_svg(FIGURES[name](), joinpath(OUT, name * ".svg"))
        println("wrote ", path, " (", round(Int, filesize(path) / 1024), " KiB)")
    end
end

end # module

isinteractive() || Lecture07CameraFigures.main(isempty(ARGS) ? collect(keys(Lecture07CameraFigures.FIGURES)) : ARGS)
