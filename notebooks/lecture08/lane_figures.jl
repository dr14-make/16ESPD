module Lecture08LaneFigures
using Plots
import PlotlyBase, PlotlyKaleido
plotly()
include(joinpath(@__DIR__, "..", "..", "scripts", "handson08_lane.jl"))
include(joinpath(@__DIR__, "..", "..", "scripts", "plotly_svg.jl"))

const ROAD = joinpath(@__DIR__, "..", "..", "assets", "roads", "curve_mu.crg")
const COLORS = (short = "#0072B2", reference = "#009E73", long = "#D55E00")
const EXAGGERATION = 10
const SHOWN = 1150
const TRANSITIONS = ((350, 400), (470, 570), (760, 860), (930, 980))

"""The CRG reference line: station, heading, position of the lane center, and curvature."""
function centerline()
    lines = readlines(ROAD)
    data = lines[findfirst(==("\$\$\$\$"), lines)+1:end]
    phi = [parse(Float64, first(split(l))) for l in data if !isempty(strip(l))]
    du = 2.0
    s = du .* (0:length(phi)-1)
    x, y = zeros(length(phi)), zeros(length(phi))
    for k in 2:length(phi)
        x[k] = x[k-1] + du * (cos(phi[k-1]) + cos(phi[k])) / 2
        y[k] = y[k-1] + du * (sin(phi[k-1]) + sin(phi[k])) / 2
    end
    kappa = [diff(phi) ./ du; 0.0]
    (; s = collect(s), phi, x, y, kappa)
end

lerp(c, field, s) = begin
    k = clamp(searchsortedlast(c.s, s), 1, length(c.s) - 1)
    w = (s - c.s[k]) / (c.s[k+1] - c.s[k])
    getfield(c, field)[k] * (1 - w) + getfield(c, field)[k+1] * w
end

"""A point offset `e` to the left of the lane center at station `s`, the offset exaggerated."""
function mapped(c, s, e)
    phi = lerp(c, :phi, s)
    lerp(c, :x, s) - EXAGGERATION * e * sin(phi), lerp(c, :y, s) + EXAGGERATION * e * cos(phi)
end

function draw(traces)
    c = centerline()
    font = (; tickfontsize=11, guidefontsize=12, titlefontsize=13)
    shown = c.s .<= SHOWN
    half = 1.75
    top = plot(; font..., aspect_ratio=:equal, legend=false, framestyle=:none, grid=false, ticks=false,
               title="Bird's-eye view, lateral deviation ×$(EXAGGERATION)")
    for side in (-half, half)
        edge = [mapped(c, s, side) for s in c.s[shown]]
        plot!(top, first.(edge), last.(edge); color=:gray, linestyle=:dash, linewidth=1)
    end
    for (case, L) in pairs(lane_previews)
        z = traces[case]
        k = z.s .<= SHOWN
        path = [mapped(c, s, e) for (s, e) in zip(z.s[k], z.e[k])]
        plot!(top, first.(path), last.(path); color=COLORS[case], linewidth=2)
        # A car and the lane-center point it aims at, mid left bend and mid right bend.
        for station in (435.0, 665.0)
            n = findfirst(>=(station), z.s)
            car = mapped(c, z.s[n], z.e[n])
            aim = mapped(c, z.s[n] + L, 0.0)
            plot!(top, [car[1], aim[1]], [car[2], aim[2]]; color=COLORS[case], linewidth=1)
            scatter!(top, [aim[1]], [aim[2]]; color=COLORS[case], markersize=5, markerstrokewidth=0)
            scatter!(top, [car[1]], [car[2]]; color=COLORS[case], markersize=7, markershape=:rect)
        end
    end
    for (station, label) in ((435, "Left"), (665, "Right"), (895, "Left"))
        p = mapped(c, station, 3.2)
        annotate!(top, p[1], p[2], text(label, 12, "#333333"))
    end

    curvature = plot(c.s[shown], 1000 .* c.kappa[shown]; font..., legend=false, color="#333333",
                     linewidth=2, ylabel="κ (1/km)", ylims=(-5.5, 5.5), xlims=(0, SHOWN))
    annotate!(curvature, 20, 3.8, text("+ left bend, − right bend", 11, :left, "#333333"))

    verdict(case, z) = case === :short ? "4 m: late, drifts outside, weaves ($(lane_score(z).reversals) reversals)" :
                       case === :long ? "30 m: cuts every corner ($(round(maximum(abs, z.e); digits=2)) m)" :
                       "12 m, practical default: stays in the band ($(round(maximum(abs, z.e); digits=2)) m)"
    rows = map(collect(pairs(lane_previews))) do (case, L)
        z = traces[case]
        k = z.s .<= SHOWN
        r = plot(; font..., legend=false, ylims=(-1.6, 1.6), xlims=(0, SHOWN), ylabel="offset (m)")
        plot!(r, Shape([0, SHOWN, SHOWN, 0], [-0.5, -0.5, 0.5, 0.5]); color=:green, fillalpha=0.1, linealpha=0)
        for (a, b) in TRANSITIONS
            plot!(r, Shape([a, b, b, a], [-1.6, -1.6, 1.6, 1.6]); color=:gray, fillalpha=0.08, linealpha=0)
        end
        hline!(r, [0.0]; color="#333333", linewidth=1)
        plot!(r, z.s[k], z.e[k]; color=COLORS[case], linewidth=2)
        annotate!(r, SHOWN - 10, -1.25, text(verdict(case, z), 11, :right, COLORS[case]))
        r
    end
    annotate!(rows[1], 10, 1.3, text("0 = lane center = target; + = left of center", 11, :left, "#333333"))
    plot!(rows[end]; xlabel="Distance along road (m)")
    l = @layout [a{0.24h}; b{0.13h}; c; d; e]
    p = plot(top, curvature, rows...; layout=l, size=(1100, 760))
    save_svg(p, normpath(@__DIR__, "..", "..", "slides", "decks", "lecture-08", "public", "figures", "09-lane-keeping.svg"))
end
main() = draw(map(L -> lane_trace(lane_run(L)), lane_previews))
end

if abspath(PROGRAM_FILE) == @__FILE__
    Lecture08LaneFigures.main()
end
