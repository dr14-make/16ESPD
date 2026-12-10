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
    opts = (; linewidth=2, legend=false)
    pitch = plot(on.t, rad2deg.(on.pitch); opts..., ylabel="Pitch (deg)", title="Body pitch (negative = nose dive)")
    seat = plot(on.t, on.seat_accel; opts..., ylabel="Seat accel. (m/s²)")
    travel = plot(off.t, 1000 .* off.travel; linewidth=2, linestyle=:dash, legend=:topright,
                  label="Without pretensioner", ylabel="Forward travel (mm)", xlabel="Time (s)")
    plot!(travel, on.t, 1000 .* on.travel; linewidth=2, label="With pretensioner")
    plot(pitch, seat, travel; layout=(3, 1), size=(960, 600), link=:x, xlims=(1.5, 7))
end

function main()
    on = half_car_aeb(; pretensioner=true)
    off = half_car_aeb(; pretensioner=false)
    mkpath(OUT)
    println("wrote ", save_svg(draw(on, off), joinpath(OUT, "07-half-car-aeb.svg")))
end
end

if abspath(PROGRAM_FILE) == @__FILE__
    Lecture08HalfCarFigures.main()
end
