using Test
using Random

include("../notebooks/lecture07/scan_matching.jl")
using .ScanMatching

@testset "Scan matching recovers a 1 m, 5° offset" begin
    world = street_world()
    map = map_points(world)
    truth = Pose(3.0, -1.0, deg2rad(10))
    scan = take_scan(world, truth; rng = MersenneTwister(1))
    for (dx, dy, dθ) in ((1.0, 0.0, 5.0), (0.0, 1.0, -5.0), (-1.0, 0.0, -5.0), (0.0, -1.0, 5.0))
        initial = Pose(truth.x + dx, truth.y + dy, truth.θ + deg2rad(dθ))
        result = icp(scan, map; initial)
        e = pose_error(result.pose, truth)
        @test result.converged
        @test e.distance < 0.03
        @test abs(rad2deg(e.dθ)) < 0.1
    end
end

@testset "Scan matching slides along a featureless wall" begin
    world = corridor_world()
    map = map_points(world)
    truth = Pose(0.0, 0.5, deg2rad(2))
    scan = take_scan(world, truth; rng = MersenneTwister(1))
    result = icp(scan, map; initial = Pose(truth.x + 1.0, truth.y + 0.3, truth.θ + deg2rad(5)))
    e = pose_error(result.pose, truth)
    @test abs(e.dy) < 0.03
    @test abs(rad2deg(e.dθ)) < 0.1
    @test abs(e.dx) > 0.9

    corridor = translation_information(scan, map, result.pose)
    @test corridor.condition < 1e-3
    @test abs(corridor.weakest[1]) > 0.99

    street = street_world()
    street_scan = take_scan(street, truth; rng = MersenneTwister(1))
    @test translation_information(street_scan, map_points(street), truth).condition > 0.05
end

@testset "In the car's frame, the map moves" begin
    pose = Pose(3.0, -1.0, deg2rad(10))
    p = Point(4.0, 2.0)
    @test transform(inverse(pose), transform(pose, p)) ≈ p
    @test transform(inverse(pose), Point(pose.x, pose.y)) ≈ Point(0, 0) atol = 1e-12
end
