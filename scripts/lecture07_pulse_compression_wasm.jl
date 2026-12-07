# Exports Lecture7.PulseCompressionTransient as a WebAssembly module (DyadWasm 0.9, ABI
# wasmcodegen-1). Runs in dyad-lang's export environment, not the Dyad distribution:
#   julia-1.13.2 --project=<export env> scripts/lecture07_pulse_compression_wasm.jl <out dir>
# with this library developed into that environment.
using DyadWasm, WasmCodegen, VehicleSystemsComponents

spec = VehicleSystemsComponents.Lecture7.PulseCompressionTransient__Spec()
out = joinpath(ARGS[1], "pulse_compression.wasm")
mkpath(ARGS[1])
t = @elapsed manifest = DyadWasm.export_wasm(spec, out)
println("built in $(round(t, digits = 1)) s: $(filesize(out)) bytes, initialization ",
    manifest["initialization"], ", params ", join((p["name"] for p in manifest["params"]), ", "))
