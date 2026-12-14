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
    orange, green, ink = "#D55E00", "#009E73", "#333333"
    font = (; tickfontsize=12, guidefontsize=13, titlefontsize=14)
    a = plot(t[keep], raw[keep]; font..., ylabel="Lead accel. (m/s²)", ylims=(-12, 4), legend=false,
             color="#0072B2", linewidth=1.5,
             title="CCRs, parked target, ego 50 km/h: tracker's estimate of the parked car's acceleration")
    hline!(a, [0.0]; color=ink, linestyle=:dash, linewidth=1.5)
    annotate!(a, 0.9, 1.6, text("true value: 0 (parked)", 11, :left, ink))
    annotate!(a, 0.13, -11, text("← first Doppler update: $(peak) m/s², off scale", 11, :left, ink))
    b = plot(; font..., xlabel="Time (s)", ylabel="AEB request (m/s²)", ylims=(-10, 1), legend=false)
    confirmed = symbolic_container(on).aeb.confirmation_time
    tc = on.sol.prob.ps[confirmed]
    # The unconfirmed window is drawn first so the request curves sit on top of it.
    for (panel, (lo, hi)) in ((a, (-12, 4)), (b, (-10, 1)))
        plot!(panel, Shape([0, tc, tc, 0], [lo, lo, hi, hi]); color=:gray, fillalpha=0.18, linealpha=0)
    end
    annotate!(b, tc / 2 + 0.04, -5.0, text("not yet confirmed", 11, :center, ink))
    for (r, color) in ((off, orange), (on, green))
        t, y = window(r, symbolic_container(r).aeb.a_req)
        changes = unique!([1; findall(!iszero, diff(y)) .+ 1; length(t)])
        plot!(b, t[changes], y[changes]; color, linewidth=2.5, seriestype=:steppost)
    end
    vline!(b, [tc]; color=ink, linewidth=2)
    tw, w = window(on, symbolic_container(on).aeb.warning)
    warn = tw[findfirst(>(0.5), w)]
    scatter!(b, [warn], [0.0]; color=green, markersize=8, markershape=:diamond)
    annotate!(b, warn, -0.9, text("warning $(round(warn; digits=2)) s", 11, :center, green))
    annotate!(b, 0.2, -8.3, text("unconfirmed: full braking at 0.1 s", 11, :left, orange))
    annotate!(b, 3.62, -8.3, text("confirmed", 11, :left, green))
    annotate!(b, 2.45, -3.3, text("partial", 11, :left, green))
    annotate!(b, 1.95, -1.4, text("standstill hold −2", 11, :left, orange))
    p = plot(a, b; layout=(2,1), size=(960,560), link=:x, xlims=(0,5))
    path = joinpath(@__DIR__, "../../slides/decks/lecture-08/public/figures/05-track-confirmation.svg")
    save_svg(p, path)
    filesize(path) < 300_000 || error("Figure exceeds slide size budget")
end
end
if abspath(PROGRAM_FILE) == @__FILE__
    Lecture08TrackConfirmation.main()
end
