using Test
include("../scripts/lecture08_half_car.jl")
using .Lecture08HalfCar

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
    ref = Lecture08HalfCar.aeb_run(:ccrs50)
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
    @test 0 < b.comfort < c.comfort < Inf
    @test all(r -> string(r.retcode)=="Success", (bump,b,c))
end
