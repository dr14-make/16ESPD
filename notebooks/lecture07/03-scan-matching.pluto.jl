### A Pluto.jl notebook ###
# v1.0.3

using Markdown
using InteractiveUtils

# This Pluto notebook uses @bind for interactivity. When running this notebook outside of Pluto, the following 'mock version' of @bind gives bound variables a default value (instead of an error).
macro bind(def, element)
    #! format: off
    return quote
        local iv = try Base.loaded_modules[Base.PkgId(Base.UUID("6e696c72-6542-2067-7265-42206c756150"), "AbstractPlutoDingetjes")].Bonds.initial_value catch; b -> missing; end
        local el = $(esc(element))
        global $(esc(def)) = Core.applicable(Base.get, el) ? Base.get(el) : iv(el)
        el
    end
    #! format: on
end

# ╔═╡ 056db8a7-217f-4667-baf6-11a6912c76cd
begin
    import Pkg
    Pkg.activate(joinpath(@__DIR__, "..", ".."))
    # The dyad-3.5 kernel ships Plots with the plotly backend and Kaleido, but not GR.
    using Plots, PlutoUI, Printf, Random
    plotly()
    default(fontfamily = "sans-serif", background_color = :white)
    include(joinpath(@__DIR__, "scan_matching.jl"))
    using .ScanMatching
end

# ╔═╡ f66cc27a-f26e-4bed-8d32-bf7007084e68
md"""
# Lecture 7 — Where exactly am I? Lidar scan matching

A lidar car knows where it is to a few centimeters by laying its scan on a map recorded
earlier. This notebook does it in 2D, from above:

1. a street recorded as a **point map**: building fronts, side-street corners, poles;
2. a **scan** from the car, with range noise and a 30 m range, in the car's own frame;
3. **ICP**, iterative closest point, shifting and turning the scan onto the map, one iteration
   at a time; the shift and turn it ends at is the car's **pose**;
4. the same iterations seen from the car, where the map moves and the car stands still;
5. a street with no features, where the match slides.
"""

# ╔═╡ d40c50ce-2b69-43ad-a124-86b23027da4d
begin
    street = street_world()
    street_map = map_points(street)
    # Where the car really is: unknown to the car, known to us to grade the match.
    truth = Pose(3.0, -1.0, deg2rad(10))
    scan = take_scan(street, truth; rng = MersenneTwister(1))
    # A sparser copy of the same map to draw: thousands fewer points, the same picture.
    street_drawn = map_points(street; spacing = 0.25)
end;

# ╔═╡ feeb7a9a-079a-41b4-9c72-cdcc1fec5ed0
begin
    MAP_COLOR = "#9aa6b2"
    SCAN_COLOR = "#1f5fa8"
    CAR_COLOR = "#2e8b57"

    xy(ps) = (first.(ps), last.(ps))

    # The car as a dot at its position with a stroke along its heading.
    function car!(p, pose; color, label = "car")
        tip = transform(pose, Point(4.0, 0.0))
        plot!(p, [pose.x, tip[1]], [pose.y, tip[2]]; color, linewidth = 3, label = "")
        scatter!(p, [pose.x], [pose.y]; color, markersize = 7, markerstrokecolor = :black,
            label)
    end

    function scene(map, scan_points, pose; title = "", xlims = (-32, 38), ylims = (-16, 16),
            car_color = SCAN_COLOR, legend = :topright)
        p = plot(; aspect_ratio = :equal, xlims, ylims, title, legend,
            xlabel = "x (m)", ylabel = "y (m)", size = (700, 360))
        inside(q) = xlims[1] <= q[1] <= xlims[2] && ylims[1] <= q[2] <= ylims[2]
        scatter!(p, xy(filter(inside, map))...; markersize = 1.2, markerstrokewidth = 0,
            color = MAP_COLOR, label = "map")
        scatter!(p, xy(scan_points)...; markersize = 2, markerstrokewidth = 0,
            color = SCAN_COLOR, label = "scan")
        return car!(p, pose; color = car_color)
    end
end;

# ╔═╡ 8070785a-f470-4fa4-ae0a-248f52c55140
md"""
## The map and the scan

Left, the map in its own frame (meters along and across the street), and the car where it
really is. Right, what the lidar hands over: points in the car's own frame, the car at the
origin, heading along x. Nothing in the scan says where on the street it was taken.
"""

# ╔═╡ 097127ed-d097-4b7f-b2e8-0554e27690e3
plot(
    scene(street_drawn, transform(truth, scan), truth; title = "map, car where it is",
        car_color = CAR_COLOR),
    scene(Point[], scan, Pose(0, 0, 0); title = "scan, in the car's frame",
        xlims = (-35, 35), legend = false),
    layout = (1, 2), size = (1000, 360))

# ╔═╡ 1569e217-7137-4775-9802-f1d810870301
md"""
## Matching the scan to the map

The car starts from a guess, from GPS or from where it was a scan ago: here the truth plus an
error you set. Each ICP iteration pairs every scan point with its nearest map point, then
solves for the shift and turn that lays the pairs on top of each other best. That move puts the
scan in a new place, the pairs change, and it repeats until the scan stops moving.

**Starting error along the street** (m) and **in heading** (°):
"""

# ╔═╡ 74a7611f-64de-4421-85e0-572ab643ce0d
@bind start_dx Slider(-2.0:0.25:2.0; default = 1.0, show_value = true)

# ╔═╡ 7793d9ac-c172-43cd-986a-13120f3c2c85
@bind start_dθ Slider(-10:1:10; default = 5, show_value = true)

# ╔═╡ 3cad2ac8-f28f-41f6-b819-7f2ed1c204f1
begin
    start = Pose(truth.x + start_dx, truth.y, truth.θ + deg2rad(start_dθ))
    result = icp(scan, street_map; initial = start)
end;

# ╔═╡ a7ef4263-7631-4f2c-b489-c69553a69a5f
md"**Iteration**, 0 is the starting guess:"

# ╔═╡ ae9dde70-5212-44b6-8a3f-9b854ddfa738
@bind k Slider(0:(length(result.history) - 1); default = 0, show_value = true)

# ╔═╡ 3dfa8396-8cbc-48c3-bd59-4c4ae513c8be
begin
    pose_k = result.history[k + 1]
    error_k = pose_error(pose_k, truth)
    scene(street_drawn, transform(pose_k, scan), pose_k;
        title = @sprintf("iteration %d: off by %.3f m, %.2f°", k, error_k.distance,
            rad2deg(error_k.dθ)))
end

# ╔═╡ 2dfbfc93-541e-4d37-81e2-ae2b2cd7ead5
let
    e = pose_error(result.pose, truth)
    Markdown.parse("""
    After **$(length(result.history) - 1)** iterations the match $(result.converged ? "has settled" : "has not settled yet"):
    the estimated pose is off by **$(@sprintf("%.1f", 100 * e.distance)) cm** and
    **$(@sprintf("%.3f", rad2deg(e.dθ)))°**, from a start $(@sprintf("%.2f", abs(start_dx))) m and
    $(abs(start_dθ))° off. GPS alone gives meters.

    The first iterations take big steps; the last ones creep. The scan's points along the
    building fronts pull it across the street at once, but only the few surfaces that face
    along the street (side-street corners, recesses, poles) pull it along, so that direction
    settles last.
    """)
end

# ╔═╡ 9f96437b-479d-451d-8ec0-d6913b66dbd7
md"""
## In the car's own frame, the map moves

> "The engines don't move the ship at all. The ship stays where it is, and the engines move the
> universe around it." — Professor Farnsworth, *Futurama*

The same iterations, drawn the way the car sees them: the scan stays where the lidar measured
it, with the car at the origin, and it is the **map** that is shifted and turned until it lines
up. The move that brings the map onto the scan is the inverse of the car's pose: read
backwards, it says where the car is.
"""

# ╔═╡ c37aa103-5680-4626-be6d-73a4e2a9d658
scene(transform(inverse(pose_k), street_drawn), scan, Pose(0, 0, 0);
    title = @sprintf("iteration %d, car's frame: the map moves", k), xlims = (-35, 35))

# ╔═╡ 9c673663-e33c-489d-9306-f128e5738e66
md"""
## A street with nothing on it

Now a long straight road between two plain walls, and the same kind of start: a meter off
along the road, a little off across it and in heading. Every surface the lidar sees faces
across the road. ICP fixes the across-road position and the heading, but nothing pulls it
along: the scan **slides along the walls** and stops wherever the starting guess put it.
"""

# ╔═╡ e9fa1142-2451-4a52-a2a2-0b98be9b55a9
begin
    corridor = corridor_world()
    corridor_map = map_points(corridor)
    corridor_truth = Pose(0.0, 0.5, deg2rad(2))
    corridor_scan = take_scan(corridor, corridor_truth; rng = MersenneTwister(1))
    corridor_start = Pose(corridor_truth.x + 1.0, corridor_truth.y + 0.3,
        corridor_truth.θ + deg2rad(5))
    corridor_result = icp(corridor_scan, corridor_map; initial = corridor_start)
    corridor_error = pose_error(corridor_result.pose, corridor_truth)
end;

# ╔═╡ c1121670-bdb1-463d-b678-6fc146f6c4b1
let
    p = scene(map_points(corridor; spacing = 0.25), transform(corridor_result.pose, corridor_scan),
        corridor_result.pose; xlims = (-35, 35), ylims = (-12, 12),
        title = @sprintf("matched, still %.2f m off along the road", corridor_error.dx))
    car!(p, corridor_truth; color = CAR_COLOR, label = "car where it is")
end

# ╔═╡ 392cc85e-0161-4993-8ddd-3c8f11353cf0
let
    street_info = translation_information(scan, street_map, result.pose)
    corridor_info = translation_information(corridor_scan, corridor_map,
        corridor_result.pose)
    Markdown.parse("""
    How firmly a scan fixes the car's position can be read before any matching: a surface
    only pushes back along its own normal. Sum the normals the scan points land on, and the
    **condition** compares the weakest direction with the strongest: 1 is surfaces facing
    every way, 0 a direction nothing constrains.

    | | condition | weakest direction | along-road error after ICP |
    |---|---|---|---|
    | street | $(@sprintf("%.3f", street_info.condition)) | ($(@sprintf("%.2f", street_info.weakest[1])), $(@sprintf("%.2f", street_info.weakest[2]))) | $(@sprintf("%.1f", 100 * abs(pose_error(result.pose, truth).dx))) cm |
    | plain walls | $(@sprintf("%.3f", corridor_info.condition)) | ($(@sprintf("%.2f", corridor_info.weakest[1])), $(@sprintf("%.2f", corridor_info.weakest[2]))) | $(@sprintf("%.1f", 100 * abs(corridor_error.dx))) cm |

    Even the street is weak along the road, which is why its last iterations creep; the plain
    walls are blind to it. A localizer that knows its condition can say so and fall back on
    odometry instead of trusting the match. This is why an HD map records every pole, sign
    and curb it can, and part of why a camera-only car does without maps altogether (Lecture
    9): in a tunnel or on an open road the map has little to match against.
    """)
end

# ╔═╡ 0f3e2d47-8b1a-4c3e-9f6d-5a2b7c8e1d90
md"""
## The deck's figure

The scan from the starting guess (1 m along the street and 5° off) and after ICP, side by
side. `export_scan_matching_figure.jl` writes it to the deck's `05-scan-matching` slot.
"""

# ╔═╡ 6b5c4a39-2e1f-4d8a-b7c6-1f0e9d8c7b6a
scan_matching_figure = let
    fixed = icp(scan, street_map; initial = Pose(truth.x + 1.0, truth.y, truth.θ + deg2rad(5)))
    before, after = first(fixed.history), fixed.pose
    e = pose_error(after, truth)
    plot(
        scene(street_drawn, transform(before, scan), before;
            title = "before: the scan (blue) where the guess puts it", legend = false),
        scene(street_drawn, transform(after, scan), after;
            title = @sprintf("after ICP: on the map (gray), off by %.0f mm", 1000 * e.distance),
            legend = false),
        layout = (1, 2), size = (1100, 360))
end

# ╔═╡ Cell order:
# ╠═056db8a7-217f-4667-baf6-11a6912c76cd
# ╟─f66cc27a-f26e-4bed-8d32-bf7007084e68
# ╠═d40c50ce-2b69-43ad-a124-86b23027da4d
# ╟─feeb7a9a-079a-41b4-9c72-cdcc1fec5ed0
# ╟─8070785a-f470-4fa4-ae0a-248f52c55140
# ╟─097127ed-d097-4b7f-b2e8-0554e27690e3
# ╟─1569e217-7137-4775-9802-f1d810870301
# ╟─74a7611f-64de-4421-85e0-572ab643ce0d
# ╟─7793d9ac-c172-43cd-986a-13120f3c2c85
# ╠═3cad2ac8-f28f-41f6-b819-7f2ed1c204f1
# ╟─a7ef4263-7631-4f2c-b489-c69553a69a5f
# ╟─ae9dde70-5212-44b6-8a3f-9b854ddfa738
# ╟─3dfa8396-8cbc-48c3-bd59-4c4ae513c8be
# ╟─2dfbfc93-541e-4d37-81e2-ae2b2cd7ead5
# ╟─9f96437b-479d-451d-8ec0-d6913b66dbd7
# ╟─c37aa103-5680-4626-be6d-73a4e2a9d658
# ╟─9c673663-e33c-489d-9306-f128e5738e66
# ╠═e9fa1142-2451-4a52-a2a2-0b98be9b55a9
# ╟─c1121670-bdb1-463d-b678-6fc146f6c4b1
# ╟─392cc85e-0161-4993-8ddd-3c8f11353cf0
# ╟─0f3e2d47-8b1a-4c3e-9f6d-5a2b7c8e1d90
# ╟─6b5c4a39-2e1f-4d8a-b7c6-1f0e9d8c7b6a
