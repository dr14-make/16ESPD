"""
Lane detection on a metric bird's-eye view, down to the two numbers lane keeping steers on: the
car's lateral offset from the lane center and its heading against the lane, at a look-ahead
distance.

    bird's-eye view ─▶ lane_mask ─▶ column_histogram ─▶ seed_columns
                                                              │
                                                              ▼
            lane_state ◀─ lane_center ◀─ fit_line ◀─ to_ground ◀─ sliding_windows

[`detect_lanes`](@ref) runs every stage; [`lane_state`](@ref) reads the result.

# Frames and signs (ISO 8855)

Every length is in meters and every angle in radians, in the vehicle frame of `CameraGeometry`:
`x` forward, `y` left, origin on the road under the car. The bird's-eye view is a
`CameraGeometry.BevGrid`: row 1 farthest ahead, column 1 farthest left. A lane line is a
polynomial `y(x)` in that frame.

The car's pose in its lane is given in the **lane frame**: `x` along the lane, `y` left of the
lane center. Its lateral offset `e` is its `y` there, positive when the car is **left** of the
lane center, and its heading `ψ` is its yaw against the lane direction, positive when the car
points **left** of the lane (counterclockwise seen from above). Both read as ISO 8855 does, so a
car at `(e, ψ) = (0, 0)` is centered and parallel, and lane keeping steers to bring both to zero.
"""
module LaneDetection

using LinearAlgebra
using ..CameraGeometry: Camera, CameraPose, BevGrid, ground_point

export camera_in_lane, lane_truth
export lane_mask, column_histogram, seed_columns, sliding_windows, to_ground
export LaneLine, fit_line, lateral, slope, lane_center, lane_width
export LaneFit, detect_lanes, LaneState, lane_state

# ---------------------------------------------------------------------------------------------
# The car in its lane
# ---------------------------------------------------------------------------------------------

"""
    camera_in_lane(cam, offset, heading) -> Camera

The car's camera `cam` (its pose in the vehicle frame) placed in the lane frame for a car at
lateral offset `offset` (m, positive left of the lane center) and heading `heading` (rad,
positive turned left of the lane direction).

Render a scene whose lane runs along `x` with its center on `y = 0`, such as
`CameraGeometry.SyntheticGround()`, through the returned camera: that is the image the car's
camera takes. The bird's-eye view is then made with `cam` itself, so it is in the vehicle frame.
"""
function camera_in_lane(cam::Camera, offset::Real, heading::Real)
    p = cam.pose
    s, c = sincos(heading)
    pose = CameraPose(; x = c * p.x - s * p.y, y = offset + s * p.x + c * p.y,
        height = p.height, pitch = p.pitch, yaw = p.yaw + heading)
    return Camera(cam.intrinsics, pose)
end

"""
    lane_truth(offset, heading, lookahead) -> (; offset, heading)

What [`lane_state`](@ref) should read at `lookahead` meters for a car at `offset` and
`heading` (see [`camera_in_lane`](@ref)) in a straight lane. The lane center is the line
`y(x) = -offset / cos(heading) - x tan(heading)` in the vehicle frame, so at the look-ahead the
offset is `offset / cos(heading) + lookahead · tan(heading)` and the heading is `heading`.
"""
lane_truth(offset::Real, heading::Real, lookahead::Real) =
    (; offset = offset / cos(heading) + lookahead * tan(heading), heading = float(heading))

# ---------------------------------------------------------------------------------------------
# Stage 1: which cells are paint
# ---------------------------------------------------------------------------------------------

"""
    lane_mask(bev, grid; max_width = 0.4, contrast = 0.2) -> Matrix{Float64}

Each cell's evidence of paint: how much brighter it is than the road on **both** sides, at
`max_width / 2` meters to its left and right along its row, or `0` below `contrast`.

A lane marking is a bright stripe narrower than `max_width`. A wider bright patch, such as a
calibration square or sunlit asphalt, has at least one bright side and scores zero, and the
score is a brightness difference, so it does not move with the overall exposure. The value
(not just `> 0`) is kept: the line fit weights each cell by it, which places a line between
cells.
"""
function lane_mask(bev::AbstractMatrix{<:Real}, grid::BevGrid; max_width::Real = 0.4,
        contrast::Real = 0.2)
    k = max(1, round(Int, max_width / 2 * grid.scale))
    rows, cols = size(bev)
    mask = zeros(rows, cols)
    for r in 1:rows, c in (1 + k):(cols - k)
        ridge = bev[r, c] - max(bev[r, c - k], bev[r, c + k])
        ridge >= contrast && (mask[r, c] = ridge)
    end
    return mask
end

# ---------------------------------------------------------------------------------------------
# Stage 2: where each line starts
# ---------------------------------------------------------------------------------------------

"""
    column_histogram(mask; near_fraction = 0.25) -> Vector{Float64}

The mask summed down each column over the rows nearest the car. Only the near rows vote: a line
the car is turned against runs diagonally across the view, and the farther rows would smear its
peak sideways.
"""
function column_histogram(mask::AbstractMatrix; near_fraction::Real = 0.25)
    rows = size(mask, 1)
    first_row = max(1, rows - round(Int, near_fraction * rows) + 1)
    return vec(sum(view(mask, first_row:rows, :); dims = 1))
end

"""
    seed_columns(histogram, grid; band = (0.3, 4.0), min_votes = 3.0) -> (left, right)

The starting column of the left and the right lane line: the strongest histogram peak whose
lateral distance from the car lies within `band` meters, on each side. `nothing` for a side
whose peak has fewer than `min_votes` (summed mask values), rather than a guess.
"""
function seed_columns(histogram::AbstractVector, grid::BevGrid; band = (0.3, 4.0),
        min_votes::Real = 3.0)
    ys = [ground_point(grid, 1, c)[2] for c in eachindex(histogram)]
    function peak(side)
        columns = findall(y -> band[1] <= side * y <= band[2], ys)
        isempty(columns) && return nothing
        best = columns[argmax(view(histogram, columns))]
        return histogram[best] >= min_votes ? best : nothing
    end
    return (peak(1), peak(-1))
end

# ---------------------------------------------------------------------------------------------
# Stage 3: follow each line away from the car
# ---------------------------------------------------------------------------------------------

"""
    sliding_windows(mask, seed; count = 12, margin = 12, min_votes = 2.0) -> (cells, boxes)

From the nearest row outward, `count` boxes stacked along the view, each `2 margin + 1` columns
wide, collect the mask cells of one line. Each box is centered where the paint in the box below
was (mask-weighted); a box holding less than `min_votes` keeps the previous center, because an
empty box says nothing about where the line went. `boxes` are `(first_row, last_row,
first_column, last_column)`, for drawing.
"""
function sliding_windows(mask::AbstractMatrix, seed; count::Integer = 12,
        margin::Integer = 12, min_votes::Real = 2.0)
    cells = CartesianIndex{2}[]
    boxes = NTuple{4, Int}[]
    isnothing(seed) && return (cells, boxes)
    rows, cols = size(mask)
    height = max(1, rows ÷ count)
    center = Float64(seed)
    for i in 1:count
        high = rows - (i - 1) * height
        low = max(1, rows - i * height + 1)
        low > high && break
        left = clamp(round(Int, center) - margin, 1, cols)
        right = clamp(round(Int, center) + margin, 1, cols)
        push!(boxes, (low, high, left, right))
        total, moment = 0.0, 0.0
        for c in left:right, r in low:high
            w = mask[r, c]
            w > 0 || continue
            push!(cells, CartesianIndex(r, c))
            total += w
            moment += w * c
        end
        total >= min_votes && (center = moment / total)
    end
    return (cells, boxes)
end

"""
    to_ground(cells, grid) -> Vector{NTuple{2, Float64}}

Bird's-eye cells to their road points `(x, y)` in the vehicle frame, meters.
"""
to_ground(cells, grid::BevGrid) = [ground_point(grid, I[1], I[2]) for I in cells]

# ---------------------------------------------------------------------------------------------
# Stage 4: a line as a curve
# ---------------------------------------------------------------------------------------------

"""
    LaneLine(coeffs)

A lane line in the vehicle frame, `y(x) = c₀ + c₁ x + c₂ x²` with `coeffs = (c₀, c₁, c₂)`, in
meters. It is the clothoid's short-range form `y = y₀ + tan(θ) x + κ/2 x²`: `c₀` is where the
line crosses the car's lateral axis, `c₁` the tangent of its direction against the car's
(positive: the line bends away to the left), and `2 c₂` its curvature in 1/m (positive: it curves
left).
"""
struct LaneLine
    coeffs::NTuple{3, Float64}
end

"Lateral position `y` of the line, in meters, at `x` meters ahead."
lateral(line::LaneLine, x::Real) = line.coeffs[1] + line.coeffs[2] * x + line.coeffs[3] * x^2

"Slope `dy/dx` of the line at `x` meters ahead."
slope(line::LaneLine, x::Real) = line.coeffs[2] + 2 * line.coeffs[3] * x

"""
    fit_line(points, weights = ones; degree = 2, min_points = 30, min_span = 5.0) -> LaneLine or nothing

Weighted least-squares polynomial `y(x)` of `degree` 1 or 2 through road points `(x, y)`.
`nothing` when fewer than `min_points` points or a stretch shorter than `min_span` meters along
`x` would have to carry the fit: a quadratic through a short clump bends wildly beyond it.
"""
function fit_line(points::AbstractVector, weights::AbstractVector = ones(length(points));
        degree::Integer = 2, min_points::Integer = 30, min_span::Real = 5.0)
    degree in (1, 2) || throw(ArgumentError("degree must be 1 or 2"))
    length(points) >= min_points || return nothing
    xs, ys = first.(points), last.(points)
    lo, hi = extrema(xs)
    hi - lo >= min_span || return nothing
    sw = sqrt.(weights)
    A = hcat(ones(length(xs)), xs, xs .^ 2)[:, 1:(degree + 1)]
    c = (sw .* A) \ (sw .* ys)
    return LaneLine((c[1], c[2], degree == 2 ? c[3] : 0.0))
end

"The line midway between `left` and `right`."
lane_center(left::LaneLine, right::LaneLine) = LaneLine((left.coeffs .+ right.coeffs) ./ 2)

"Lateral distance in meters from `right` to `left` at `x` meters ahead."
lane_width(left::LaneLine, right::LaneLine, x::Real) = lateral(left, x) - lateral(right, x)

# ---------------------------------------------------------------------------------------------
# The whole chain
# ---------------------------------------------------------------------------------------------

"What one bird's-eye view produced. A line is `nothing` when it was not found."
struct LaneFit
    mask::Matrix{Float64}
    left::Union{LaneLine, Nothing}
    right::Union{LaneLine, Nothing}
    left_boxes::Vector{NTuple{4, Int}}
    right_boxes::Vector{NTuple{4, Int}}
end

"""
    detect_lanes(bev, grid; max_width = 0.4, contrast = 0.2, band = (0.3, 4.0),
        count = 12, margin = 0.6, degree = 2) -> LaneFit

Every stage on the bird's-eye view `bev` laid out on `grid`: [`lane_mask`](@ref),
[`column_histogram`](@ref), [`seed_columns`](@ref) within `band` meters, [`sliding_windows`](@ref)
`margin` meters to each side, and [`fit_line`](@ref) weighted by the mask.
"""
function detect_lanes(bev::AbstractMatrix{<:Real}, grid::BevGrid; max_width = 0.4,
        contrast = 0.2, band = (0.3, 4.0), count = 12, margin = 0.6, degree = 2)
    mask = lane_mask(bev, grid; max_width, contrast)
    seeds = seed_columns(column_histogram(mask), grid; band)
    half = max(1, round(Int, margin * grid.scale))
    found = map(seeds) do seed
        cells, boxes = sliding_windows(mask, seed; count, margin = half)
        (fit_line(to_ground(cells, grid), mask[cells]; degree), boxes)
    end
    return LaneFit(mask, found[1][1], found[2][1], found[1][2], found[2][2])
end

"""
    LaneState

What lane keeping reads, at the look-ahead distance `lookahead` (m) ahead of the car:

- `offset` (m): lateral offset of the car's look-ahead point `(lookahead, 0)` from the lane
  center, measured along the car's `y` axis. **Positive: the car is left of the lane center.**
  It is `-y_c(lookahead)` for the lane center `y_c(x)` in the vehicle frame; at `lookahead = 0`
  it is the car's own offset (to within `1/cos(heading)`), and further out it grows by about
  `lookahead · heading`.
- `heading` (rad): the car's heading against the lane's direction at the look-ahead,
  `-atan(y_c'(lookahead))`. **Positive: the car points left of the lane**, counterclockwise as
  ISO 8855 yaw.
- `curvature` (1/m): the lane center's curvature there, positive when the lane bends left.
- `width` (m): the distance between the two lines there, a plausibility check.

A car left of center and pointing left needs steering to the right, a negative ISO steering
angle: a look-ahead controller steers `δ = -(k_y offset + k_ψ heading)`.
"""
struct LaneState
    lookahead::Float64
    offset::Float64
    heading::Float64
    curvature::Float64
    width::Float64
end

"""
    lane_state(detection, lookahead) -> LaneState or nothing
    lane_state(left, right, lookahead) -> LaneState

The [`LaneState`](@ref) at `lookahead` meters ahead, from both fitted lines; `nothing` when the
detection is missing either line.
"""
function lane_state(left::LaneLine, right::LaneLine, lookahead::Real)
    center = lane_center(left, right)
    s = slope(center, lookahead)
    κ = 2 * center.coeffs[3] / (1 + s^2)^1.5
    return LaneState(lookahead, -lateral(center, lookahead), -atan(s), κ,
        lane_width(left, right, lookahead))
end

lane_state(d::LaneFit, lookahead::Real) =
    isnothing(d.left) || isnothing(d.right) ? nothing : lane_state(d.left, d.right, lookahead)

end # module
