module ScoringTests
using Test
include("../scripts/handson08_score.jl")
include("handson08_poor.jl")
const S = PracticalScore
@testset "ACC grading boundaries" begin
    for bad in (false,true)
        lo,hi = bad ? (-3.51,2.01) : (-3.50001,2.00001)
        x = (;t=[0.,5.],gap=fill(bad ? 0. : 1.,2),desired=fill(3.,2), request=[lo,hi],measured=[lo,hi],
             v=fill(bad ? 2e-5 : 1e-5,2),set=zeros(2))
        @test all(r -> r.pass != bad,S.acc_rows(x,:constant))
    end
end
@testset "AEB contact and nuisance intervention" begin
    for gap in (0.,eps()), brake in (0.,-1.), warning in (false,true)
        x = (; t=[0.,1.],gap=fill(gap,2),v=ones(2),request=[0.,brake],warning=[false,warning],measured=zeros(2),cmd=zeros(2))
        @test getproperty.(S.aeb_rows(x,:follow),:pass) == [gap>0,brake==0,!warning]
    end
end
@testset "Lane boundaries" begin
    for bad in (false,true)
        n = bad ? 15 : 14
        t = collect(0:n-1).*0.5
        w = [isodd(i) ? 0. : (bad ? 46. : 45.) for i in 1:n]
        x = (;t,w,e=fill(bad ? .51 : .5,n),s=t,ay=[i==1 ? .5 : (bad ? 3.1 : 3.) for i in 1:n])
        @test all(r -> r.pass != bad,S.lane_rows(x))
    end
end
@testset "Incomplete solve" begin
    rows = S.Row[]
    S.assess(rows, [], "failure", identity, identity, identity) do
        (;sol=(;retcode=:MaxIters))
    end
    @test !only(rows).pass && only(rows).measured == "MaxIters"
end
@testset "Student ACC and scorecard" begin
    step = S.score_acc(controller = S.H08.ReferenceACC)
    @test length(step.rows) == 21 && all(r -> r.pass, step.rows)
    card = S.scorecard((; rows = step.rows))
    @test card isa S.Markdown.MD
    @test length(only(card.content).rows) == 22
end
@testset "Reference and poor controllers" begin
    for poor in (false,true)
        result = S.score_all(student=false, acc_transform=poor ? fixed_gap : identity, aeb_transform=poor ? late_brake : identity)
        @info "Scorecard" poor seconds=result.seconds
        @test length(result.rows) == 35
        for r in result.rows
            println((;poor,r.test,r.metric,r.measured,r.limit,r.pass))
            @test r.metric != "Run"
            # At 10 and 20 km/h a 0.5 s TTC still leaves room to stop, so the late AEB ends within
            # millimeters of contact either way; those two rows say nothing about the scorer.
            poor && r.test in ("AEB ccrs10", "AEB ccrs20") && continue
            collision = startswith(r.test,"AEB ccr")
            @test r.pass == !(poor && (r.metric == "Settled gap error (m)" || collision))
        end
        poor && @test any(r -> r.test == "AEB ccrs50" && !r.pass,result.rows)
    end
end
end
