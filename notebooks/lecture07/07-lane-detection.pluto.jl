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

# ╔═╡ 9d540d42-d787-40ef-b91c-cd01379b056e
begin
    import Pkg
    Pkg.activate(joinpath(@__DIR__, "..", ".."))
    # The dyad-3.5 kernel ships Plots with the plotly backend and Kaleido, but not GR. Nothing
    # here simulates a Dyad model, so the library itself is not loaded.
    using Plots, PlutoUI
    plotly()
end

# ╔═╡ b36b0005-41a4-4d90-a82b-fc09b9199518
begin
    include(joinpath(@__DIR__, "camera_geometry.jl"))
    include(joinpath(@__DIR__, "lane_detection.jl"))
    using .CameraGeometry, .LaneDetection
end

# ╔═╡ 5da8ebbf-4dc6-4533-9265-cdf849e016af
md"""
# Lecture 7 — From a road image to the lane

Lane keeping, in Lecture 8, steers on two numbers read at a **look-ahead** distance `L` ahead of
the car:

- the **lateral offset**: how far the car's look-ahead point is from the lane center, in meters,
  **positive when the car is left of the center**;
- the **heading**: the angle between the car's direction and the lane's there, in radians,
  **positive when the car points left of the lane**.

Both follow ISO 8855, `y` left and yaw counterclockwise, like everything in the camera
notebook. This notebook gets them from the front camera's image in four steps, every one a
function in `lane_detection.jl`:

1. warp the image to the **bird's-eye view** (the camera notebook's inverse perspective map);
2. pick out the **paint**: cells brighter than the road on both sides;
3. follow each line away from the car with **sliding windows** and **fit** a curve
   ``y(x) = c_0 + c_1 x + c_2 x^2`` through its paint, in meters;
4. average the two lines into the **lane center** and read the offset and heading at `L`.

The road is the camera notebook's synthetic one; the sliders below move the car in its lane, so
the true answer is known.
"""

# ╔═╡ 357c1fcf-e1b5-4eaa-9de7-2794c6d681ec
md"""
### Where the car is in its lane

**Lateral offset** of the car from the lane center in meters, positive to the left
"""

# ╔═╡ 4d44b612-c503-49f4-89fc-ac4e36b66ca4
@bind offset Slider(-1.0:0.05:1.0; default = 0.4, show_value = true)

# ╔═╡ 46722489-6dda-47e4-8ef6-46c90fdf0faa
md"**Heading** of the car against the lane in degrees, positive turned to the left"

# ╔═╡ 64f2ccbd-aca5-4d2b-bce0-22a74950ba08
@bind heading_deg Slider(-5.0:0.25:5.0; default = 2.0, show_value = true)

# ╔═╡ 2858eaa6-11b6-4169-8b34-6fb347c5d524
md"**Look-ahead** distance in meters, where the two numbers are read"

# ╔═╡ 640c00c4-f3d9-443c-b1d7-16855a88cae5
@bind lookahead Slider(0.0:1.0:30.0; default = 15.0, show_value = true)

# ╔═╡ fefba0f7-b7d0-4708-a338-20cd9932dbb2
begin
    # The Dyad camera block's camera: 1100 px on 1280 × 720, 1.22 m up, level.
    cam = Camera(; f = 1100.0, width = 1280, height = 720, mount_height = 1.22)
    grid = BevGrid(; x_min = 4.0, x_max = 34.0, y_min = -6.0, y_max = 6.0, scale = 10.0)
    heading = deg2rad(heading_deg)
    image = render(SyntheticGround(), camera_in_lane(cam, offset, heading))
    bev = inverse_perspective_map(image, cam, grid)
    fit = detect_lanes(bev, grid)
    xs, ys = bev_axes(grid)
end;

# ╔═╡ 07106781-1bf9-40ad-ac10-1477a5bd774b
md"""
### What the camera sees

The car is moved, not the road: `camera_in_lane` places the car's camera in the lane for the
sliders' offset and heading, and the road is rendered through it. Every step after this one
knows only the image and where the camera is mounted on the car.
"""

# ╔═╡ 4314a011-6bb2-4f16-9b74-6b6ae53e0d59
heatmap(1:2:1280, 1:2:720, image[1:2:end, 1:2:end]; c = :grays, clims = (0, 1), yflip = true,
    aspect_ratio = :equal, colorbar = false, xlims = (0.5, 1280.5), ylims = (0.5, 720.5),
    xlabel = "u [px]", ylabel = "v [px]", size = (900, 520), title = "Front camera")

# ╔═╡ 0fe461de-f6a9-4ece-994b-4c6a4036ac80
md"""
### Paint, and the lines through it

Left: the bird's-eye view, 4 to 34 m ahead, with the fitted lines, the lane center (dashed),
the car's own axis (dotted) and the look-ahead line. Right: the **mask**, each cell's
brightness above the road on both sides 0.2 m away. A line 0.15 m wide is brighter than both of
its sides; a checkerboard square 0.5 m wide is not, so the calibration mat ahead drops out.
The boxes are the sliding windows' search, each re-centered on the paint found below it.
"""

# ╔═╡ 64f614ef-2f13-4685-b270-7ac9ca3ee949
let
    # Plots wants ascending axes: reverse both, then flip y so the car's left is on the left.
    panel(Z, title; kw...) = heatmap(reverse(ys), reverse(xs), reverse(Z); xflip = true,
        aspect_ratio = :equal, colorbar = false, xlims = (-6, 6), ylims = (4, 34),
        xlabel = "y, left [m]", ylabel = "x, ahead [m]", title, legend = false, kw...)
    a = panel(bev, "Bird's-eye view and fit"; c = :grays, clims = (0, 1))
    b = panel(fit.mask, "Paint mask and windows"; c = :viridis, clims = (0, 0.6))
    x = range(grid.x_min, grid.x_max; length = 61)
    for line in (fit.left, fit.right)
        isnothing(line) || plot!(a, lateral.(Ref(line), x), x; color = :orangered, lw = 3)
    end
    if !isnothing(fit.left) && !isnothing(fit.right)
        center = lane_center(fit.left, fit.right)
        plot!(a, lateral.(Ref(center), x), x; color = :orangered, lw = 2, ls = :dash)
    end
    plot!(a, [0, 0], [grid.x_min, grid.x_max]; color = :deepskyblue, lw = 2, ls = :dot)
    hline!(a, [lookahead]; color = :gold, lw = 2)
    for (r1, r2, c1, c2) in vcat(fit.left_boxes, fit.right_boxes)
        (x1, y1), (x2, y2) = ground_point(grid, r1 - 0.5, c1 - 0.5), ground_point(grid, r2 + 0.5, c2 + 0.5)
        plot!(b, [y1, y2, y2, y1, y1], [x1, x1, x2, x2, x1]; color = :white, lw = 1)
    end
    plot(a, b; layout = (1, 2), size = (900, 900))
end

# ╔═╡ 5bf0a15e-6b58-44a9-95fe-975a6779d496
let
    state = lane_state(fit, lookahead)
    truth = lane_truth(offset, heading, lookahead)
    if isnothing(state)
        missing_side = isnothing(fit.left) ? "left" : "right"
        md"**No lane**: the detector found no $(missing_side) line, and says so rather than guess."
    else
        md"""
        ### The two numbers at $(lookahead) m

        |                         | measured | true | error |
        |:------------------------|---------:|-----:|------:|
        | lateral offset [m]      | $(round(state.offset; digits = 3)) | $(round(truth.offset; digits = 3)) | $(round(100 * (state.offset - truth.offset); digits = 1)) cm |
        | heading [°]             | $(round(rad2deg(state.heading); digits = 2)) | $(round(rad2deg(truth.heading); digits = 2)) | $(round(rad2deg(state.heading - truth.heading); digits = 3))° |
        | lane width [m]          | $(round(state.width; digits = 3)) | 3.5 | |

        The offset is read on the look-ahead line, so it is the car's own offset plus what its
        heading adds over the look-ahead: ``e / \cos\psi + L \tan\psi``. At `L = 0` it is the
        car's offset itself. A car left of center and pointing left reads both numbers
        positive, and lane keeping steers right, a negative ISO steering angle, to bring both
        back to zero.
        """
    end
end

# ╔═╡ 9e566832-5c27-4571-bbf3-64270586614d
md"""
### What breaks it

The fit is only as good as the bird's-eye view under it. Map the image with a pitch half a degree
off, as the camera notebook's calibration slider does, and the lines converge: the lane reads
3.38 m wide at 5 m and 2.75 m at 30 m. Both lines shrink toward the car's axis, not toward the
lane center, so a car parallel to the lane 0.4 m left of center reads 0.36 m and −0.16° at
15 m. A car ahead covers the paint, worn markings leave a side with `nothing`, and a junction or
a merging lane puts a third line in the search band; the synthetic road has none of those, real
camera frames do.
"""

# ╔═╡ Cell order:
# ╟─5da8ebbf-4dc6-4533-9265-cdf849e016af
# ╠═9d540d42-d787-40ef-b91c-cd01379b056e
# ╠═b36b0005-41a4-4d90-a82b-fc09b9199518
# ╟─357c1fcf-e1b5-4eaa-9de7-2794c6d681ec
# ╟─4d44b612-c503-49f4-89fc-ac4e36b66ca4
# ╟─46722489-6dda-47e4-8ef6-46c90fdf0faa
# ╟─64f2ccbd-aca5-4d2b-bce0-22a74950ba08
# ╟─2858eaa6-11b6-4169-8b34-6fb347c5d524
# ╟─640c00c4-f3d9-443c-b1d7-16855a88cae5
# ╠═fefba0f7-b7d0-4708-a338-20cd9932dbb2
# ╟─07106781-1bf9-40ad-ac10-1477a5bd774b
# ╠═4314a011-6bb2-4f16-9b74-6b6ae53e0d59
# ╟─0fe461de-f6a9-4ece-994b-4c6a4036ac80
# ╠═64f614ef-2f13-4685-b270-7ac9ca3ee949
# ╟─5bf0a15e-6b58-44a9-95fe-975a6779d496
# ╟─9e566832-5c27-4571-bbf3-64270586614d
