module ScoringFigures
include("../../scripts/handson08_score.jl")
include("../../test/handson08_poor.jl")
using Printf

# Show the worst outcome across runs for each limit; the notebook gives the full breakdown.
function draw(reference, poor, out)
    open(out,"w") do io
        println(io, "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 640 480'><rect width='640' height='480' fill='white'/><g font-family='sans-serif' font-size='17' fill='#172536'>")
        text(x,y,s) = println(io,"<text x='$x' y='$y'>",replace(s,"&"=>"&amp;","<"=>"&lt;"),"</text>")
        text(12,26,"Worst measured outcome across scenarios")
        for (x,s) in zip((12,282,407,515),("Metric","Limit","Reference","Poor"))
            text(x,60,s)
        end
        groups = unique([(first(split(r.test)),r.metric) for r in reference.rows])
        for (i,(step,metric)) in enumerate(groups)
            y = 62 + 33i
            text(12,y,"$step $metric")
            for (x,result) in ((407,reference),(515,poor))
                rows = filter(r -> startswith(r.test,step) && r.metric==metric,result.rows)
                r = startswith(first(rows).limit,">") ? argmin(r->r.measured,rows) : argmax(r->r.measured,rows)
                x == 407 && text(282,y,r.limit)
                text(x,y,@sprintf("%.4g %s",r.measured,r.pass ? "✓" : "✗"))
            end
        end
        println(io,"</g></svg>")
    end
end
function main()
    reference = PracticalScore.score_all(student=false)
    poor = PracticalScore.score_all(student=false,acc_transform=fixed_gap,aeb_transform=late_brake)
    all(r -> r.pass,reference.rows) && all(r -> r.metric != "Run",poor.rows) || error("Incomplete scorecards")
    draw(reference,poor,joinpath(@__DIR__,"../../slides/decks/lecture-08/public/figures/10-scoring.svg"))
    @show reference.seconds poor.seconds
    foreach(println,filter(r->!r.pass,poor.rows))
end
if abspath(PROGRAM_FILE) == @__FILE__
    main()
end
end
