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

# ╔═╡ d592bb5b-3bc1-5220-ae7b-36e2f8647dd1
begin
    import Pkg
    Pkg.activate(joinpath(@__DIR__, "..", ".."))
    # The dyad-3.5 kernel ships Plots with the plotly backend and Kaleido, but not GR.
    using Plots, PlutoUI, Printf, Random
    plotly()
    include(joinpath(@__DIR__, "radar_chain.jl"))
    include(joinpath(@__DIR__, "lidar_chain.jl"))
    using .RadarChain, .LidarChain
end

# ╔═╡ 960e0ae8-e752-55c7-9393-b417b3ad7d4c
md"""
# Lecture 7 — Radar and lidar, from raw data to objects

Neither sensor hands the car what it measured. A radar chip turns its beat signal into an
**object list**, range and speed per object, before anything leaves the bumper; a lidar's point
cloud becomes boxes on the car's computer. This notebook runs both chains on synthetic data:

1. **radar:** beat signal of four targets → range FFT → Doppler FFT → range–Doppler map → CFAR →
   clustering → object list;
2. **lidar:** a scan of a road with four objects → ground removal → clustering → box fit →
   object list.

Every step is a plain function in `radar_chain.jl` and `lidar_chain.jl` next to this notebook:
raw data in, object list out, so a simulator's samples or a recorded scan can replace the
synthetic input without touching the chain.
"""

# ╔═╡ bc5a2369-c92c-51eb-8ff0-6370abee9df3
md"""
## Radar

### The chirp setting

A long-range front radar at 77 GHz, after TI's example in the deck: every chirp ramps at
10 MHz/µs, the ADC takes 256 complex samples at 10 MHz, and a frame is 256 chirps every 38 µs.
"""

# ╔═╡ e1311d63-5cd5-5665-83ff-081bc3c442d3
let r = RADAR
    md"""
    | | | |
    |---|---|---|
    | range cell | ``c/(2B)`` | $(@sprintf("%.2f", range_resolution(r))) m |
    | largest range | ``N\,c/(2B)`` | $(@sprintf("%.0f", max_range(r))) m |
    | speed cell | ``\lambda/(2 N_c T_c)`` | $(@sprintf("%.2f", speed_resolution(r))) m/s |
    | largest speed | ``\pm\lambda/(4 T_c)`` | ±$(@sprintf("%.1f", max_speed(r))) m/s (±$(@sprintf("%.0f", 3.6max_speed(r))) km/h) |
    | frame time | ``N_c T_c`` | $(@sprintf("%.1f", 1e3 * r.n_chirps * r.t_chirp)) ms |
    """
end

# ╔═╡ 4605d0c8-230a-50f5-b93e-52b608feee5b
md"""
### The scene

The lead car 40 m ahead, closing; a car overtaking it at the same range, pulling away; a
pedestrian at 60 m, a weak reflector; a stopped car at 75 m, which closes at our own 20 m/s.

**Lead car's radial speed** in m/s (negative: closing). Past ±25.6 m/s it folds over to the
other side of the map: the Doppler FFT cannot tell a phase step of more than half a turn per
chirp from a smaller one the other way.
"""

# ╔═╡ 52b0ccff-8d14-58a8-ac52-961b6ed5b5a6
@bind lead_speed Slider(-30.0:0.5:30.0; default = -3.0, show_value = true)

# ╔═╡ 9969f8e9-5aeb-5f11-9d83-dc965c00873b
md"""
**Noise** per ADC sample, relative to a 1 m² reflector's echo at 10 m. Raise it and watch the
pedestrian sink under the CFAR threshold first, then the stopped car far away.
"""

# ╔═╡ b52d0e7f-08f9-5826-a4fa-0e68d8a42fd0
@bind radar_noise Slider(0.1:0.1:4.0; default = 1.0, show_value = true)

# ╔═╡ 85ab2d47-2ad8-5311-8bc8-837a2918db51
begin
    targets = [Target(TARGETS[1].range, lead_speed, TARGETS[1].rcs); TARGETS[2:end]]
    target_names = ["lead car", "overtaking car", "pedestrian", "stopped car"]
    beat = beat_signal(RADAR, targets; noise = radar_noise, rng = MersenneTwister(1))
    radar = radar_objects(RADAR, beat)
    # A target counts as found when an object lies within one cell of it in range and speed.
    function found_by(t, objects)
        any(objects) do o
            abs(o.range - t.range) <= range_resolution(RADAR) &&
                abs(o.speed - t.speed) <= speed_resolution(RADAR)
        end
    end
    found = [found_by(t, radar.objects) for t in targets]
end;

# ╔═╡ 4d28e475-baee-554d-a354-cbc2f172a801
md"""
### The range–Doppler map and CFAR

Left, the map: range across, radial speed up, power in dB as color. Right, one row of it, the
range cut at the pedestrian's speed: the power, and the CFAR threshold that follows the noise
around each cell. A cell is a detection where the power crosses the threshold.
"""

# ╔═╡ f97bf490-0a2b-5f39-ba57-34a0a6dbcb17
begin
    BLUE, VERMILLION, GREEN, GRAY = "#0072B2", "#D55E00", "#009E73", "#555555"
    STYLE = (; grid = true, gridalpha = 0.25, guidefontsize = 16, tickfontsize = 14,
        titlefontsize = 17, left_margin = 10Plots.mm, bottom_margin = 8Plots.mm,
        top_margin = 2Plots.mm, right_margin = 4Plots.mm)
    colored(text, color) = "<span style=\"color:$color\">$text</span>"
end;

# ╔═╡ e9042cfd-2774-5294-b613-7371d1589209
rd_plot = let r = RADAR, rd = radar.rd, det = radar.cfar.detected
    ranges, speeds = range_axis(r), speed_axis(r)
    shown = findall(<=(100), ranges)
    floor_db = 10log10(sum(radar.cfar.threshold) / length(radar.cfar.threshold))
    Z = permutedims(rd.power_db[shown, :])

    a = plot(; xlabel = "range [m]", ylabel = "radial speed [m/s]", xlims = (0, 100),
        ylims = extrema(speeds), legend = false,
        title = "Range–Doppler map: CFAR detections white, $(colored("targets", VERMILLION))")
    heatmap!(a, ranges[shown], speeds, Z; c = :viridis, clims = (floor_db - 25, floor_db + 30),
        colorbar_title = "power [dB]")
    # Plots transposes a heatmap's matrix for a JSON writer that wrote matrices column by
    # column; the JSON 1.x on the dyad-3.5 kernel writes them row by row, so the transpose
    # is undone here or plotly draws the map on its side.
    a.series_list[end][:z] = Plots.Surface(permutedims(Z))
    cells = findall(det[shown, :])
    scatter!(a, ranges[first.(Tuple.(cells))], speeds[last.(Tuple.(cells))]; color = :white,
        markersize = 2.5, markerstrokewidth = 0)
    for (t, name, ok) in zip(targets, target_names, found)
        φ = range(0, 2π; length = 41)
        plot!(a, t.range .+ 3 .* cos.(φ), t.speed .+ 2 .* sin.(φ); color = VERMILLION, lw = 2.5)
        annotate!(a, t.range + 2, t.speed + 2.5,
            text(ok ? name : "$name: missed", 13, ok ? :white : VERMILLION, :left))
    end

    ped = targets[3]
    m = argmin(abs.(speeds .- ped.speed))
    b = plot(; xlabel = "range [m]", ylabel = "power [dB]", xlims = (0, 100), legend = false,
        title = "Range cut at $(@sprintf("%.1f", speeds[m])) m/s: $(colored("power", BLUE)), " *
                "$(colored("CFAR threshold", GRAY))")
    plot!(b, ranges[shown], rd.power_db[shown, m]; color = BLUE, lw = 1.5)
    plot!(b, ranges[shown], 10 .* log10.(radar.cfar.threshold[shown, m]); color = GRAY, lw = 2,
        linestyle = :dash)
    hits = filter(n -> det[n, m], shown)
    scatter!(b, ranges[hits], rd.power_db[hits, m]; color = BLUE, markersize = 6,
        markerstrokewidth = 0)
    vline!(b, [ped.range]; color = VERMILLION, lw = 1.5, linestyle = :dot)
    annotate!(b, ped.range + 1.5, maximum(rd.power_db[shown, m]),
        text(found[3] ? "pedestrian" : "pedestrian: missed", 13, VERMILLION, :left, :top))

    plot(a, b; layout = grid(1, 2; widths = [0.56, 0.44]), size = (1280, 460), STYLE...)
end

# ╔═╡ ddc78f79-e818-5f14-a3c5-9e78196c75ca
md"""
### The object list

What leaves the radar: one line per group of touching detected cells, at its strongest cell.
The range has the Doppler shift's share of the beat tone taken out, a few centimeters at these
speeds.
"""

# ╔═╡ 7feaa9ca-2416-53c7-a344-2e42000a9efa
let
    rows = ["| $(@sprintf("%.2f", o.range)) | $(@sprintf("%.2f", o.speed)) | $(@sprintf("%.1f", o.power_db)) | $(o.cells) |"
            for o in radar.objects]
    truth = ["| $name | $(t.range) | $(t.speed) | $(found[k] ? "found" : "**missed**") |"
             for (k, (t, name)) in enumerate(zip(targets, target_names))]
    Markdown.parse("""
    | range [m] | speed [m/s] | peak [dB] | cells |
    |---:|---:|---:|---:|
    $(join(rows, "\n"))

    | target | true range [m] | true speed [m/s] | |
    |---|---:|---:|---|
    $(join(truth, "\n"))
    """)
end

# ╔═╡ 3ae1b700-1aaa-54a0-8683-9fd26b1a6b2a
md"""
## Lidar

A 64-channel roof lidar at 1.6 m, CARLA's field of view (+5° to −25°, 60 m), one turn in
0.4° steps. The road is flat; on it stand a car ahead in our lane, a car alongside on the left,
a pedestrian at the right curb and a car parked at an angle further on. The points come as CARLA
delivers them: rows of `(x, y, z, intensity)` in the sensor's frame, x forward, y to the right.

**Range noise** of every point, standard deviation in cm.
"""

# ╔═╡ 1a17312f-0d25-5848-8468-59742b8ee9f7
@bind lidar_noise_cm Slider(0:1:10; default = 2, show_value = true)

# ╔═╡ 6ddf464e-e2f5-5ca7-b967-9ec53b61f816
begin
    scan = synthetic_scan(LIDAR, SCENE; noise = lidar_noise_cm / 100, rng = MersenneTwister(1))
    lidar = lidar_objects(scan.points; rng = MersenneTwister(2))
end;

# ╔═╡ 8533a330-0a90-5805-9be6-3d6c75518800
md"""
### Ground removal, clustering, boxes

From above. Left, the scan, colored by height: the road dark, objects bright. Middle, the road removed: RANSAC finds the plane
that most points lie on and drops every point within 15 cm of it; the rest are grouped, two
points sharing a cluster when they are closer than 0.6 m. Right, a box fitted around each
cluster, its edges lined up with the faces the points lie on, beside the true objects, dashed.
The lidar sees only the faces turned toward it: the car ahead is a thin box across its tail.
"""

# ╔═╡ b6bb7043-5f23-5ab5-9724-fe5ac96913e9
lidar_plot = let P = scan.points, ground = lidar.ground
    frame = (; xlims = (-4, 30), ylims = (-9, 9), aspect_ratio = :equal, legend = false,
        xlabel = "x, forward [m]", ylabel = "y, right [m]", yflip = true)
    near = findall(i -> -4 <= P[i, 1] <= 30 && abs(P[i, 2]) <= 9, axes(P, 1))
    palette = [BLUE, VERMILLION, GREEN, "#CC79A7", "#E69F00", "#56B4E9"]

    a = scatter(P[near, 1], P[near, 2]; marker_z = P[near, 3], c = :viridis, clims = (-1.7, -0.3), markersize = 1.2,
        markerstrokewidth = 0, colorbar = false, title = "Scan, $(length(near)) points",
        frame...)
    b = plot(; title = "Road removed, $(length(lidar.clusters)) clusters", frame...)
    c = plot(; title = "Boxes and $(colored("true objects", GRAY))", frame...)
    for (k, (o, idx)) in enumerate(zip(lidar.objects, lidar.clusters))
        color = palette[mod1(k, length(palette))]
        for p in (b, c)
            scatter!(p, P[idx, 1], P[idx, 2]; color, markersize = 1.6, markerstrokewidth = 0)
        end
        plot!(c, box_corners(o)...; color, lw = 2.5)
    end
    for t in SCENE
        plot!(c, box_corners(t)...; color = GRAY, lw = 1.5, linestyle = :dash)
    end
    plot(a, b, c; layout = (1, 3), size = (1280, 340), STYLE..., left_margin = 8Plots.mm,
        top_margin = 0Plots.mm, bottom_margin = 6Plots.mm)
end

# ╔═╡ 6c482cec-e8c4-5bdb-b42b-95df65b3f92c
md"""
### The object list

One line per cluster: the box's center and size in m, its heading, and how many points hold it
up. The ground removal flagged $(count(lidar.ground)) of $(size(scan.points, 1)) points.
"""

# ╔═╡ 4a73b376-7fa7-578a-bc0b-daf05cdaf463
let
    rows = ["| $(@sprintf("%.1f", o.range)) | $(@sprintf("%.2f", o.x)) | $(@sprintf("%.2f", o.y)) | $(@sprintf("%.2f", o.length)) × $(@sprintf("%.2f", o.width)) × $(@sprintf("%.2f", o.height)) | $(@sprintf("%.0f", rad2deg(o.yaw))) | $(o.points) |"
            for o in lidar.objects]
    Markdown.parse("""
    | range [m] | x [m] | y [m] | length × width × height [m] | heading [°] | points |
    |---:|---:|---:|---:|---:|---:|
    $(join(rows, "\n"))
    """)
end

# ╔═╡ 2b0b5104-048e-57f3-abfb-be71e5c80672
md"""
### Try

- Push the lead car's speed past −25.6 m/s: where does it land on the map, and what speed does
  the object list report?
- Raise the radar noise until the pedestrian is missed. Which target goes next, and why that one?
- Raise the lidar noise to 10 cm. Which step suffers first: the ground removal, the clusters or
  the boxes?
"""

# ╔═╡ Cell order:
# ╠═d592bb5b-3bc1-5220-ae7b-36e2f8647dd1
# ╟─960e0ae8-e752-55c7-9393-b417b3ad7d4c
# ╟─bc5a2369-c92c-51eb-8ff0-6370abee9df3
# ╟─e1311d63-5cd5-5665-83ff-081bc3c442d3
# ╟─4605d0c8-230a-50f5-b93e-52b608feee5b
# ╟─52b0ccff-8d14-58a8-ac52-961b6ed5b5a6
# ╟─9969f8e9-5aeb-5f11-9d83-dc965c00873b
# ╟─b52d0e7f-08f9-5826-a4fa-0e68d8a42fd0
# ╠═85ab2d47-2ad8-5311-8bc8-837a2918db51
# ╟─4d28e475-baee-554d-a354-cbc2f172a801
# ╟─f97bf490-0a2b-5f39-ba57-34a0a6dbcb17
# ╠═e9042cfd-2774-5294-b613-7371d1589209
# ╟─ddc78f79-e818-5f14-a3c5-9e78196c75ca
# ╟─7feaa9ca-2416-53c7-a344-2e42000a9efa
# ╟─3ae1b700-1aaa-54a0-8683-9fd26b1a6b2a
# ╟─1a17312f-0d25-5848-8468-59742b8ee9f7
# ╠═6ddf464e-e2f5-5ca7-b967-9ec53b61f816
# ╟─8533a330-0a90-5805-9be6-3d6c75518800
# ╠═b6bb7043-5f23-5ab5-9724-fe5ac96913e9
# ╟─6c482cec-e8c4-5bdb-b42b-95df65b3f92c
# ╟─4a73b376-7fa7-578a-bc0b-daf05cdaf463
# ╟─2b0b5104-048e-57f3-abfb-be71e5c80672
