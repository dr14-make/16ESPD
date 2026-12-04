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

# ╔═╡ 281f6618-c9db-42bd-95cc-2e108ff61736
md"""
# Lecture 7 — What a camera detector sees

A detector is a neural network that puts a **box**, a **class** and a **score** on every object
it recognizes in a frame. This notebook runs YOLOX-nano, a small open detector (Megvii,
Apache-2.0), on the CPU on a dashcam still, and shows what it hands the tracker: a list of boxes
whose scores are low, jump from one setting to the next, and miss objects outright.

The model (3.7 MB) is downloaded on the first run and checked against a pinned SHA-256. The
notebook brings its own environment, `detection-env/`, so the course library stays light.
"""

# ╔═╡ 1e251c2d-e4a6-4df6-aa8e-1a9290c21069
begin
    import Pkg
    Pkg.activate(joinpath(@__DIR__, "detection-env"))
    Pkg.instantiate()
    # The dyad-3.5 kernel ships Plots with the plotly backend and Kaleido, but not GR.
    using Plots
    import PlotlyBase, PlotlyKaleido
    plotly()
    using PlutoUI
    using ImageCore: N0f8, RGB
    using JpegTurbo: jpeg_decode
    include(joinpath(@__DIR__, "detector.jl"))
    include(joinpath(@__DIR__, "detection_plots.jl"))
    using .Detector, .DetectionPlots
end

# ╔═╡ b10a5613-8b71-436d-baa4-09017997bc88
model = load_detector(:nano)

# ╔═╡ 699d8929-b78c-4c29-8f22-e6056889edf0
md"""
## Frames

One frame for now: a CC0 dashcam still from Interstate 10 in Florida (Wikimedia Commons, source
in `data/lecture07/README.md`), with a flatbed trailer in the right lane. A recorded sequence
goes into `frame_files` unchanged; the slider and the per-frame plot below then step through it.
"""

# ╔═╡ ca174db7-a97d-452f-a574-71330953c1e2
frame_files = [joinpath(@__DIR__, "..", "..", "data", "lecture07", "dashcam_i10_trucks.jpg")]

# ╔═╡ a3763d8b-67f1-4123-b38f-b62f0550ccd6
frames = [jpeg_decode(RGB{N0f8}, f) for f in frame_files]

# ╔═╡ 3ec3c022-1276-46b9-97e2-eadcf8129357
md"""
**Score threshold** (detections below it are dropped):
"""

# ╔═╡ f61fb5e4-d01f-40e3-bc90-1756986a2cb1
@bind conf Slider(0.05:0.05:0.5; default = 0.1, show_value = true)

# ╔═╡ eb69a3cc-d4b3-4be0-af10-0af711da3686
md"""
**Frame:**
"""

# ╔═╡ cf0c7833-2fc9-4fe9-9424-8437588604b1
@bind frame Slider(1:length(frames); default = 1, show_value = true)

# ╔═╡ f1e9da77-ffa4-4480-9ab0-5d508c5965c3
detections = [detect(model, img; conf) for img in frames]

# ╔═╡ 5a009a77-85b1-41d3-a566-57941fcb30eb
boxes_figure = boxes_plot(frames[frame], detections[frame])

# ╔═╡ 9ec4ed62-eeb1-4a66-a5ca-3994ad863666
[(class = d.class, score = round(d.score; digits = 2), box_px = round.(Int, d.box))
 for d in detections[frame]]

# ╔═╡ f3b65f48-0c01-4d9b-a481-e026a30accf3
scores_plot(detections, frame)

# ╔═╡ 68fe1902-105b-487b-b5a4-9eeffb8d471f
frame_ms = let img = frames[frame]
    detect(model, img; conf)
    1000 * sort([(@elapsed detect(model, img; conf)) for _ in 1:10])[5]
end

# ╔═╡ 84a9fda3-4251-414a-bd31-603f47d8a5b8
md"""
The whole pipeline (letterbox, network, decode, non-maximum suppression) takes
**$(round(frame_ms; digits = 1)) ms** a frame on this CPU: a 30 Hz camera leaves 33 ms.

## What the tracker gets

- The trailer is a `truck` at about **0.24**. Move the threshold to 0.25 and it is gone: one
  setting decides whether the object exists. A tracker that has seen it for a second keeps it.
- The parked cars at the left edge are not found at all by nano. The larger YOLOX-s finds one at
  0.49, at about five times the CPU time.
- Nothing in the list says how far away the truck is, or that it is the same truck as in the last
  frame. Distance comes from the box's bottom edge and the flat-ground formula; identity is the
  tracker's job.
"""

# ╔═╡ Cell order:
# ╟─281f6618-c9db-42bd-95cc-2e108ff61736
# ╠═1e251c2d-e4a6-4df6-aa8e-1a9290c21069
# ╠═b10a5613-8b71-436d-baa4-09017997bc88
# ╟─699d8929-b78c-4c29-8f22-e6056889edf0
# ╠═ca174db7-a97d-452f-a574-71330953c1e2
# ╠═a3763d8b-67f1-4123-b38f-b62f0550ccd6
# ╟─3ec3c022-1276-46b9-97e2-eadcf8129357
# ╟─f61fb5e4-d01f-40e3-bc90-1756986a2cb1
# ╟─eb69a3cc-d4b3-4be0-af10-0af711da3686
# ╟─cf0c7833-2fc9-4fe9-9424-8437588604b1
# ╠═f1e9da77-ffa4-4480-9ab0-5d508c5965c3
# ╠═5a009a77-85b1-41d3-a566-57941fcb30eb
# ╠═9ec4ed62-eeb1-4a66-a5ca-3994ad863666
# ╠═f3b65f48-0c01-4d9b-a481-e026a30accf3
# ╠═68fe1902-105b-487b-b5a4-9eeffb8d471f
# ╟─84a9fda3-4251-414a-bd31-603f47d8a5b8
