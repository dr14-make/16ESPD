# Lecture 7 radar and tracker: seeded noise repeats run to run, the radar's errors have the
# spread its parameters say, and the Kalman tracker's gap estimate beats the raw radar.

using DyadInterface: symbolic_container

const _H07 = VehicleSystemsComponents.HandsOn07

@testset "Lecture 7 radar samples" begin
    r = _H07.RadarSceneTransient()
    s, m = r.sol, symbolic_container(r)
    @test string(s.retcode) == "Success"
    taken = s(0.025:0.05:30.0; idxs = m.radar.sample_time).u
    @test taken ≈ 0.0:0.05:29.95 atol = 1e-9
    @test all(==(1.0), s(0.025:0.05:30.0; idxs = m.radar.valid).u)
    e = radar_errors(s, m)
    @test length(e.range) == 560
    # 560 samples put the sample standard deviation within about ±6 % of sigma at 2σ.
    @test 0.36 < rms(e.range) < 0.44
    @test 0.09 < rms(e.range_rate) < 0.11
    @test abs(sum(e.range) / length(e.range)) < 0.05
    @test minimum(s(0.0:0.01:30.0; idxs = m.scene.gap).u) ≈ 10.0 atol = 1e-3
    @test s(30.0; idxs = m.scene.gap) ≈ 100.0 atol = 1e-3
end

@testset "Lecture 7 same seed, same run" begin
    a, b = _H07.RadarTrackingTransient(), _H07.RadarTrackingTransient()
    ma, mb = symbolic_container(a), symbolic_container(b)
    @test a.sol[ma.radar.core.range] == b.sol[mb.radar.core.range]
    @test a.sol[ma.radar.core.range_rate] == b.sol[mb.radar.core.range_rate]
    # Each run compiles the model afresh, and the filter's arithmetic may be ordered differently.
    @test maximum(abs.(a.sol[ma.tracker.radar_update.gap] .- b.sol[mb.tracker.radar_update.gap])) < 1e-9
end

@testset "Lecture 7 tracker beats the radar" begin
    r = _H07.RadarTrackingTransient()
    s, m = r.sol, symbolic_container(r)
    @test string(s.retcode) == "Success"
    raw, est = radar_errors(s, m), tracker_errors(s, m)
    @test rms(est.gap) < 0.6 * rms(raw.range)
    # The filter's own sigma sits near the 0.18-0.19 m of a radar-only steady state; the true
    # error is larger because the lead car's 1.5 m/s² outruns q = 1 m²/s³, and the filter lags.
    @test 0.17 < sqrt(sum(est.p11) / length(est.p11)) < 0.21
    @test rms(est.gap) > sqrt(sum(est.p11) / length(est.p11))
    @test rms(est.gap_rate) < 1.0
end

@testset "Lecture 7 camera fusion" begin
    fused, repeated = _H07.RadarCameraTrackingTransient(), _H07.RadarCameraTrackingTransient()
    s, m = fused.sol, symbolic_container(fused)
    sr, mr = repeated.sol, symbolic_container(repeated)
    @test string(s.retcode) == "Success"
    @test string(sr.retcode) == "Success"

    camera_times = (0:899) ./ 30 .+ 1 / 60
    camera_samples = s(camera_times; idxs = m.camera.pixel_row).u
    taken = s(camera_times; idxs = m.camera.sample_time).u
    @test taken ≈ (0:899) ./ 30 atol = 1e-9
    @test camera_samples == sr(camera_times; idxs = mr.camera.pixel_row).u
    @test all(==(1.0), s(camera_times; idxs = m.camera.valid).u)
    pixel_noise = camera_samples .- (1100 * 1.22) ./ s(taken; idxs = m.scene.gap).u
    @test 0.9 < rms(pixel_noise) < 1.1
    radar_times = 0.025:0.05:30.0
    @test s(radar_times; idxs = m.radar.range).u == sr(radar_times; idxs = mr.radar.range).u
    @test s(radar_times; idxs = m.radar.range_rate).u == sr(radar_times; idxs = mr.radar.range_rate).u

    ticks = 2.0:0.01:29.99
    gap = s(ticks; idxs = m.scene.gap).u
    gain = s(ticks .+ 0.005; idxs = m.tracker.camera_k1).u
    active = gain .> 0
    near, far = gain[active .& (gap .< 15)], gain[active .& (gap .> 40)]
    @test !isempty(near) && !isempty(far) && sum(near) / length(near) > sum(far) / length(far)

    radar = _H07.RadarTrackingTransient()
    @test string(radar.sol.retcode) == "Success"
    e_fused = tracker_errors(s, m).gap
    e_radar = tracker_errors(radar.sol, symbolic_container(radar)).gap
    close = gap .< 20
    @test rms(e_fused[close]) < rms(e_radar[close])

    doppler = _H07.RadarCameraRangeRateTrackingTransient()
    sd, md = doppler.sol, symbolic_container(doppler)
    @test string(sd.retcode) == "Success"
    # Compare only camera update ticks in the same true-gap bin, not zeros between updates.
    middle = 10 .<= gap .< 20
    doppler_gain = sd(ticks .+ 0.005; idxs = md.tracker.camera_k1).u
    @test (doppler_gain .> 0) == active
    step3 = gain[middle .& active]
    step4 = doppler_gain[middle .& active]
    @test !isempty(step3)
    @test sum(step4) / length(step4) <= sum(step3) / length(step3) / 5

    e_doppler = tracker_errors(sd, md)
    @test rms(e_doppler.gap) < rms(e_fused)
    @test rms(e_doppler.gap_rate) < rms(tracker_errors(s, m).gap_rate)
    rate_gain = sd(ticks .+ 0.005; idxs = md.tracker.rate_k2).u
    radar_gain = sd(ticks .+ 0.005; idxs = md.tracker.radar_k1).u
    @test (rate_gain .> 0) == (radar_gain .> 0)
end

@testset "Lecture 7 camera dropout" begin
    r = _H07.RadarCameraDropoutTrackingTransient()
    s, m = r.sol, symbolic_container(r)
    @test string(s.retcode) == "Success"

    # Query halfway between filter ticks to read their held outputs unambiguously.
    drop_start, drop_stop = 12.0, 14.5
    held = (drop_start:0.01:(drop_stop - 0.01)) .+ 0.005
    @test all(iszero, s(held; idxs = m.tracker.camera_k1).u)
    @test any(>(0), s(held; idxs = m.tracker.radar_k1).u)
    after = (drop_stop:0.01:(drop_stop + 2.0 - 0.01)) .+ 0.005
    @test any(>(0), s(after; idxs = m.tracker.camera_k1).u)

    sigma(t) = sqrt(s(t; idxs = m.tracker.p11))
    before = sigma(drop_start - 0.005)
    at_end = sigma(drop_stop - 0.005) # last held value before the camera can return
    @test at_end > before
    # Radar and camera corrections cause a sawtooth; check re-entry into the band within 2 s.
    @test any(t -> abs(sigma(t) / before - 1) <= 0.10, after)
end

@testset "Lecture 7 lidar fusion" begin
    baseline = _H07.RadarCameraRangeRateTrackingTransient()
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

    lidar_times = 0.05:0.1:29.95
    taken = sf(lidar_times; idxs = mf.lidar.sample_time).u
    range = sf(lidar_times; idxs = mf.lidar.range).u
    @test taken ≈ 0.0:0.1:29.9 atol = 1e-9
    @test all(==(1.0), sf(lidar_times; idxs = mf.lidar.valid).u)
    @test all(iszero, sd(lidar_times; idxs = md.lidar.valid).u)
    @test range == sd(lidar_times; idxs = md.lidar.range).u
    @test 0.04 < rms(range .- sf(taken; idxs = mf.scene.gap).u) < 0.06

    held = 0.005:0.01:29.995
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
