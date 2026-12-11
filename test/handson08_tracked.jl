module TrackedPractical
using Test
include(joinpath(@__DIR__, "..", "scripts", "handson08.jl"))

const clearance = (; ccrs10 = 10.349, ccrs20 = 19.907, ccrs30 = 28.602, ccrs40 = 36.396, ccrs50 = 42.25, ccrm50 = 27.985, ccrm80 = 49.248, ccrb12_2 = 0.957, ccrb12_6 = 10.385, ccrb40_2 = 6.874, ccrb40_6 = 38.385, follow = 30.898)

@testset "Tracked $kind $case" for (kind, cases) in ((:acc, (:constant, :follow, :switch)), (:aeb, (AEB_CASES..., :follow))), case in cases
    r = kind === :acc ? acc_run(case; tracked = true) : aeb_run(case; tracked = true, confirm_track = false)
    @test string(r.sol.retcode) == "Success"
    m = symbolic_container(r)
    gap_error = r.sol(r.sol.t; idxs=m.sensor.gap).u .- r.sol[m.lead.gap]
    rate_error = r.sol(r.sol.t; idxs=m.sensor.gap_rate).u .- r.sol[m.lead.gap_rate]
    c = kind === :acc ? acc_checkpoint(acc_trace(r), case) : aeb_checkpoint(aeb_trace(r))
    if kind === :acc
    expected = (; constant = 0.056, follow = 0.236, switch = 0.245)
    @test c.gap_error ≈ expected[case] atol=0.005
    @test c.max_overspeed <= 1e-5 && c.min_gap > 0
else
    x = aeb_trace(r)
    @test c.min_gap ≈ clearance[case] atol=0.02
    if case === :follow
        @test c.brake_samples == c.warning_samples == 0
    elseif startswith(String(case), "ccrs") || startswith(String(case), "ccrm")
        i = findfirst(==(-9.), x.request)
        @info "First full braking" case time=x.t[i] ttc=x.ttc[i] lead_accel=r.sol[m.aeb.lead_accel][i] required=r.sol[m.aeb.required][i]
        @info "Unconfirmed partial" case time=x.t[findall(==(-4.), x.request)[1:min(1,end)]]
        @test x.t[i] == 0 && x.ttc[i] > 2.6
    end
end
@info "Tracked checkpoint" kind case c gap=extrema(gap_error) rate=extrema(rate_error)
end
@testset "Confirmed tracked $case" for case in (AEB_CASES..., :follow)
    r = aeb_run(case; tracked=true)
    @test string(r.sol.retcode) == "Success"
    x = aeb_trace(r)
    firsttime(pred, values) = (i = findfirst(pred, values); isnothing(i) ? Inf : x.t[i])
    warning = firsttime(!iszero, x.warning)
    partial = firsttime(==(-4.), x.request)
    full = firsttime(==(-9.), x.request)
    @info "Confirmed checkpoint" case warning partial full gap=minimum(x.gap)
    expected = (; ccrs10=(1.40, 2.50, Inf, 3.107), ccrs20=(1.40, 2.42, Inf, 4.109),
        ccrs30=(1.41, 2.42, Inf, 3.977), ccrs40=(1.41, 2.42, 4.09, 2.910),
        ccrs50=(1.41, 2.41, 2.546, 8.139), ccrm50=(1.40, 2.42, Inf, 2.709),
        ccrm80=(1.41, 2.41, 2.573, 8.141))
    if haskey(expected, case)
        @test all(isapprox(a, b; atol=0.02) for (a,b) in zip((warning,partial,full,minimum(x.gap)), expected[case]))
        @test 0 < warning < partial < full
        @test minimum(x.gap) > 0
    else
        @test minimum(x.gap) ≈ clearance[case] atol=0.02
        if case === :follow
            @test all(iszero, x.warning) && all(iszero, x.request)
        end
    end
end
end
