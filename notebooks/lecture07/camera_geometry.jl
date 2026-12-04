"""
The pinhole camera chain on flat ground: intrinsics, mounting pose, projection, back-projection,
pixel-row ranging, inverse perspective mapping, and a synthetic ground scene to render through it.

# Frames

- **Vehicle frame** (ISO 8855, as in the Lecture 3 body frame): `x` forward, `y` left, `z` up,
  right-handed, in meters. The origin is on the road, so the road is the plane `z = 0`.
- **Optical frame**: `x` right, `y` down, `z` forward along the optical axis (the OpenCV
  convention), so `K` applies to it directly. It is right-handed too, so no mirror sits between
  the two frames.
- **Pixels**: `u` runs right along a row, `v` down along a column. `image[r, c]` is the pixel
  whose center is at `(u, v) = (c, r)`, so pixel centers sit on integers and the image spans
  `u ∈ [0.5, width + 0.5]`. A centered principal point is therefore `((width + 1)/2, (height + 1)/2)`.

# Pose angles

Radians. `pitch > 0` tilts the optical axis **down** toward the road; `yaw > 0` turns it **left**
(counterclockwise seen from above, as ISO yaw). A camera with `yaw = π` looks backward,
`yaw = ±π/2` to the left or right. There is no roll and no lens distortion: a real surround
fisheye is undistorted to this model before any of it applies.

# A scene is a function on the ground

Anything callable as `scene(x, y)`, returning a brightness for the road point `(x, y)`, can be
rendered with [`render`](@ref); [`SyntheticGround`](@ref) is one. An image is a plain matrix
indexed `image[row, column]`, and [`inverse_perspective_map`](@ref) takes any such matrix whose
elements support `+` and scaling by a real.
"""
module CameraGeometry

using LinearAlgebra

export Intrinsics, CameraPose, Camera, intrinsics_from_fov
export intrinsic_matrix, rotation_matrix, extrinsics, projection_matrix, ground_homography
export project, back_project_ground, ray_direction, horizon_row
export row_from_distance, distance_from_row, distance_error
export BevGrid, bev_size, bev_axes, ground_point, bev_cell, inverse_perspective_map, visible_cells
export sample_bilinear, SyntheticGround, render

# ---------------------------------------------------------------------------------------------
# Camera
# ---------------------------------------------------------------------------------------------

"""
    Intrinsics(; f, cx, cy, width, height)

A pinhole with square pixels: focal length `f` and principal point `(cx, cy)` in pixels, image
size in pixels. Without `cx`, `cy` the principal point is the image center.
"""
Base.@kwdef struct Intrinsics
    f::Float64
    width::Int
    height::Int
    cx::Float64 = (width + 1) / 2
    cy::Float64 = (height + 1) / 2
end

"""
    intrinsics_from_fov(width, height, hfov) -> Intrinsics

Centered intrinsics whose horizontal field of view across the full image width is `hfov`
radians: `f = width / (2 tan(hfov/2))`.
"""
intrinsics_from_fov(width::Integer, height::Integer, hfov::Real) =
    Intrinsics(; f = width / (2 * tan(hfov / 2)), width, height)

"""
    CameraPose(; x = 0, y = 0, height, pitch = 0, yaw = 0)

Where the camera's optical center sits in the vehicle frame, `(x, y, height)` in meters, and
where it looks: `pitch` down and `yaw` left, in radians (see the module docstring).
"""
Base.@kwdef struct CameraPose
    x::Float64 = 0.0
    y::Float64 = 0.0
    height::Float64
    pitch::Float64 = 0.0
    yaw::Float64 = 0.0
end

"A camera: intrinsics plus pose. Every projection function takes one."
struct Camera
    intrinsics::Intrinsics
    pose::CameraPose
end

"""
    Camera(; f, width, height, mount_height, pitch = 0, yaw = 0, x = 0, y = 0)

A centered camera in one call. `height` is the image's height in pixels; `mount_height` is the
optical center's height above the road in meters.
"""
Camera(; f, width, height, mount_height, pitch = 0.0, yaw = 0.0, x = 0.0, y = 0.0) =
    Camera(Intrinsics(; f, width, height), CameraPose(; x, y, height = mount_height, pitch, yaw))

"""
    intrinsic_matrix(intr) -> Matrix{Float64}

    K = [f 0 cx; 0 f cy; 0 0 1]

Maps an optical-frame point `(X, Y, Z)` to the homogeneous pixel `(u Z, v Z, Z)`.
"""
intrinsic_matrix(k::Intrinsics) = [k.f 0.0 k.cx; 0.0 k.f k.cy; 0.0 0.0 1.0]

"""
    rotation_matrix(pose) -> Matrix{Float64}

Vehicle-frame vectors to optical-frame vectors. Its rows are the camera's right, down and
forward axes expressed in the vehicle frame, so its transpose maps back.
"""
function rotation_matrix(p::CameraPose)
    sp, cp = sincos(p.pitch)
    sy, cy = sincos(p.yaw)
    forward = (cp * cy, cp * sy, -sp)
    right = (sy, -cy, 0.0)
    down = (-sp * cy, -sp * sy, -cp)  # forward × right
    return [right[1] right[2] right[3]
            down[1] down[2] down[3]
            forward[1] forward[2] forward[3]]
end

"Optical center in the vehicle frame."
center(p::CameraPose) = [p.x, p.y, p.height]

"""
    extrinsics(pose) -> (R, t)

`p_optical = R * p_vehicle + t`, with `t = -R * center`.
"""
function extrinsics(p::CameraPose)
    R = rotation_matrix(p)
    return R, -R * center(p)
end

"""
    projection_matrix(cam) -> Matrix{Float64}  # 3×4

`P = K [R t]`: homogeneous vehicle point `(x, y, z, 1)` to homogeneous pixel.
"""
function projection_matrix(cam::Camera)
    R, t = extrinsics(cam.pose)
    return intrinsic_matrix(cam.intrinsics) * hcat(R, t)
end

"""
    ground_homography(cam) -> Matrix{Float64}  # 3×3

`P` with the `z` column dropped: road point `(x, y, 1)` to homogeneous pixel. Its inverse maps
a pixel back to the road; the pair is the whole inverse perspective map.
"""
ground_homography(cam::Camera) = projection_matrix(cam)[:, [1, 2, 4]]

"""
    project(cam, p) -> (u, v) or nothing

The pixel a vehicle-frame point `p = (x, y, z)` lands on. `nothing` for a point at or behind the
camera, which has no pixel. The pixel may lie outside the image; check it against the size.
"""
function project(cam::Camera, p)
    R, t = extrinsics(cam.pose)
    q = R * [p[1], p[2], p[3]] + t
    q[3] > 0 || return nothing
    k = cam.intrinsics
    return (k.f * q[1] / q[3] + k.cx, k.f * q[2] / q[3] + k.cy)
end

"""
    ray_direction(cam, u, v) -> Vector{Float64}

Unit vector in the vehicle frame along which pixel `(u, v)` looks.
"""
function ray_direction(cam::Camera, u::Real, v::Real)
    k = cam.intrinsics
    d = rotation_matrix(cam.pose)' * [(u - k.cx) / k.f, (v - k.cy) / k.f, 1.0]
    return d / norm(d)
end

"""
    back_project_ground(cam, u, v) -> (x, y) or nothing

The road point `z = 0` that pixel `(u, v)` sees. `nothing` at or above the horizon, where the ray
never meets the road ahead of the camera.
"""
back_project_ground(cam::Camera, u::Real, v::Real) =
    ground_hit(rotation_matrix(cam.pose), cam.intrinsics, cam.pose, u, v)

# `R` passed in so `render` builds it once per image rather than once per ray.
function ground_hit(R::AbstractMatrix, k::Intrinsics, p::CameraPose, u::Real, v::Real)
    a, b = (u - k.cx) / k.f, (v - k.cy) / k.f
    dz = R[1, 3] * a + R[2, 3] * b + R[3, 3]
    dz < 0 || return nothing
    s = -p.height / dz
    return (p.x + s * (R[1, 1] * a + R[2, 1] * b + R[3, 1]),
        p.y + s * (R[1, 2] * a + R[2, 2] * b + R[3, 2]))
end

"""
    horizon_row(cam) -> Float64

Image row of the horizon, where the road at infinity appears: `cy - f tan(pitch)`. Pitching
the camera down raises the horizon in the image.
"""
horizon_row(cam::Camera) = cam.intrinsics.cy - cam.intrinsics.f * tan(cam.pose.pitch)

# ---------------------------------------------------------------------------------------------
# Distance from a pixel row
# ---------------------------------------------------------------------------------------------

"""
    row_from_distance(d; f, h) -> Δv

Pixels below the horizon at which a road point `d` meters ahead appears, for a level camera at
height `h` with focal length `f` pixels: `Δv = f h / d`. The Dyad `CameraCore` block's
`pixel_row` without noise.
"""
row_from_distance(d::Real; f::Real, h::Real) = f * h / d

"""
    distance_from_row(Δv; f, h) -> d

Inverse of [`row_from_distance`](@ref): `d = f h / Δv`, the Dyad `CameraCore` block's `range`.
"""
distance_from_row(Δv::Real; f::Real, h::Real) = f * h / Δv

"""
    distance_from_row(cam, v) -> d

Ground distance, measured along the optical axis's heading, to the road point seen on image row
`v` at the image's center column: `h / tan(pitch + atan((v - cy)/f))`. With `pitch = 0` this is
`f h / (v - cy)`. `Inf` at or above the horizon.
"""
function distance_from_row(cam::Camera, v::Real)
    k, p = cam.intrinsics, cam.pose
    angle = p.pitch + atan((v - k.cy) / k.f)
    return angle > 0 ? p.height / tan(angle) : Inf
end

"""
    distance_error(d; f, h, σ_px = 1) -> σ_d

First-order distance error of a level camera for a row error of `σ_px` pixels:
`|∂d/∂Δv| σ_px = d² σ_px / (f h)`. Quadratic in distance.
"""
distance_error(d::Real; f::Real, h::Real, σ_px::Real = 1.0) = d^2 * σ_px / (f * h)

# ---------------------------------------------------------------------------------------------
# Bird's-eye view
# ---------------------------------------------------------------------------------------------

"""
    BevGrid(; x_min, x_max, y_min, y_max, scale)

A metric raster of the road in the vehicle frame, `scale` cells per meter. Row 1 is the far
edge `x_max` and rows run toward the rear; column 1 is the left edge `y_max` and columns run to
the right. Drawn with the first row on top, it reads like a map with the car heading up, left on
the left. Cell `(r, c)` covers a square of side `1/scale` whose center is
[`ground_point`](@ref)`(grid, r, c)`.
"""
Base.@kwdef struct BevGrid
    x_min::Float64
    x_max::Float64
    y_min::Float64
    y_max::Float64
    scale::Float64
end

"`(rows, columns)` of the raster."
bev_size(g::BevGrid) =
    (round(Int, (g.x_max - g.x_min) * g.scale), round(Int, (g.y_max - g.y_min) * g.scale))

"""
    bev_axes(grid) -> (xs, ys)

Cell-center coordinates: `xs[r]` for each row, descending, and `ys[c]` for each column,
descending.
"""
function bev_axes(g::BevGrid)
    rows, cols = bev_size(g)
    return ([ground_point(g, r, 1)[1] for r in 1:rows], [ground_point(g, 1, c)[2] for c in 1:cols])
end

"""
    ground_point(grid, r, c) -> (x, y)

Vehicle-frame center of cell `(r, c)`.
"""
ground_point(g::BevGrid, r::Real, c::Real) =
    (g.x_max - (r - 0.5) / g.scale, g.y_max - (c - 0.5) / g.scale)

"""
    bev_cell(grid, x, y) -> (r, c)

The cell containing road point `(x, y)`; the indices may fall outside [`bev_size`](@ref).
"""
bev_cell(g::BevGrid, x::Real, y::Real) =
    (floor(Int, (g.x_max - x) * g.scale) + 1, floor(Int, (g.y_max - y) * g.scale) + 1)

"""
    sample_bilinear(image, u, v, fill) -> value

`image` at the continuous pixel `(u, v)`, interpolated between the four nearest pixel centers;
`fill` outside the span of pixel centers.
"""
function sample_bilinear(image::AbstractMatrix, u::Real, v::Real, fill)
    rows, cols = size(image)
    (1 <= u <= cols && 1 <= v <= rows) || return fill
    c0 = clamp(floor(Int, u), 1, max(cols - 1, 1))
    r0 = clamp(floor(Int, v), 1, max(rows - 1, 1))
    c1, r1 = min(c0 + 1, cols), min(r0 + 1, rows)
    a, b = u - c0, v - r0
    top = (1 - a) * image[r0, c0] + a * image[r0, c1]
    bottom = (1 - a) * image[r1, c0] + a * image[r1, c1]
    return (1 - b) * top + b * bottom
end

"""
    inverse_perspective_map(image, cam, grid; fill = zero(eltype(image))) -> Matrix

The bird's-eye view: for each cell of `grid`, project its center through `cam` and sample
`image` there. Valid only for what lies on the flat road; anything standing up is smeared
away from the camera. Cells the camera does not see get `fill`.
"""
function inverse_perspective_map(image::AbstractMatrix, cam::Camera, grid::BevGrid;
        fill = zero(eltype(image)))
    H = ground_homography(cam)
    out = Matrix{typeof(fill)}(undef, bev_size(grid))
    for I in CartesianIndices(out)
        x, y = ground_point(grid, I[1], I[2])
        w = H[3, 1] * x + H[3, 2] * y + H[3, 3]
        out[I] = w > 0 ?
                 sample_bilinear(image, (H[1, 1] * x + H[1, 2] * y + H[1, 3]) / w,
            (H[2, 1] * x + H[2, 2] * y + H[2, 3]) / w, fill) : fill
    end
    return out
end

"""
    visible_cells(cam, grid) -> BitMatrix

`true` for each cell of `grid` whose center projects inside `cam`'s image, in front of it.
"""
function visible_cells(cam::Camera, grid::BevGrid)
    k = cam.intrinsics
    map(CartesianIndices(bev_size(grid))) do I
        x, y = ground_point(grid, I[1], I[2])
        px = project(cam, (x, y, 0.0))
        !isnothing(px) && 1 <= px[1] <= k.width && 1 <= px[2] <= k.height
    end
end

# ---------------------------------------------------------------------------------------------
# Synthetic scene
# ---------------------------------------------------------------------------------------------

"""
    SyntheticGround(; kwargs...)

A flat road as a function of the vehicle-frame point `(x, y)`, returning a brightness in
`[0, 1]`. Painted on asphalt, from bottom to top:

- `checkers`: calibration mats, each `(x_min, x_max, y_min, y_max)` in meters, of squares of
  side `square`; the square at the mat's `(x_min, y_min)` corner is dark;
- two solid lane lines of width `line_width` centered at `y = ±lane_half_width`, running from
  `x = lane_from` to `x = lane_to`;
- `parking_box`: a rectangle outline `(x_min, x_max, y_min, y_max)` of width `line_width`.

Defaults: a 4 × 3 m mat ahead in the ego lane, a 6 × 3 m mat on the left, a 3.5 m wide lane,
and a parking bay on the right.
"""
Base.@kwdef struct SyntheticGround
    asphalt::Float64 = 0.35
    paint::Float64 = 0.95
    dark::Float64 = 0.08
    light::Float64 = 0.85
    square::Float64 = 0.5
    checkers::Vector{NTuple{4, Float64}} = [(5.0, 9.0, -1.5, 1.5), (-3.0, 3.0, 3.0, 6.0)]
    lane_half_width::Float64 = 1.75
    line_width::Float64 = 0.15
    lane_from::Float64 = -60.0
    lane_to::Float64 = 120.0
    parking_box::NTuple{4, Float64} = (-1.25, 3.75, -6.0, -3.5)
end

inside(x, y, (x0, x1, y0, y1)) = x0 <= x <= x1 && y0 <= y <= y1

function (g::SyntheticGround)(x::Real, y::Real)
    w = g.line_width / 2
    if g.lane_from <= x <= g.lane_to && abs(abs(y) - g.lane_half_width) <= w
        return g.paint
    end
    bx0, bx1, by0, by1 = g.parking_box
    if inside(x, y, (bx0 - w, bx1 + w, by0 - w, by1 + w)) &&
       !inside(x, y, (bx0 + w, bx1 - w, by0 + w, by1 - w))
        return g.paint
    end
    for mat in g.checkers
        inside(x, y, mat) || continue
        i = floor(Int, (x - mat[1]) / g.square) + floor(Int, (y - mat[3]) / g.square)
        return iseven(i) ? g.dark : g.light
    end
    return g.asphalt
end

"""
    render(scene, cam; sky = 0.9, supersample = 2) -> Matrix{Float64}

The image `cam` takes of the flat road `scene` (callable as `scene(x, y)`): each pixel averages
`supersample²` rays spread evenly over its area, and a ray that misses the road shows `sky`.
"""
function render(scene, cam::Camera; sky::Real = 0.9, supersample::Integer = 2)
    k = cam.intrinsics
    offsets = ((1:supersample) .- 0.5) ./ supersample .- 0.5
    n = supersample^2
    image = Matrix{Float64}(undef, k.height, k.width)
    R = rotation_matrix(cam.pose)
    for r in 1:k.height, c in 1:k.width
        acc = 0.0
        for dv in offsets, du in offsets
            g = ground_hit(R, k, cam.pose, c + du, r + dv)
            acc += isnothing(g) ? sky : scene(g[1], g[2])
        end
        image[r, c] = acc / n
    end
    return image
end

end # module
