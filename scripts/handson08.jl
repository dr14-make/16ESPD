# Lecture 8 ACC: run, score and plot the same traces in the practical and the tests.
using VehicleSystemsComponents
using DyadInterface: symbolic_container
using Plots

const H08 = VehicleSystemsComponents.HandsOn08
const ACC_RUNS = (constant = :ACCConstantTransient, follow = :ACCFollowTransient,
                  switch = :ACCModeSwitchTransient)
function acc_run(case::Symbol; student = false)
    analysis = getproperty(H08, ACC_RUNS[case])
    student || return analysis()
    dv, recovery = (; constant = (0., 0.), follow = (-4., 4.), switch = (6., 0.))[case]
    analysis(model = H08.StarterFollow(name = :student, lead_dv = dv, recovery = recovery))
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
