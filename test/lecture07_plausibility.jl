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
