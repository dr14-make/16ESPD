using ForwardDiff
using VehicleSystemsComponents: road_surface, lane_errors, lane_station, quadratic_basis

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
            # CRG steps are 2 m chords; the independent fixture uses circular arcs.
            @test lane_station(grip, x, y) ≈ s atol=0.002
            for e in (-0.13, 0.13), L in (0, 12)
                ψ = h + e + 2π
                args = (grip, x-L*cos(ψ), y-L*sin(ψ), ψ)
                offset, error = L == 0 ? lane_errors(args...) : lane_errors(args..., L)
                @test offset ≈ d atol=0.001
                @test error ≈ e atol=1e-5
            end
        end
    end
    # The 2 m chord grid smooths the heading where the designed curvature jumps.
    join_heading_atol = 0.0041
    for s in (400, 520, 760, 880)
        x, y, h = pose(s)
        _, error = lane_errors(grip, x, y, h)
        @test abs(error) <= join_heading_atol
    end

    @testset "Projection derivatives at fitted u=$u" for u in (475.5, 572.5, 803.5)
        i, a, b, c, _ = quadratic_basis(grip.u_breaks, u)
        value(coefs) = a*coefs[i] + b*coefs[i+1] + c*coefs[i+2]
        v, h = value(grip.center), value(grip.heading)
        # This fixture's start frame coincides with the world frame.
        for d in (-0.05, 0.0, 0.05)
            x, y = u - d*sin(h), v + d*cos(h)
            for k in 1:3, (dx, dy) in ((1, 0), (0, 1))
                f(t) = k == 3 ? lane_station(grip, x + dx*t, y + dy*t) : lane_errors(grip, x + dx*t, y + dy*t, h)[k]
                δ = 1e-4
                @test ForwardDiff.derivative(f, 0.0) ≈ (f(δ) - f(-δ))/(2δ) atol=1e-8
            end
        end
    end
end
