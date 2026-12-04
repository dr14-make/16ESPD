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

# ╔═╡ 796de2a3-28bf-4c78-b916-cddb3b1ec088
begin
    import Pkg
    Pkg.activate(joinpath(@__DIR__, "..", ".."))
    # The dyad-3.5 kernel ships Plots with the plotly backend and Kaleido, but not GR. Nothing
    # here simulates a Dyad model, so the library itself is not loaded.
    using Plots, PlutoUI
    plotly()
end

# ╔═╡ c1172b0d-818a-466f-b801-226e84b6cc29
begin
    include(joinpath(@__DIR__, "camera_geometry.jl"))
    using .CameraGeometry
end

# ╔═╡ 221723f9-2240-4040-b987-c73529a8c5ef
md"""
# Lecture 7 — The camera chain

A camera turns a point in the world into a pixel in three steps, and every step is a few lines of
plain Julia in `camera_geometry.jl`:

1. **mounting pose** (extrinsics): where the camera sits on the car and where it looks;
2. **projection**: the point, now in the camera's frame, goes through the pinhole;
3. **intrinsics** `K`: the focal length and the principal point turn that into a pixel.

Going back is the hard part. A pixel is a direction, not a distance. On a flat road the
direction meets the ground in exactly one point, and that is all the flat-ground range of the
Dyad camera block and the bird's-eye view use.

The road below is synthetic: a calibration checkerboard ahead and one to the left, two lane
lines 3.5 m apart, a parking bay on the right. The vehicle frame is ISO: `x` forward, `y` left,
`z` up, origin on the road.
"""

# ╔═╡ 07b15525-51e9-453a-bf97-1d210c080fc4
md"""
### Intrinsics and mounting pose

**Focal length** `f` in pixels: the Dyad camera block uses 1100 px on a 1280 × 720 image, about
60° across.
"""

# ╔═╡ 592f5c95-934d-4c5a-9799-8e8717d536e5
@bind f Slider(400.0:50.0:2000.0; default = 1100.0, show_value = true)

# ╔═╡ 5b7cc5be-d767-4b06-91be-ad2184637b06
md"**Mounting height** in meters (Dyad: 1.22 m, behind the windshield)"

# ╔═╡ 12a7ac9e-4abe-4525-ae83-d58eb2f099af
@bind mount_height Slider(0.5:0.02:2.5; default = 1.22, show_value = true)

# ╔═╡ db64286a-efaf-423e-b9a3-f4be1468de86
md"**Pitch** in degrees, positive tilts the camera down toward the road"

# ╔═╡ dfec1bc4-e5c2-4f3c-bcd8-aabe20da8277
@bind pitch_deg Slider(-5.0:0.5:30.0; default = 0.0, show_value = true)

# ╔═╡ e4d56241-1cb4-4d2a-81fb-77da1e72880e
md"**Yaw** in degrees, positive turns the camera to the left"

# ╔═╡ 79ec92d3-6795-4c26-aed8-00fd6c9c6644
@bind yaw_deg Slider(-30.0:1.0:30.0; default = 0.0, show_value = true)

# ╔═╡ f45ecc6a-f77b-497f-b5e0-dc243073e9ee
begin
    cam = Camera(; f, width = 1280, height = 720, mount_height,
        pitch = deg2rad(pitch_deg), yaw = deg2rad(yaw_deg))
    K = intrinsic_matrix(cam.intrinsics)
    R, t = extrinsics(cam.pose)
    md"""
    ``K`` = $(round.(K; digits = 1))

    ``R`` = $(round.(R; digits = 3)), ``t`` = $(round.(t; digits = 3)) m

    The rows of ``R`` are the camera's right, down and forward axes written in the vehicle
    frame; ``t`` is the car's origin seen from the camera. The horizon sits on image row
    **$(round(horizon_row(cam); digits = 1))**: the principal point's row
    $(cam.intrinsics.cy) moved up by ``f \tan(\text{pitch})``.
    """
end

# ╔═╡ 7b933aa9-8b46-48c2-8927-b7ce14edd733
md"""
### A point lands on a pixel

Place a point in the vehicle frame, in meters. Height `z = 0` is on the road.
"""

# ╔═╡ b239b705-d7f6-4cbf-baab-9c0fa7e23c57
@bind point PlutoUI.combine() do Child
    md"""
    x (ahead) $(Child("x", Slider(2.0:0.5:60.0; default = 20.0, show_value = true)))
    y (left) $(Child("y", Slider(-6.0:0.25:6.0; default = -1.75, show_value = true)))
    z (up) $(Child("z", Slider(0.0:0.1:3.0; default = 0.0, show_value = true)))
    """
end

# ╔═╡ 21c77eb5-8db0-4998-91b2-c77815dc2d11
scene = SyntheticGround()

# ╔═╡ 0d0671d4-6a47-4d60-821f-b623c9258e72
image = render(scene, cam; supersample = 1)

# ╔═╡ 666db18e-e966-4952-a7ea-c2b67e169ecc
begin
    pixel = project(cam, (point.x, point.y, point.z))
    # Every second pixel is drawn: the browser would otherwise receive a million cells.
    view_plot = heatmap(1:2:1280, 1:2:720, image[1:2:end, 1:2:end]; c = :grays, clims = (0, 1),
        yflip = true, aspect_ratio = :equal, colorbar = false, xlims = (0.5, 1280.5),
        ylims = (0.5, 720.5), xlabel = "u [px]", ylabel = "v [px]", size = (900, 560),
        title = "What the camera sees")
    hline!(view_plot, [horizon_row(cam)]; color = :orange, ls = :dash, label = "horizon")
    if !isnothing(pixel)
        scatter!(view_plot, [pixel[1]], [pixel[2]]; color = :red, markersize = 7,
            label = "the point")
    end
    view_plot
end

# ╔═╡ 8300f476-04af-45dc-bf0c-8f3d91cac421
let
    if isnothing(pixel)
        md"The point is behind the camera: it has no pixel."
    else
        u, v = pixel
        back = back_project_ground(cam, u, v)
        inside = 0.5 <= u <= 1280.5 && 0.5 <= v <= 720.5
        md"""
        The point lands on pixel ``(u, v)`` = ($(round(u; digits = 1)), $(round(v; digits = 1)))$(inside ? "" : ", outside the image").

        Back-projected onto the road, that pixel is
        $(isnothing(back) ? "above the horizon: its ray never meets the road" :
          "the road point (x, y) = ($(round(back[1]; digits = 2)), $(round(back[2]; digits = 2))) m").
        For a point on the road (z = 0) that is the point itself; lift it with the `z` slider
        and the flat-ground assumption puts it farther away than it is.
        """
    end
end

# ╔═╡ ce862c05-50df-45b2-9b16-a9c4ed22a917
md"""
### One pixel, many meters

For a level camera a road point `d` meters ahead sits ``\Delta v = f h / d`` rows below the
horizon, the Dyad camera block's line `pixel_row = f * h / target_range`. Invert it for the
range, and differentiate it for what one pixel of error costs:

```math
\sigma_d = \frac{d^2}{f\,h}\,\sigma_v
```

The error grows with the square of the distance. The curves use the sliders' `f` and `h`; the
dots are the Dyad block's 1100 px and 1.22 m.
"""

# ╔═╡ 0e8435fd-1893-472e-8215-ea758c50bab7
let
    d = 2.0:0.5:100.0
    exact = d .- distance_from_row.(row_from_distance.(d; f, h = mount_height) .+ 1;
        f, h = mount_height)
    p = plot(d, distance_error.(d; f, h = mount_height); lw = 3, label = "d² / (f h)",
        xlabel = "distance d [m]", ylabel = "range error for 1 px [m]", legend = :topleft,
        size = (900, 420))
    plot!(p, d, exact; lw = 2, ls = :dash, label = "exact, one row nearer the horizon")
    marks = [10.0, 40.0, 80.0]
    scatter!(p, marks, distance_error.(marks; f = 1100.0, h = 1.22); color = :black,
        label = "Dyad block: " * join(
            ["$(round(distance_error(m; f = 1100.0, h = 1.22); digits = 2)) m at $(Int(m)) m"
             for m in marks], ", "))
    p
end

# ╔═╡ a7d1c0e2-5f3b-4a8e-9c61-2b4d7e8f9a10
md"""
### The road from above

Every pixel below the horizon belongs to exactly one road point, so the image can be redrawn
as a map: for each cell of a metric grid on the road, project its center into the image and
read the pixel there. This is **inverse perspective mapping**, the bird's-eye view the lane
detector fits its lines in. The lane lines, which meet at the horizon in the camera image, come
out parallel and 3.5 m apart, and the checkerboard's squares come out square.

It is only right for what lies flat on the road. And it is only right if the pose it assumes is
the camera's real pose: give the map a pitch that is off by a fraction of a degree and the lane
lines splay.
"""

# ╔═╡ b3e9f2a4-6c1d-4f7b-8e20-3a5c9d0e1f22
md"**Pitch error** of the calibration in degrees: the map assumes the slider's pitch plus this"

# ╔═╡ c4f0a3b5-7d2e-4a8c-9f31-4b6dae1f2a33
@bind pitch_error_deg Slider(-2.0:0.1:2.0; default = 0.0, show_value = true)

# ╔═╡ d5a1b4c6-8e3f-4b9d-a042-5c7ebf2a3b44
begin
    bev_grid = BevGrid(; x_min = 4.0, x_max = 34.0, y_min = -6.0, y_max = 6.0, scale = 10.0)
    believed = Camera(cam.intrinsics, CameraPose(; x = cam.pose.x, y = cam.pose.y,
        height = cam.pose.height, pitch = cam.pose.pitch + deg2rad(pitch_error_deg),
        yaw = cam.pose.yaw))
    bev = inverse_perspective_map(image, believed, bev_grid)
    xs, ys = bev_axes(bev_grid)
    # Plots wants ascending axes: reverse both, then flip y so the car's left is on the left.
    heatmap(reverse(ys), reverse(xs), reverse(bev); c = :grays, clims = (0, 1),
        xflip = true, aspect_ratio = :equal, colorbar = false, xlabel = "y, left [m]",
        ylabel = "x, ahead [m]", size = (520, 900),
        title = "Bird's-eye view, $(bev_grid.scale) cells per meter")
end

# ╔═╡ Cell order:
# ╟─221723f9-2240-4040-b987-c73529a8c5ef
# ╠═796de2a3-28bf-4c78-b916-cddb3b1ec088
# ╠═c1172b0d-818a-466f-b801-226e84b6cc29
# ╟─07b15525-51e9-453a-bf97-1d210c080fc4
# ╟─592f5c95-934d-4c5a-9799-8e8717d536e5
# ╟─5b7cc5be-d767-4b06-91be-ad2184637b06
# ╟─12a7ac9e-4abe-4525-ae83-d58eb2f099af
# ╟─db64286a-efaf-423e-b9a3-f4be1468de86
# ╟─dfec1bc4-e5c2-4f3c-bcd8-aabe20da8277
# ╟─e4d56241-1cb4-4d2a-81fb-77da1e72880e
# ╟─79ec92d3-6795-4c26-aed8-00fd6c9c6644
# ╠═f45ecc6a-f77b-497f-b5e0-dc243073e9ee
# ╟─7b933aa9-8b46-48c2-8927-b7ce14edd733
# ╟─b239b705-d7f6-4cbf-baab-9c0fa7e23c57
# ╠═21c77eb5-8db0-4998-91b2-c77815dc2d11
# ╠═0d0671d4-6a47-4d60-821f-b623c9258e72
# ╠═666db18e-e966-4952-a7ea-c2b67e169ecc
# ╟─8300f476-04af-45dc-bf0c-8f3d91cac421
# ╟─ce862c05-50df-45b2-9b16-a9c4ed22a917
# ╠═0e8435fd-1893-472e-8215-ea758c50bab7
# ╟─a7d1c0e2-5f3b-4a8e-9c61-2b4d7e8f9a10
# ╟─b3e9f2a4-6c1d-4f7b-8e20-3a5c9d0e1f22
# ╟─c4f0a3b5-7d2e-4a8c-9f31-4b6dae1f2a33
# ╠═d5a1b4c6-8e3f-4b9d-a042-5c7ebf2a3b44
