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
    heave = plot(ylabel="Body heave (mm)", xlabel="Time (s)", legend=false)
    seat = plot(ylabel="Seat acceleration (m/s²)", legend=:topright)
    rear = plot(ylabel="Rear body acceleration (m/s²)", xlabel="Time (s)", legend=false)
    for (mode,r) in zip(modes,roads)
        i = searchsortedfirst(r.t,0.88):searchsortedlast(r.t,1.35+2.7/speed)
        label = "$mode: $(round(r.comfort;digits=3)) m/s² Wk RMS"
        j = searchsortedfirst(r.t,0.5):5:searchsortedlast(r.t,4.0)
        plot!(heave,r.t[j],1000 .* r.heave[j]; label=false)
        plot!(seat,r.t[i],r.seat[i]; label)
        plot!(rear,r.t[i],r.rear[i]; label=false)
    end
    for x in 1 .+ [2.7,3.2] ./ speed
        plot!(rear,[x,x],collect(ylims(rear)); color=:gray, linestyle=:dash, label=false)
    end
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
