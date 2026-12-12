module Lecture08TrackConfirmation
using Plots
import PlotlyBase, PlotlyKaleido
plotly()
include(joinpath(@__DIR__, "../../scripts/handson08.jl"))
include(joinpath(@__DIR__, "../../scripts/plotly_svg.jl"))

function main()
    off, on = (aeb_run(:ccrs50; tracked=true, confirm_track=c) for c in (false, true))
    all(r -> string(r.sol.retcode) == "Success", (off, on)) || error("Incomplete CCRs 50 solve")
    function window(r, signal)
        t = r.sol.t
        i = 1:searchsortedlast(t, 5.0)
        t[i], r.sol[signal][i]
    end
    m = symbolic_container(on)
    t, raw = window(on, m.aeb.raw_lead_accel)
    peak = round(Int, minimum(raw))
    # Keep both extrema in each 5 ms bin so a subpixel spike is not averaged away.
    keep = [1, length(t)]
    k = 1
    while k <= length(t)
        stop = searchsortedlast(t, t[k] + 0.005)
        push!(keep, argmin(j -> raw[j], k:stop), argmax(j -> raw[j], k:stop))
        k = stop + 1
    end
    sort!(unique!(keep))
    a = plot(t[keep], raw[keep]; ylabel="Lead accel. (m/s²)", ylims=(-12, 4), legend=false,
             title="Confirmed run: inferred lead acceleration (startup peak $(peak) m/s², off scale)")
    b = plot(; xlabel="Time (s)", ylabel="AEB request (m/s²)", legend=:bottomright)
    confirmed = symbolic_container(on).aeb.confirmation_time
    tc = on.sol.prob.ps[confirmed]
    for (panel, label) in ((a, false), (b, "Track confirmed ($(tc) s)"))
        vline!(panel, [tc]; color=:gray, linestyle=:dash, label)
    end
    for (r, label) in ((off, "Unconfirmed"), (on, "Confirmed"))
        t, y = window(r, symbolic_container(r).aeb.a_req)
        changes = unique!([1; findall(!iszero, diff(y)) .+ 1; length(t)])
        plot!(b, t[changes], y[changes]; label, linewidth=2, seriestype=:steppost)
    end
    p = plot(a, b; layout=(2,1), size=(960,520), link=:x, xlims=(0,5))
    path = joinpath(@__DIR__, "../../slides/decks/lecture-08/public/figures/05-track-confirmation.svg")
    save_svg(p, path)
    filesize(path) < 300_000 || error("Figure exceeds slide size budget")
end
end
if abspath(PROGRAM_FILE) == @__FILE__
    Lecture08TrackConfirmation.main()
end
