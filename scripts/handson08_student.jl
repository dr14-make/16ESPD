# Lecture 8: check a student's own controllers against the practical's requirements, and copy the
# scoring notebook and a validation script into their project. Every number and limit comes from
# `PracticalScore`.
isdefined(Main, :VehicleSystemsComponents) || @eval using VehicleSystemsComponents
isdefined(@__MODULE__, :VehicleSystemsComponents) || @eval import Main.VehicleSystemsComponents
isdefined(@__MODULE__, :acc_run) || include(joinpath(@__DIR__, "handson08.jl"))
isdefined(@__MODULE__, :lane_run) || include(joinpath(@__DIR__, "handson08_lane.jl"))
isdefined(@__MODULE__, :PracticalScore) || include(joinpath(@__DIR__, "handson08_score.jl"))

component_name(c) = isnothing(c) ? "the library's starter" : "$(parentmodule(c)).$(nameof(c))"

function report_check(title, result)
    failed = count(r -> !r.pass, result.rows)
    println("\n", title)
    display(PracticalScore.scorecard(result))
    if failed == 0
        println("All $(length(result.rows)) checks pass.")
    else
        println("$failed of $(length(result.rows)) checks fail. Plot a failing run with ",
            "`result.failures[1].second()`, where `result` is what this call returned.")
    end
    result
end

"""
    check_acc(controller)

Run the three ACC scenarios with `controller`, such as `MyCar.StarterACC`, print its scorecard and
return `(; rows, failures)` as `PracticalScore.score_acc` does.
"""
check_acc(controller) =
    report_check("ACC: $(component_name(controller))", PracticalScore.score_acc(; controller))

"""
    check_aeb(bench)

Run every AEB case and the follow run on `bench`, such as `MyCar.StarterAEBRun`, print its
scorecard and return `(; rows, failures)` as `PracticalScore.score_aeb` does.
"""
check_aeb(bench) = report_check("AEB: $(component_name(bench))", PracticalScore.score_aeb(; bench))

"""
    check_lane(keeper)

Drive the curved road with `keeper`, such as `MyCar.StarterLaneKeeper`, print its scorecard and
return `(; rows, failures)` as `PracticalScore.score_lane` does.
"""
check_lane(keeper) = report_check("Lane: $(component_name(keeper))", PracticalScore.score_lane(; keeper))

"""
    check_all(; acc, aeb_bench, keeper = nothing, tracked = false)

Score ACC and AEB, and lane keeping when `keeper` is given, in one scorecard; returns the result of
`PracticalScore.score_all`.
"""
function check_all(; acc, aeb_bench, keeper = nothing, tracked = false)
    result = PracticalScore.score_all(; acc, aeb_bench, keeper, tracked, lane = !isnothing(keeper))
    report_check("Lecture 8 practical ($(round(result.seconds; digits = 1)) s)", result)
end

# A package added with Pkg.add lives read-only in the depot and `cp` would carry that mode over,
# leaving a copy Pluto or an editor cannot save; writing the bytes gives a normal file.
function copy_into(src, dir, name, force)
    dest = joinpath(abspath(dir), name)
    !force && ispath(dest) &&
        error("$dest already exists. Pass `force = true` to replace it with a fresh copy.")
    write(dest, read(src))
    dest
end

"""
    get_scoring_notebook(dir = pwd(); force = false)

Copy the Lecture 8 scoring notebook into `dir`, your MyCar folder, and print how to start Pluto.
An existing copy is kept unless `force = true`. Returns the path of the copy.
"""
function get_scoring_notebook(dir = pwd(); force = false)
    src = joinpath(@__DIR__, "..", "notebooks", "lecture08", "08-scoring.pluto.jl")
    dest = copy_into(src, dir, "08-scoring.pluto.jl", force)
    println("Copied the scoring notebook to $dest")
    println("Start Pluto from a fresh REPL (close this one, then F1 › Dyad: Open Julia REPL) in ",
        dirname(dest), ":")
    println("""
        using Pkg; Pkg.activate(temp = true); Pkg.add("Pluto")
        import Pluto; Pluto.run(notebook = "08-scoring.pluto.jl")""")
    dest
end

"""
    get_validation_script(dir = pwd(); force = false)

Write `validate_lecture08.jl` into `dir`, your MyCar folder; run it with
`include("validate_lecture08.jl")`. An existing copy is kept unless `force = true`. Returns its path.
"""
function get_validation_script(dir = pwd(); force = false)
    isfile(joinpath(dir, "Project.toml")) ||
        error("$(abspath(dir)) has no Project.toml. Pass your MyCar folder, or `cd` into it first.")
    src = joinpath(@__DIR__, "templates", "validate_lecture08.jl")
    dest = copy_into(src, dir, "validate_lecture08.jl", force)
    println("Wrote $dest")
    println("Run it from the REPL in $(dirname(dest)) with:  include(\"validate_lecture08.jl\")")
    dest
end
