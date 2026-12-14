# julia +dyad-3.5.0 --project=. notebooks/lecture08/aeb_figures.jl [05-aeb-ccrs|05-aeb-ccrb]
module Lecture08AEBFigures
using Plots
import PlotlyBase, PlotlyKaleido
plotly()
include(joinpath(@__DIR__, "..", "..", "scripts", "handson08.jl"))
include(joinpath(@__DIR__, "..", "..", "scripts", "plotly_svg.jl"))

const OUT = normpath(@__DIR__, "..", "..", "slides", "decks", "lecture-08", "public", "figures")
const FIGURES = Dict("05-aeb-ccrs" => :ccrs50, "05-aeb-ccrb" => :ccrb12_6)

function draw(x, case, comparison, lead=nothing)
    if !isnothing(comparison)
        blue, red, gray, ink = "#0072B2", "#D55E00", "#888888", "#333333"
        font = (; tickfontsize=12, guidefontsize=13, titlefontsize=13)
        trigger(z) = z.t[findfirst(<=(-8.99), z.request)]
        tb, tr = trigger(x), trigger(comparison)
        # The model has no crash, so the TTC-only gap past first contact is not a real gap.
        contact = findfirst(<=(0.), comparison.gap)
        tcontact = comparison.t[contact]
        upto(z, n) = NamedTuple{keys(z)}(map(v -> v isa AbstractVector && length(v) == length(z.t) ? v[1:n] : v, values(z)))
        cmp_gap = upto(comparison, contact)
        panels = map((:gap, :v, :request, :measured),
                     ("True gap (m)", "Speed (m/s)", "AEB request (m/s²)", "Measured accel. (m/s²)")) do field, axis
            p = plot(; font..., ylabel=axis, legend=false, xlabel="Time (s)")
            field == :v && plot!(p, lead.t, lead.v; color=gray, linewidth=2.5)
            field == :measured && plot!(p, lead.t, lead.a; color=gray, linewidth=2.5)
            c = field == :gap ? cmp_gap : comparison
            plot!(p, x.t, x[field]; color=blue, linewidth=2.5)
            plot!(p, c.t, c[field]; color=red, linewidth=2.5, linestyle=:dash)
            vline!(p, [1.0]; color=gray, linestyle=:dot, linewidth=1.5)
            vline!(p, [tb]; color=blue, linestyle=:dot, linewidth=1.5)
            vline!(p, [tr]; color=red, linestyle=:dot, linewidth=1.5)
            p
        end
        g, v, q, m = panels
        hline!(g, [0.]; color=ink, linewidth=1)
        scatter!(g, [tcontact], [0.]; color=red, markersize=7)
        annotate!(g, tcontact + 0.1, 1.2, text("contact at $(round(tcontact; digits=2)) s", 11, :left, red))
        annotate!(g, 5.9, minimum(x.gap) + 1.5, text("stops with $(round(minimum(x.gap); digits=2)) m", 11, :right, blue))
        annotate!(v, 5.9, 10.0, text("grey: lead, brakes at 6 m/s²", 11, :right, gray))
        annotate!(q, tb + 0.05, -6.5, text("TTC + required decel. brakes at $(round(tb; digits=2)) s", 11, :left, blue))
        annotate!(q, tr + 0.05, -4.5, text("TTC only at $(round(tr; digits=2)) s", 11, :left, red))
        annotate!(q, 5.9, -1.2, text("standstill hold −2", 11, :right, ink))
        annotate!(m, 5.9, -4.5, text("grey: lead", 11, :right, gray))
        plot!(g; title="CCRb: both at 50 km/h, 12 m apart; lead brakes at 6 m/s² from t = 1 s")
        plot!(v; title="blue: TTC + required decel. · red dashed: TTC only")
        return plot(g, v, q, m; layout=(2,2), size=(1040,540), link=:x, xlims=(0, 6))
    end
    opts = (; xlabel="Time (s)", linewidth=2, legend=:topright)
    g = plot(x.t, x.gap; opts..., ylabel="Gap (m)", label="")
    i = argmin(x.gap)
    scatter!(g, [x.t[i]], [x.gap[i]]; color=:red, label="Minimum: $(round(x.gap[i]; digits=3)) m")
    # TTC and required deceleration describe avoidance only before first contact.
    contact = findfirst(<=(0.), x.gap)
    approach = 1:(isnothing(contact) ? length(x.t) : contact - 1)
    tc = plot(x.t[approach], min.(x.ttc[approach], 5); opts..., ylabel="TTC (s)", label="TTC (capped at 5 s)", legend=:topleft)
    for (level, stage) in ((2.6, "Warning"), (1.6, "Partial"), (0.9, "Full"))
        hline!(tc, [level]; linestyle=:dash, label="$stage: $level s")
    end
    # An inactive AEB has no braking request; do not plot its arbitration sentinel.
    a = plot(x.t, min.(0, x.request); opts..., ylabel="Acceleration (m/s²)", label="Full reference request")
    plot!(a, x.t, x.cmd; label="Command", linestyle=:dash)
    plot!(a, x.t, x.measured; label="Measured")
    q = plot(x.t, x.v; opts..., ylabel="Ego speed (m/s)", label="")
    plot(g, tc, a, q; layout=(2,2), size=(1040,480), link=:x)
end

function lead_trace(r)
    s, m = r.sol, symbolic_container(r)
    v = s[m.ego.motion.vx] .+ s[m.lead.gap_rate]
    dv, start, duration = (s.prob.ps[q] for q in (m.lead_dv, m.t_change, m.duration))
    a = (dv / duration) .* (start .<= s.t .< start + duration)
    (; t = s.t, v, a)
end

function main(names=sort(collect(keys(FIGURES))))
    mkpath(OUT)
    for name in names
        case = FIGURES[name]
        r = aeb_run(case)
        string(r.sol.retcode) == "Success" || error("$case: $(r.sol.retcode)")
        comparison = case == :ccrb12_6 ? aeb_trace(aeb_run(case; use_required=false)) : nothing
        lead = case == :ccrb12_6 ? lead_trace(r) : nothing
        println("wrote ", save_svg(draw(aeb_trace(r), case, comparison, lead), joinpath(OUT, name * ".svg")))
    end
end
end

if abspath(PROGRAM_FILE) == @__FILE__
    isempty(ARGS) ? Lecture08AEBFigures.main() : Lecture08AEBFigures.main(ARGS)
end
