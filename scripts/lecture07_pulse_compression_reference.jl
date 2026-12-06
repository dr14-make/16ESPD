# Native reference for a wasm build of Lecture7.PulseCompressionBench: steps the model the way a
# page would, 10 ms per step, sets the scenario parameters between steps, and writes the outputs
# at every communication point.
#   julia +dyad-3.5.0 --project=. scripts/lecture07_pulse_compression_reference.jl [out.csv]
using VehicleSystemsComponents, DyadInterface, ModelingToolkit
using DyadInterface.SciMLBase: init, step!
using SymbolicIndexingInterface: getsym, setp, parameter_values

const L7 = VehicleSystemsComponents.Lecture7
const STEP = 0.01
const STOP = 20.0

const INPUTS = [:lfm, :tau, :bandwidth, :range1, :separation, :two_targets, :speed, :exaggeration,
    :sigma]
const OUTPUTS = [:rx_re, :rx_im, :out_mag, :range_axis]

# One pulse repetition (400 samples, 4 s) per scene, so each scene draws one full sweep.
function scene(t)
    base = (lfm = 0.0, tau = 40e-9, bandwidth = 300e6, range1 = 18.0, separation = 4.0,
        two_targets = 1.0, speed = 0.0, exaggeration = 0.0, sigma = 1.0)
    t < 4 && return base
    t < 8 && return merge(base, (lfm = 1.0,))
    t < 12 && return merge(base, (lfm = 1.0, sigma = 3.0))
    t < 16 && return merge(base, (lfm = 1.0, sigma = 0.0, speed = -30.0, exaggeration = 3.5))
    return merge(base, (tau = 10e-9,))
end

out = isempty(ARGS) ?
      joinpath(@__DIR__, "..", "docs", "research_notes", "data", "lecture07_pulse_compression_reference.csv") :
      ARGS[1]
mkpath(dirname(out))

# The clock ticks only inside the problem's tspan, so it must cover the scripted run.
spec = L7.PulseCompressionTransient__Spec(stop = STOP + STEP)
t_setup = @elapsed setup = DyadInterface.setup_analysis(spec)
sys = setup.prob.f.sys
setters = Dict(k => setp(setup.prob, getproperty(sys, k)) for k in INPUTS)
getters = [getsym(setup.prob, getproperty(sys, k)) for k in OUTPUTS]

function run(setup)
    integ = init(setup.prob, setup.config.alg; save_everystep = false)
    rows = Vector{Vector{Float64}}()
    n = round(Int, STOP / STEP)
    for i in 0:(n - 1)
        t = i * STEP
        s = scene(t)
        for k in INPUTS
            setters[k](integ, getproperty(s, k))
        end
        # Stepping to the exact tick time; summed steps drift below it and miss the tick.
        step!(integ, (i + 1) * STEP - integ.t, true)
        push!(rows, vcat(integ.t, [getproperty(s, k) for k in INPUTS], [g(integ) for g in getters]))
    end
    return integ, rows
end

t_first = @elapsed integ, rows = run(setup)
t_warm = @elapsed integ, rows = run(setup)
println("retcode $(integ.sol.retcode); setup $(round(t_setup, digits = 1)) s, first run ",
    "$(round(t_first, digits = 2)) s, warm run $(round(t_warm, digits = 3)) s for $STOP s simulated")

open(out, "w") do io
    println(io, join(vcat("time", string.(INPUTS), string.(OUTPUTS)), ","))
    for r in rows
        println(io, join(r, ","))
    end
end
println("wrote $(length(rows)) rows to $out")
