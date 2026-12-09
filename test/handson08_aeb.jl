using Test

module AEBPractical
include(joinpath(@__DIR__, "..", "scripts", "handson08.jl"))
end

@testset "Neutral starter in cruise" begin
    r = AEBPractical.aeb_run(:ccrs50; student = true)
    x = AEBPractical.aeb_trace(r)
    @test string(r.sol.retcode) == "Success"
    @test all(iszero, x.request) && all(iszero, x.warning)
    @test x.selected == x.normal
    @test minimum(x.gap) <= 0
end

@testset "AEB: $case" for case in (AEBPractical.AEB_CASES..., :follow)
    r = AEBPractical.aeb_run(case)
    x = AEBPractical.aeb_trace(r)
    c = AEBPractical.aeb_checkpoint(x)
    @info "AEB checkpoint" case c
    @test string(r.sol.retcode) == "Success"
    @test last(x.t) ≈ (case === :follow ? 62 : 10)
    @test c.min_gap > 0
    @test first(x.ttc) >= 4 - 1e-10
    @test x.selected ≈ ifelse.(x.request .< 0, min.(x.normal, x.request), x.normal)
    @test all(a -> a in (-9., -4., 0.), x.request)
    @test all(x.warning[x.request .< 0])
    if case in (:ccrs50, :ccrm80)
        @test 0 < c.command_delay < 0.2
        @test 0 < c.achieved_delay < 0.4
        @test maximum(x.brake) > 0
        @test 8.55 <= c.peak_deceleration < 10.5
        @test all(abs.(diff(x.cmd)) .<= 65 .* diff(x.t) .+ 0.002)
    elseif case === :follow
        @test c.brake_samples == c.warning_samples == 0
        @test x.selected == x.normal
    end
end
