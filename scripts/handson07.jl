# Lecture 7 hands-on: the plots and checkpoint numbers of every step, for the Julia REPL.
#
#     using VehicleSystemsComponents
#     include(joinpath(pkgdir(VehicleSystemsComponents), "scripts", "handson07.jl"))
#
# Every function takes a finished run, such as `r1 = solution` after ▷ or
# `r1 = H07.RadarSceneTransient()`. Errors are RMS over 2–30 s.

using VehicleSystemsComponents
using DyadInterface: symbolic_container
using Plots
using Statistics: mean

const H07 = VehicleSystemsComponents.HandsOn07

"Root mean square: square each value, average the squares, take the square root."
rms(x) = sqrt(mean(abs2, x))

# A sample is held until the next one, so each held value is read half a period after it was taken
# and compared with the truth at the moment it was taken.
"Each `sensor` sample taken in 2–30 s: the true gap when it was taken, and the range error."
function sensor_errors(r, sensor, period)
    s, m = r.sol, symbolic_container(r)
    held = collect(2.0:period:(30 - period / 2)) .+ period / 2
    taken = s(held, idxs = getproperty(m, sensor).sample_time).u
    gap = s(taken, idxs = m.scene.gap).u
    (gap = gap, error = s(held, idxs = getproperty(m, sensor).range).u .- gap)
end

"The radar's range RMS error."
radar_rms(r) = rms(sensor_errors(r, :radar, 0.05).error)

"The tracker's errors on every 10 ms filter tick in 2–30 s, with the tick and the true gap."
function tracker_errors(r)
    s, m = r.sol, symbolic_container(r)
    t = collect(2.0:0.01:29.99)
    gap = s(t, idxs = m.scene.gap).u
    (t = t, gap = gap, error = s(t .+ 0.005, idxs = m.tracker.gap).u .- gap,
     rate_error = s(t .+ 0.005, idxs = m.tracker.gap_rate).u .- s(t, idxs = m.scene.gap_rate).u)
end

"The tracker's gap RMS error."
tracker_rms(r) = rms(tracker_errors(r).error)

"A tracker gain on its own update ticks in 2–30 s, the zeros between them dropped."
function gain_ticks(r, port)
    s, m = r.sol, symbolic_container(r)
    t = collect(2.0:0.01:29.99)
    k = s(t .+ 0.005, idxs = getproperty(m.tracker, port)).u
    on = k .> 0
    (t = t[on], gap = s(t, idxs = m.scene.gap).u[on], k = k[on])
end

"Mean of a gain over its update ticks with the true gap in [lo, hi)."
gain_mean(g, lo, hi) = mean(g.k[lo .<= g.gap .< hi])

# Step 1

"Step 1: the true gap and the radar samples, 12–16 s."
function radar_plot(r)
    s, m = r.sol, symbolic_container(r)
    tc, tk = 12:0.005:16, 12:0.05:16
    plot(tc, s(tc, idxs = m.scene.gap).u, label = "true gap", lw = 2, xlabel = "time [s]",
        ylabel = "gap [m]")
    scatter!(tk, s(tk .+ 0.025, idxs = m.radar.range).u, label = "radar")
end

"Step 1: the true gap rate and the radar's Doppler samples, 12–16 s."
function radar_rate_plot(r)
    s, m = r.sol, symbolic_container(r)
    tc, tk = 12:0.005:16, 12:0.05:16
    plot(tc, s(tc, idxs = m.scene.gap_rate).u, label = "true gap rate", lw = 2,
        xlabel = "time [s]", ylabel = "gap rate [m/s]")
    scatter!(tk, s(tk .+ 0.025, idxs = m.radar.range_rate).u, label = "radar Doppler")
end

"Step 1: the radar's range-rate RMS error."
function radar_rate_rms(r)
    s, m = r.sol, symbolic_container(r)
    held = collect(2.0:0.05:29.95) .+ 0.025
    taken = s(held, idxs = m.radar.sample_time).u
    rms(s(held, idxs = m.radar.range_rate).u .- s(taken, idxs = m.scene.gap_rate).u)
end

# Step 2

"Step 2: each sensor's range error against the true gap when the sample was taken."
function range_error_plot(r)
    cam, rad = sensor_errors(r, :camera, 1 / 30), sensor_errors(r, :radar, 0.05)
    scatter(cam.gap, cam.error, ms = 2, label = "camera", xlabel = "true gap [m]",
        ylabel = "range error [m]")
    scatter!(rad.gap, rad.error, ms = 2, label = "radar")
end

"Step 2: each sensor's range RMS error with the true gap below 20 m and above 40 m."
function near_far(r)
    near(e) = rms(e.error[e.gap .< 20])
    far(e) = rms(e.error[e.gap .> 40])
    cam, rad = sensor_errors(r, :camera, 1 / 30), sensor_errors(r, :radar, 0.05)
    (camera = (near = near(cam), far = far(cam)), radar = (near = near(rad), far = far(rad)))
end

# Step 3

"Step 3: the tracker's gap RMS error with the true gap below 20 m."
close_rms(r) = (e = tracker_errors(r); rms(e.error[e.gap .< 20]))

"Step 3: the camera's and the radar's gap gain against the true gap."
function gains_plot(r)
    cam, rad = gain_ticks(r, :camera_k1), gain_ticks(r, :radar_k1)
    scatter(cam.gap, cam.k, ms = 2, label = "camera k1", xlabel = "true gap [m]",
        ylabel = "gap gain")
    scatter!(rad.gap, rad.k, ms = 2, label = "radar k1")
end

"Step 3: the camera's mean gap gain at 10–11 m, 20–21 m and beyond 40 m."
function camera_gains(r)
    cam = gain_ticks(r, :camera_k1)
    (at_10m = gain_mean(cam, 10, 11), at_20m = gain_mean(cam, 20, 21),
     beyond_40m = gain_mean(cam, 40, Inf))
end

"Step 3: both mean gains in 1 m bins from 20 m to 26 m, to find where they cross."
function gain_crossing(r)
    cam, rad = gain_ticks(r, :camera_k1), gain_ticks(r, :radar_k1)
    [(gap = lo, camera = gain_mean(cam, lo, lo + 1), radar = gain_mean(rad, lo, lo + 1))
     for lo in 20:25]
end

# Step 4

"Step 4: gap and rate RMS errors, and the mean camera gain at 10–20 m, without and with Doppler."
function doppler_numbers(r3, r4)
    e3, e4 = tracker_errors(r3), tracker_errors(r4)
    c3, c4 = gain_ticks(r3, :camera_k1), gain_ticks(r4, :camera_k1)
    (gap = (rms(e3.error), rms(e4.error)), rate = (rms(e3.rate_error), rms(e4.rate_error)),
     camera_gain = (gain_mean(c3, 10, 20), gain_mean(c4, 10, 20)))
end

"Step 4: the camera's gap gain against the true gap, without and with Doppler."
function camera_gain_plot(r3, r4)
    c3, c4 = gain_ticks(r3, :camera_k1), gain_ticks(r4, :camera_k1)
    scatter(c3.gap, c3.k, ms = 2, label = "step 3", xlabel = "true gap [m]",
        ylabel = "camera gap gain")
    scatter!(c4.gap, c4.k, ms = 2, label = "step 4, with Doppler")
end

"Step 4: the Doppler rate gain on the radar's update ticks."
function rate_gain_plot(r)
    g = gain_ticks(r, :rate_k2)
    scatter(g.t, g.k, ms = 2, label = "rate k2", xlabel = "time [s]",
        ylabel = "Doppler rate gain")
end

# Step 5

"Step 5: the tracker's σ, √p11, above the camera's gain, 10–18 s."
function dropout_plot(r)
    s, m = r.sol, symbolic_container(r)
    tc = 10:0.005:18
    g = gain_ticks(r, :camera_k1)
    w = 10 .<= g.t .< 18
    p1 = plot(tc, sqrt.(s(tc, idxs = m.tracker.p11).u), legend = false, title = "√p11",
        ylabel = "gap σ [m]")
    p2 = scatter(g.t[w], g.k[w], ms = 2, legend = false, title = "camera k1",
        xlabel = "time [s]", ylabel = "gain")
    plot(p1, p2; layout = (2, 1))
end

"Step 5: the tracker's σ just before, at the end of, and two seconds after the dropout."
function dropout_sigmas(r)
    s, m = r.sol, symbolic_container(r)
    σ(t) = sqrt(s(t, idxs = m.tracker.p11))
    (before = σ(11.995), at_end = σ(14.495), after = σ(16.505))
end

"Step 5: the tracker's gap RMS error inside the dropout window, 12–14.5 s."
in_window(r) = (e = tracker_errors(r); rms(e.error[12 .<= e.t .< 14.5]))

# Step 6a

"Step 6a: gap and rate RMS errors, and the lidar's mean gain on its update ticks."
lidar_numbers(r) = (gap = tracker_rms(r), rate = rms(tracker_errors(r).rate_error),
    lidar_gain = mean(gain_ticks(r, :lidar_k1).k))

"Step 6a: the lidar's gap gain on its update ticks."
function lidar_gain_plot(r)
    g = gain_ticks(r, :lidar_k1)
    scatter(g.t, g.k, ms = 2, label = "lidar k1", xlabel = "time [s]",
        ylabel = "lidar gap gain")
end

# Step 6b

# Step6WriteFilter holds the estimate in `hold_gap` and `hold_p11`; the reference RadarTracking
# outputs it from `tracker`.
function estimate(r)
    m = symbolic_container(r)
    hasproperty(m, :hold_gap) ? (gap = m.hold_gap.y, p11 = m.hold_p11.y) :
        (gap = m.tracker.gap, p11 = m.tracker.p11)
end

"Step 6b: the filter's and the radar's gap RMS error, and the filter's own σ, √mean(p11)."
function filter_numbers(r)
    s, m = r.sol, symbolic_container(r)
    est = estimate(r)
    t = collect(2.0:0.01:29.99)
    (filter = rms(s(t .+ 0.005, idxs = est.gap).u .- s(t, idxs = m.scene.gap).u),
     radar = radar_rms(r), sigma = sqrt(mean(s(t .+ 0.005, idxs = est.p11).u)))
end

"Step 6b: the true gap, the radar samples and the filter's estimate, 12–14 s."
function filter_plot(r)
    s, m = r.sol, symbolic_container(r)
    est = estimate(r)
    tc, tk = 12:0.002:14, 12:0.05:14
    plot(tc, s(tc, idxs = m.scene.gap).u, label = "true gap", lw = 2, xlabel = "time [s]",
        ylabel = "gap [m]")
    scatter!(tk, s(tk .+ 0.025, idxs = m.radar.range).u, label = "radar")
    plot!(tc, s(tc, idxs = est.gap).u, label = "Kalman", lw = 2)
end

"Step 6b: the filter's own σ, √p11, 12–14 s."
function filter_sigma_plot(r)
    s = r.sol
    tc = 12:0.002:14
    plot(tc, sqrt.(s(tc, idxs = estimate(r).p11).u), label = "√p11", xlabel = "time [s]",
        ylabel = "gap σ [m]")
end
