# The filter-tuning notebook's rig: a remade solve is the reference analysis rerun, and the
# two noise settings move the tracker the way the notebook tells students they do.

import Plots
include(joinpath(@__DIR__, "..", "notebooks", "lecture07", "filter_tuning.jl"))

const FT_RIG = FilterTuning.TuningRig()

@testset "Filter tuning: a retune is the analysis rerun" begin
    reference = FilterTuning.consistency(FilterTuning.retune(FT_RIG))
    @test reference.rms_error ≈ 0.226 atol = 1e-3

    tuned = FilterTuning.retune(FT_RIG; q = 4.0)
    fresh = VehicleSystemsComponents.HandsOn07.RadarTrackingTransient(progress = false,
        model = VehicleSystemsComponents.HandsOn07.RadarTracking(name = :RadarTracking,
            __overrides = Dict("tracker.q" => 4.0)))
    held = 0.005:0.01:30.0
    m, mf = symbolic_container(tuned), symbolic_container(fresh)
    @test maximum(abs.(tuned.sol(held; idxs = m.tracker.gap).u .-
        fresh.sol(held; idxs = mf.tracker.gap).u)) < 1e-9
    @test maximum(abs.(tuned.sol(held; idxs = m.radar.range).u .-
        fresh.sol(held; idxs = mf.radar.range).u)) < 1e-9
end

@testset "Filter tuning: q trades lag for noise" begin
    # From a second after the lead car starts braking, once the lag has built up, to 8 s.
    braking(c) = mean(c.error[3.0 .<= c.t .< 8.0])
    low, mid, high = (FilterTuning.consistency(FilterTuning.retune(FT_RIG; q)) for q in (1.0, 4.0, 20.0))
    # While the lead car brakes the estimate trails the closing gap, so the lag is positive.
    @test braking(low) > 0.1
    @test braking(high) < 0.3 * braking(low)
    @test low.rms_sigma < mid.rms_sigma < high.rms_sigma
    # The reference q is overconfident by its lag; q = 4 m²/s³ makes the ±2σ band honest.
    @test low.inside_2sigma < 0.9
    @test 0.93 < mid.inside_2sigma < 0.97
end

@testset "Filter tuning: NIS flags a wrong R" begin
    honest = FilterTuning.consistency(FilterTuning.retune(FT_RIG; q = 4.0))
    optimistic = FilterTuning.consistency(FilterTuning.retune(FT_RIG; sigma_r = 0.1))
    pessimistic = FilterTuning.consistency(FilterTuning.retune(FT_RIG; sigma_r = 1.6))
    @test 0.85 < honest.mean_nis < 1.15
    @test honest.windows_inside > 0.9
    @test optimistic.mean_nis > 10
    @test pessimistic.mean_nis < 0.2
    @test optimistic.windows_inside == 0 && pessimistic.windows_inside == 0
    @test FilterTuning.estimate_plot(honest) isa Plots.Plot
    @test FilterTuning.error_plot(honest; reference = optimistic) isa Plots.Plot
    @test FilterTuning.consistency_plot(honest) isa Plots.Plot
end
