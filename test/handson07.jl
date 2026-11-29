using Test
using VehicleSystemsComponents
using DyadInterface: symbolic_container

const H07 = VehicleSystemsComponents.HandsOn07

@testset "HandsOn07 references stand alone" begin
    # Students edit the starters in place, so a reference that uses one inherits their edits.
    references = read(joinpath(@__DIR__, "..", "dyad", "HandsOn07", "References.dyad"), String)
    @test !occursin(r"\bStep[123]\w*", references)
end

const H07_CHECKPOINTS = (radar_rms = 0.406, tracker_rms = 0.226, starter_rms = 0.430, fused_rms = 0.183, fused_close_rms = 0.073)

@testset "HandsOn07 step 1: radar against the true gap" begin
    for run in (H07.Step1RadarSceneTransient(), H07.RadarSceneTransient())
        s, m = run.sol, symbolic_container(run)
        @test string(s.retcode) == "Success"
        @test rms(radar_errors(s, m).range) ≈ H07_CHECKPOINTS.radar_rms atol = 1e-3
    end
end

@testset "HandsOn07 step 2: the tracker" begin
    starter = H07.Step2RadarTrackingTransient()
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
