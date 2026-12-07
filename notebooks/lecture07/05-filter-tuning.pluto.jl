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

# ╔═╡ 025eaa46-fb41-41fd-9c2f-1027ef6d8162
begin
    import Pkg
    Pkg.activate(joinpath(@__DIR__, "..", ".."))
    include(joinpath(@__DIR__, "..", "lecture01", "support.jl"))
    using .Lecture01Support
    # The dyad-3.5 kernel ships Plots with the plotly backend and Kaleido, but not GR.
    VehicleSystemsComponents = setup(backend = :plotly)
    using Plots
    using PlutoUI
    include(joinpath(@__DIR__, "filter_tuning.jl"))
    using .FilterTuning
end

# ╔═╡ 90633a6d-226f-4eb3-a3ed-64103db364d4
md"""
# Lecture 7 — Tuning the Kalman filter

The tracker of hands-on step 6b, `RadarTracker`, has two noise settings, and neither comes off
a data sheet:

- **Q**, the process noise. `q` (m²/s³) is how hard the filter expects the gap rate to change:
  over one second its rate guess drifts by about √q m/s. Too small and the filter trusts its
  constant-rate model through a braking lead car and lags; too large and it follows the noise.
- **R**, the sample noise. `sigma_r` (m) is how noisy the filter *believes* the radar is.
  The radar in this scene really has σ = 0.4 m. Claim less and the filter chases every sample;
  claim more and it smooths and lags.

Both sliders rerun the reference analysis `HandsOn07.RadarTrackingTransient` with the new
values. The filter's equations are the Dyad blocks below; this notebook only sets the two
parameters and reads the results.

**Why the radar-only tracker.** With one sensor, Q and R are one number each, and the radar's
true noise is known, so a wrong R is a plain mismatch you can read off the plots. The camera's
R grows with the square of the gap and the fused trackers mix three sensors' gains, which
hides what the two knobs do.
"""

# ╔═╡ a80b09df-bd1d-453b-8b0b-a51939e134be
show_dyad("KalmanPredict")

# ╔═╡ 0a43ae64-ba30-41e3-bead-08127bee3e24
show_dyad("RangeUpdate")

# ╔═╡ d715e969-482f-48d2-b2c9-75e428302d42
md"""
### The rig

The analysis runs once here and compiles the model, about a minute in a fresh session. A slider
move then `remake`s the compiled problem with the new `tracker.q` and `tracker.sigma_r` and
solves it again. The first such solve, the reference run below, takes some 20 s while the
solver specializes; every slider move after it takes a fraction of a second. The result equals a fresh `RadarTrackingTransient` with the two
parameters overridden, which recompiles and takes 12–15 s a run. The radar keeps its seed, so
every run sees the same samples.
"""

# ╔═╡ 1a2104e7-8414-4470-8dd4-352be3758910
rig = TuningRig()

# ╔═╡ 8d886fb0-3e6a-4d65-85ff-059707df21f0
reference = consistency(retune(rig));

# ╔═╡ c782aec6-f3ec-4745-ac07-d38b5646dcc2
md"""
### Experiment

**Process noise** `q` [m²/s³] — the reference is 1.
"""

# ╔═╡ b0a1956e-a8de-4501-8d09-b0cbbb0c1aec
@bind q Slider([0.01, 0.03, 0.1, 0.3, 1.0, 2.0, 4.0, 10.0, 30.0, 100.0]; default = 1.0, show_value = true)

# ╔═╡ 16af255a-46ec-4ba7-b39c-57ab6d7ccd83
md"""
**Sample noise the filter assumes** `sigma_r` [m] — the radar's true σ is 0.4.
"""

# ╔═╡ dde8a53f-8c54-44a0-aed1-ae13e0b9ff5c
@bind sigma_r Slider([0.05, 0.1, 0.2, 0.3, 0.4, 0.6, 0.8, 1.2, 1.6, 2.4]; default = 0.4, show_value = true)

# ╔═╡ a2e8cc33-1724-4900-8be9-13ae5cd9df5c
tuned = consistency(retune(rig; q, sigma_r));

# ╔═╡ fd97f604-2667-4b4d-8eba-41ff81418a66
let
    f(x, d = 3) = round(x; digits = d)
    pct(x) = string(round(Int, 100x), " %")
    Markdown.parse("""
    | over 2–30 s | q = $q, sigma_r = $sigma_r | reference (1, 0.4) | honest filter |
    |---|---|---|---|
    | RMS gap error [m] | $(f(tuned.rms_error)) | $(f(reference.rms_error)) | as small as it gets |
    | RMS σ the filter claims [m] | $(f(tuned.rms_sigma)) | $(f(reference.rms_sigma)) | close to the RMS error |
    | error inside ± 2σ | $(pct(tuned.inside_2sigma)) | $(pct(reference.inside_2sigma)) | about 95 % |
    | mean NIS | $(f(tuned.mean_nis, 2)) | $(f(reference.mean_nis, 2)) | 1 |
    | 1 s NIS means inside the band | $(pct(tuned.windows_inside)) | $(pct(reference.windows_inside)) | about 95 % |
    """)
end

# ╔═╡ b3d0f80a-8f3b-4257-b9ef-937effa1ba8c
md"""
## 1. The belief and its band

The shaded band is ± 2σ, σ = √p11, the belief's own claim of how far off it is. At the closest
approach (14 s) the gap turns from closing to opening; a filter that expects a constant rate
keeps closing past it, and with a small `q` the true gap leaves the band.
"""

# ╔═╡ 138939ed-0273-4f25-ae94-0ab7e00c2cf1
belief_plot(tuned)

# ╔═╡ ac191dd9-6f0d-43ac-a341-9675aa2cb6bd
md"""
## 2. The error against the band

The error is belief − true gap, the gray trace is the reference tuning. While the lead car
brakes (2–8 s) the gap closes ever faster than the filter's constant-rate model expects and the
belief sits above the truth; once it accelerates (8–20 s) the sign flips. That offset is the
**lag**. A larger `q` shrinks it and widens the band; a
smaller `sigma_r` shrinks it too, but lets the radar noise through.
"""

# ╔═╡ b78f4455-02ca-4d05-a751-4dc20d3966d3
error_plot(tuned; reference)

# ╔═╡ 06a98238-5d74-4489-99d7-8c815312fa9d
md"""
## 3. Is the filter honest?

**Top: error / σ.** A filter whose σ is right keeps this inside ± 2 about 95 % of the time.
Mostly outside means the filter is overconfident; hugging zero means it is underconfident.
This needs the true gap, which only a simulation or a reference sensor has.

**Bottom: normalized innovation squared, NIS = ν²/S.** On every radar update the filter
predicts the sample with variance S = p11 + sigma_r²; the innovation ν is how far the sample
landed from the predicted belief.
For an honest filter ν²/S averages to 1, and a 1 s mean of its 20 samples stays inside the red
band 95 % of the time. NIS needs no truth, so it is the check you can run in a car.

**Try:**
- `sigma_r = 0.1`: the filter claims the radar is four times better than it is. NIS sits far
  above the band and the error leaves ± 2σ.
- `sigma_r = 1.6`: the claim is four times too pessimistic. NIS falls below the band, the
  band is wide and the lag grows.
- `q = 0.1` with the true `sigma_r`: the lag pushes the error out of its band in every
  maneuver, and the innovations grow with it: NIS climbs out of the band while the lead car
  brakes or accelerates and drops back while it cruises (20–24 s).
- `q = 4` with the true `sigma_r`: the error is inside ± 2σ about 95 % of the time, the RMS
  error is a little below the reference's, and NIS stays in its band.
"""

# ╔═╡ 8f1c3a52-6b0e-4d41-9a7e-2c5d4e3f1a60
consistency_plot(tuned)

# ╔═╡ Cell order:
# ╟─90633a6d-226f-4eb3-a3ed-64103db364d4
# ╠═025eaa46-fb41-41fd-9c2f-1027ef6d8162
# ╟─a80b09df-bd1d-453b-8b0b-a51939e134be
# ╟─0a43ae64-ba30-41e3-bead-08127bee3e24
# ╟─d715e969-482f-48d2-b2c9-75e428302d42
# ╠═1a2104e7-8414-4470-8dd4-352be3758910
# ╠═8d886fb0-3e6a-4d65-85ff-059707df21f0
# ╟─c782aec6-f3ec-4745-ac07-d38b5646dcc2
# ╟─b0a1956e-a8de-4501-8d09-b0cbbb0c1aec
# ╟─16af255a-46ec-4ba7-b39c-57ab6d7ccd83
# ╟─dde8a53f-8c54-44a0-aed1-ae13e0b9ff5c
# ╠═a2e8cc33-1724-4900-8be9-13ae5cd9df5c
# ╟─fd97f604-2667-4b4d-8eba-41ff81418a66
# ╟─b3d0f80a-8f3b-4257-b9ef-937effa1ba8c
# ╠═138939ed-0273-4f25-ae94-0ab7e00c2cf1
# ╟─ac191dd9-6f0d-43ac-a341-9675aa2cb6bd
# ╠═b78f4455-02ca-4d05-a751-4dc20d3966d3
# ╟─06a98238-5d74-4489-99d7-8c815312fa9d
# ╠═8f1c3a52-6b0e-4d41-9a7e-2c5d4e3f1a60
