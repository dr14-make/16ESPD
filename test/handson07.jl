using Test
using VehicleSystemsComponents
using DyadInterface: symbolic_container
import ModelingToolkit as MTK

const H07 = VehicleSystemsComponents.HandsOn07

@testset "HandsOn07 references stand alone" begin
    # Students edit the starters in place, so a reference that uses one inherits their edits.
    references = read(joinpath(@__DIR__, "..", "dyad", "HandsOn07", "References.dyad"), String)
    @test !occursin(r"\bStep\d+\w*", references)
end

const H07_CHECKPOINTS = (radar_rms = 0.406, tracker_rms = 0.226, starter_rms = 0.430, fused_rms = 0.183, fused_close_rms = 0.073)

@testset "HandsOn07 step 1: radar against the true gap" begin
    for run in (H07.Step1RadarSceneTransient(), H07.RadarSceneTransient())
        s, m = run.sol, symbolic_container(run)
        @test string(s.retcode) == "Success"
        @test rms(radar_errors(s, m).range) ≈ H07_CHECKPOINTS.radar_rms atol = 1e-3
    end
end

function step2_filled_model()
    model = H07.Step2CameraScene(name = :filled_camera_scene)
    localvar(sys, name) = getproperty(sys, name; namespace = false)
    core = localvar(localvar(model, :camera), :core)
    f, h, target_range, pixel_noise, pixel_row, range = map(
        name -> localvar(core, name), (:f, :h, :target_range, :pixel_noise, :pixel_row, :range))
    # Apply the two student edits to the compiled starter, retaining its clock and wiring.
    projection = pixel_row ~ f * h / max(target_range, 0.1) + pixel_noise
    inverse = range ~ f * h / max(pixel_row, 1.0)
    eqs = map(MTK.get_eqs(core)) do eq
        isequal(eq.lhs, projection.lhs) && return projection
        isequal(eq.lhs, inverse.lhs) && return inverse
        return eq
    end
    filled = MTK.ConstructionBase.setproperties(core, (; eqs))
    return MTK.substitute_component(model, model.camera.core => filled)
end

function step2_range_rms(sol, scene, sensor, period)
    held = (2.0:period:30.0 - period / 2) .+ period / 2
    taken = sol(held; idxs = sensor.sample_time).u
    gap = sol(taken; idxs = scene.gap).u
    error = sol(held; idxs = sensor.range).u .- gap
    return (close = rms(error[gap .< 20.0]), far = rms(error[gap .> 40.0]))
end

@testset "HandsOn07 step 2: camera range against the true gap" begin
    starter = H07.Step2CameraSceneTransient()
    s, m = starter.sol, symbolic_container(starter)
    @test string(s.retcode) == "Success"
    @test all(iszero, s(2.015:1/30:29.99; idxs = m.camera.range).u)

    reference = H07.CameraSceneTransient()
    filled = H07.Step2CameraSceneTransient(model = step2_filled_model())
    for run in (reference, filled)
        s, m = run.sol, symbolic_container(run)
        @test string(s.retcode) == "Success"
        camera = step2_range_rms(s, m.scene, m.camera, 1 / 30)
        radar = step2_range_rms(s, m.scene, m.radar, 0.05)
        @test camera.close ≈ 0.159 atol = 1e-3
        @test camera.far ≈ 4.449 atol = 1e-3
        @test radar.close ≈ 0.383 atol = 1e-3
        @test radar.far ≈ 0.407 atol = 1e-3
    end
end

@testset "HandsOn07 step 6b: write the filter" begin
    starter = H07.Step6WriteFilterTransient()
    s, m = starter.sol, symbolic_container(starter)
    @test string(s.retcode) == "Success"
    # As shipped the update copies each radar sample and the predict holds it.
    @test rms(tracker_errors(s, m).gap) ≈ H07_CHECKPOINTS.starter_rms atol = 1e-3
    @test all(==(0.0), s(0.005:0.01:30.0; idxs = m.tracker.gap_rate).u)

    reference = H07.RadarTrackingTransient()
    s, m = reference.sol, symbolic_container(reference)
    @test string(s.retcode) == "Success"
    @test rms(radar_errors(s, m).range) ≈ H07_CHECKPOINTS.radar_rms atol = 1e-3
    @test rms(tracker_errors(s, m).gap) ≈ H07_CHECKPOINTS.tracker_rms atol = 1e-3
end

@testset "HandsOn07 step 3: camera fusion" begin
    run = H07.RadarCameraTrackingTransient()
    s, m = run.sol, symbolic_container(run)
    @test string(s.retcode) == "Success"
    e = tracker_errors(s, m).gap
    close = s(2.0:0.01:29.99; idxs = m.scene.gap).u .< 20
    @test rms(e) ≈ H07_CHECKPOINTS.fused_rms atol = 1e-3
    @test rms(e[close]) ≈ H07_CHECKPOINTS.fused_close_rms atol = 1e-3
end
