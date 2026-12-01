# Lecture 7 radar and tracker: seeded noise repeats run to run, the radar's errors have the
# spread its parameters say, and the Kalman tracker's gap estimate beats the raw radar.

const _H07 = VehicleSystemsComponents.HandsOn07
const L07_RADAR_TRACKING = _H07.RadarTrackingTransient()
const L07_DOPPLER_TRACKING = _H07.RadarCameraRangeRateTrackingTransient()

@testset "Lecture 7 radar samples" begin
    r = _H07.RadarSceneTransient()
    s, m = r.sol, symbolic_container(r)
    @test string(s.retcode) == "Success"
    ticks = filter_ticks((0.0, 30.0), 0.05)
    held = ticks .+ 0.025
    taken = s(held; idxs = m.radar.sample_time).u
    @test taken ≈ ticks atol = 1e-9
    @test all(==(1.0), s(held; idxs = m.radar.valid).u)
    (; error) = sensor_range_errors(s, m.scene, m.radar, 0.05)
    rate_error = s(held; idxs = m.radar.range_rate).u .- s(taken; idxs = m.scene.gap_rate).u
    rate_error = rate_error[taken .>= 2.0]
    @test length(error) == 560
    # 560 samples put the sample standard deviation within about ±6 % of sigma at 2σ.
    @test 0.36 < rms(error) < 0.44
    @test 0.09 < rms(rate_error) < 0.11
    @test abs(mean(error)) < 0.05
    @test minimum(s(0.0:0.01:30.0; idxs = m.scene.gap).u) ≈ 10.0 atol = 1e-3
    @test s(30.0; idxs = m.scene.gap) ≈ 100.0 atol = 1e-3
end

@testset "Lecture 7 same seed, same run" begin
    # Repeat this run explicitly to check independent seeded simulations.
    a, b = L07_RADAR_TRACKING, _H07.RadarTrackingTransient()
    ma, mb = symbolic_container(a), symbolic_container(b)
    @test a.sol[ma.radar.core.range] == b.sol[mb.radar.core.range]
    @test a.sol[ma.radar.core.range_rate] == b.sol[mb.radar.core.range_rate]
    # Each run compiles the model afresh, and the filter's arithmetic may be ordered differently.
    @test maximum(abs.(a.sol[ma.tracker.radar_update.gap] .- b.sol[mb.tracker.radar_update.gap])) < 1e-9
end

@testset "Lecture 7 tracker beats the radar" begin
    s, m = L07_RADAR_TRACKING.sol, symbolic_container(L07_RADAR_TRACKING)
    @test string(s.retcode) == "Success"
    raw = sensor_range_errors(s, m.scene, m.radar, 0.05)
    est = tracker_errors(s, m)
    @test rms(est.gap) < 0.6 * rms(raw.error)
    # The filter's own sigma sits near the 0.18-0.19 m of a radar-only steady state; the true
    # error is larger because the lead car's 1.5 m/s² outruns q = 1 m²/s³, and the filter lags.
    sigma = sqrt(mean(est.p11))
    @test 0.17 < sigma < 0.21
    @test rms(est.gap) > sigma
    @test rms(est.gap_rate) < 1.0
end

@testset "Lecture 7 camera fusion" begin
    fused, repeated = _H07.RadarCameraTrackingTransient(), _H07.RadarCameraTrackingTransient()
    s, m = fused.sol, symbolic_container(fused)
    sr, mr = repeated.sol, symbolic_container(repeated)
    @test string(s.retcode) == "Success"
    @test string(sr.retcode) == "Success"

    camera_ticks = filter_ticks((0.0, 30.0), 1 / 30)
    camera_times = camera_ticks .+ 1 / 60
    camera_samples = s(camera_times; idxs = m.camera.pixel_row).u
    taken = s(camera_times; idxs = m.camera.sample_time).u
    @test taken ≈ camera_ticks atol = 1e-9
    @test camera_samples == sr(camera_times; idxs = mr.camera.pixel_row).u
    @test all(==(1.0), s(camera_times; idxs = m.camera.valid).u)
    pixel_noise = camera_samples .- (1100 * 1.22) ./ s(taken; idxs = m.scene.gap).u
    @test 0.9 < rms(pixel_noise) < 1.1
    radar_times = held_ticks((0.0, 30.0), 0.05)
    @test s(radar_times; idxs = m.radar.range).u == sr(radar_times; idxs = mr.radar.range).u
    @test s(radar_times; idxs = m.radar.range_rate).u == sr(radar_times; idxs = mr.radar.range_rate).u

    @test string(L07_DOPPLER_TRACKING.sol.retcode) == "Success"
    rate_gain = h07_output(L07_DOPPLER_TRACKING, :rate_k2)
    radar_gain = h07_output(L07_DOPPLER_TRACKING, :radar_k1)
    @test (rate_gain .> 0) == (radar_gain .> 0)
end

@testset "Lecture 7 camera dropout" begin
    r = _H07.RadarCameraDropoutTrackingTransient()
    s, m = r.sol, symbolic_container(r)
    @test string(s.retcode) == "Success"

    # Query halfway between filter ticks to read their held outputs unambiguously.
    drop_start, drop_stop = 12.0, 14.5
    after = held_ticks((drop_stop, drop_stop + 2.0), 0.01)
    sigma(t) = sqrt(s(t; idxs = m.tracker.p11))
    before = sigma(drop_start - 0.005)
    # Radar and camera corrections cause a sawtooth; check re-entry into the band within 2 s.
    @test any(t -> abs(sigma(t) / before - 1) <= 0.10, after)
end

@testset "Lecture 7 lidar fusion" begin
    baseline = L07_DOPPLER_TRACKING
    fused = _H07.RadarCameraLidarTrackingTransient()
    # Keep the lidar clock and noise running, but mark all its samples invalid.
    off_model = _H07.RadarCameraLidarTracking(name = :lidar_off,
        __overrides = Dict("lidar.drop_stop" => 31.0))
    disabled = _H07.RadarCameraLidarTrackingTransient(model = off_model)
    sb, mb = baseline.sol, symbolic_container(baseline)
    sf, mf = fused.sol, symbolic_container(fused)
    sd, md = disabled.sol, symbolic_container(disabled)
    @test all(s -> string(s.retcode) == "Success", (sb, sf, sd))
    @test rms(tracker_errors(sf, mf).gap) < rms(tracker_errors(sb, mb).gap)

    lidar_ticks = filter_ticks((0.0, 30.0), 0.1)
    lidar_times = lidar_ticks .+ 0.05
    taken = sf(lidar_times; idxs = mf.lidar.sample_time).u
    range = sf(lidar_times; idxs = mf.lidar.range).u
    @test taken ≈ lidar_ticks atol = 1e-9
    @test all(==(1.0), sf(lidar_times; idxs = mf.lidar.valid).u)
    @test all(iszero, sd(lidar_times; idxs = md.lidar.valid).u)
    @test range == sd(lidar_times; idxs = md.lidar.range).u
    @test 0.04 < rms(range .- sf(taken; idxs = mf.scene.gap).u) < 0.06

    held = held_ticks((0.0, 30.0), 0.01)
    active = sf(held; idxs = mf.tracker.lidar_k1).u .> 0
    # A coincident filter tick can read the sample on that tick or the next. Check
    # one correction per sensor period without pinning clock callback ordering.
    @test all(==(1), sum(reshape(active, 10, :); dims = 1))
    @test all(iszero, sd(held; idxs = md.tracker.lidar_k1).u)
    for output in (:gap, :gap_rate, :p11, :radar_k1, :rate_k2, :camera_k1)
        a = sb(held; idxs = getproperty(mb.tracker, output)).u
        b = sd(held; idxs = getproperty(md.tracker, output)).u
        @test maximum(abs.(a .- b)) < 1e-9
    end
end
