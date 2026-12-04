using Test, Random

include(joinpath(@__DIR__, "..", "notebooks", "lecture07", "radar_chain.jl"))
include(joinpath(@__DIR__, "..", "notebooks", "lecture07", "lidar_chain.jl"))
using .RadarChain, .LidarChain

@testset "radar: beat signal to object list" begin
    x = randn(MersenneTwister(0), ComplexF64, 64)
    dft = [sum(x[n] * cis(-2π * (k - 1) * (n - 1) / 64) for n in 1:64) for k in 1:64]
    @test maximum(abs.(RadarChain.fft(x) .- dft)) < 1e-10

    dR, dv = range_resolution(RADAR), speed_resolution(RADAR)
    for seed in 1:3
        beat = beat_signal(RADAR, TARGETS; noise = 0.5, rng = MersenneTwister(seed))
        (; objects) = radar_objects(RADAR, beat)
        @test length(objects) == length(TARGETS)
        for t in TARGETS
            matches = filter(o -> abs(o.range - t.range) <= dR && abs(o.speed - t.speed) <= dv,
                objects)
            @test length(matches) == 1
        end
    end

    # More noise lifts the CFAR threshold over the pedestrian; the cars stay detected.
    beat = beat_signal(RADAR, TARGETS; noise = 2.0, rng = MersenneTwister(1))
    (; objects) = radar_objects(RADAR, beat)
    found(t) = any(o -> abs(o.range - t.range) <= dR && abs(o.speed - t.speed) <= dv, objects)
    @test !found(TARGETS[3])
    @test all(found, TARGETS[[1, 2]])
end

@testset "lidar: point cloud to object list" begin
    for seed in 1:3
        scan = synthetic_scan(LIDAR, SCENE; rng = MersenneTwister(seed))
        @test size(scan.points, 2) == 4 && eltype(scan.points) == Float32
        (; objects, ground, clusters) = lidar_objects(scan.points; rng = MersenneTwister(seed))
        road = scan.labels .== 0
        @test all(ground[road])
        @test count(ground .& .!road) < 0.1 * count(.!road)

        @test length(clusters) == length(SCENE)
        for k in eachindex(SCENE)
            holding = filter(c -> any(==(k), scan.labels[c]), clusters)
            @test length(holding) == 1
            @test all(==(k), scan.labels[only(holding)])
        end
        for (o, c) in zip(objects, clusters)
            @test all(i -> inside_box(o, scan.points[i, 1:3]), c)
        end

        # The parked car shows two faces, so its box takes the car's heading.
        parked = only(o for (o, c) in zip(objects, clusters) if scan.labels[first(c)] == 4)
        @test abs(rem(parked.yaw - SCENE[4].yaw, π, RoundNearest)) < deg2rad(2)
    end
end
