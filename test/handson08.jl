using Test

module ACCPractical
include(joinpath(@__DIR__, "..", "scripts", "handson08.jl"))
end

@testset "Rolling starter" begin
    r = ACCPractical.acc_run(:constant; student = true)
    x = ACCPractical.acc_trace(r)
    @test string(r.sol.retcode) == "Success"
    @test first(x.v) ≈ 20.0
    @test all(iszero, x.request)
end

@testset "Reference ACC: $case" for case in (:constant, :follow, :switch)
    run = ACCPractical.acc_run(case)
    @test string(run.sol.retcode) == "Success"
    x = ACCPractical.acc_trace(run)
    c = ACCPractical.acc_checkpoint(x, case)
    @info "ACC checkpoint" case c
    @test c.min_gap > 0
    @test c.gap_error <= 2
    @test c.max_overspeed <= 1e-5
    for (lo, hi) in (c.requested, c.measured)
        @test -3.5 - 1e-5 <= lo <= hi <= 2 + 1e-5
    end
    if case === :constant
        @test maximum(x.lead) - minimum(x.lead) < 1e-5
    elseif case === :follow
        @test minimum(x.lead) < min(first(x.lead), last(x.lead)) - 0.1
        @test ACCPractical.acc_follow_plot(x) isa ACCPractical.Plots.Plot
    else
        @test last(x.lead) > last(x.set)
        @test c.late_gap_opening > 0
        @test c.late_speed_error < 0.2
        @test any(x.gap_request .< x.speed_request)
        @test last(x.speed_request) < last(x.gap_request)
        @test ACCPractical.acc_mode_plot(x) isa ACCPractical.Plots.Plot
    end
end
