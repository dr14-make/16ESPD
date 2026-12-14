using Test

module AEBPractical
include(joinpath(@__DIR__, "..", "scripts", "handson08.jl"))
end

@testset "Neutral starter in cruise" begin
    # Deliberately start below the set speed so a disconnected selector cannot pass.
    H = AEBPractical.H08
    r = H.AEBTransient(model = H.StarterAEBRun(name = :car, cruise_only = true,
        ego_v0 = 50 / 3.6, lead_v0 = 0., gap0 = 4 * 50 / 3.6, v_set = 60 / 3.6))
    x = AEBPractical.aeb_trace(r)
    @test string(r.sol.retcode) == "Success"
    @test all(iszero, x.request) && all(iszero, x.warning)
    @test first(x.normal) > 0.1
    @test x.selected == x.normal
    @test minimum(x.gap) <= 0
end

@test :ccrs10 in AEBPractical.AEB_CASES

@testset "AEB: $case" for case in (AEBPractical.AEB_CASES..., :follow)
    r = AEBPractical.aeb_run(case)
    x = AEBPractical.aeb_trace(r)
    c = AEBPractical.aeb_checkpoint(x)
    @info "AEB checkpoint" case c
    @test string(r.sol.retcode) == "Success"
    @test last(x.t) ≈ (case === :follow ? 62 : 20)
    @test c.min_gap > 0
    @test first(x.ttc) >= 4 - 1e-10
    @test x.selected ≈ ifelse.(x.request .< 0, min.(x.normal, x.request), x.normal)
    @test all(a -> a in (-9., -4., -2., 0.), x.request)
    @test all(x.warning[x.request .<= -4])
    if startswith(String(case), "ccrs") || startswith(String(case), "ccrm")
        i = findfirst(v -> abs(v) < 0.02, x.v)
        if startswith(String(case), "ccrs")
            @test !isnothing(i)
        else
            @test all(abs.(x.v[x.request .== -2]) .< 0.5)
        end
        if !isnothing(i)
            @test maximum(abs, x.v[i:end]) < 0.05
        end
    end
    if case === :ccrs50
        # TTC revisits these bands during braking; only the approach tests stage entry.
        first_full = findfirst(==(-9.), x.request)
        for (threshold, upper, lower) in ((2.6, (false, 0.), (true, 0.)),
                                          (1.6, (true, 0.), (true, -4.)),
                                          (0.9, (true, -4.), (true, -9.)))
            for (lo, hi, state) in ((threshold, threshold + 0.1, upper),
                                    (threshold - 0.1, threshold, lower))
                mask = (lo + 1e-8 .< x.ttc .< hi - 1e-8) .& (x.v .> 0.5)
                mask[first_full+1:end] .= false
                @test any(mask)
                @test all(==(state[1]), x.warning[mask])
                @test all(==(state[2]), x.request[mask])
            end
        end
    elseif startswith(String(case), "ccrb")
        gap0, braking = parse.(Int, split(String(case)[5:end], '_'))
        # Verify the lead itself (not ego response or a scripted metric) starts braking at 1 s.
        lead = r.sol[AEBPractical.symbolic_container(r).lead.v]
        m = AEBPractical.symbolic_container(r)
        onset = [r.sol(1., idxs=z) for z in (m.lead.gap, m.ego.motion.vx, m.lead.v)]
        @info "CCRb onset: gap, ego speed, lead speed" case onset
        @test abs(onset[1] - gap0) <= 0.2
        @test all(abs.(onset[2:3] .- 50 / 3.6) .<= 0.1)
        ramp = 0.5 .<= x.t .<= 1.5
        @test lead[ramp] ≈ 50 / 3.6 .- braking .* max.(0., x.t[ramp] .- 1.) atol=1e-4
        if case === :ccrb12_6
            first_full = findfirst(==(-9.), x.request)
            stop = findfirst(v -> abs(v) < 0.02, x.v)
            @test !isnothing(first_full) && !isnothing(stop) && first_full < stop
            if !isnothing(first_full) && !isnothing(stop)
                @test all(==(-9.), x.request[first_full:stop-1])
                @info "CCRb full request to standstill" onset=x.t[first_full] stop_time=x.t[stop]
            end
            active = r.sol[m.aeb.required_active] .!= 0
            @test any(active .& (x.ttc .> 0.9) .& (x.request .== -9.))
            i = findfirst(>=(1.2), x.t)
            @test x.ttc[i] > 2.6 && x.required[i] >= 6
        end
    end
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

@testset "CCRs50 without hold" begin
    r = AEBPractical.aeb_run(:ccrs50; hold_enabled = false)
    x = AEBPractical.aeb_trace(r)
    @test string(r.sol.retcode) == "Success" && last(x.t) ≈ 20
    i = findfirst(v -> abs(v) < 0.02, x.v)
    @test !isnothing(i)
    if !isnothing(i)
        @info "Unheld post-stop speed and clearance" maximum(x.v[i:end]) minimum(x.gap)
        @test maximum(x.v[i:end]) > 0.05
    end
end

@testset "A later full-brake episode cannot satisfy first-episode delay" begin
    late = [0., -5., -4., -9.]
    x = (; t = [0., 0.1, 0.2, 0.3], request = [0., -9., -4., -9.],
         cmd = late, measured = late, gap = ones(4), v = ones(4), warning = trues(4))
    c = AEBPractical.aeb_checkpoint(x)
    @test isnothing(c.command_delay) && isnothing(c.achieved_delay)
end

@testset "TTC-only: $case" for case in filter(c -> startswith(String(c), "ccrb"), AEBPractical.AEB_CASES)
    r = AEBPractical.aeb_run(case; use_required = false)
    c = AEBPractical.aeb_checkpoint(AEBPractical.aeb_trace(r))
    @info "TTC-only checkpoint" case c
    @test string(r.sol.retcode) == "Success" && last(r.sol.t) ≈ 20
    @test (c.min_gap <= 0) == (case === :ccrb12_6)
end

@testset "Student AEB block and bench" begin
    H = AEBPractical.H08
    # The library starter's pass-through ignores the substituted block's request.
    x = AEBPractical.aeb_trace(AEBPractical.aeb_run(:ccrs50; controller = H.ReferenceAEB))
    @test any(<(0), x.request)
    @test x.selected == x.normal
    # A bench with its own arbitration brakes; the reference bench reproduces the reference.
    c = AEBPractical.aeb_checkpoint(AEBPractical.aeb_trace(
        AEBPractical.aeb_run(:ccrs50; bench = H.ReferenceAEBRun, controller = H.ReferenceAEB)))
    @test c.min_gap ≈ AEBPractical.aeb_checkpoint(AEBPractical.aeb_trace(AEBPractical.aeb_run(:ccrs50))).min_gap atol = 1e-4
end
