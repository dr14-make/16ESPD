# julia +dyad-3.5.0 --project=. notebooks/lecture08/active_suspension_figures.jl
module ActiveSuspensionFigures
using Plots
import PlotlyBase, PlotlyKaleido
plotly()
include(joinpath(@__DIR__, "../../scripts/lecture08_half_car.jl"))
include(joinpath(@__DIR__, "../../scripts/plotly_svg.jl"))
using .Lecture08HalfCar
const OUT = get(ENV, "WRITE_DECK", "0") == "1" ? normpath(@__DIR__, "../../slides/decks/lecture-08/public/figures") : joinpath(pwd(), "figures-lecture08")

function main(; speed=50/3.6, amplitude=1.0)
    passive, active = (active_run(k,:Stop) for k in (:Passive,:AntiDive))
    modes = (:Passive,:Skyhook,:Preview)
    roads = [active_run(k,:Road; speed, amplitude) for k in modes]
    pitch = plot(ylabel="Body pitch (deg)", legend=:bottomright)
    forces = plot(ylabel="Applied force (kN)", xlabel="Time (s)", legend=:topright)
    # Sample only visible times; solver event samples need not be uniformly spaced.
    for (r,label) in ((passive,"Passive"),(active,"Anti-dive"))
        i = unique(searchsortedfirst.(Ref(r.t), 1.5:0.005:7.0))
        plot!(pitch,r.t[i],r.pitch[i]; label)
        if r === active
            plot!(forces,r.t[i],r.front_force[i]./1000; label="Front", color=:purple)
            plot!(forces,r.t[i],r.rear_force[i]./1000; label="Rear", color=:green, linestyle=:dash)
        end
    end
    heave = plot(ylabel="Body heave (mm)", legend=false, titlefontsize=13,
                 title="1 · Body heave: the slow bounce after the bump")
    seat = plot(ylabel="Seat acceleration (m/s²)", legend=:topright, titlefontsize=13,
                title="2 · Seat, around the bump; legend: comfort score over 12 s")
    rear = plot(ylabel="Rear body acceleration (m/s²)", xlabel="Time (s)", legend=false,
                titlefontsize=13, title="3 · Rear body, around the bump")
    for (mode,r) in zip(modes,roads)
        i = searchsortedfirst(r.t,0.88):searchsortedlast(r.t,1.35+2.7/speed)
        label = "$mode: $(round(r.comfort;digits=3)) m/s² Wk RMS"
        j = searchsortedfirst(r.t,0.5):5:searchsortedlast(r.t,4.0)
        plot!(heave,r.t[j],1000 .* r.heave[j]; label=false)
        plot!(seat,r.t[i],r.seat[i]; label)
        plot!(rear,r.t[i],r.rear[i]; label=false)
    end
    # The bump starts 1.0 s in for the front wheel; the rear wheel meets it one wheelbase (2.7 m) later.
    front_on, rear_on = 1.0, 1 + 2.7 / speed
    for p in (heave, seat, rear)
        y = collect(ylims(p))
        plot!(p, [front_on, front_on], y; color=:gray, linestyle=:dot, label=false)
        for x in rear_on .+ [0, 0.5 / speed]
            plot!(p, [x, x], y; color=:gray, linestyle=:dash, label=false)
        end
    end
    top = last(ylims(heave))
    annotate!(heave, front_on - 0.03, 0.85top, text("front wheel on bump", 10, :right))
    annotate!(heave, rear_on + 0.06, 0.85top, text("rear wheel on bump", 10, :left))
    mkpath(OUT)
    for (file,p) in (("08-anti-dive",plot(pitch,forces;layout=(2,1),size=(960,520))),
                     ("08-comfort",plot(heave,seat,rear;layout=(3,1),size=(960,720))))
        path = save_svg(p,joinpath(OUT,file*".svg"))
        println(path, ": ", filesize(path), " bytes")
    end
end
end
if abspath(PROGRAM_FILE) == @__FILE__
    ActiveSuspensionFigures.main()
end
