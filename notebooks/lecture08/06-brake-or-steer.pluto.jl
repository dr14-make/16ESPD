### A Pluto.jl notebook ###
# v1.0.3

using Markdown
using InteractiveUtils

# This Pluto notebook uses @bind for interactivity. When running this notebook outside of Pluto, the following 'mock version' of @bind gives bound variables a default value (instead of an error).
macro bind(def, element)
    #! format: off
    return quote
        local iv = try Base.loaded_modules[Base.PkgId(Base.UUID("6e696c72-6542-2067-7265-42206c756150"), "AbstractPlutoDingetjes")].Bonds.initial_value catch; b -> missing; end
        local el = $(esc(element))
        global $(esc(def)) = Core.applicable(Base.get, el) ? Base.get(el) : iv(el)
        el
    end
    #! format: on
end

# ╔═╡ 05fa053f-9764-46a1-8407-73589968bf51
begin
    import Pkg
    Pkg.activate(joinpath(@__DIR__, "..", ".."))
    # The dyad-3.5 kernel ships Plots with the plotly backend and Kaleido, but not GR. Nothing
    # here simulates a Dyad model, so the library itself is not loaded.
    using Plots, PlutoUI, Printf
    plotly()
    default(fontfamily = "sans-serif", background_color = :white)
    include(joinpath(@__DIR__, "brake_or_steer.jl"))
    using .BrakeOrSteer
end

# ╔═╡ a1a574f5-26d3-4d28-963a-b17c653573ed
md"""
# Lecture 8 — Brake or steer

A standing obstacle ahead. The car can stop in front of it, or swerve past it by one lane width
``w``. Braking at a constant deceleration ``a_x``, or swerving at a constant lateral acceleration
``a_y`` and unchanged forward speed, both at the full tire grip ``a_x = a_y = \mu g``:

```math
s_\text{brake} = \frac{v^2}{2\,a_x}, \qquad
s_\text{steer} = v\,\sqrt{\frac{2\,w}{a_y}}, \qquad
v^\ast = 2\,a_x\,\sqrt{\frac{2\,w}{a_y}} = 2\sqrt{2\,w\,\mu\,g}
```

Braking grows with ``v^2``, swerving with ``v``, so above ``v^\ast`` swerving needs less
distance. The formulas are in `brake_or_steer.jl`.

Values: μ = $(MU_DRY) on dry asphalt and $(MU_WET) on wet, this example's assumed friction;
w = $(LANE_WIDTH) m, one motorway lane; g = $(G) m/s². The model
ignores the time to build brake pressure and steering angle.
"""

# ╔═╡ 452ec2ec-3329-41b5-9535-f4b8d4ed260b
md"""
## The figure on the slide

`export_brake_or_steer_figure.jl` writes it to the deck's `06-brake-or-steer` slot.
"""

# ╔═╡ 909fe72e-9a3e-4745-b693-6c1a2df0c264
brake_or_steer_figure = let
    BLUE, VERMILLION = "#0072B2", "#D55E00"
    v = range(0, 150 / 3.6; length = 301)
    p = plot(; xlims = (0, 150), ylims = (0, 180), xlabel = "speed v [km/h]",
        ylabel = "distance to the obstacle [m]",
        title = "μ = $MU_DRY dry, $MU_WET wet;  w = $LANE_WIDTH m;  " *
                "a<sub>x</sub> = a<sub>y</sub> = μg",
        legend = :topleft, grid = true, gridalpha = 0.25, size = (1100, 560),
        left_margin = 6Plots.mm, bottom_margin = 6Plots.mm, guidefontsize = 18,
        tickfontsize = 16, titlefontsize = 19, legendfontsize = 16)
    for (name, μ, color) in (("dry", MU_DRY, BLUE), ("wet", MU_WET, VERMILLION))
        a = μ * G
        plot!(p, kmh.(v), braking_distance.(v; a_x = a); color, lw = 4,
            label = "brake, $name")
        plot!(p, kmh.(v), swerve_distance.(v; a_y = a); color, lw = 4, ls = :dash,
            label = "swerve, $name")
        vx = crossover_speed(μ)
        sx = braking_distance(vx; a_x = a)
        scatter!(p, [kmh(vx)], [sx]; color, markersize = 10, markerstrokewidth = 0, label = "")
        # The crossover distance is 4w whatever μ, so the two labels go on opposite sides.
        right = μ == MU_DRY
        annotate!(p, kmh(vx) + (right ? 1.5 : -1.5), sx + (right ? -4 : 4),
            text(@sprintf("v* = %.0f km/h", kmh(vx)), 18, color, right ? :left : :right,
                right ? :top : :bottom))
    end
    p
end

# ╔═╡ cab18f0d-3724-49fb-99b5-288379b48840
md"""
## Try other grip and lane widths

μ $(@bind μ Slider(0.1:0.05:1.2; default = MU_DRY, show_value = true))
w [m] $(@bind w Slider(1.0:0.25:5.0; default = LANE_WIDTH, show_value = true))
"""

# ╔═╡ f8dd80ab-0de8-4b15-a4f5-0559c15e9c40
let
    a = μ * G
    vx = crossover_speed(μ; w)
    v = range(0, 150 / 3.6; length = 301)
    plot(kmh.(v), braking_distance.(v; a_x = a); lw = 3, label = "brake",
        xlabel = "speed v [km/h]", ylabel = "distance [m]", legend = :topleft,
        title = @sprintf("v* = %.0f km/h", kmh(vx)))
    plot!(kmh.(v), swerve_distance.(v; a_y = a, w); lw = 3, ls = :dash, label = "swerve")
    vline!([kmh(vx)]; color = :gray, ls = :dot, label = "")
end

# ╔═╡ Cell order:
# ╠═05fa053f-9764-46a1-8407-73589968bf51
# ╟─a1a574f5-26d3-4d28-963a-b17c653573ed
# ╟─452ec2ec-3329-41b5-9535-f4b8d4ed260b
# ╟─909fe72e-9a3e-4745-b693-6c1a2df0c264
# ╟─cab18f0d-3724-49fb-99b5-288379b48840
# ╟─f8dd80ab-0de8-4b15-a4f5-0559c15e9c40
