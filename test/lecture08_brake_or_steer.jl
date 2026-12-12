using Test

include("../notebooks/lecture08/brake_or_steer.jl")
using .BrakeOrSteer

"The speed where `f` changes sign on `(lo, hi)`, by bisection."
function sign_change(f, lo, hi)
    for _ in 1:100
        mid = (lo + hi) / 2
        sign(f(mid)) == sign(f(lo)) ? (lo = mid) : (hi = mid)
    end
    return (lo + hi) / 2
end

@testset "Brake-or-steer crossover lies where the curves meet" begin
    dry, wet = MU_DRY * G, MU_WET * G
    for (a_x, a_y, w) in ((dry, dry, LANE_WIDTH), (wet, wet, LANE_WIDTH), (8.0, 5.0, 2.5))
        gap(v) = braking_distance(v; a_x) - swerve_distance(v; a_y, w)
        v = crossover_speed(; a_x, a_y, w)
        @test sign_change(gap, 0.1, 100.0) ≈ v rtol = 1e-9
        @test gap(0.9v) < 0 < gap(1.1v)
    end
    @test crossover_speed(MU_DRY) ≈ 2sqrt(2LANE_WIDTH * MU_DRY * G)
    @test kmh(crossover_speed(MU_WET)) < kmh(crossover_speed(MU_DRY))
    # The slide's numbers: dry crossover at 57 km/h, where both maneuvers need 4w = 14 m.
    v = crossover_speed(MU_DRY)
    @test kmh(v) ≈ 57 atol = 0.5
    @test braking_distance(v; a_x = dry) ≈ 14 atol = 0.05
    @test swerve_distance(v; a_y = dry) ≈ 14 atol = 0.05
end
