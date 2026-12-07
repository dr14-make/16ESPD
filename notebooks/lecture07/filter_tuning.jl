"""
Rerun the Lecture 7 reference tracker with other noise settings and read whether it is honest.

[`TuningRig`](@ref) runs `HandsOn07.RadarTrackingTransient` once, which compiles the model.
[`retune`](@ref) then `remake`s that analysis's problem with the tracker's `q` and `sigma_r` and
solves it again: a slider move costs a solve, not a compile. The filter's equations stay in
`dyad/Vehicle/Perception/KalmanFilter.dyad`; this module sets parameters and reads signals.

A [`TrackerRun`](@ref) opens with `symbolic_container` like an analysis result, so the
hands-on REPL helpers of `scripts/handson07.jl` (`tracker_errors`, `belief`, `rms`), which
this module includes, read it as they read `RadarTrackingTransient()`.

Every statistic is taken over 2–30 s, after the start-up transient.
"""
module FilterTuning

using DyadInterface
using DyadInterface: symbolic_container
using ModelingToolkit: remake
using OrdinaryDiffEqDefault: solve
using Statistics: mean
using Plots
using VehicleSystemsComponents

include(joinpath(pkgdir(VehicleSystemsComponents), "scripts", "handson07.jl"))

export TuningRig, TrackerRun, retune, consistency, nis_bounds,
    belief_plot, error_plot, consistency_plot

"The reference run's tracker settings, the `RadarTracker` defaults."
const REFERENCE = (q = 1.0, sigma_r = 0.4)

"""
    TuningRig()

The compiled reference analysis `HandsOn07.RadarTrackingTransient`: its problem, its system
and the solver settings of its spec. Building one runs the analysis, which compiles the model
(about a minute on a cold session).
"""
struct TuningRig
    prob::Any
    sys::Any
    solve_kwargs::NamedTuple
end

function TuningRig()
    spec = H07.RadarTrackingTransient__Spec()
    result = H07.RadarTrackingTransient(progress = false)
    return TuningRig(result.sol.prob, symbolic_container(result),
        (abstol = spec.abstol, reltol = spec.reltol, tstops = spec.tstops))
end

Base.show(io::IO, ::TuningRig) = print(io, "TuningRig(RadarTrackingTransient)")

"""
One solve of the reference analysis with the tracker's process-noise intensity `q` (m²/s³)
and assumed radar range noise `sigma_r` (m). The radar itself keeps its true noise of 0.4 m
and its seed, so every run sees the same samples.
"""
struct TrackerRun
    sol::Any
    sys::Any
    q::Float64
    sigma_r::Float64
end

DyadInterface.symbolic_container(r::TrackerRun) = r.sys

Base.show(io::IO, r::TrackerRun) = print(io, "TrackerRun(q = ", r.q, ", sigma_r = ", r.sigma_r, ")")

"""
    retune(rig; q = 1.0, sigma_r = 0.4) -> TrackerRun

Solve the rig's analysis again with the tracker's `q` and `sigma_r` set, every other parameter
as the analysis has it. The result equals a fresh `RadarTrackingTransient` with the same two
overrides, without its compile.
"""
function retune(rig::TuningRig; q = REFERENCE.q, sigma_r = REFERENCE.sigma_r)
    m = rig.sys
    prob = remake(rig.prob; p = [m.tracker.q => float(q), m.tracker.sigma_r => float(sigma_r)])
    return TrackerRun(solve(prob; rig.solve_kwargs...), m, float(q), float(sigma_r))
end

"""
    nis_bounds(n; z = 1.96) -> (lo, hi)

Two-sided 95 % bounds of the mean of `n` independent χ²(1) samples, the band the mean
normalized innovation squared of a consistent filter stays in. Wilson–Hilferty approximation
of the χ²(n) quantiles, within 1 % of the exact ones for `n ≥ 10`.
"""
function nis_bounds(n; z = 1.96)
    c = 2 / (9n)
    return ((1 - c - z * sqrt(c))^3, (1 - c + z * sqrt(c))^3)
end

"""
    consistency(r; window = 1.0) -> NamedTuple

The tracker's errors and the belief's own account of them, over 2–30 s.

- `t`, `gap`, `belief`, `error`, `sigma`: on every 10 ms filter tick, the true gap, the updated
  belief's gap, its error (belief − truth, m) and the belief's σ = √p11 (m).
- `normalized`: `error / sigma`; a consistent filter keeps about 95 % of it inside ±2.
- `t_update`, `nis`: on every radar update tick, the normalized innovation squared ν²/S, which
  needs no truth and averages to 1 for a consistent filter.
- `t_window`, `nis_window`, `bounds`: `nis` averaged over consecutive `window`-second blocks
  and the 95 % band of such a block mean (see [`nis_bounds`](@ref)).
- `rms_error`, `rms_sigma`, `inside_2sigma`, `mean_nis`, `windows_inside`: the summary numbers.
"""
function consistency(r; window = 1.0)
    s, m = r.sol, symbolic_container(r)
    e = tracker_errors(r)
    held = e.t .+ 0.005
    sigma = sqrt.(s(held, idxs = m.tracker.p11).u)
    upd = m.tracker.radar_update
    on = s(held, idxs = upd.s).u .> 0
    t_update = e.t[on]
    nis = s(held[on], idxs = upd.nu).u .^ 2 ./ s(held[on], idxs = upd.S).u
    edges = first(e.t):window:(last(e.t) + 0.01)
    blocks = [findall(t -> lo <= t < lo + window, t_update) for lo in edges[1:end-1]]
    t_window = collect(edges[1:end-1]) .+ window / 2
    nis_window = [mean(nis[b]) for b in blocks]
    bounds = nis_bounds(round(Int, mean(length.(blocks))))
    normalized = e.error ./ sigma
    return (t = e.t, gap = e.gap, belief = e.gap .+ e.error, error = e.error, sigma,
        normalized, t_update, nis, t_window, nis_window, bounds,
        rms_error = rms(e.error), rms_sigma = sqrt(mean(abs2, sigma)),
        inside_2sigma = mean(abs.(normalized) .<= 2), mean_nis = mean(nis),
        windows_inside = mean(bounds[1] .<= nis_window .<= bounds[2]))
end

"""
    belief_plot(c; from = 10.0, to = 18.0) -> Plot

True gap, the updated belief and its ±2σ band from a [`consistency`](@ref) result, between `from`
and `to` seconds. The default window holds the closest approach at 14 s, where the lead car
changes from braking to accelerating and a filter with too small a `q` lags.
"""
function belief_plot(c; from = 10.0, to = 18.0)
    w = from .<= c.t .<= to
    p = plot(c.t[w], c.gap[w]; lw = 3, color = "#555555", label = "true gap",
        xlabel = "time [s]", ylabel = "gap [m]")
    plot!(p, c.t[w], c.belief[w]; ribbon = 2 .* c.sigma[w], fillalpha = 0.25, lw = 2,
        color = "#0072B2", label = "belief ± 2σ")
    return p
end

"""
    error_plot(c; reference = nothing) -> Plot

The belief's error against the ±2σ band the belief claims for it, 2–30 s. A `reference`
[`consistency`](@ref) result is drawn faintly behind for comparison.
"""
function error_plot(c; reference = nothing)
    p = plot(; xlabel = "time [s]", ylabel = "gap error [m]")
    if reference !== nothing
        plot!(p, reference.t, reference.error; color = :gray, alpha = 0.5, label = "reference error")
    end
    plot!(p, c.t, 2 .* c.sigma; color = :red, lw = 2, label = "± 2σ")
    plot!(p, c.t, -2 .* c.sigma; color = :red, lw = 2, label = "")
    plot!(p, c.t, c.error; color = 1, lw = 1.5, label = "error")
    return p
end

"""
    consistency_plot(c) -> Plot

Two consistency checks from a [`consistency`](@ref) result. Top: the error in units of the
belief's own σ, which should stay inside ±2 about 95 % of the time. Bottom: the normalized
innovation squared averaged over 1 s blocks, on a log axis, against the band a consistent
filter's block mean stays in.
"""
function consistency_plot(c)
    p1 = plot(c.t, c.normalized; lw = 1.5, label = "error / σ", ylabel = "error / σ")
    hline!(p1, [-2, 2]; color = :red, lw = 2, label = "± 2")
    p2 = scatter(c.t_window, c.nis_window; ms = 5, label = "mean ν²/S per second",
        yscale = :log10, xlabel = "time [s]", ylabel = "NIS")
    hline!(p2, collect(c.bounds); color = :red, lw = 2, label = "95 % band")
    hline!(p2, [1.0]; color = :black, ls = :dash, label = "")
    return plot(p1, p2; layout = (2, 1), link = :x)
end

end
