include(joinpath(@__DIR__, "..", "scripts", "handson08_lane.jl"))

import ModelingToolkit as MTK

@testset "Generated ideal lane sensor ports" begin
    V = VehicleSystemsComponents
    road = V.road_grip("dyad://VehicleSystemsComponents/roads/curve_mu.crg")
    surface = V.RoadSurface(10, 20, 0, 1, road.u0, road.u_breaks, road.v_breaks, road.coefficients,
        road.center, road.heading, road.arc, road.extent, road.default, road.blend)
    sensor = Lane08.IdealLaneSensor(name = :sensor, surface = surface)
    p = MTK.toggle_namespacing(sensor, false)
    eqs = MTK.equations(sensor)
    outputs = (p.lane_offset, p.heading_error, p.station)
    rhs = [only(eq.rhs for eq in eqs if isequal(eq.lhs, port)) for port in outputs]
    ports = first(MTK.Symbolics.build_function(rhs, p.x, p.y, p.psi, p.L; expression = Val(false)))
    evaluate(x, y, yaw, L) = ports(10-y, 20+x, π/2+yaw, L)
    # On the straight the preview point shifts laterally by L*sin(psi);
    # station instead refers to the car itself, and the heading is wrapped.
    for d in (-1.5, 1.5), yaw in (-0.12, 0.12), L in (0.0, 12.0)
        offset, heading, station = evaluate(201.0, d, 2π + yaw, L)
        @test offset ≈ d + L*sin(yaw) atol=1e-8
        @test heading ≈ yaw atol=1e-8
        @test station ≈ 201.0 atol=1e-8
    end
    # Put the preview point on the first circular arc. Using the heading at
    # the CG instead of at the preview point would now change the answer.
    R, ramp, L = 247.0, 50.0, 12.0
    # Linear curvature k(u) = u/(ramp*R) gives this quadratic heading.
    # Integrate the unit tangent independently of the sampled road fixture.
    theta(u) = u^2/(2*ramp*R)
    du = ramp/1000
    mid = ((1:1000) .- 0.5) .* du
    x0 = 350 + du*sum(u -> cos(theta(u)), mid)
    y0 = du*sum(u -> sin(theta(u)), mid)
    h0 = theta(ramp)
    h = h0 + 40/R  # preview at station 440, CG also on the 400–470 m arc
    yaw = h - 0.1
    xc, yc = x0 - R*sin(h0), y0 + R*cos(h0)
    x = xc + R*sin(h) - L*cos(yaw)
    y = yc - R*cos(h) - L*sin(yaw)
    offset, heading, station = evaluate(x, y, yaw, L)
    @test offset ≈ 0 atol=0.001
    @test heading ≈ -0.1 atol=1e-5
    @test station ≈ 400 + R*(atan(x-xc, yc-y) - h0) atol=0.002
end

@testset "Offset peaks ignore jitter and flat tops" begin
    @test lane_peaks([0, .08, .08, -.01, .1, -.06, -.06, .04]) == [.1, -.06]
end

@testset "Lane keeping: $case" for (case, L) in pairs(lane_previews)
    trace = lane_trace(lane_run(L))
    score = lane_score(trace)
    @info "Lane checkpoint" case L score
    if case == :reference
        @test score.ay <= 3
        @test score.jerk <= 5
        @test score.offset <= 0.5
        @test score.reversals <= 12
        @test length(score.exit_peaks) <= 3
    elseif case == :short
        @test score.offset > 0.5
        @test score.reversals > 12
        # On the exit straight, alternating offsets distinguish weaving from corner cutting.
        @test length(lane_peaks(trace.e[trace.s .>= 980]; deadband = 0.18)) >= 4
    else
        @test score.reversals <= 12
        # Use the interior of the 570–760 m right plateau, leaving one long
        # preview (30 m) at each end. Negative offset is toward the center.
        @test maximum(trace.e[600 .< trace.s .< 730]) < -0.5
    end
    @test score.rate <= 90
    @test maximum(abs, trace.v .- 80/3.6) < 0.12
    @test maximum(abs, trace.gap .- 42) < (case == :short ? 1.2 : 1.0)
end

@testset "Starter completes with neutral wheel" begin
    z = lane_trace(Lane08.StarterLaneTransient())
    @test maximum(abs, z.w) < 1e-8
end

@testset "Student keeper substituted into the starter scene" begin
    student = lane_score(lane_trace(lane_run(; controller = Lane08.ReferenceLaneKeeper)))
    reference = lane_score(lane_trace(lane_run(lane_previews.reference)))
    @test student.offset ≈ reference.offset atol = 1e-6
    @test student.reversals == reference.reversals
end
