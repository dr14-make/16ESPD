"""
Writes the Lecture 8 deck's string-stability figures into `slides/decks/lecture-08/public/figures/`.

    julia +dyad-3.5.0 --project=. notebooks/lecture08/string_figures.jl

Both are the string-stability notebook's column at its defaults: five cars at 90 km/h, drive lag
τ = 0.5 s, gains k1 = 0.2 1/s², k2 = 0.5 1/s, and the leader braking at 3 m/s² for 2 s.

- `04-string-constant-distance`: every car's speed and each follower's gap error with a constant
  distance of 47 m, the time-gap run's gap at 90 km/h;
- `04-string-time-gap`: the same with d0 = 2 m and h = 1.8 s.
"""
module Lecture08StringFigures

using Plots
import PlotlyBase, PlotlyKaleido
plotly()
include(joinpath(@__DIR__, "..", "..", "scripts", "plotly_svg.jl"))
include(joinpath(@__DIR__, "string_stability.jl"))
using .StringStability

const OUT = normpath(@__DIR__, "..", "..", "slides", "decks", "lecture-08", "public", "figures")

const STYLE = (; grid = true, gridalpha = 0.25, left_margin = 10Plots.mm,
    bottom_margin = 7Plots.mm, top_margin = 1Plots.mm, right_margin = 4Plots.mm,
    guidefontsize = 16, tickfontsize = 14, titlefontsize = 17, legendfontsize = 14)

const TIME_GAP = Platoon(; h = 1.8, d0 = 2.0)
const CONSTANT_DISTANCE = Platoon(; h = 0.0, d0 = TIME_GAP.d0 + TIME_GAP.h * TIME_GAP.v0)

function column(platoon, policy)
    run = simulate(platoon)
    peaks = round.(peak_errors(run); digits = 1)
    a = speed_plot(run; title = "$policy: speeds", ylims = (0, 110), xlabel = "")
    b = gap_error_plot(run; legend = false,
        title = "Gap errors, peaks " * join(peaks, " → ", " → ") * " m")
    return plot(a, b; layout = grid(2, 1), size = (1280, 760), STYLE...)
end

const FIGURES = Dict(
    "04-string-constant-distance" => () -> column(CONSTANT_DISTANCE, "Constant distance 47 m"),
    "04-string-time-gap" => () -> column(TIME_GAP, "Constant time gap 2 m + 1.8 s · v"))

function main(names = collect(keys(FIGURES)))
    mkpath(OUT)
    for name in names
        path = save_svg(FIGURES[name](), joinpath(OUT, name * ".svg"))
        println("wrote ", path, " (", round(Int, filesize(path) / 1024), " KiB)")
    end
    for (name, platoon) in (("constant distance", CONSTANT_DISTANCE), ("time gap", TIME_GAP))
        run = simulate(platoon)
        println(name, ": peaks ", round.(peak_errors(run); digits = 2), " m, car 5 / car 2 ",
            round(amplification(run); digits = 2), ", max |Γ| ", round(string_gain(platoon);
                digits = 3), ", lowest speeds ", round.(3.6 .* vec(minimum(run.v; dims = 1));
                digits = 1), " km/h")
    end
end

end # module

isinteractive() || Lecture08StringFigures.main(isempty(ARGS) ? collect(keys(Lecture08StringFigures.FIGURES)) : ARGS)
