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
    b = findfirst(==(-9.), x.request)
    @info "Unconfirmed true TTC at full braking" case ttc=(isnothing(b) ? nothing : x.ttc[b])
    if case === :follow
        @test c.brake_samples == c.warning_samples == 0
    elseif startswith(String(case), "ccrs") || startswith(String(case), "ccrm")
        i = findfirst(==(-9.), x.request)
        @info "First full braking" case time=x.t[i] ttc=x.ttc[i] lead_accel=r.sol[m.aeb.lead_accel][i] required=r.sol[m.aeb.required][i]
        j = findfirst(==(-4.), x.request)
        @info "Unconfirmed entry" case warning=x.t[findfirst(!iszero, x.warning)] partial=(isnothing(j) ? Inf : x.t[j]) gap=c.min_gap
        if case === :ccrs50
            raw = r.sol[m.aeb.raw_lead_accel]
            k = argmin(raw)
            @test raw[k] < -10
            @test r.sol[m.aeb.lead_accel][k] == -10
        end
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
    gap = minimum(x.gap)
    i = findfirst(==(-9.), x.request)
    ttc = isnothing(i) ? Inf : x.ttc[i]
    @info "Confirmed checkpoint" case warning partial full ttc gap
    expected = (; ccrs10=(1.40, 2.50, Inf, 3.107), ccrs20=(1.40, 2.42, Inf, 4.109),
        ccrs30=(1.41, 2.42, Inf, 3.977), ccrs40=(1.41, 2.42, 4.09, 2.910),
        ccrs50=(1.41, 2.41, 3.58, 2.980), ccrm50=(1.40, 2.42, Inf, 2.709),
        ccrm80=(1.41, 2.41, 3.42, 1.445))
    if haskey(expected, case)
        w, p, b, d = expected[case]
        @test warning ≈ w atol=0.02
        @test partial ≈ p atol=0.02
        @test full ≈ b atol=0.02
        @test gap ≈ d atol=0.02
        if !isnothing(i)
            @test ttc <= 0.95 # Allow 0.05 s for measured versus true TTC.
        end
        @test 0 < warning < partial < full
        @test gap > 0
    else
        @test gap ≈ clearance[case] atol=0.02
        if case === :follow
            @test all(iszero, x.warning) && all(iszero, x.request)
        end
    end
end
@testset "Acquisition at nonzero start" begin
    r = aeb_run(:ccrs50; tracked=true, start=2.)
    @test string(r.sol.retcode) == "Success"
    a = symbolic_container(r).aeb
    age = r.sol[a.track_age]
    @test age ≈ r.sol.t .- 2.
    @test all(iszero, r.sol[a.estimate_ready][age .< 0.7999])
    @test all(!iszero, r.sol[a.estimate_ready][age .> 0.8001])
end
@testset "Close-start TTC during acquisition" begin
    r = aeb_run(:close50; tracked=true)
    @test string(r.sol.retcode) == "Success"
    a = symbolic_container(r).aeb
    x = aeb_trace(r)
    w = findfirst(!iszero, x.warning)
    p = findfirst(==(-4.), x.request)
    b = findfirst(==(-9.), x.request)
    @test w <= p < b
    @test x.t[b] < 0.8
    @test all(iszero, r.sol[a.required_active][x.t .< 0.8])
    off = aeb_run(:close50; tracked=true, confirm_track=false)
    @test string(off.sol.retcode) == "Success"
    y = aeb_trace(off)
    j = findfirst(==(-9.), y.request)
    k = findfirst(==(-4.), y.request)
    @info "Close-start unconfirmed" warning=y.t[findfirst(!iszero,y.warning)] partial=(isnothing(k) ? Inf : y.t[k]) full=y.t[j] ttc=y.ttc[j] gap=minimum(y.gap)
    @info "Close-start entry" warning=x.t[w] partial=x.t[p] full=x.t[b] ttc=x.ttc[b] gap=minimum(x.gap)
end
end
