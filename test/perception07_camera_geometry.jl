# Lecture 7 camera geometry: projection and back-projection invert each other on the road, the
# pixel-row range is the Dyad camera block's formula, and the bird's-eye view is metric.

using Random: MersenneTwister

include("../notebooks/lecture07/camera_geometry.jl")
using .CameraGeometry

# The Dyad CameraSensor's defaults: f = 1100 px, h = 1.22 m.
const L07_F, L07_H = 1100.0, 1.22
const L07_FRONT = Camera(; f = L07_F, width = 1280, height = 720, mount_height = L07_H)

@testset "Lecture 7 camera: project then back-project a ground point" begin
    rng = MersenneTwister(283)
    worst = 0.0
    checked = 0
    for _ in 1:200
        cam = Camera(; f = 400 + 1200 * rand(rng), width = 1280, height = 720,
            mount_height = 0.5 + 2 * rand(rng), pitch = deg2rad(-5 + 45 * rand(rng)),
            yaw = 2π * rand(rng), x = 4 * rand(rng) - 2, y = 2 * rand(rng) - 1)
        heading = (cos(cam.pose.yaw), sin(cam.pose.yaw))
        along, across = 3 + 40 * rand(rng), 6 * rand(rng) - 3
        p = (cam.pose.x + along * heading[1] - across * heading[2],
            cam.pose.y + along * heading[2] + across * heading[1], 0.0)
        px = project(cam, p)
        isnothing(px) && continue
        q = back_project_ground(cam, px...)
        isnothing(q) && continue
        worst = max(worst, hypot(q[1] - p[1], q[2] - p[2]))
        # The ground homography is the same projection restricted to z = 0.
        w = ground_homography(cam) * [p[1], p[2], 1.0]
        @test collect(px) ≈ w[1:2] ./ w[3] rtol = 1e-12
        checked += 1
    end
    @test checked > 150
    @test worst < 1e-9

    # Points behind the camera and pixels above the horizon have no counterpart.
    @test isnothing(project(L07_FRONT, (-5.0, 0.0, 0.0)))
    @test isnothing(back_project_ground(L07_FRONT, 640.5, horizon_row(L07_FRONT) - 1))

    # A point off the road projects too: 1 m up, 20 m ahead, 2 m left of a level camera.
    u, v = project(L07_FRONT, (20.0, 2.0, 1.0 + L07_H))
    @test u ≈ L07_FRONT.intrinsics.cx - L07_F * 2 / 20
    @test v ≈ L07_FRONT.intrinsics.cy - L07_F * 1 / 20
end

@testset "Lecture 7 camera: horizon and pitched ranging" begin
    cam = Camera(; f = L07_F, width = 1280, height = 720, mount_height = L07_H,
        pitch = deg2rad(8))
    far = project(cam, (1e7, 0.0, 0.0))
    @test far[2] ≈ horizon_row(cam) atol = 1e-3
    @test horizon_row(cam) < cam.intrinsics.cy
    for d in (3.0, 10.0, 30.0)
        _, v = project(cam, (d, 0.0, 0.0))
        @test distance_from_row(cam, v) ≈ d rtol = 1e-12
    end
end

@testset "Lecture 7 camera: pixel row to distance is the Dyad camera block's formula" begin
    # Geometry: a level camera puts a road point d ahead f h / d rows below the horizon.
    for d in (5.0, 10.0, 20.0, 40.0, 80.0)
        _, v = project(L07_FRONT, (d, 0.0, 0.0))
        Δv = v - horizon_row(L07_FRONT)
        @test Δv ≈ row_from_distance(d; f = L07_F, h = L07_H) rtol = 1e-12
        @test distance_from_row(L07_FRONT, v) ≈ d rtol = 1e-12
        @test back_project_ground(L07_FRONT, L07_FRONT.intrinsics.cx, v)[1] ≈ d rtol = 1e-12
    end

    # The block itself: every 30 Hz sample of the reference CameraScene.
    run = VehicleSystemsComponents.HandsOn07.CameraSceneTransient()
    s, m = run.sol, symbolic_container(run)
    f, h = s.ps[m.camera.f], s.ps[m.camera.h]
    @test (f, h) == (L07_F, L07_H)
    held = filter_ticks((0.0, 30.0), 1 / 30) .+ 1 / 60
    rows = s(held; idxs = m.camera.pixel_row).u
    ranges = s(held; idxs = m.camera.range).u
    gaps = s(s(held; idxs = m.camera.sample_time).u; idxs = m.scene.gap).u
    @test length(rows) == 900
    @test maximum(abs.(distance_from_row.(rows; f, h) .- ranges) ./ ranges) < 1e-12
    noise = rows .- row_from_distance.(gaps; f, h)
    # The block adds N(0, 1 px) to f h / d; 900 samples hold the RMS within about ±5 %.
    @test 0.9 < sqrt(sum(abs2, noise) / length(noise)) < 1.1
end

@testset "Lecture 7 camera: the distance error grows with d²" begin
    σ(d) = distance_error(d; f = L07_F, h = L07_H)
    @test σ(10.0) ≈ 0.0745 atol = 5e-4
    @test σ(40.0) ≈ 1.19 atol = 5e-3
    @test σ(80.0) / σ(40.0) ≈ 4.0
    # Against the exact change of d for one pixel more below the horizon.
    for d in (10.0, 40.0)
        Δv = row_from_distance(d; f = L07_F, h = L07_H)
        exact = d - distance_from_row(Δv + 1; f = L07_F, h = L07_H)
        @test exact ≈ σ(d) rtol = 0.04
    end
end

@testset "Lecture 7 camera: the bird's-eye view puts a ground point in its cell" begin
    grid = BevGrid(; x_min = 4.0, x_max = 24.0, y_min = -4.0, y_max = 4.0, scale = 20.0)
    @test bev_size(grid) == (400, 160)
    @test bev_cell(grid, ground_point(grid, 37, 101)...) == (37, 101)

    # A 0.45 m square centered on the center of cell (200, 101): 9 × 9 cells.
    x0, y0 = 14.025, -1.025
    @test all(ground_point(grid, 200, 101) .≈ (x0, y0))
    spot(x, y) = Float64(abs(x - x0) <= 0.225 && abs(y - y0) <= 0.225)
    cam = Camera(; f = L07_F, width = 1280, height = 720, mount_height = L07_H,
        pitch = deg2rad(4), yaw = deg2rad(3))
    bev = inverse_perspective_map(render(spot, cam; sky = 0.0, supersample = 4), cam, grid)
    lit = findall(>(0.5), bev)
    r̄ = sum(I -> I[1], lit) / length(lit)
    c̄ = sum(I -> I[2], lit) / length(lit)
    xc, yc = ground_point(grid, r̄, c̄)
    @test hypot(xc - x0, yc - y0) < 0.02
    @test bev_cell(grid, x0, y0) == (round(Int, r̄), round(Int, c̄)) == (200, 101)
    # One image row spans 0.15 m of road at 14 m, three cells, so the edges blur along x.
    @test 60 <= length(lit) <= 100

    # The default scene's lane lines come out parallel and 3.5 m apart at every distance.
    road = inverse_perspective_map(render(SyntheticGround(), cam), cam, grid)
    for r in (40, 200, 360)
        x, _ = ground_point(grid, r, 1)
        x > 9.5 || continue  # beyond the front calibration mat
        paint = findall(>(0.8), road[r, :])
        left, right = filter(<(80), paint), filter(>(80), paint)
        yl = ground_point(grid, r, sum(left) / length(left))[2]
        yr = ground_point(grid, r, sum(right) / length(right))[2]
        @test yl ≈ 1.75 atol = 0.03
        @test yr ≈ -1.75 atol = 0.03
    end

    # The camera sees nothing behind it.
    rear = BevGrid(; x_min = -10.0, x_max = 0.0, y_min = -2.0, y_max = 2.0, scale = 5.0)
    @test !any(visible_cells(cam, rear))
    @test all(==(0.0), inverse_perspective_map(ones(720, 1280), cam, rear))
end
