# julia +dyad-3.5.0 --project=. notebooks/lecture08/aeb_figures.jl [05-aeb-ccrs|05-aeb-ccrb]
module Lecture08AEBFigures
using Plots
import PlotlyBase, PlotlyKaleido
plotly()
include(joinpath(@__DIR__, "..", "..", "scripts", "handson08.jl"))
include(joinpath(@__DIR__, "..", "..", "scripts", "plotly_svg.jl"))

const OUT = normpath(@__DIR__, "..", "..", "slides", "decks", "lecture-08", "public", "figures")
const FIGURES = Dict("05-aeb-ccrs" => :ccrs50, "05-aeb-ccrb" => :ccrb12_6)

function draw(x, case, comparison)
    if !isnothing(comparison)
        panels = map((:gap, :v, :request, :measured),
                     ("True gap (m)", "Ego speed (m/s)", "Request (m/s²)", "Measured (m/s²)")) do field, axis
            p = plot(x.t, x[field]; ylabel=axis, legend=:topright, xlabel="Time (s)", label="Full reference (stop)")
            plot!(p, comparison.t, comparison[field]; linestyle=:dash, label="TTC only (contact)")
            field == :gap && hline!(p, [0.]; color=:black, label="Contact boundary")
            p
        end
        return plot(panels...; layout=(2,2), size=(1040,480), link=:x)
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

function main(names=sort(collect(keys(FIGURES))))
    mkpath(OUT)
    for name in names
        case = FIGURES[name]
        r = aeb_run(case)
        string(r.sol.retcode) == "Success" || error("$case: $(r.sol.retcode)")
        comparison = case == :ccrb12_6 ? aeb_trace(aeb_run(case; use_required=false)) : nothing
        println("wrote ", save_svg(draw(aeb_trace(r), case, comparison), joinpath(OUT, name * ".svg")))
    end
end
end

if abspath(PROGRAM_FILE) == @__FILE__
    isempty(ARGS) ? Lecture08AEBFigures.main() : Lecture08AEBFigures.main(ARGS)
end
