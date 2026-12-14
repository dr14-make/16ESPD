using Test

module ACCPractical
include(joinpath(@__DIR__, "..", "scripts", "handson08.jl"))
end

@testset "Rolling starter" begin
    r = ACCPractical.acc_run(:constant; student = true)
    x = ACCPractical.acc_trace(r)
    @test string(r.sol.retcode) == "Success"
    @test first(x.v) ≈ 20.0
    @test last(x.t) ≈ 62.0
    @test all(isfinite, x.request)
end

@testset "Reference ACC: $case" for case in (:constant, :follow, :switch)
    run = ACCPractical.acc_run(case)
    @test string(run.sol.retcode) == "Success"
    x = ACCPractical.acc_trace(run)
    ramp(start) = clamp.((x.t .- start) ./ 6, 0, 1)
dv, recovery = (; constant = (0, 0), follow = (-4, 4), switch = (6, 0))[case]
@test all(isapprox.(x.lead, 20 .+ dv .* ramp(16) .+ recovery .* ramp(34); atol = 1e-8))
@test all(==(24), x.set)
@test all(isapprox.(x.request, clamp.(min.(x.speed_request, x.gap_request), -3.5, 2); atol = 1e-10))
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
@testset "Reference ACC limits" begin
    h = ACCPractical.H08
    r = h.ACCConstantTransient(model = h.ACCClampProbe(name = :probe), stop = 5.0)
    acc = ACCPractical.symbolic_container(r).acc
    @test extrema(r.sol[acc.a_req]) == (-3.5, 2.0)
end

@testset "Rolling pose and pedal reversal" begin
    h = ACCPractical.H08
    r = h.ACCConstantTransient(model = h.PedalReversal(name = :probe), stop = 20.0)
    m = ACCPractical.symbolic_container(r)
    sol, car = r.sol, m.ego.car
    for i in 1:2
        @test first(sol[car.body.r[i]]) ≈ (10, -3)[i]
        @test first(sol[car.body.v[i]]) ≈ 15 * (cos(0.3), sin(0.3))[i]
    end
    @test first(sol[car.body.phi]) ≈ 0.3
    for wheel in (:fl, :fr, :rl, :rr)
        @test first(sol[getproperty(car, wheel).inertia.w]) ≈
              (15 + sol.prob.ps[m.ego.dv_wheel]) / sol.prob.ps[m.ego.radius]
    end
    @test last(sol.t) ≈ 20.0
    throttle = sol[m.pedals.throttle]
    @test minimum(throttle[10 .<= sol.t .< 14]) >= 0.999
    off = findfirst((sol.t .>= 14) .& (throttle .<= 0.001))
    @test !isnothing(off)
    if !isnothing(off)
        @info "Throttle fully released after reversal" seconds = sol.t[off] - 14
        @test sol.t[off] - 14 < 5.0
    end
    release = findfirst((sol.t .>= 14) .& (throttle .< 0.99))
    @test !isnothing(release)
    if !isnothing(release)
        @info "Throttle below 99% after reversal" seconds = sol.t[release] - 14
        @test sol.t[release] - 14 < 1.25
    end
end

# A student's copy lives in their own module; any component with ACC's ports stands in for it.
@testset "Student controller substituted into the starter scene" begin
    h = ACCPractical.H08
    x = ACCPractical.acc_trace(ACCPractical.acc_run(:follow; controller = h.ReferenceACC))
    reference = ACCPractical.acc_trace(ACCPractical.acc_run(:follow))
    # Solver steps differ slightly between the two compiled systems, so compare the checkpoint.
    c, r = ACCPractical.acc_checkpoint(x, :follow), ACCPractical.acc_checkpoint(reference, :follow)
    @test c.settled_errors ≈ r.settled_errors atol = 1e-6
    @test all(isapprox.(c.requested, r.requested; atol = 1e-6))
    @test c.max_speed ≈ r.max_speed atol = 1e-6
end
