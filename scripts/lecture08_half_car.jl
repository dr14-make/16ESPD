module Lecture08HalfCar

import VehicleSystemsComponents: HandsOn08 as H08
using DyadInterface: symbolic_container
export wk_filter, wk_rms, half_car_aeb, half_car_road

function half_car_aeb(; pretensioner=true)
    r = H08.HalfCarStopTransient(model=H08.HalfCarStop(name=:car, pretensioner=pretensioner))
    m = symbolic_container(r)
    t = r.sol.t
    sample(x) = r.sol[x]
    return (; t, pitch=sample(m.body.pitch), seat_accel=sample(m.body.seat_accel),
            travel=sample(m.torso.x), tension=sample(m.torso.tension), slack=sample(m.torso.slack),
            full=sample(m.scene.aeb.full_active), warning=sample(m.scene.aeb.warning), ax=sample(m.scene.ego.motion.ax), request=sample(m.scene.aeb.a_req),
            retcode=r.sol.retcode)
end

function half_car_road(case::Symbol)
    case in (:bump, :B, :C) || throw(ArgumentError("unknown road"))
    r = H08.HalfCarRoadTransient(model=H08.HalfCarRoad(name=:road, bump=case===:bump,
                                                        amplitude=case===:C ? 2.0 : 1.0))
    m = symbolic_container(r).body
    t = 0:0.001:12
    sample(x) = collect(r.sol(t; idxs=x).u)
    p = r.sol.prob.ps
    wheelbase = p[m.a] + p[m.b]
    static_f = 9.81 * (p[m.mf] + (p[m.m]*p[m.b] + p[m.ms]*(p[m.b]+p[m.xs]))/wheelbase)
    static_r = 9.81 * p[m.m_total] - static_f
    return (; t, tire_f=static_f .+ sample(m.ktf*(m.road_f-m.zf)),
            tire_r=static_r .+ sample(m.ktr*(m.road_r-m.zr)), front=sample(m.zf), rear=sample(m.zr), comfort=wk_rms(sample(m.seat_accel),1000),
            retcode=r.sol.retcode)
end

# Apply (a*s²+b*s+c)/(s²+d*s+e) using s=2fs*(1-z⁻¹)/(1+z⁻¹).
function _wk_section!(x, k, a, b, c, d, e)
    k2 = k*k
    norm = k2 + d*k + e
    b0, b1, b2 = (a*k2+b*k+c, 2*(c-a*k2), a*k2-b*k+c) ./ norm
    a1, a2 = (2*(e-k2), k2-d*k+e) ./ norm
    z1 = z2 = 0.0
    for i in eachindex(x)
        u = x[i]
        v = b0*u + z1
        z1 = b1*u - a1*v + z2
        z2 = b2*u - a2*v
        x[i] = v
    end
end

"""
    wk_filter(acceleration, fs)

ISO 2631-1 vertical whole-body Wk weighting of uniformly sampled acceleration.
`fs` is in Hz; use e.g. 1000 Hz or higher to limit bilinear frequency warping.
Returns a new vector in the input units. All sections start at rest.
"""
function wk_filter(acceleration::AbstractVector{<:Real}, fs::Real)
    isfinite(fs) && fs > 0 || throw(ArgumentError("fs must be finite and positive"))
    x = collect(Float64, acceleration)
    k = 2.0*fs
    w1,w2,w3,w4,w5,w6 = 2π .* (0.4, 100.0, 12.5, 12.5, 2.37, 3.35)
    # Band limits (Butterworth), acceleration/velocity transition, upward step.
    _wk_section!(x,k,1,0,0,sqrt(2)*w1,w1^2)
    _wk_section!(x,k,0,0,w2^2,sqrt(2)*w2,w2^2)
    _wk_section!(x,k,0,w4^2/w3,w4^2,w4/0.63,w4^2)
    _wk_section!(x,k,1,w5/0.91,w5^2,w6/0.91,w6^2)
    return x
end

"RMS of the Wk-weighted acceleration over the entire record, including startup."
function wk_rms(acceleration::AbstractVector{<:Real}, fs::Real)
    isempty(acceleration) && throw(ArgumentError("RMS needs at least one sample"))
    x = wk_filter(acceleration, fs)
    return sqrt(sum(abs2, x)/length(x))
end

export active_run
function active_run(mode::Symbol, scenario::Symbol; kwargs...)
    mode in (:Passive, :Skyhook, :AntiDive, :Preview) || throw(ArgumentError("unknown controller"))
    scenario in (:Stop, :Road) || throw(ArgumentError("unknown scenario"))
    plant = getproperty(H08, Symbol(mode, scenario))(; name=:car, kwargs...)
    analysis = scenario === :Stop ? H08.HalfCarStopTransient : H08.HalfCarRoadTransient
    r = analysis(model=plant)
    string(r.sol.retcode) == "Success" || error("Incomplete $mode $scenario: $(r.sol.retcode)")
    m = symbolic_container(r)
    t = scenario === :Stop ? r.sol.t : 0:0.001:12
    sample(x) = scenario === :Stop ? r.sol[x] : collect(r.sol(t; idxs=x).u)
    seat = sample(m.body.seat_accel)
    return (; t, pitch=rad2deg.(sample(m.body.pitch)), seat, heave=sample(m.body.z), rear=sample(m.rear_accel),
            front_force=sample(m.front_act.applied), rear_force=sample(m.rear_act.applied),
            comfort=scenario === :Road ? wk_rms(seat,1000) : missing)
end
end # module
 