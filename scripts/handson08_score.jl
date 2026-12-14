module PracticalScore
using Markdown
include("handson08.jl")
include("handson08_lane.jl")

struct Row
    test::String
    metric::String
    measured::Union{Real,String}
    limit::String
    pass::Bool
end
const SYMBOLS = Dict(">" => ">", ">=" => "≥", "<=" => "≤", "==" => "=")
# `shown` is the requirement a student reads; `bound` adds the tests' numerical tolerance.
row(test, metric, x, op, bound, shown = bound) =
    Row(test, metric, x, "$(SYMBOLS[string(op)]) $shown", op(x, bound))
function acc_rows(x, case)
    c = acc_checkpoint(x, case)
    id = "ACC $case"
    rows = [row(id,"True gap (m)",c.min_gap,>,0), row(id,"Settled gap error (m)",c.gap_error,<=,2),
            row(id,"Speed minus set (m/s)",c.max_overspeed,<=,1e-5,0)]
    for (name, (lo, hi)) in (("Requested",c.requested), ("Measured",c.measured))
        push!(rows, row(id,"$name minimum (m/s²)",lo,>=,-3.50001,-3.5), row(id,"$name maximum (m/s²)",hi,<=,2.00001,2))
    end
    rows
end
function aeb_rows(x, case)
    c = aeb_checkpoint(x)
    id = "AEB $case"
    rows = [row(id,"True gap (m)",c.min_gap,>,0)]
    if case == :follow
        push!(rows,row(id,"Braking samples",c.brake_samples,==,0),row(id,"Warning samples",c.warning_samples,==,0))
    end
    rows
end
function lane_rows(x)
    c = lane_score(x)
    [row("Lane","Peak offset (m)",c.offset,<=,0.5), row("Lane","Steering reversals",c.reversals,<=,12),
     row("Lane","Peak wheel rate (°/s)",c.rate,<=,90), row("Lane","Peak lateral acceleration (m/s²)",c.ay,<=,3),
     row("Lane","Peak lateral jerk (m/s³)",c.jerk,<=,5)]
end

function assess(run, rows, failures, id, trace, score, draw)
    try
        result = run()
        string(result.sol.retcode) == "Success" || error(string(result.sol.retcode))
        x = trace(result)
        batch = score(x)
        append!(rows,batch)
        all(r -> r.pass,batch) || push!(failures,id => (() -> draw(x)))
    catch err
        err isa InterruptException && rethrow()
        push!(rows,Row(id,"Run",sprint(showerror,err),"Success",false))
    end
end

# `controller`, `bench` and `keeper` take a student's own components, such as `MyCar.StarterACC`;
# `nothing` falls back to the library's starter (`student = true`) or reference.
function score_acc(; student=true, tracked=false, acc_transform=identity, controller=nothing)
    rows, failures = Row[], Pair{String,Any}[]
    for case in keys(ACC_RUNS)
        assess(rows, failures, "ACC $case",acc_trace,x -> acc_rows(x,case),acc_follow_plot) do
            acc_run(case; controller,student,tracked,transform=acc_transform)
        end
    end
    (; rows, failures)
end

function score_aeb(; student=true, tracked=false, aeb_transform=identity, controller=nothing, bench=nothing)
    rows, failures = Row[], Pair{String,Any}[]
    for case in (AEB_CASES..., :follow)
        assess(rows, failures, "AEB $case",aeb_trace,x -> aeb_rows(x,case),x -> plot(x.t,[x.gap x.request x.warning];
            layout=(3,1),label=["Gap (m)" "Request (m/s²)" "Warning"],xlabel="Time (s)")) do
            aeb_run(case; bench,controller,student,tracked,transform=aeb_transform)
        end
    end
    (; rows, failures)
end

function score_lane(; student=true, keeper=nothing)
    rows, failures = Row[], Pair{String,Any}[]
    assess(rows, failures, "Lane",lane_trace,lane_rows,x -> plot(x.s,[x.e x.w x.ay];layout=(3,1),
        label=["Offset (m)" "Wheel (°)" "Lateral acceleration (m/s²)"],xlabel="Station (m)")) do
        isnothing(keeper) ? (student ? Lane08.StarterLaneTransient() : lane_run(lane_previews.reference)) :
            lane_run(; controller=keeper)
    end
    (; rows, failures)
end

function score_all(; student=true, tracked=false, lane=false, acc_transform=identity, aeb_transform=identity,
                   acc=nothing, aeb=nothing, aeb_bench=nothing, keeper=nothing)
    rows = Row[]
    failures = Pair{String,Any}[]
    function collect_step(step)
        append!(rows, step.rows)
        append!(failures, step.failures)
    end
    seconds = @elapsed begin
        collect_step(score_acc(; student, tracked, acc_transform, controller=acc))
        collect_step(score_aeb(; student, tracked, aeb_transform, controller=aeb, bench=aeb_bench))
        lane && collect_step(score_lane(; student, keeper))
    end
    (; rows, failures, seconds)
end

"The scorecard of `score_all` as a table: one row per check, its limit and pass or fail."
scorecard(result) = Markdown.MD(Markdown.Table(vcat([["Run", "Metric", "Measured", "Limit", "Result"]],
    [[r.test, r.metric, string(r.measured isa Real ? round(r.measured; sigdigits=6) : r.measured), r.limit,
      r.pass ? "✓" : "✗"] for r in result.rows]), [:l, :l, :r, :r, :c]))
end
