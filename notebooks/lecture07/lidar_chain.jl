"""
A lidar's processing chain, from a point cloud to an object list.

    scan  = synthetic_scan(LIDAR, SCENE; noise, rng)   # (; points, labels)
    gr    = remove_ground(scan.points; rng)            # RANSAC road plane, ground flags
    cl    = euclidean_clusters(scan.points[.!gr.ground, 1:3])
    boxes = fit_box.(...)                              # one oriented box per cluster

or all at once with [`lidar_objects`](@ref).

Points are the rows of an `N × 4` `Float32` matrix `(x, y, z, intensity)` in the sensor's frame:
x forward, y to the right, z up, the layout of CARLA's `sensor.lidar.ray_cast` measurement, so a
CARLA sweep enters the chain as it arrives. The chain reads only the first three columns.
"""
module LidarChain

using LinearAlgebra: cross, norm, dot, normalize
using Random: AbstractRNG, default_rng
using Statistics: mean

export Lidar, LIDAR, Box, SCENE, synthetic_scan, remove_ground, euclidean_clusters, fit_box,
    lidar_objects, box_corners, inside_box

"""
    Lidar(; height, channels, upper_fov, lower_fov, azimuth_step, max_range)

A rotating lidar mounted `height` m above a flat road. `channels` beams spread evenly from
`upper_fov` to `lower_fov` (degrees of elevation, up positive), each sampling every
`azimuth_step` degrees over a full turn, out to `max_range` m.
"""
Base.@kwdef struct Lidar
    height::Float64
    channels::Int
    upper_fov::Float64
    lower_fov::Float64
    azimuth_step::Float64
    max_range::Float64
end

"""
    LIDAR

A 64-channel roof lidar with CARLA's field of view (+5° to −25°, 60 m), at 1.6 m and 0.4°
azimuth steps: about 58 000 rays per turn, of which most hit the road.
"""
const LIDAR = Lidar(; height = 1.6, channels = 64, upper_fov = 5.0, lower_fov = -25.0,
    azimuth_step = 0.4, max_range = 60.0)

"""
    Box(x, y, yaw, length, width, height)

A box standing on the road: center `(x, y)` in m in the sensor's frame, `yaw` in rad from the
x axis toward y, `length` along its own heading, `width` across, `height` up.
"""
struct Box
    x::Float64
    y::Float64
    yaw::Float64
    length::Float64
    width::Float64
    height::Float64
end

"""
    SCENE

A car ahead in our lane, a car alongside in the left lane, a pedestrian at the right curb and a
car parked at an angle further on the right.
"""
const SCENE = [
    Box(14.0, 0.0, 0.0, 4.5, 1.8, 1.5),
    Box(4.0, -3.5, 0.0, 4.6, 1.9, 1.6),
    Box(9.0, 4.5, 0.0, 0.6, 0.6, 1.8),
    Box(24.0, 6.0, deg2rad(-30), 4.4, 1.8, 1.5),
]

# Ray from the origin along unit `d` against `b` standing on the road `h` below the sensor:
# slab test in the box's own frame. Returns the entry distance, or `Inf` for a miss.
function hit(b::Box, h, d)
    s, c = sincos(b.yaw)
    o = (-(c * b.x + s * b.y), -(-s * b.x + c * b.y), h - b.height / 2)
    v = (c * d[1] + s * d[2], -s * d[1] + c * d[2], d[3])
    half = (b.length / 2, b.width / 2, b.height / 2)
    t0, t1 = -Inf, Inf
    for k in 1:3
        if abs(v[k]) < 1e-12
            abs(o[k]) <= half[k] || return Inf
        else
            a, z = (-half[k] - o[k]) / v[k], (half[k] - o[k]) / v[k]
            t0, t1 = max(t0, min(a, z)), min(t1, max(a, z))
        end
    end
    return t0 <= t1 && t0 > 0 ? t0 : Inf
end

"""
    synthetic_scan(l::Lidar, boxes; noise = 0.02, rng = default_rng()) -> (; points, labels)

Cast every ray of one turn of `l` against the road plane and `boxes`, nearest hit first, and
perturb each hit's range by Gaussian noise of standard deviation `noise` m. Rays that hit
nothing within `max_range` return no point. `points` is `N × 4` `Float32` in the sensor's frame
with intensity `exp(-0.004 r)`, CARLA's default atmospheric attenuation; `labels[i]` is 0 for a
road point and `k` for a point on `boxes[k]`, ground truth that real data does not carry.
"""
function synthetic_scan(l::Lidar, boxes; noise = 0.02, rng::AbstractRNG = default_rng())
    rows = NTuple{4, Float32}[]
    labels = Int[]
    elevations = range(deg2rad(l.upper_fov), deg2rad(l.lower_fov); length = l.channels)
    for az in deg2rad.(0:l.azimuth_step:(360 - l.azimuth_step)), el in elevations
        d = (cos(el) * cos(az), cos(el) * sin(az), sin(el))
        t, label = d[3] < 0 ? (-l.height / d[3], 0) : (Inf, 0)
        for (k, b) in pairs(boxes)
            tb = hit(b, l.height, d)
            tb < t && ((t, label) = (tb, k))
        end
        t <= l.max_range || continue
        r = t + noise * randn(rng)
        push!(rows, (r * d[1], r * d[2], r * d[3], exp(-0.004 * r)))
        push!(labels, label)
    end
    points = [rows[i][j] for i in eachindex(rows), j in 1:4]
    return (; points, labels)
end

"""
    remove_ground(points; threshold = 0.15, iterations = 200, max_tilt = 15, rng = default_rng())
        -> (; ground, normal, offset)

Find the road as the plane with the most points within `threshold` m (RANSAC over random point
triples, ignoring planes tilted more than `max_tilt` degrees from horizontal so that a large
vertical wall cannot win), refine it by least squares on its inliers, and flag every point within
`threshold` of it. The plane is `normal ⋅ p = offset`, `normal` a unit vector pointing up.
Object points lower than `threshold` above the road are flagged as ground too.
"""
function remove_ground(points::AbstractMatrix; threshold = 0.15, iterations = 200,
        max_tilt = 15, rng::AbstractRNG = default_rng())
    P = Float64.(points[:, 1:3])
    N = size(P, 1)
    best_count, n, off = -1, [0.0, 0.0, 1.0], 0.0
    for _ in 1:iterations
        a, b, c = (P[i, :] for i in rand(rng, 1:N, 3))
        m = cross(b - a, c - a)
        norm(m) < 1e-9 && continue
        m = normalize(m) .* sign(m[3] + eps())
        m[3] < cosd(max_tilt) && continue
        k = count(abs.(P * m .- dot(m, a)) .< threshold)
        k > best_count && ((best_count, n, off) = (k, m, dot(m, a)))
    end
    inliers = abs.(P * n .- off) .< threshold
    # Least squares z = αx + βy + γ on the inliers.
    A = [P[inliers, 1] P[inliers, 2] ones(count(inliers))]
    α, β, γ = A \ P[inliers, 3]
    n = normalize([-α, -β, 1.0])
    off = γ * n[3]
    ground = BitVector(abs.(P * n .- off) .< threshold)
    return (; ground, normal = n, offset = off)
end

"""
    euclidean_clusters(xyz; tolerance = 0.6, min_points = 5) -> Vector{Vector{Int}}

Group the rows of `xyz` (`N × 3`, m) so that two points closer than `tolerance` m share a
cluster, chaining through intermediate points. Clusters with fewer than `min_points` points are
dropped as noise. Returns row indices per cluster, largest first. A spatial hash on a grid of
`tolerance`-sized cells keeps the neighbor search to the 27 surrounding cells.
"""
function euclidean_clusters(xyz::AbstractMatrix; tolerance = 0.6, min_points = 5)
    N = size(xyz, 1)
    key(i) = Tuple(floor.(Int, xyz[i, 1:3] ./ tolerance))
    grid = Dict{NTuple{3, Int}, Vector{Int}}()
    for i in 1:N
        push!(get!(grid, key(i), Int[]), i)
    end
    seen = falses(N)
    clusters = Vector{Int}[]
    tol2 = tolerance^2
    for start in 1:N
        seen[start] && continue
        seen[start] = true
        members = [start]
        queue = [start]
        while !isempty(queue)
            i = pop!(queue)
            kx, ky, kz = key(i)
            for dx in -1:1, dy in -1:1, dz in -1:1
                for j in get(grid, (kx + dx, ky + dy, kz + dz), Int[])
                    seen[j] && continue
                    sum(abs2, view(xyz, i, 1:3) .- view(xyz, j, 1:3)) <= tol2 || continue
                    seen[j] = true
                    push!(members, j)
                    push!(queue, j)
                end
            end
        end
        length(members) >= min_points && push!(clusters, sort!(members))
    end
    return sort!(clusters; by = length, rev = true)
end

"""
    fit_box(xyz; yaw_step = 1.0, d0 = 0.05) -> (; x, y, z, yaw, length, width, height)

An oriented box around the points `xyz` (`N × 3`, m) by L-shape fitting: at every heading from
0 to 90° in `yaw_step`-degree steps the top-view bounding rectangle is taken, and the heading
kept is the one whose rectangle edges the points hug most closely, scored as `Σ 1/max(d, d0)`
over each point's distance `d` in m to its nearest edge. A lidar sees only the one or two faces
turned toward it, an L of points whose convex hull is a triangle: a least-area rectangle would
tilt to fit the triangle, the closeness score lines the edges up with the faces. z spans the
points. `(x, y, z)` is the box center, `yaw` in rad from x toward y, `length ≥ width`; the box
encloses every point, and can be shorter than the object, whose hidden faces return nothing.
"""
function fit_box(xyz::AbstractMatrix; yaw_step = 1.0, d0 = 0.05)
    x, y, z = xyz[:, 1], xyz[:, 2], xyz[:, 3]
    best = (-Inf, 0.0, 0.0, 0.0, 0.0, 0.0)
    for θ in deg2rad.(0:yaw_step:(90 - yaw_step))
        s, c = sincos(θ)
        u = c .* x .+ s .* y
        v = -s .* x .+ c .* y
        (u0, u1), (v0, v1) = extrema(u), extrema(v)
        d = min.(u .- u0, u1 .- u, v .- v0, v1 .- v)
        score = sum(1 ./ max.(d, d0))
        score > best[1] && (best = (score, θ, u0, u1, v0, v1))
    end
    _, θ, u0, u1, v0, v1 = best
    s, c = sincos(θ)
    uc, vc = (u0 + u1) / 2, (v0 + v1) / 2
    lu, lv = u1 - u0, v1 - v0
    lu >= lv || ((θ, lu, lv) = (θ + π / 2, lv, lu))
    z0, z1 = extrema(z)
    return (; x = c * uc - s * vc, y = s * uc + c * vc, z = (z0 + z1) / 2, yaw = θ,
        length = lu, width = lv, height = z1 - z0)
end

"""
    box_corners(b) -> (xs, ys)

The footprint's five corner coordinates (closed), for drawing a box from [`fit_box`](@ref) or a
[`Box`](@ref) in the top view.
"""
function box_corners(b)
    s, c = sincos(b.yaw)
    l, w = b.length / 2, b.width / 2
    us, vs = [l, -l, -l, l, l], [w, w, -w, -w, w]
    return b.x .+ c .* us .- s .* vs, b.y .+ s .* us .+ c .* vs
end

"""
    inside_box(b, p; margin = 1e-6) -> Bool

Whether point `p = (x, y, z)` lies in box `b` from [`fit_box`](@ref), within `margin` m.
"""
function inside_box(b, p; margin = 1e-6)
    s, c = sincos(b.yaw)
    dx, dy = p[1] - b.x, p[2] - b.y
    u, v = c * dx + s * dy, -s * dx + c * dy
    return abs(u) <= b.length / 2 + margin && abs(v) <= b.width / 2 + margin &&
           abs(p[3] - b.z) <= b.height / 2 + margin
end

"""
    lidar_objects(points; threshold, tolerance, min_points, rng) -> (; objects, ground, clusters)

The whole chain on one sweep: ground removal, Euclidean clustering of what is left, a box per
cluster. `objects` holds one box from [`fit_box`](@ref) per cluster with its point count
`points` and its range from the sensor `range`, sorted by range; `ground` flags the road points
and `clusters` holds row indices into `points`, in the order of `objects`.
"""
function lidar_objects(points::AbstractMatrix; threshold = 0.15, tolerance = 0.6,
        min_points = 5, rng::AbstractRNG = default_rng())
    (; ground) = remove_ground(points; threshold, rng)
    rest = findall(.!ground)
    xyz = Float64.(points[rest, 1:3])
    clusters = [rest[c] for c in euclidean_clusters(xyz; tolerance, min_points)]
    boxes = [merge(fit_box(Float64.(points[c, 1:3])), (; points = length(c))) for c in clusters]
    order = sortperm(boxes; by = b -> hypot(b.x, b.y))
    objects = [merge(b, (; range = hypot(b.x, b.y))) for b in boxes[order]]
    return (; objects, ground, clusters = clusters[order])
end

end
