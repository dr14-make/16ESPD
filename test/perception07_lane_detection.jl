# Lecture 7 lane detection: on the synthetic road with the car at a known offset and heading in
# its lane, the bird's-eye fit reads both back, in the ISO signs Lecture 8's lane keeping uses.

isdefined(@__MODULE__, :CameraGeometry) ||
    include("../notebooks/lecture07/camera_geometry.jl")
include("../notebooks/lecture07/lane_detection.jl")
using .CameraGeometry, .LaneDetection

const L07_LANE_CAM = Camera(; f = 1100.0, width = 1280, height = 720, mount_height = 1.22)
const L07_LANE_GRID = BevGrid(; x_min = 4.0, x_max = 34.0, y_min = -6.0, y_max = 6.0,
    scale = 10.0)

function l07_detect(offset, heading; cam = L07_LANE_CAM, scene = SyntheticGround())
    image = render(scene, camera_in_lane(cam, offset, heading))
    return detect_lanes(inverse_perspective_map(image, cam, L07_LANE_GRID), L07_LANE_GRID)
end

@testset "Lecture 7 lanes: offset and heading recovered at the look-ahead" begin
    worst_offset, worst_heading = 0.0, 0.0
    for (offset, heading_deg) in ((0.0, 0.0), (0.5, 2.0), (-0.5, -2.0), (0.8, -4.0),
            (-0.8, 4.0), (0.33, 0.0), (0.0, -3.0), (1.0, 5.0), (-1.0, -5.0))
        heading = deg2rad(heading_deg)
        fit = l07_detect(offset, heading)
        for lookahead in (0.0, 10.0, 20.0)
            state = lane_state(fit, lookahead)
            truth = lane_truth(offset, heading, lookahead)
            worst_offset = max(worst_offset, abs(state.offset - truth.offset))
            worst_heading = max(worst_heading, abs(state.heading - truth.heading))
            @test state.width ≈ 3.5 atol = 0.05
            @test abs(state.curvature) < 1e-3
        end
    end
    @test worst_offset < 0.03
    @test worst_heading < deg2rad(0.15)
end

@testset "Lecture 7 lanes: ISO signs, positive is left" begin
    # Car 0.5 m left of the lane center, parallel to it.
    left = lane_state(l07_detect(0.5, 0.0), 0.0)
    @test left.offset ≈ 0.5 atol = 0.03
    @test abs(left.heading) < deg2rad(0.15)
    # Car centered, turned 3° left: the lane runs off to its right, and 15 m ahead its nose
    # points 15 tan 3° = 0.79 m left of the lane center.
    turned = l07_detect(0.0, deg2rad(3.0))
    @test slope(turned.left, 10.0) < 0 && slope(turned.right, 10.0) < 0
    ahead = lane_state(turned, 15.0)
    @test ahead.heading ≈ deg2rad(3.0) atol = deg2rad(0.15)
    @test ahead.offset ≈ 15 * tan(deg2rad(3.0)) atol = 0.03
    @test lane_state(turned, 0.0).offset ≈ 0.0 atol = 0.03
end

@testset "Lecture 7 lanes: the pose is the car's, wherever the camera sits on it" begin
    # A windshield camera 1.5 m ahead of and 0.3 m left of the car's reference point.
    windshield = Camera(; f = 1100.0, width = 1280, height = 720, mount_height = 1.22,
        x = 1.5, y = 0.3)
    for (offset, heading_deg) in ((0.6, 3.0), (-0.6, -3.0))
        heading = deg2rad(heading_deg)
        state = lane_state(l07_detect(offset, heading; cam = windshield), 12.0)
        truth = lane_truth(offset, heading, 12.0)
        @test state.offset ≈ truth.offset atol = 0.03
        @test state.heading ≈ truth.heading atol = deg2rad(0.15)
    end
end

@testset "Lecture 7 lanes: the mask keeps paint, not wide bright patches" begin
    fit = l07_detect(0.0, 0.0)
    # The 4 × 3 m checkerboard ahead (x 5–9 m, y ±1.5 m) leaves no paint between the lines.
    (r1, c1), (r2, c2) = bev_cell(L07_LANE_GRID, 8.9, 1.4), bev_cell(L07_LANE_GRID, 5.1, -1.4)
    @test all(iszero, fit.mask[r1:r2, c1:c2])
    # A road without lane lines yields no lane rather than a guess.
    bare = l07_detect(0.0, 0.0; scene = SyntheticGround(; lane_to = -50.0))
    @test isnothing(bare.left) && isnothing(bare.right)
    @test isnothing(lane_state(bare, 10.0))
end
