include(joinpath(@__DIR__, "..", "scripts", "handson08_lane.jl"))

@testset "Lane keeping: $case" for (case, L) in pairs(lane_previews)
    trace = lane_trace(lane_run(L))
    score = lane_score(trace)
    @info "Lane checkpoint" case L score
    @test (score.offset <= 0.5) == (case != :long)
    @test (score.reversals <= 12) == (case != :short)
    @test score.rate <= 90
    @test maximum(abs, trace.v .- 80/3.6) < 0.12
    @test maximum(abs, trace.gap .- 42) < 1
end

@testset "Starter completes with neutral wheel" begin
    z = lane_trace(Lane08.StarterLaneTransient())
    @test maximum(abs, z.w) < 1e-8
end
