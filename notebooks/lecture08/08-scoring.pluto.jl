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

# ╔═╡ ce1615bf-96c4-460d-b25a-f4c200236c01
begin
    import Pkg
    Pkg.activate(joinpath(@__DIR__, "..", ".."))
    using Revise, PlutoUI, Plots
    plotly()
    include(joinpath(@__DIR__, "..", "..", "scripts", "handson08_score.jl"))
end

# ╔═╡ 0c748057-be5b-416e-8b0e-ea75fb64cdbf
md"""
# Lecture 8 — Score the practical
Choose a target and extras, then press **Run all**. Collision uses true bumper gap, even with the tracker. Compile your edited starter before running.
"""

# ╔═╡ 9a21b330-92e4-434f-bf18-c0f151474212
@bind options PlutoUI.confirm(PlutoUI.combine() do Child
    md"""Target: $(Child(:target, Select(["Student", "Reference"]))) • Tracker: $(Child(:tracked, CheckBox())) • Lane: $(Child(:lane, CheckBox()))"""
end; label="Run all")

# ╔═╡ a8a46d0a-768f-405c-97c2-65901bd66462
result = begin
    options
    Revise.revise()
    PracticalScore.score_all(student=options.target == "Student", tracked=options.tracked, lane=options.lane)
end;

# ╔═╡ 22986a94-6093-4ea3-86d5-ac6ddd9878cc
md"Scenarios and scoring: **$(round(result.seconds; digits=1)) s**."


# ╔═╡ f3cf9d80-233d-485b-a313-57605da15e23
Markdown.MD(Markdown.Table(vcat([["Run", "Metric", "Measured", "Limit", "Result"]],
[[r.test,r.metric,string(r.measured isa Real ? round(r.measured; sigdigits=6) : r.measured),r.limit,r.pass ? "✓" : "✗"] for r in result.rows]), [:l,:l,:r,:r,:c]))

# ╔═╡ accd476d-b828-4b4a-bff5-14aaae61177d
PlutoUI.ExperimentalLayout.vbox([PlutoUI.ExperimentalLayout.vbox([id, draw()]) for (id,draw) in result.failures])

# ╔═╡ Cell order:
# ╠═ce1615bf-96c4-460d-b25a-f4c200236c01
# ╠═0c748057-be5b-416e-8b0e-ea75fb64cdbf
# ╠═9a21b330-92e4-434f-bf18-c0f151474212
# ╠═a8a46d0a-768f-405c-97c2-65901bd66462
# ╠═22986a94-6093-4ea3-86d5-ac6ddd9878cc
# ╠═f3cf9d80-233d-485b-a313-57605da15e23
# ╠═accd476d-b828-4b4a-bff5-14aaae61177d
