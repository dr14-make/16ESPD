using Test
using VehicleSystemsComponents
import Plots

const H07 = VehicleSystemsComponents.HandsOn07

@testset "HandsOn07 references stand alone" begin
    # Students edit the starters in place, so a reference that uses one inherits their edits.
    references = read(joinpath(@__DIR__, "..", "dyad", "HandsOn07", "References.dyad"), String)
    @test !occursin(r"\bStep\d+\w*", references)
end

const H07_CHECKPOINTS = (radar_rms = 0.406, tracker_rms = 0.226, starter_rms = 0.430)

# The guide's REPL script, loaded the way students load it, so its numbers are the checkpoints.
const REPL07 = Module(:REPL07)
Base.include(REPL07, joinpath(pkgdir(VehicleSystemsComponents), "scripts", "handson07.jl"))

@testset "HandsOn07 step 1: radar against the true gap" begin
    for run in (H07.Step1RadarSceneTransient(), H07.RadarSceneTransient())
        s, m = run.sol, symbolic_container(run)
        @test string(s.retcode) == "Success"
        @test rms(sensor_range_errors(s, m.scene, m.radar, 0.05).error) ≈ H07_CHECKPOINTS.radar_rms atol = 1e-3
        @test REPL07.radar_rms(run) ≈ H07_CHECKPOINTS.radar_rms atol = 1e-3
        @test REPL07.radar_rate_rms(run) ≈ 0.097 atol = 1e-3
        @test REPL07.radar_plot(run) isa Plots.Plot
        @test REPL07.radar_rate_plot(run) isa Plots.Plot
    end
end

@testset "HandsOn07 step 2: camera range against the true gap" begin
    starter = H07.Step2CameraSceneTransient()
    s, m = starter.sol, symbolic_container(starter)
    @test string(s.retcode) == "Success"
    held = 2.015:1/30:29.99
    @test all(abs.(s(held; idxs = m.camera.range).u .- s(held; idxs = m.scene.gap).u) .> 5.0)

    reference = H07.CameraSceneTransient()
    s, m = reference.sol, symbolic_container(reference)
    @test string(s.retcode) == "Success"
    camera = step2_range_rms(s, m.scene, m.camera, 1 / 30)
    radar = step2_range_rms(s, m.scene, m.radar, 0.05)
    @test camera.close ≈ 0.159 atol = 1e-3
    @test camera.far ≈ 4.449 atol = 1e-3
    @test radar.close ≈ 0.383 atol = 1e-3
    @test radar.far ≈ 0.407 atol = 1e-3
    near_far = REPL07.near_far(reference)
    @test near_far.camera.near ≈ 0.159 atol = 1e-3
    @test near_far.camera.far ≈ 4.449 atol = 1e-3
    @test near_far.radar.near ≈ 0.383 atol = 1e-3
    @test near_far.radar.far ≈ 0.407 atol = 1e-3
    @test REPL07.range_error_plot(reference) isa Plots.Plot
end

const H07_RADAR_TRACKING = H07.RadarTrackingTransient()

@testset "HandsOn07 step 6b: write the filter" begin
    starter = H07.Step6WriteFilterTransient()
    s, m = starter.sol, symbolic_container(starter)
    @test string(s.retcode) == "Success"
    # As shipped the update copies each radar sample and the predict holds it.
    estimate = (gap = m.hold_gap.y, gap_rate = m.hold_rate.y, p11 = m.hold_p11.y)
    @test rms(tracker_errors(s, m; estimate...).gap) ≈ H07_CHECKPOINTS.starter_rms atol = 1e-3
    @test all(==(0.0), s(0.005:0.01:30.0; idxs = m.hold_rate.y).u)
    @test REPL07.filter_numbers(starter).filter ≈ H07_CHECKPOINTS.starter_rms atol = 1e-3

    s, m = H07_RADAR_TRACKING.sol, symbolic_container(H07_RADAR_TRACKING)
    @test string(s.retcode) == "Success"
    @test rms(sensor_range_errors(s, m.scene, m.radar, 0.05).error) ≈ H07_CHECKPOINTS.radar_rms atol = 1e-3
    @test rms(tracker_errors(s, m).gap) ≈ H07_CHECKPOINTS.tracker_rms atol = 1e-3
    numbers = REPL07.filter_numbers(H07_RADAR_TRACKING)
    @test numbers.filter ≈ H07_CHECKPOINTS.tracker_rms atol = 1e-3
    @test numbers.radar ≈ H07_CHECKPOINTS.radar_rms atol = 1e-3
    @test numbers.sigma ≈ 0.193 atol = 1e-3
    @test REPL07.filter_plot(H07_RADAR_TRACKING) isa Plots.Plot
    @test REPL07.filter_sigma_plot(H07_RADAR_TRACKING) isa Plots.Plot
end

h07_errors(run; kwargs...) = tracker_errors(run.sol, symbolic_container(run); kwargs...)

@testset "HandsOn07 steps 3–6a" begin
    # The independent reference models represent the completed wiring exercises.
    radar = H07_RADAR_TRACKING
    step3 = H07.RadarCameraTrackingTransient()
    step4 = H07.RadarCameraRangeRateTrackingTransient()
    gap = step3.sol(H07_TICKS; idxs = symbolic_container(step3).scene.gap).u
    step3_errors = h07_errors(step3)
    step4_errors = h07_errors(step4)
    camera_gain = h07_output(step3, :camera_k1)
    radar_gain = h07_output(step3, :radar_k1)
    close = gap .< 20

    @testset "Step 3: wire the camera" begin
        starter = H07.Step3RadarCameraTrackingTransient()
        @test all(run -> string(run.sol.retcode) == "Success", (starter, radar, step3))
        @test all(iszero, h07_output(starter, :camera_k1))
        @test rms(h07_errors(starter).gap) ≈ H07_CHECKPOINTS.tracker_rms atol = 1e-3
        @test rms(step3_errors.gap) ≈ 0.183 atol = 1e-3
        @test rms(step3_errors.gap[close]) ≈ 0.073 atol = 1e-3
        @test rms(h07_errors(radar).gap[close]) ≈ 0.225 atol = 1e-3
        @test h07_gain(camera_gain, 10 .<= gap .< 11) ≈ 0.32 atol = 0.01
        @test h07_gain(camera_gain, 20 .<= gap .< 21) ≈ 0.14 atol = 0.005
        @test h07_gain(camera_gain, gap .> 40) ≈ 0.005 atol = 0.0005
        # Interpolate the gain difference at the centers of adjacent 1 m gap bins.
        delta(lo) = h07_gain(camera_gain, lo .<= gap .< lo + 1) -
                    h07_gain(radar_gain, lo .<= gap .< lo + 1)
        a, b = delta(22), delta(23)
        @test a > 0 > b
        @test 22.5 + a / (a - b) ≈ 23.0 atol = 0.5
        @test REPL07.tracker_rms(step3) ≈ 0.183 atol = 1e-3
        @test REPL07.close_rms(step3) ≈ 0.073 atol = 1e-3
        @test REPL07.close_rms(radar) ≈ 0.225 atol = 1e-3
        gains = REPL07.camera_gains(step3)
        @test gains.at_10m ≈ 0.32 atol = 0.01
        @test gains.at_20m ≈ 0.14 atol = 0.005
        @test gains.beyond_40m ≈ 0.005 atol = 0.0005
        crossing = REPL07.gain_crossing(step3)
        @test crossing[3].camera > crossing[3].radar && crossing[4].camera < crossing[4].radar
        @test REPL07.gains_plot(step3) isa Plots.Plot
    end

    @testset "Step 4: wire radar Doppler" begin
        starter = H07.Step4RadarCameraRangeRateTrackingTransient()
        @test all(run -> string(run.sol.retcode) == "Success", (starter, step4))
        @test all(iszero, h07_output(starter, :range_rate))
        @test all(iszero, h07_output(starter, :rate_k2))
        @test h07_output(starter, :gap) ≈ h07_output(step3, :gap) atol = 1e-8
        doppler_gain = h07_output(step4, :camera_k1)
        @test (camera_gain .> 0) == (doppler_gain .> 0)
        middle = 10 .<= gap .< 20
        before, after = h07_gain(camera_gain, middle), h07_gain(doppler_gain, middle)
        @test before ≈ 0.257 atol = 0.0005
        @test after ≈ 0.042 atol = 0.0005
        @test before / after ≈ 6.2 atol = 0.05
        @test rms(step3_errors.gap_rate) ≈ 0.586 atol = 1e-3
        @test rms(step4_errors.gap) ≈ 0.0404 atol = 5e-5
        @test rms(step4_errors.gap_rate) ≈ 0.0942 atol = 5e-5
        numbers = REPL07.doppler_numbers(step3, step4)
        @test numbers.gap[2] ≈ 0.0404 atol = 5e-5
        @test numbers.rate[1] ≈ 0.586 atol = 1e-3
        @test numbers.camera_gain[1] / numbers.camera_gain[2] ≈ 6.2 atol = 0.05
        @test 0.82 < minimum(REPL07.gain_ticks(step4, :rate_k2).k) < 0.88
        @test REPL07.camera_gain_plot(step3, step4) isa Plots.Plot
        @test REPL07.rate_gain_plot(step4) isa Plots.Plot
    end

    @testset "Step 5: set the camera dropout window" begin
        starter = H07.Step5RadarCameraDropoutTrackingTransient()
        reference = H07.RadarCameraDropoutTrackingTransient()
        model = H07.Step5RadarCameraDropoutTracking(name = :filled_dropout,
            __overrides = Dict("camera.drop_start" => 12.0, "camera.drop_stop" => 14.5))
        filled = H07.Step5RadarCameraDropoutTrackingTransient(; model)
        @test string(starter.sol.retcode) == "Success"
        @test h07_output(starter, :p11) ≈ h07_output(step3, :p11) atol = 1e-8
        drop = 12.0 .<= H07_TICKS .< 14.5
        @test round.(Int, extrema(gap[drop])) == (10, 13)
        @test rms(h07_errors(step3; window = (12.0, 14.5)).gap) ≈ 0.041 atol = 1e-3
        for run in (reference, filled)
            @test string(run.sol.retcode) == "Success"
            @test all(iszero, h07_output(run, :camera_k1)[drop])
            @test any(>(0), h07_output(run, :radar_k1)[drop])
            @test any(>(0), h07_output(run, :camera_k1)[H07_TICKS .>= 14.5])
            s, m = run.sol, symbolic_container(run)
            sigma(t) = sqrt(s(t; idxs = m.tracker.p11))
            @test sigma(11.995) ≈ 0.071 atol = 1e-3
            @test sigma(14.495) ≈ 0.201 atol = 1e-3
            @test sigma(16.505) ≈ 0.073 atol = 1e-3
            @test rms(h07_errors(run; window = (12.0, 14.5)).gap) ≈ 0.193 atol = 1e-3
            @test values(REPL07.dropout_sigmas(run)) == (sigma(11.995), sigma(14.495), sigma(16.505))
            @test REPL07.in_window(run) ≈ 0.193 atol = 1e-3
        end
        @test REPL07.in_window(step3) ≈ 0.041 atol = 1e-3
        @test REPL07.dropout_plot(reference) isa Plots.Plot
    end

    @testset "Step 6a: wire the lidar" begin
        starter = H07.Step6aRadarCameraLidarTrackingTransient()
        reference = H07.RadarCameraLidarTrackingTransient()
        @test all(run -> string(run.sol.retcode) == "Success", (starter, reference))
        @test all(iszero, h07_output(starter, :lidar_k1))
        @test h07_errors(starter).gap ≈ step4_errors.gap atol = 1e-8
        reference_errors = h07_errors(reference)
        @test rms(reference_errors.gap) ≈ 0.0212 atol = 5e-5
        @test rms(reference_errors.gap_rate) ≈ 0.0942 atol = 5e-5
        @test mean(filter(>(0), h07_output(reference, :lidar_k1))) ≈ 0.143 atol = 0.0005
        numbers = REPL07.lidar_numbers(reference)
        @test numbers.gap ≈ 0.0212 atol = 5e-5
        @test numbers.lidar_gain ≈ 0.143 atol = 0.0005
        @test REPL07.lidar_gain_plot(reference) isa Plots.Plot
    end
end
