# Lecture 8: check your own controllers against the practical's requirements.
#
# Compile your project first, then run this from the Studio REPL in your project folder:
#     include("validate_lecture08.jl")
# It scores whichever of StarterACC, StarterAEBRun and StarterLaneKeeper your project has, prints
# a scorecard for each and a summary at the end. The full run takes several minutes.

import TOML
using VehicleSystemsComponents
include(joinpath(pkgdir(VehicleSystemsComponents), "scripts", "handson08_student.jl"))

# Your project's module is named in the Project.toml next to this file, such as MyCar.
project_name = TOML.parsefile(joinpath(@__DIR__, "Project.toml"))["name"]
project = Base.require(Main, Symbol(project_name))
# Pick up components recompiled since this REPL loaded them.
isdefined(Main, :Revise) && Main.Revise.revise()

checks = [
    "ACC" => (:StarterACC, check_acc),
    "AEB" => (:StarterAEBRun, check_aeb),
    "Lane" => (:StarterLaneKeeper, check_lane),
]

results = Dict{String, Any}()
for (part, (component, check)) in checks
    if isdefined(project, component)
        results[part] = check(getproperty(project, component))
    else
        println("\n$part: $project_name has no $component yet, skipped.")
    end
end

println("\nLecture 8 summary for $project_name")
for (part, (component, _)) in checks
    haskey(results, part) || continue
    rows = results[part].rows
    failed = count(r -> !r.pass, rows)
    verdict = failed == 0 ? "PASS" : "FAIL ($failed of $(length(rows)) checks)"
    println("  ", rpad("$part ($component)", 30), verdict)
end
all_pass = !isempty(results) && all(r -> all(row -> row.pass, r.rows), values(results))
if isempty(results)
    println("Nothing scored: duplicate the starters into $project_name and compile first.")
elseif all_pass
    println("Every scored requirement is met.")
else
    println("Not every requirement is met yet. results[\"ACC\"].failures[1].second() plots the first ",
            "failing ACC run; use \"AEB\" or \"Lane\" for the others.")
end
