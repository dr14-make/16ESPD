"""
Lidar localization by scan matching, in 2D.

A street is drawn as line segments (building fronts, side-street corners) and circles (poles).
A mapping drive samples it into a point map; a car somewhere on the street takes a scan by ray
casting, with range noise and a limited range and field of view. Point-to-point ICP shifts and
turns the scan until it lies on the map, and the shift and turn it finds is the car's pose.

Notebook `03-scan-matching.pluto.jl` animates it and `test/perception07_scan_matching.jl`
checks the recovered pose.

Frames and sign conventions: a [`Pose`](@ref) `(x, y, θ)` is the car's position in meters and
heading in radians (counterclockwise from the map's x axis) in the map frame. A scan's points
are in the car's frame (x forward, y left). `transform(pose, points)` takes car-frame points to
the map frame: `p_map = R(θ) p_car + (x, y)`.
"""
module ScanMatching

using LinearAlgebra
using Random
using StaticArrays

export Pose, Point, World, transform, compose, inverse, pose_error,
    street_world, corridor_world, map_points, take_scan, icp, translation_information

const Point = SVector{2, Float64}

"""
    Pose(x, y, θ)

A rigid 2D transform: the car's position `x`, `y` in meters and heading `θ` in radians, in the
map frame.
"""
struct Pose
    x::Float64
    y::Float64
    θ::Float64
end

rotation(θ) = @SMatrix [cos(θ) -sin(θ); sin(θ) cos(θ)]

"""
    transform(pose, p)
    transform(pose, points)

Apply `pose` to a car-frame point or vector of points: `R(θ) p + (x, y)`.
"""
transform(pose::Pose, p::Point) = rotation(pose.θ) * p + Point(pose.x, pose.y)
transform(pose::Pose, ps::AbstractVector{Point}) = [transform(pose, p) for p in ps]

"""
    compose(a, b)

The transform that applies `b` first, then `a`.
"""
function compose(a::Pose, b::Pose)
    t = transform(a, Point(b.x, b.y))
    return Pose(t[1], t[2], wrap(a.θ + b.θ))
end

"""
    inverse(pose)

The transform that undoes `pose`. Applied to map points, it gives the map as seen from the car.
"""
function inverse(pose::Pose)
    t = -(rotation(-pose.θ) * Point(pose.x, pose.y))
    return Pose(t[1], t[2], wrap(-pose.θ))
end

wrap(θ) = mod(θ + π, 2π) - π

"""
    pose_error(estimate, truth) -> (; dx, dy, distance, dθ)

Position error in meters (map frame) and heading error in radians, `estimate - truth`.
"""
function pose_error(estimate::Pose, truth::Pose)
    dx, dy = estimate.x - truth.x, estimate.y - truth.y
    return (; dx, dy, distance = hypot(dx, dy), dθ = wrap(estimate.θ - truth.θ))
end

"""
    World(segments, poles)

The ground truth the lidar sees: `segments` is a vector of `(a, b)` point pairs (walls, in
meters), `poles` a vector of `(center, radius)`.
"""
struct World
    segments::Vector{Tuple{Point, Point}}
    poles::Vector{Tuple{Point, Float64}}
end

"""
    street_world()

A 120 m street along the map's x axis, 14 m between building fronts. The fronts step in and
out, side streets break them, and poles stand on both curbs: surfaces face along the street as
well as across it, so a scan pins the car down in both directions.
"""
function street_world()
    P = Point
    segments = Tuple{Point, Point}[
        # north side, y > 0: fronts with recessed entrances and two side streets
        (P(-60, 7), P(-34, 7)), (P(-34, 7), P(-34, 9)), (P(-34, 9), P(-28, 9)),
        (P(-28, 9), P(-28, 7)), (P(-28, 7), P(-22, 7)), (P(-22, 7), P(-22, 15)),
        (P(-14, 15), P(-14, 7)), (P(-14, 7), P(4, 7)),
        (P(4, 7), P(4, 9)), (P(4, 9), P(12, 9)), (P(12, 9), P(12, 7)),
        (P(12, 7), P(36, 7)), (P(36, 7), P(36, 15)), (P(44, 15), P(44, 7)), (P(44, 7), P(60, 7)),
        # south side, y < 0: buildings that jut out, then a side street
        (P(-60, -7), P(-46, -7)), (P(-46, -7), P(-46, -5.5)), (P(-46, -5.5), P(-38, -5.5)),
        (P(-38, -5.5), P(-38, -7)), (P(-38, -7), P(-6, -7)), (P(-6, -7), P(-6, -5.5)),
        (P(-6, -5.5), P(8, -5.5)), (P(8, -5.5), P(8, -7)), (P(8, -7), P(24, -7)),
        (P(24, -7), P(24, -15)), (P(32, -15), P(32, -7)), (P(32, -7), P(60, -7)),
    ]
    poles = [(P(x, y), 0.15) for x in -50.0:12.5:50.0 for y in (5.0, -4.5)]
    return World(segments, poles)
end

"""
    corridor_world(; length = 200.0, half_width = 7.0)

The featureless case: two straight parallel walls, `length` meters long along the map's x axis,
`half_width` meters either side of it, nothing else. Every surface faces across the road, so
nothing in a scan says where along it the car is.
"""
function corridor_world(; length = 200.0, half_width = 7.0)
    h, L = half_width, length / 2
    return World([(Point(-L, h), Point(L, h)), (Point(-L, -h), Point(L, -h))],
        Tuple{Point, Float64}[])
end

"""
    map_points(world; spacing = 0.05) -> Vector{Point}

The point map a mapping drive records: every wall and pole sampled every `spacing` meters, in
the map frame.
"""
function map_points(world::World; spacing = 0.05)
    pts = Point[]
    for (a, b) in world.segments
        n = max(1, round(Int, norm(b - a) / spacing))
        append!(pts, (a + (b - a) * (i / n) for i in 0:n))
    end
    for (c, r) in world.poles
        n = max(8, round(Int, 2π * r / spacing))
        append!(pts, (c + r * Point(cos(φ), sin(φ)) for φ in range(0, 2π; length = n + 1)[1:n]))
    end
    return pts
end

"""
    take_scan(world, pose; max_range = 30.0, fov = 2π, resolution = deg2rad(0.5),
              σ = 0.02, rng = Random.default_rng()) -> Vector{Point}

A lidar scan from a car at `pose`: one beam every `resolution` radians across `fov` centered on
the heading, each returning the nearest wall or pole within `max_range` meters, its range
perturbed by Gaussian noise of standard deviation `σ` meters. Beams that hit nothing return no
point. Points are in the car's frame.
"""
function take_scan(world::World, pose::Pose; max_range = 30.0, fov = 2π,
        resolution = deg2rad(0.5), σ = 0.02, rng = Random.default_rng())
    origin = Point(pose.x, pose.y)
    n = fov >= 2π ? round(Int, 2π / resolution) : round(Int, fov / resolution) + 1
    angles = fov >= 2π ? (0:(n - 1)) .* resolution : range(-fov / 2, fov / 2; length = n)
    scan = Point[]
    for φ in angles
        u = Point(cos(φ), sin(φ))
        r = cast(world, origin, rotation(pose.θ) * u)
        r <= max_range || continue
        push!(scan, (r + σ * randn(rng)) * u)
    end
    return scan
end

# Distance along the ray `o + r d` (|d| = 1) to the nearest wall or pole; Inf if none.
function cast(world::World, o::Point, d::Point)
    best = Inf
    for (a, b) in world.segments
        e = b - a
        den = d[1] * e[2] - d[2] * e[1]
        abs(den) < 1e-12 && continue
        w = a - o
        r = (w[1] * e[2] - w[2] * e[1]) / den
        s = (w[1] * d[2] - w[2] * d[1]) / den
        (r > 0 && 0 <= s <= 1) && (best = min(best, r))
    end
    for (c, ρ) in world.poles
        w = c - o
        b = dot(w, d)
        disc = b^2 - (dot(w, w) - ρ^2)
        disc < 0 && continue
        r = b - sqrt(disc)
        r > 0 && (best = min(best, r))
    end
    return best
end

"""
    icp(scan, map; initial = Pose(0, 0, 0), iterations = 100, max_pair_distance = 2.0,
        tolerance = 1e-5) -> (; pose, history, residuals, pairs, converged)

Point-to-point iterative closest point. Each iteration moves the scan (car frame) into the map
frame with the current pose, pairs every scan point with its nearest map point (brute force),
drops pairs further apart than `max_pair_distance` meters, and solves for the rigid transform
that best lays the paired scan points on their map points in the least-squares sense (closed
form). That transform updates the pose.

`history[k]` is the pose after `k - 1` iterations (`history[1] == initial`), `residuals[k]` the
RMS distance in meters of the pairs that iteration used, and `pairs` the number of pairs in the
last one. Stops when an update moves the pose by less than `tolerance` (meters and radians).
"""
function icp(scan::AbstractVector{Point}, map::AbstractVector{Point}; initial = Pose(0, 0, 0),
        iterations = 100, max_pair_distance = 2.0, tolerance = 1e-5)
    pose = initial
    history = [pose]
    residuals = Float64[]
    npairs = 0
    converged = false
    for _ in 1:iterations
        moved = transform(pose, scan)
        src, dst = Point[], Point[]
        sq = 0.0
        for p in moved
            q, d2 = nearest(map, p)
            d2 <= max_pair_distance^2 || continue
            push!(src, p)
            push!(dst, q)
            sq += d2
        end
        npairs = length(src)
        npairs >= 3 || break
        push!(residuals, sqrt(sq / npairs))
        step = align(src, dst)
        pose = compose(step, pose)
        push!(history, pose)
        if hypot(step.x, step.y) < tolerance && abs(step.θ) < tolerance
            converged = true
            break
        end
    end
    return (; pose, history, residuals, pairs = npairs, converged)
end

function nearest(map::AbstractVector{Point}, p::Point)
    best, d2 = first(map), Inf
    for q in map
        e = sum(abs2, q - p)
        e < d2 && ((best, d2) = (q, e))
    end
    return best, d2
end

# Closed-form least-squares rigid transform taking `src` onto `dst` (2D Kabsch): the rotation
# angle is the atan2 of the centered cross and dot sums, the translation then maps centroids.
function align(src::Vector{Point}, dst::Vector{Point})
    cs, cd = sum(src) / length(src), sum(dst) / length(dst)
    sdot, scross = 0.0, 0.0
    for (p, q) in zip(src, dst)
        a, b = p - cs, q - cd
        sdot += dot(a, b)
        scross += a[1] * b[2] - a[2] * b[1]
    end
    θ = atan(scross, sdot)
    t = cd - rotation(θ) * cs
    return Pose(t[1], t[2], θ)
end

"""
    translation_information(scan, map, pose; neighbors = 6) -> (; λ, weakest, condition)

How firmly the surfaces a scan sees fix the car's position. Each scan point, placed in the map
frame by `pose`, contributes `n nᵀ` with `n` the unit normal of the map surface nearest it
(from the `neighbors` nearest map points); a surface only constrains motion along its normal.
`λ` are the eigenvalues of the summed 2×2 matrix divided by the number of points, ascending,
`weakest` the unit map-frame direction of the smaller one, and `condition` = `λ[1] / λ[2]`
between 0 (one direction entirely unconstrained: the match can slide along it) and 1 (surfaces
facing every way equally).
"""
function translation_information(scan::AbstractVector{Point}, map::AbstractVector{Point},
        pose::Pose; neighbors = 6)
    J = zeros(2, 2)
    for p in transform(pose, scan)
        n = surface_normal(map, p, neighbors)
        J .+= n * n'
    end
    J ./= length(scan)
    F = eigen(Symmetric(J))
    return (; λ = F.values, weakest = Point(F.vectors[:, 1]), condition = F.values[1] / F.values[2])
end

function surface_normal(map::AbstractVector{Point}, p::Point, k)
    idx = partialsortperm([sum(abs2, q - p) for q in map], 1:k)
    pts = map[idx]
    c = sum(pts) / k
    C = sum((q - c) * (q - c)' for q in pts)
    return Point(eigen(Symmetric(Matrix(C))).vectors[:, 1])
end

end # module
