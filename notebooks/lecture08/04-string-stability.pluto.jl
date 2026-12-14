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

# ╔═╡ 3fec47a1-8aa6-41af-a4e2-ef000a3463cd
begin
    import Pkg
    Pkg.activate(joinpath(@__DIR__, "..", ".."))
    # The dyad-3.5 kernel ships Plots with the plotly backend and Kaleido, but not GR. Nothing
    # here simulates a Dyad model, so the library itself is not loaded.
    using Plots, PlutoUI
    plotly()
end

# ╔═╡ 14ddec0a-615b-4612-874e-694956aa2d64
begin
    include(joinpath(@__DIR__, "string_stability.jl"))
    using .StringStability
end

# ╔═╡ 91396e3f-2324-4531-a454-43cd378059f3
md"""
# Lecture 8 — String stability

Five cars drive in a column at 90 km/h. Each follower has its own ACC and sees only the car
directly in front: the gap `d` and the gap rate `ḋ`, the lead's speed minus its own. Each asks
for the acceleration of the deck's gap law,

```math
a_\text{req} = k_1\,(d - d_\text{des}) + k_2\,\dot d,
```

and its drive delivers it through a first-order lag `τ`: `τ ȧ = a_req − a`. The cars are point
masses; there is no road load and no braking limit, so nothing but the spacing policy differs
between the two runs.

The leader brakes at 3 m/s² for two seconds, from 90 to 68 km/h, then drives on. Every
follower starts in a steady follow at its desired gap. The code is `string_stability.jl`.
"""

# ╔═╡ e0186baa-1ec5-4a85-8f64-f4b9d32c8882
md"""
### The column

Both runs use the same drive lag and gains, the `Platoon` defaults: τ = 0.5 s, k₁ = 0.2 1/s²,
k₂ = 0.5 1/s, and the practical's d₀ = 2 m, h = 1.8 s. The constant-distance run holds, at every
speed, the gap the default 1.8 s time gap gives at 90 km/h: `d₀ + h·v₀` = 47 m. It stays at 47 m
when the slider moves.
"""

# ╔═╡ ab3de122-268f-47f5-bf5c-dfb19485006e
base = Platoon()

# ╔═╡ 660477af-601b-4d35-a0cf-0b18ee9422c9
distance_platoon = constant_distance(base)

# ╔═╡ 06cdbecc-4419-4e0a-a950-a74f8f78e867
md"""
## 1. Constant distance: `d_des = d₀`

The second car's drive lags, so it loses gap while the leader brakes. To win the gap back it keeps
braking after the leader has stopped braking, and drops to 60 km/h while the leader holds 68. The
third car sees that longer, deeper slowdown and slows longer and deeper still, and so on down the
column.
"""

# ╔═╡ bb25ff03-c955-4a5d-8db5-0e992c6d07c1
distance_run = simulate(distance_platoon);

# ╔═╡ 14a54951-a297-4285-b5ac-93a447b625f3
column_figure(distance_run; size = (900, 700))

# ╔═╡ c434dc9f-28d1-442f-b7dd-627f681a165f
md"""
## 2. Constant time gap: `d_des = d₀ + h·v`

**Time gap** `h` [s] — the practical asks for 1.8. Pull it down and watch the column turn. The
slider stops at 0.5 s: below that the cars in this run collide.
"""

# ╔═╡ 4dea547d-530d-48aa-91a4-1315a570b258
@bind h Slider(0.5:0.1:3.0; default = 1.8, show_value = true)

# ╔═╡ 31cb3228-9a7b-42a1-a7c8-7a106ecf36f4
time_gap = Platoon(; tau = base.tau, k1 = base.k1, k2 = base.k2, h, d0 = base.d0, v0 = base.v0,
    length = base.length)

# ╔═╡ 5a0e6f43-0b2a-4a8e-9a3c-7d1f2b9e4c61
gap_run = simulate(time_gap);

# ╔═╡ 7c2d9b15-3e4f-4f6a-8b1d-2e5a6c7f8d92
column_figure(gap_run; size = (900, 700))

# ╔═╡ 9e4f1a27-5b6c-4d8e-a0f3-4a7b8c9d0e13
let
    f(x) = round(x; digits = 2)
    row(name, run) = "| $name | " * join(f.(peak_errors(run)), " | ") *
                     " | $(f(amplification(run))) | $(round(string_gain(run.platoon); digits = 3)) |"
    Markdown.parse("""
    | peak gap error [m] | car 2 | car 3 | car 4 | car 5 | car 5 / car 2 | max \\|Γ(jω)\\| |
    |---|---:|---:|---:|---:|---:|---:|
    $(row("constant distance", distance_run))
    $(row("time gap h = $h s", gap_run))
    """)
end

# ╔═╡ b1a2c3d4-6e7f-4a8b-9c0d-1e2f3a4b5c6d
md"""
## 3. Why the time gap matters

How much of one car's acceleration reaches the next is the transfer function

```math
\Gamma(s) = \frac{k_2 s + k_1}{\tau s^3 + s^2 + (k_2 + k_1 h)\,s + k_1},
```

the same one that carries a gap error from one follower to the next. The column is string
stable when `|Γ(jω)| ≤ 1` at every frequency. At low frequency that holds when
`k₁h² + 2k₂h ≥ 2`, so with `h = 0` it fails whatever the gains: constant distance amplifies
slow disturbances in every column. With these gains the time gap must be at least
$(round(stable_time_gap(base); digits = 2)) s, and since `k₂ + k₁h ≤ 1/(2τ)` up to
h = $(round((1 / (2base.tau) - base.k2) / base.k1; digits = 1)) s, nothing amplifies at high
frequency either.

A gain just above 1 grows slowly: five cars are too few to show it near the limit. Push the
slider well below the limit to see the error grow down the column.
"""

# ╔═╡ Cell order:
# ╟─91396e3f-2324-4531-a454-43cd378059f3
# ╠═3fec47a1-8aa6-41af-a4e2-ef000a3463cd
# ╠═14ddec0a-615b-4612-874e-694956aa2d64
# ╟─e0186baa-1ec5-4a85-8f64-f4b9d32c8882
# ╠═ab3de122-268f-47f5-bf5c-dfb19485006e
# ╠═660477af-601b-4d35-a0cf-0b18ee9422c9
# ╟─06cdbecc-4419-4e0a-a950-a74f8f78e867
# ╠═bb25ff03-c955-4a5d-8db5-0e992c6d07c1
# ╟─14a54951-a297-4285-b5ac-93a447b625f3
# ╟─c434dc9f-28d1-442f-b7dd-627f681a165f
# ╟─4dea547d-530d-48aa-91a4-1315a570b258
# ╠═31cb3228-9a7b-42a1-a7c8-7a106ecf36f4
# ╠═5a0e6f43-0b2a-4a8e-9a3c-7d1f2b9e4c61
# ╟─7c2d9b15-3e4f-4f6a-8b1d-2e5a6c7f8d92
# ╟─9e4f1a27-5b6c-4d8e-a0f3-4a7b8c9d0e13
# ╟─b1a2c3d4-6e7f-4a8b-9c0d-1e2f3a4b5c6d
