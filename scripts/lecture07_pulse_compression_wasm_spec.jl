# Spec for the dyad-wasm skill's build_unit.jl: the pulse-compression bench as a cosim unit.
using VehicleSystemsComponents

const NAME = "pulse_compression"
build_model() = VehicleSystemsComponents.Lecture7.PulseCompressionBench(name = :model)
const INPUTS = ["lfm", "tau", "bandwidth", "range1", "separation", "two_targets", "speed",
    "exaggeration", "sigma"]
const OUTPUTS = ["rx_re", "rx_im", "out_mag", "range_axis"]
