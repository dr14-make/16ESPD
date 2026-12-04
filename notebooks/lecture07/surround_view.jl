# One `CameraGeometry` per session: a second copy would bring its own `Camera` type, and cameras
# built from one would not dispatch on functions of the other.
isdefined(@__MODULE__, :CameraGeometry) || include(joinpath(@__DIR__, "camera_geometry.jl"))

"""
Surround view, the 360° parking camera: four wide-angle cameras on the car, each image mapped
back onto one metric grid of the road around the car, the four blended into one top view.

The stitch takes images and the cameras' calibrated poses, nothing else. Here the images are
rendered from a synthetic road with [`render_views`](@ref); four real or simulated (CARLA)
images, in the same order as their cameras, go into [`stitch`](@ref) unchanged.

Frames and angles are those of `CameraGeometry`: vehicle frame ISO 8855 (`x` forward, `y` left,
`z` up, origin on the road, here under the middle of the car), pitch positive down, yaw positive
left. The cameras are pinholes. Real surround cameras are fisheyes of about 190°; their images
are undistorted to a pinhole model before any of this applies.
"""
module SurroundView

using ..CameraGeometry

export CAR_FOOTPRINT, surround_rig, surround_scene, surround_grid, with_pose_error
export render_views, edge_weight, Stitch, stitch, seam_error, seam_map

"""
Body outline `(x_min, x_max, y_min, y_max)` in meters of a 4.1 × 1.75 m hatchback centered on
the origin. No camera sees the road under it.
"""
const CAR_FOOTPRINT = (-2.05, 2.05, -0.875, 0.875)

"""
    surround_rig(; width = 640, height = 480, hfov = deg2rad(140))
        -> (; front, rear, left, right)

Four centered pinhole cameras of horizontal field of view `hfov` across `width` pixels, at the
mounting places of a production surround system on the car of [`CAR_FOOTPRINT`](@ref):

| camera | where                 | x [m] | y [m] | height [m] | pitch | yaw  |
|:-------|:----------------------|------:|------:|-----------:|------:|-----:|
| front  | grille                |  2.00 |  0    |       0.65 |  25°  |   0  |
| rear   | tailgate, above plate | -2.00 |  0    |       0.95 |  30°  | 180° |
| left   | under the left mirror |  0.50 |  0.95 |       1.00 |  55°  |  90° |
| right  | under the right mirror|  0.50 | -0.95 |       1.00 |  55°  | -90° |

The mirror cameras look steeply down because the road beside the car is close.
"""
function surround_rig(; width::Integer = 640, height::Integer = 480, hfov::Real = deg2rad(140))
    k = intrinsics_from_fov(width, height, hfov)
    cam(x, y, h, pitch, yaw) =
        Camera(k, CameraPose(; x, y, height = h, pitch = deg2rad(pitch), yaw = deg2rad(yaw)))
    return (; front = cam(2.0, 0.0, 0.65, 25, 0), rear = cam(-2.0, 0.0, 0.95, 30, 180),
        left = cam(0.5, 0.95, 1.0, 55, 90), right = cam(0.5, -0.95, 1.0, 55, -90))
end

"""
    with_pose_error(cam; pitch = 0, yaw = 0, height = 0) -> Camera

`cam` moved off its pose: `pitch` and `yaw` radians and `height` meters added. Rendering with
the moved camera and stitching with the original is a camera knocked off its calibration.
"""
function with_pose_error(cam::Camera; pitch::Real = 0.0, yaw::Real = 0.0, height::Real = 0.0)
    p = cam.pose
    return Camera(cam.intrinsics, CameraPose(; x = p.x, y = p.y, height = p.height + height,
        pitch = p.pitch + pitch, yaw = p.yaw + yaw))
end

"""
    surround_scene() -> SyntheticGround

The road around the car: a 2 × 2 m calibration mat at each corner of the car, where two
cameras' views overlap (a surround system is calibrated on mats placed just there), the ego
lane's two lines 3.5 m apart running past the car, and a parking bay on the right.
"""
surround_scene() = SyntheticGround(;
    checkers = [(2.6, 4.6, 2.0, 4.0), (2.6, 4.6, -4.0, -2.0),
        (-4.6, -2.6, 2.0, 4.0), (-4.6, -2.6, -4.0, -2.0)],
    parking_box = (-2.25, 2.25, -5.0, -2.6))

"""
    surround_grid(; scale = 20) -> BevGrid

The top view's grid: 6.5 m ahead of and behind the car's center, 5.5 m to each side, `scale`
cells per meter.
"""
surround_grid(; scale::Real = 20.0) =
    BevGrid(; x_min = -6.5, x_max = 6.5, y_min = -5.5, y_max = 5.5, scale)

"""
    render_views(scene, cameras; supersample = 2) -> collection of images

Each camera's image of the flat road `scene`, in the order and with the keys of `cameras`.
This is the one step a set of real or simulated camera images replaces.
"""
render_views(scene, cameras; supersample::Integer = 2) =
    map(cam -> render(scene, cam; supersample), cameras)

"""
    edge_weight(cam, x, y) -> Float64

Pixels from the road point `(x, y)`'s image in `cam` to the nearest image border, `0` when the
point is outside the image or behind the camera. A view's weight falls to zero at its border, so
blending by it leaves no step where one view ends inside another.
"""
function edge_weight(cam::Camera, x::Real, y::Real)
    px = project(cam, (x, y, 0.0))
    isnothing(px) && return 0.0
    k = cam.intrinsics
    u, v = px
    return max(0.0, min(u - 0.5, k.width + 0.5 - u, v - 0.5, k.height + 0.5 - v))
end

in_footprint(fp, x, y) = fp[1] <= x <= fp[2] && fp[3] <= y <= fp[4]

"""
    Stitch

The result of [`stitch`](@ref):

- `image`: the blended top view on `grid`, `fill` where no camera sees and under the car;
- `views`: each camera's own inverse perspective map on `grid`;
- `weights`: each camera's [`edge_weight`](@ref) per cell, zero under the car;
- `grid`.
"""
struct Stitch{T}
    image::Matrix{T}
    views::Vector{Matrix{T}}
    weights::Vector{Matrix{Float64}}
    grid::BevGrid
end

"""
    stitch(images, cameras, grid; footprint = CAR_FOOTPRINT, fill = 0.0) -> Stitch

Map each image back onto the road `grid` through its camera's calibrated pose (inverse
perspective mapping) and blend the maps cell by cell, each weighted by its
[`edge_weight`](@ref): where views overlap, the camera that sees a cell nearer its image center
counts more. `images` and `cameras` are matched by iteration order. Cells inside the body
`footprint` `(x_min, x_max, y_min, y_max)` get `fill`; `nothing` keeps them.

The images may be any matrices `inverse_perspective_map` takes, a camera's rendered views or
four real ones.
"""
function stitch(images, cameras, grid::BevGrid; footprint = CAR_FOOTPRINT, fill = 0.0)
    cams = collect(Camera, cameras)
    imgs = collect(images)
    length(imgs) == length(cams) ||
        throw(ArgumentError("$(length(imgs)) images for $(length(cams)) cameras"))
    views = [inverse_perspective_map(img, cam, grid; fill) for (img, cam) in zip(imgs, cams)]
    weights = map(cams) do cam
        map(CartesianIndices(bev_size(grid))) do I
            x, y = ground_point(grid, I[1], I[2])
            !isnothing(footprint) && in_footprint(footprint, x, y) ? 0.0 : edge_weight(cam, x, y)
        end
    end
    total = sum(weights)
    image = map(CartesianIndices(total)) do I
        total[I] > 0 || return fill
        sum(views[i][I] * weights[i][I] for i in eachindex(views)) / total[I]
    end
    return Stitch(image, views, weights, grid)
end

overlap(s::Stitch, i, j) = (s.weights[i] .> 0) .& (s.weights[j] .> 0)

"""
    seam_error(s::Stitch) -> Float64
    seam_error(s::Stitch, i, j) -> Float64

How badly the views disagree where they overlap: the root-mean-square difference between two
cameras' ground maps over the cells both see, in image brightness units. Without an index pair,
pooled over every overlapping pair. With the true poses each road point lands in the same cell in
both maps and only resampling blur is left; a camera off its calibration puts the road somewhere
else in its map, and the error grows. `NaN` without any overlap.
"""
function seam_error(s::Stitch)
    acc, n = 0.0, 0
    for i in eachindex(s.views), j in (i + 1):lastindex(s.views)
        m = overlap(s, i, j)
        acc += sum(abs2, s.views[i][m] .- s.views[j][m]; init = 0.0)
        n += count(m)
    end
    return n > 0 ? sqrt(acc / n) : NaN
end

function seam_error(s::Stitch, i::Integer, j::Integer)
    m = overlap(s, i, j)
    any(m) || return NaN
    return sqrt(sum(abs2, s.views[i][m] .- s.views[j][m]) / count(m))
end

"""
    seam_map(s::Stitch) -> Matrix{Float64}

Per cell, the largest absolute difference between any two views that both see it; `NaN` where
fewer than two do. Drawn over the top view, it shows where the seam tears.
"""
function seam_map(s::Stitch)
    out = fill(NaN, size(s.image))
    for I in CartesianIndices(out)
        seen = [v[I] for (v, w) in zip(s.views, s.weights) if w[I] > 0]
        length(seen) >= 2 && (out[I] = Float64(maximum(seen) - minimum(seen)))
    end
    return out
end

end # module
