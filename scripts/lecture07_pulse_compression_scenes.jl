# Native reference for the wasm module: each scene run from t = 0, as the module runs it, with
# out_mag and range_axis at the middle of every 10 ms tick.
#   julia +dyad-3.5.0 --project=. scripts/lecture07_pulse_compression_scenes.jl [out.json]
using VehicleSystemsComponents, DyadInterface, ModelingToolkit, JSON
using DyadInterface.SciMLBase: solve, remake
using SymbolicIndexingInterface: setp, getsym
const L7 = VehicleSystemsComponents.Lecture7
const STOP = 4.0
base = Dict(:lfm => 0.0, :tau => 40e-9, :bandwidth => 300e6, :range1 => 18.0, :separation => 4.0,
    :two_targets => 1.0, :speed => 0.0, :exaggeration => 0.0, :sigma => 1.0)
scenes = [base, merge(base, Dict(:lfm => 1.0)), merge(base, Dict(:lfm => 1.0, :sigma => 3.0)),
    merge(base, Dict(:lfm => 1.0, :sigma => 0.0, :speed => -30.0, :exaggeration => 3.5)),
    merge(base, Dict(:tau => 10e-9))]
setup = DyadInterface.setup_analysis(L7.PulseCompressionTransient__Spec(stop = STOP + 0.005))
sys = setup.prob.f.sys
ticks = 0.01 .* (1:400) .- 0.005   # mid-interval: the held value of tick k
result = map(scenes) do s
    prob = deepcopy(setup.prob)
    for (k, v) in s
        setp(prob, getproperty(sys, k))(prob, v)
    end
    sol = solve(prob, setup.config.alg)
    Dict("params" => Dict(string(k) => v for (k, v) in s), "retcode" => string(sol.retcode),
        "out_mag" => [sol(t; idxs = sys.out_mag) for t in ticks],
        "range_axis" => [sol(t; idxs = sys.range_axis) for t in ticks])
end
out = isempty(ARGS) ? joinpath(@__DIR__, "..", "docs", "research_notes", "data", "lecture07_pulse_compression_scenes.json") : ARGS[1]
write(out, JSON.json(result))
println([r["retcode"] for r in result])
