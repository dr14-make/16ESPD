# Lecture 8 string stability: with the same gains and drive lag, a constant distance passes the
# leader's brake tap down the column grown, the practical's time gap of 2 m + 1.8 s shrinks it.

include("../notebooks/lecture08/string_stability.jl")
using .StringStability

const L08_TIME_GAP = Platoon(; h = 1.8, d0 = 2.0)
const L08_DISTANCE = Platoon(; h = 0.0, d0 = 2.0 + 1.8 * L08_TIME_GAP.v0)

@testset "Lecture 8 string stability: constant distance amplifies" begin
    run = simulate(L08_DISTANCE)
    peaks = peak_errors(run)
    @test length(peaks) == 4
    @test issorted(peaks)
    @test amplification(run) > 1.5
    @test string_gain(L08_DISTANCE) > 1.2
    # Every follower settles back to its gap once the leader drives on.
    @test maximum(abs, gap_errors(run)[end, 1:2]) < 0.01
end

@testset "Lecture 8 string stability: constant time gap attenuates" begin
    run = simulate(L08_TIME_GAP)
    peaks = peak_errors(run)
    @test issorted(peaks; rev = true)
    @test amplification(run) < 0.6
    @test string_gain(L08_TIME_GAP) ≤ 1 + 1e-9
    @test stable_time_gap(L08_TIME_GAP) < 1.8
    @test maximum(abs, gap_errors(run)[end, :]) < 0.01
    # The leader's speed drop reaches every follower and none undershoots it.
    @test minimum(run.v) ≈ 25.0 - 3.0 * 2.0 atol = 0.05
end

@testset "Lecture 8 string stability: a short time gap amplifies again" begin
    short = Platoon(; h = 0.5, d0 = 2.0)
    @test string_gain(short) > 1
    @test issorted(peak_errors(simulate(short)))
end
