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

# ╔═╡ 308f0803-00cd-4ec7-a06d-880365c9e434
begin
    import Pkg
    Pkg.activate(joinpath(@__DIR__, "..", ".."))
    # The dyad-3.5 kernel ships Plots with the plotly backend and Kaleido, but not GR. Nothing
    # here simulates a Dyad model, so the library itself is not loaded.
    using Plots, PlutoUI
    plotly()
end

# ╔═╡ c4952618-8b38-4571-9904-cf2a697b35e4
begin
    include(joinpath(@__DIR__, "surround_view.jl"))
    using .CameraGeometry, .SurroundView
end

# ╔═╡ d2f19a40-c016-4552-a1d8-ea0b77ee00db
md"""
# Lecture 7 — Surround view

The parking camera's top view, the car seen from above with the road all around it, is not
taken from above. Four wide-angle cameras take it: one in the grille, one on the tailgate, one
under each mirror. Each image goes through the inverse perspective map of the camera notebook
onto **one** metric grid of the road around the car, and where two cameras see the same cell
their maps are blended.

The functions are in `surround_view.jl`, on top of `camera_geometry.jl`. The road is synthetic,
drawn in code: a calibration mat at each corner of the car, where neighboring views overlap, the
two lane lines past the car, a parking bay on the right. The vehicle frame is ISO: `x` forward,
`y` left, `z` up, origin on the road under the middle of the car.
"""

# ╔═╡ 52b06f2c-ecbc-43e7-b906-f48891d14ae5
md"""
### Four cameras

Each is a 640 × 480 pinhole 140° across. The front one sits 0.65 m up in the grille pitched 25°
down, the rear one 0.95 m up on the tailgate pitched 30° down, and the two mirror cameras 1 m up
looking sideways and 55° down, because the road beside the car is close. Real surround cameras
are fisheyes of about 190°; their images are undistorted to this pinhole model first.
"""

# ╔═╡ 2eb2f2bc-fd6b-46b8-897f-d5b9491dddea
begin
    rig = surround_rig()
    scene = surround_scene()
    cells = surround_grid()
end;

# ╔═╡ 0aa6d309-1b26-4457-8b7c-7ef08dccd14c
md"""
### Knock a camera off its calibration

The stitch below always uses the calibrated poses. The sliders move a camera's **real** pitch in
degrees, as a bumped mirror or a heavy load in the boot would: the image it takes changes, the
pose the stitch assumes does not.
"""

# ╔═╡ a812e11f-2a1c-415f-bcd1-701cd2dba90b
@bind pitch_error PlutoUI.combine() do Child
    md"""
    front $(Child("front", Slider(-3.0:0.1:3.0; default = 0.0, show_value = true)))
    rear $(Child("rear", Slider(-3.0:0.1:3.0; default = 0.0, show_value = true)))

    left $(Child("left", Slider(-3.0:0.1:3.0; default = 0.0, show_value = true)))
    right $(Child("right", Slider(-3.0:0.1:3.0; default = 0.0, show_value = true)))
    """
end

# ╔═╡ 4bd0d309-8ee4-4a1a-943a-d6d3c71a6c16
begin
    actual = NamedTuple{keys(rig)}(
        with_pose_error(rig[k]; pitch = deg2rad(pitch_error[k])) for k in keys(rig))
    images = render_views(scene, actual)
end;

# ╔═╡ 1e5a3d70-49bd-49f2-87b7-aae36102fccd
let
    rows, cols = size(images.front)
    # Every second pixel is drawn: the browser would otherwise receive a million cells.
    panels = [heatmap(1:2:cols, 1:2:rows, img[1:2:end, 1:2:end]; c = :grays, clims = (0, 1),
                  yflip = true, aspect_ratio = :equal, colorbar = false,
                  xlims = (0.5, cols + 0.5), ylims = (0.5, rows + 0.5), title = String(name))
              for (name, img) in pairs(images)]
    plot(panels...; layout = (2, 2), size = (900, 700))
end

# ╔═╡ b87df4ca-e097-4867-9b5a-0c5ca83e8028
md"""
### One top view

For every cell of the grid, each camera that sees it contributes its pixel, weighted by how far
that pixel is from its image's border: in an overlap the camera that sees the cell nearer its
image center counts more, and a view fades out instead of ending in a step. The road under the
car, blue, is seen by no camera. Neither is a sliver beside the rear bumper, black: the mirror
cameras do not reach that far back that close to the body, and the rear camera sits behind it.

Tick the box to color each overlap cell by how much the two cameras disagree there.
"""

# ╔═╡ d2f0ab06-af2e-4188-ac11-40d8a84d5102
top = stitch(images, rig, cells);

# ╔═╡ ea7b0132-c6ff-497f-8b48-d743e0b2d254
md"Show the disagreement in the overlaps $(@bind show_seams CheckBox(; default = false))"

# ╔═╡ 423fa285-666a-4daa-bfa0-376b4eef2736
let
    xs, ys = bev_axes(cells)
    # Plots wants ascending axes: reverse both, then flip y so the car's left is on the left.
    p = heatmap(reverse(ys), reverse(xs), reverse(top.image); c = :grays, clims = (0, 1),
        xflip = true, aspect_ratio = :equal, colorbar = false, xlabel = "y, left [m]",
        ylabel = "x, ahead [m]", size = (620, 720), title = "Stitched top view")
    if show_seams
        heatmap!(p, reverse(ys), reverse(xs), reverse(seam_map(top)); c = :reds,
            clims = (0, 1), colorbar = true)
    end
    x0, x1, y0, y1 = CAR_FOOTPRINT
    plot!(p, Shape([y0, y1, y1, y0], [x0, x0, x1, x1]); color = "#0072B2", linewidth = 0,
        label = false)
end

# ╔═╡ 9f6ef4af-974a-4fea-b97a-194de5071f1c
let
    pairs_ = [("front", "left", 1, 3), ("front", "right", 1, 4), ("rear", "left", 2, 3),
        ("rear", "right", 2, 4)]
    rows = join(["| $a / $b | $(round(seam_error(top, i, j); digits = 3)) |"
                 for (a, b, i, j) in pairs_], "\n")
    Markdown.parse("""
    ### Seam error

    The root-mean-square brightness difference between two cameras' maps over the cells both
    see; the road's brightness runs from 0.08 (a dark checker) to 0.95 (paint).

    **All overlaps: $(round(seam_error(top); digits = 3))**

    | overlap | seam error |
    |:--|--:|
    $rows

    With every slider at zero only resampling blur is left, about 0.04. Two degrees of pitch on
    one camera move its share of a corner mat tens of centimeters away from its neighbor's: the
    seam tears, the error over all overlaps rises about fivefold, and the overlaps that camera
    is not part of do not change.
    """)
end

# ╔═╡ 72f040a2-871d-4f6e-9160-067314aa6857
md"""
### Real cameras

`stitch(images, cameras, grid)` takes four images and the four calibrated cameras and nothing
else. Here the images come from `render_views`; four CARLA camera images, or four undistorted
fisheye frames from a car, go into the same call, and the top view comes out the same way. What a
real rig adds is the calibration: the factory parks the car between mats like these and solves
for the poses that make the seams vanish.
"""

# ╔═╡ Cell order:
# ╟─d2f19a40-c016-4552-a1d8-ea0b77ee00db
# ╠═308f0803-00cd-4ec7-a06d-880365c9e434
# ╠═c4952618-8b38-4571-9904-cf2a697b35e4
# ╟─52b06f2c-ecbc-43e7-b906-f48891d14ae5
# ╠═2eb2f2bc-fd6b-46b8-897f-d5b9491dddea
# ╟─0aa6d309-1b26-4457-8b7c-7ef08dccd14c
# ╟─a812e11f-2a1c-415f-bcd1-701cd2dba90b
# ╠═4bd0d309-8ee4-4a1a-943a-d6d3c71a6c16
# ╠═1e5a3d70-49bd-49f2-87b7-aae36102fccd
# ╟─b87df4ca-e097-4867-9b5a-0c5ca83e8028
# ╠═d2f0ab06-af2e-4188-ac11-40d8a84d5102
# ╟─ea7b0132-c6ff-497f-8b48-d743e0b2d254
# ╠═423fa285-666a-4daa-bfa0-376b4eef2736
# ╟─9f6ef4af-974a-4fea-b97a-194de5071f1c
# ╟─72f040a2-871d-4f6e-9160-067314aa6857
