using Test
include("../scripts/lecture08_half_car.jl")
using .Lecture08HalfCar
include("../scripts/handson08.jl")

@testset "Vertical acceleration Wk weighting" begin
    fs = 2000
    t = (0:16fs-1) ./ fs
    # Rounded nominal Wk magnitudes (ISO 2631-1). Discard startup and
    # measure over whole periods, so phase lag does not affect the result.
    for (f, gain) in ((0.5, 0.418), (1, 0.482), (4, 0.967),
                      (8, 1.036), (16, 0.768), (80, 0.132))
        x = sinpi.(2f .* t)
        y = wk_filter(x, fs)
        tail = 8fs+1:length(t)
        @test sqrt(sum(abs2, y[tail])/sum(abs2, x[tail])) ≈ gain rtol=0.02
    end
    pulse = [1.0; zeros(1023)]
    @test wk_rms(pulse, fs) ≈ sqrt(sum(abs2, wk_filter(pulse, fs))/length(pulse))
    @test_throws ArgumentError wk_filter(pulse, 0)
    @test_throws ArgumentError wk_rms(Float64[], fs)
end
@testset "CCRs 50 restraint and passive pitch" begin
    on, off = half_car_aeb(), half_car_aeb(pretensioner=false)
    dive = -rad2deg(minimum(on.pitch))
    x, y = maximum(on.travel), maximum(off.travel)
    @show dive pretensioned=x unrestrained_slack=y braking=minimum(on.ax)
    @test 1 < dive < 3
    @test abs(last(on.pitch)) < deg2rad(0.1)
    @test 0 < x < 0.1
    @test y-x ≈ 0.06 atol=0.025
    for run in (on,off)
        @test string(run.retcode) == "Success"
        @test all(isfinite, run.travel) && all(isfinite, run.pitch)
        @test all(iszero, run.tension[run.travel .< run.slack])
    end
    full = findfirst(==(true), on.full)
    partial = (on.request[1:full-1] .< 0)
    @test any(partial)
    @test all(s -> isapprox(s, 0.060; atol=1e-6), on.slack[1:full-1][partial])
    deadline = searchsortedlast(on.t, on.t[full] + 0.020)
    @show slack_at_deadline=on.slack[deadline]
    @test on.slack[deadline] < 0.005
    ref = aeb_run(:ccrs50)
    m = Lecture08HalfCar.symbolic_container(ref)
    @test on.request[searchsortedlast.(Ref(on.t), 0:0.02:20)] ==
          ref.sol(0:0.02:20; idxs=m.aeb.a_req).u
end
@testset "Road propagation and seat comfort" begin
    bump = half_car_road(:bump)
    delay = bump.t[argmax(bump.rear)] - bump.t[argmax(bump.front)]
    b, c = half_car_road(:B), half_car_road(:C)
    @show delay B=b.comfort C=c.comfort
    @show minimum(bump.tire_f) minimum(bump.tire_r)
    @test minimum(bump.tire_f) > 0
    @test minimum(bump.tire_r) > 0
    @test delay ≈ 2.7/(50/3.6) rtol=0.1
    @test b.comfort ≈ 0.480 atol=0.005 # Allow 1% for integration and sampling.
    @test c.comfort ≈ 2b.comfort rtol=0.005
    @test all(r -> string(r.retcode)=="Success", (bump,b,c))
end
@testset "Active suspension on CCRs 50 and class B plus bump" begin
    modes = (:Passive, :Skyhook, :AntiDive, :Preview)
    stops = Dict(k => active_run(k,:Stop) for k in modes)
    roads = Dict(k => active_run(k,:Road) for k in modes)
    rear_window = 1 .+ (2.7 .+ (0.0,0.5)) ./ (50/3.6)
    rear_peak(r) = maximum(abs, r.rear[rear_window[1] .<= r.t .<= rear_window[2]])
    for k in modes
        s,r = stops[k], roads[k]
        f = max(maximum(abs,s.front_force), maximum(abs,r.front_force))
        b = max(maximum(abs,s.rear_force), maximum(abs,r.rear_force))
        @info "Suspension metrics" k pitch=maximum(abs,s.pitch) comfort=r.comfort f b rear=rear_peak(r)
        @test max(f,b) <= 4000
    end
    @test maximum(abs,stops[:AntiDive].pitch) < maximum(abs,stops[:Passive].pitch)
    @testset "Anti-dive releases at standstill" begin
        stop = stops[:AntiDive]
        held = stop.t .>= 5.0 # CCRs 50 is stationary by 5 s.
        front = maximum(abs, stop.front_force[held])
        rear = maximum(abs, stop.rear_force[held])
        @info "Standstill" front rear pitch=last(stop.pitch)
        @test front < 50
        @test rear < 50
        @test abs(last(stop.pitch)) < 0.1
    end
    for k in (:Skyhook,:Preview)
        @test roads[k].comfort < roads[:Passive].comfort
    end
    @test rear_peak(roads[:Preview]) < 0.8rear_peak(roads[:Passive])
end
