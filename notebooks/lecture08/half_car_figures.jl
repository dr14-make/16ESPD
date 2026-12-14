# julia +dyad-3.5.0 --project=. notebooks/lecture08/half_car_figures.jl
module Lecture08HalfCarFigures
using Plots
import PlotlyBase, PlotlyKaleido
plotly()
include(joinpath(@__DIR__, "..", "..", "scripts", "lecture08_half_car.jl"))
include(joinpath(@__DIR__, "..", "..", "scripts", "plotly_svg.jl"))

using .Lecture08HalfCar

const OUT = normpath(@__DIR__, "..", "..", "slides", "decks", "lecture-08", "public", "figures")

function draw(on, off)
    limits = (1.2, 6.0)
    window(t) = max(firstindex(t), searchsortedfirst(t, limits[1])-1):min(lastindex(t), searchsortedlast(t, limits[2])+1)
    i, j = window(on.t), window(off.t)
    # Keep endpoints and vertical extrema in each subpixel time bin.
    function visible(t, y, indices)
        keep = [first(indices)]
        k = first(indices)
        while k <= last(indices)
            hi = min(last(indices), searchsortedlast(t, t[k] + (limits[2]-limits[1])/960))
            bin = k:hi
            lo_y, hi_y = extrema((argmin(n -> y[n], bin), argmax(n -> y[n], bin)))
            push!(keep, lo_y, hi_y)
            k = hi + 1
        end
        push!(keep, last(indices))
        return unique!(keep)
    end
    p, s = visible(on.t, on.pitch, i), visible(on.t, on.seat_accel, i)
    u, v = visible(on.t, on.travel, i), visible(off.t, off.travel, j)
    x = visible(on.t, on.ax, i)
    at(cond) = on.t[findfirst(cond, eachindex(on.t))]
    warn = at(n -> on.warning[n] > 0.5)
    partial = at(n -> on.request[n] <= -3.99)
    full = at(n -> on.full[n] > 0.5)
    stop = at(n -> on.t[n] > full && on.request[n] == -2.0)
    stages = ((warn, "warning"), (partial, "partial"), (full, "full"), (stop, "car stops"))
    font = (; tickfontsize=12, guidefontsize=13, titlefontsize=13)
    opts = (; font..., linewidth=2, legend=false, xlabel="Time (s)")
    accel = plot(on.t[x], on.ax[x]; opts..., color="#333333", ylabel="Long. accel. (m/s²)", ylims=(-11, 2.5), yticks=-9:3:0,
                 title="CCRs, parked target, 50 km/h; reversible electric pretensioner fired by AEB full braking")
    pitch = plot(on.t[p], rad2deg.(on.pitch[p]); opts..., ylabel="Pitch (deg)", yticks=-3:1:1)
    seat = plot(on.t[s], on.seat_accel[s]; opts..., ylabel="Seat, vertical (m/s²)")
    travel = plot(off.t[v], 1000 .* off.travel[v]; opts..., linestyle=:dash, ylabel="Forward travel (mm)")
    plot!(travel, on.t[u], 1000 .* on.travel[u]; linewidth=2)
    annotate!(pitch, limits[2] - 0.05, -2.4, text("negative = nose down", 11, :right, "#333333"))
    annotate!(travel, full - 0.08, 1000 * maximum(off.travel) - 8, text("slack belt", 11, :right, "#333333"))
    annotate!(travel, limits[2] - 0.05, 18, text("with pretensioner", 11, :right, "#333333"))
    for panel in (accel, pitch, seat, travel), (ts, _) in stages
        vline!(panel, [ts]; color=:gray, linestyle=:dot)
    end
    for (ts, label) in stages
        annotate!(accel, ts + 0.03, 1.2, text(label, 10, :left, "#555555"))
    end
    plot(accel, pitch, seat, travel; layout=(4, 1), size=(1100, 700), link=:x, xlims=limits)
end

function main()
    on = half_car_aeb(; pretensioner=true)
    off = half_car_aeb(; pretensioner=false)
    all(r -> string(r.retcode) == "Success", (on, off)) || error("Incomplete half-car stop")
    mkpath(OUT)
    println("wrote ", save_svg(draw(on, off), joinpath(OUT, "07-half-car-aeb.svg")))
end
end

if abspath(PROGRAM_FILE) == @__FILE__
    Lecture08HalfCarFigures.main()
end
