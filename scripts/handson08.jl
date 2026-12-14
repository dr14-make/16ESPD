# Lecture 8 ACC: run, score and plot the same traces in the practical and the tests.
isdefined(Main, :VehicleSystemsComponents) || @eval using VehicleSystemsComponents
isdefined(@__MODULE__, :VehicleSystemsComponents) || @eval import Main.VehicleSystemsComponents
using DyadInterface: symbolic_container
using Plots
using ModelingToolkit: substitute_component

const H08 = VehicleSystemsComponents.HandsOn08
const ACC_RUNS = (constant = :ACCConstantTransient, follow = :ACCFollowTransient,
                  switch = :ACCModeSwitchTransient)
with_tracker(m) = substitute_component(m, m.sensor => H08.TrackedGapSensor(name = :sensor))

"Put `controller`, a component from any module such as `MyCar.StarterACC`, in place of `m.acc`."
with_acc(m, controller) = substitute_component(m, m.acc => controller(name = :acc))

"""
    acc_run(case; controller = nothing, student = false, tracked = false, transform = identity)

Run one ACC case. `controller = MyCar.StarterACC` runs a student's own block in the starter scene;
`student = true` runs the library's `StarterACC`; neither runs `ReferenceACC`.
"""
function acc_run(case::Symbol; controller = nothing, student = false, tracked = false, transform = identity)
    analysis = getproperty(H08, ACC_RUNS[case])
    student || tracked || transform !== identity || !isnothing(controller) || return analysis()
    dv, recovery = (; constant = (0., 0.), follow = (-4., 4.), switch = (6., 0.))[case]
    bench = student || !isnothing(controller) ? H08.StarterFollow : H08.ReferenceFollow
    model = bench(name = :car, lead_dv = dv, recovery = recovery)
    isnothing(controller) || (model = with_acc(model, controller))
    analysis(model = transform(tracked ? with_tracker(model) : model))
end

"Read the generated model here only; use saved states, including both sides of solver events."
function acc_trace(r)
    sol, m = r.sol, symbolic_container(r)
    t = sol.t
    sample(x) = sol[x]
    v = sample(m.ego.motion.vx)
    return (; t, v, lead = sample(m.lead.v), set = fill(sol.prob.ps[m.v_set], length(t)),
            gap = sample(m.lead.gap), sensed_gap = sample(m.sensor.gap),
            desired = 2 .+ 1.8 .* v, request = sample(m.acc.a_req), measured = sample(m.ego.motion.ax),
            speed_request = hasproperty(m.acc, :a_speed) ? sample(m.acc.a_speed) : nothing,
            gap_request = hasproperty(m.acc, :a_gap) ? sample(m.acc.a_gap) : nothing)
end

# Score five seconds at the end of each settled plateau, not a single endpoint.
# Once the lead outruns the set speed its gap SHOULD open: do not score that phase as following.
function acc_windows(x, case)
    last5(stop) = (stop - 5, stop)
    case === :constant && return [last5(last(x.t))]
    # First appreciable rise from the minimum lead speed after the slowdown (or initial plateau).
    vmin = minimum(x.lead)
    imin = findfirst(v -> v <= vmin + 1e-6, x.lead)
    irise = findnext(v -> v > x.lead[imin] + 1e-4, x.lead, imin + 1)
    isnothing(irise) && error("expected the lead to speed up in $case")
    before = last5(x.t[irise - 1])
    case === :switch && return [before]
    case === :follow || error("unknown follow case: $case")
    return [before, last5(last(x.t))]
end

function acc_checkpoint(x, case)
    errors = map(acc_windows(x, case)) do (lo, hi)
        first(x.t) <= lo < hi <= last(x.t) || error("settling window outside trace")
        mask = lo .<= x.t .<= hi
        maximum(abs, x.gap[mask] .- x.desired[mask])
    end
    late = findfirst(>=(last(x.t) - 5), x.t)
    return (; settled_errors = errors, gap_error = maximum(errors), min_gap = minimum(x.gap),
            requested = extrema(x.request), measured = extrema(x.measured), max_speed = maximum(x.v),
            max_overspeed = maximum(x.v .- x.set), late_gap_opening = last(x.gap) - x.gap[late],
            late_speed_error = maximum(abs, x.v[late:end] .- x.set[late:end]))
end

function acc_follow_plot(x)
    g = plot(x.t, [x.gap x.desired]; legend = :topright, label = ["gap" "desired gap"], ylabel = "gap [m]")
    s = plot(x.t, [x.lead x.v x.set]; legend = :topright, label = ["lead" "ego" "set"], ylabel = "speed [m/s]")
    a = plot(x.t, [x.request x.measured]; legend = :topright, label = ["requested" "measured"], ylabel = "accel. [m/s²]", xlabel = "time [s]")
    hline!(a, [-3.5, 2.0]; ls = :dash, color = :gray, label = false)
    plot(g, s, a; layout = (3, 1), link = :x, size = (1000, 620), lw = 2)
end

function acc_mode_plot(x)
    a = plot(x.t, [x.speed_request x.gap_request x.request]; legend = :topright, label = ["speed request" "gap request" "limited minimum"], ylabel = "accel. [m/s²]",
        # Once the lead pulls away the gap request grows without bound; the hand-over is near zero.
        ylims = (-1, 3))
    s = plot(x.t, [x.lead x.v x.set]; legend = :topright, label = ["lead" "ego" "set"], ylabel = "speed [m/s]", xlabel = "time [s]")
    plot(a, s; layout = (2, 1), link = :x, size = (1000, 550), lw = 2)
end
const AEB_CASES = (:ccrs10, :ccrs20, :ccrs30, :ccrs40, :ccrs50, :ccrm50, :ccrm80,
                   :ccrb12_2, :ccrb12_6, :ccrb40_2, :ccrb40_6)

"""
    aeb_run(case; bench = nothing, controller = nothing, student = false, tracked = false, ...)

Run one AEB case. `bench = MyCar.StarterAEBRun` runs a student's own bench, with their arbitration;
`controller = MyCar.StarterAEB` puts a student's AEB block in place of the bench's `aeb`. Without
either, `student = true` runs the library's `StarterAEBRun` and the default runs `ReferenceAEBRun`.
"""
function aeb_run(case::Symbol; bench = nothing, controller = nothing, student = false, hold_enabled = true, use_required = true, confirm_track = true, tracked = false, start = 0.0, transform = identity)
    own = student || !isnothing(bench) || !isnothing(controller)
    scene = something(bench, own ? H08.StarterAEBRun : H08.ReferenceAEBRun)
    # A student bench has no reference AEB parameters to override.
    options = own ? (;) : (; confirm_track, __overrides = Dict("aeb.hold_enabled" => hold_enabled,
                                                "aeb.use_required" => use_required))
    finish(model) = transform(tracked ? with_tracker(model) : model)
    swap(model) = isnothing(controller) ? model :
                  substitute_component(model, model.aeb => controller(name = :aeb))
    if case === :follow
        model = swap(scene(; options..., name = :car, lead_dv = -4., recovery = 4.))
        return H08.AEBTransient(; start, confirm_track, stop = 62., model = finish(model))
    end
    case in AEB_CASES || case === :close50 || throw(ArgumentError("unknown AEB case: $case"))
    id = String(case)
    if startswith(id, "ccrb")
        gap, braking = parse.(Int, split(id[5:end], '_'))
        v = 50 / 3.6
        model = scene(; options..., name = :car, ego_v0 = v, lead_v0 = v, v_set = v, gap0 = gap,
                      cruise_only = true, t_change = 1., lead_dv = -v, duration = v / braking)
    else
        v = (case === :close50 ? 50 : parse(Int, id[5:end])) / 3.6
        w = case === :close50 || startswith(id, "ccrs") ? 0. : 20 / 3.6
        model = scene(; options..., name = :car, ego_v0 = v, lead_v0 = w, v_set = v,
                      gap0 = case === :close50 ? 17.0 : 4 * (v - w), cruise_only = true)
    end
    H08.AEBTransient(; start, confirm_track, model = finish(swap(model)))
end

function aeb_trace(r)
    s, m = r.sol, symbolic_container(r)
    t, gap, rate = s.t, s[m.lead.gap], s[m.lead.gap_rate]
    closing = max.(0., -rate)
    ttc = map((d,c) -> c > 1e-8 ? d / c : Inf, gap, closing)
    # The scripted acceleration is ground truth for the lecture plot, not a controller input.
    dv, start, duration = (s.prob.ps[q] for q in (m.lead_dv, m.t_change, m.duration))
    required = max(0., -dv / duration) .* (start .<= t .< start + duration) .+
               closing.^2 ./ (2 .* max.(gap, eps()))
    (; t, gap, ttc, required, closing, v = s[m.ego.motion.vx], request = s[m.aeb.a_req],
       warning = s[m.aeb.warning], measured = s[m.ego.motion.ax], cmd = s[m.pedals.a_cmd],
       normal = s[m.normal_request], selected = s[m.pedals.a_req], brake = s[m.pedals.brake])
end

function aeb_checkpoint(x)
    trigger = findfirst(==(-9.), x.request)
    function delay(signal)
        isnothing(trigger) && return nothing
        i = findnext(<=( -8.55), signal, trigger) # 95% of the full-braking magnitude
        released = findnext(!=(-9.), x.request, trigger)
        isnothing(i) || (!isnothing(released) && i >= released) ? nothing : x.t[i] - x.t[trigger]
    end
    (; min_gap = minimum(x.gap), final_gap = last(x.gap), final_speed = last(x.v),
       engagements = count(diff(Int.(x.request .< 0)) .> 0), peak_deceleration = -minimum(x.measured),
       command_delay = delay(x.cmd), achieved_delay = delay(x.measured),
       brake_samples = count(<(0.), x.request), warning_samples = count(!iszero, x.warning))
end
