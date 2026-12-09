using VehicleSystemsComponents: road_surface, lane_errors

let dir = joinpath(@__DIR__, "..", "assets", "roads")
    grip = road_surface(joinpath(dir, "curve_mu.crg"); default_value = -1.0)
    height = road_surface(joinpath(dir, "curve_z.crg"); elevation = true, default_value = -1.0)
    # Independent continuous-arc reference, evaluated between grid nodes.
    function pose(s)
        x, y, h = 0.0, 0.0, 0.0
        for (len, k) in ((400, 0), (120, 1/247), (240, -1/247), (120, 1/247), (520, 0))
            d = clamp(s, 0, len)
            if iszero(k)
                x += d*cos(h)
                y += d*sin(h)
            else
                x += (sin(h+k*d)-sin(h))/k
                y += (cos(h)-cos(h+k*d))/k
            end
            h += k*d
            s -= d
        end
        return x, y, h
    end
    for s in (201, 485, 679, 831, 1251), d in (-3.0, 0.0, 3.0)
        x, y, h = pose(s)
        x -= d*sin(h)
        y += d*cos(h)
        @testset "Curve grip and height at s=$s, offset=$d" begin
            @test grip(x,y) ≈ 1 atol=1e-12
            @test height(x,y) ≈ 0 atol=1e-12
        end
        @testset "Lane errors at s=$s, offset=$d" begin
            for e in (-0.13, 0.13), L in (0, 12)
                ψ = h + e + 2π
                args = (grip, x-L*cos(ψ), y-L*sin(ψ), ψ)
                offset, error = L == 0 ? lane_errors(args...) : lane_errors(args..., L)
                @test offset ≈ d atol=0.001
                @test error ≈ e atol=1e-5
            end
        end
    end
end
