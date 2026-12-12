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
    limits = (1.5, 7)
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
    opts = (; linewidth=2, legend=false)
    pitch = plot(on.t[p], rad2deg.(on.pitch[p]); opts..., ylabel="Pitch (deg)", title="Body pitch (negative = nose dive)")
    seat = plot(on.t[s], on.seat_accel[s]; opts..., ylabel="Seat accel. (m/s²)")
    travel = plot(off.t[v], 1000 .* off.travel[v]; linewidth=2, linestyle=:dash, legend=:topright,
                  label="Without pretensioner", ylabel="Forward travel (mm)", xlabel="Time (s)")
    plot!(travel, on.t[u], 1000 .* on.travel[u]; linewidth=2, label="With pretensioner")
    plot(pitch, seat, travel; layout=(3, 1), size=(960, 600), link=:x, xlims=limits)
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
