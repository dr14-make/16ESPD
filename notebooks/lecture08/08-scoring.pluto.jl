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
    import Pkg, TOML
    # The project that holds this file: a student's MyCar when copied there, else the course library.
    project = Base.current_project(@__DIR__)
    Pkg.activate(project)
    using Revise, Plots
    using VehicleSystemsComponents
    # A student project gets PlutoUI through the course library rather than as its own dependency.
    PlutoUI = Base.require(Base.identify_package(Base.PkgId(VehicleSystemsComponents), "PlutoUI"))
    plotly()
    include(joinpath(pkgdir(VehicleSystemsComponents), "scripts", "handson08_score.jl"))
    project_name = TOML.parsefile(project)["name"]
    student_module = project_name == "VehicleSystemsComponents" ? nothing :
                     Base.require(Base.identify_package(project_name))
end

# ╔═╡ 5b0e7a52-3c41-4d8e-9f1a-6a2d1c7e4b90
"The student's own copy named `name`, or `nothing` to score the library's starter instead."
own(name) = !isnothing(student_module) && isdefined(student_module, name) ?
            getproperty(student_module, name) : nothing

# ╔═╡ 0c748057-be5b-416e-8b0e-ea75fb64cdbf
let
    # md"" reads the backticks of a nested string literal as inline code, so build the list outside it.
    found = join([isnothing(own(n)) ? "the library's $n" : "$(project_name).$n" for n in (:StarterACC, :StarterAEBRun, :StarterLaneKeeper)], ", ", " and ")
    md"""
    # Lecture 8 — Score the practical
    Choose a target and extras, then press **Run all**. Collision uses true bumper gap, even with the tracker. Compile your copies before running.

    Project: **$(project_name)**. Student scores $(found).
    """
end

# ╔═╡ 9a21b330-92e4-434f-bf18-c0f151474212
@bind options PlutoUI.confirm(PlutoUI.combine() do Child
    md"""Target: $(Child(:target, PlutoUI.Select(["Student", "Reference"]))) • Tracker: $(Child(:tracked, PlutoUI.CheckBox())) • Lane: $(Child(:lane, PlutoUI.CheckBox()))"""
end; label="Run all")

# ╔═╡ a8a46d0a-768f-405c-97c2-65901bd66462
result = begin
    options
    Revise.revise()
    PracticalScore.score_all(student=options.target == "Student", tracked=options.tracked, lane=options.lane,
        acc=options.target == "Student" ? own(:StarterACC) : nothing,
        aeb_bench=options.target == "Student" ? own(:StarterAEBRun) : nothing,
        keeper=options.target == "Student" ? own(:StarterLaneKeeper) : nothing)
end;

# ╔═╡ 22986a94-6093-4ea3-86d5-ac6ddd9878cc
md"Scenarios and scoring: **$(round(result.seconds; digits=1)) s**."


# ╔═╡ f3cf9d80-233d-485b-a313-57605da15e23
PracticalScore.scorecard(result)

# ╔═╡ accd476d-b828-4b4a-bff5-14aaae61177d
PlutoUI.ExperimentalLayout.vbox([PlutoUI.ExperimentalLayout.vbox([id, draw()]) for (id,draw) in result.failures])

# ╔═╡ Cell order:
# ╠═ce1615bf-96c4-460d-b25a-f4c200236c01
# ╠═5b0e7a52-3c41-4d8e-9f1a-6a2d1c7e4b90
# ╠═0c748057-be5b-416e-8b0e-ea75fb64cdbf
# ╠═9a21b330-92e4-434f-bf18-c0f151474212
# ╠═a8a46d0a-768f-405c-97c2-65901bd66462
# ╠═22986a94-6093-4ea3-86d5-ac6ddd9878cc
# ╠═f3cf9d80-233d-485b-a313-57605da15e23
# ╠═accd476d-b828-4b4a-bff5-14aaae61177d
