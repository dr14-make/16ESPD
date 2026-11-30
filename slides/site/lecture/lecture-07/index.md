---
title: Lecture 7 — track the car in front with radar and camera
---

[← Vehicle Systems & Components](../../index.html) · [Lecture deck →](../../lecture-07/index.html){target="_self"}

# Lecture 7: track the car in front with radar and camera

Written for Dyad Studio 3.5.1.

**What you do.** A radar tells the car how far away the car in front is, twenty times a second,
and every answer is a little wrong. A camera sees the same car thirty times a second, but measures
no distance at all: you write the two equations that turn its pixel into a range, and find out how
fast that range gets worse with distance. Then you wire both sensors into a tracker you are given
and watch it decide, sample by sample, which one to trust. You add the radar's Doppler speed, then
blind the camera for two and a half seconds and watch the tracker's uncertainty grow and recover.
Lecture 8's adaptive cruise control reads this tracker's output.

| Step | What you do | Time |
| --- | --- | --- |
| [0 · Setup](#step-0) | clone the course repository at its tag, compile, start the Julia REPL | 10 min |
| [1 · Radar against the true gap](#step-1) | run the scene, plot the radar against the truth, change the seed | 10 min |
| [2 · Camera projection and range](#step-2) | write the camera's projection and its inverse; plot both sensors' errors against the gap | 20 min |
| [3 · Fuse the camera](#step-3) | wire the camera into the given tracker; plot both gains against the gap | 20 min |
| [4 · Radar Doppler](#step-4) | wire the radar's range rate; watch the camera's gain collapse | 15 min |
| [5 · Camera dropout](#step-5) | set a dropout window; plot the tracker's uncertainty | 15 min |
| [6a · Lidar](#step-6a) (extension) | wire a third sensor into the tracker | 10 min |
| [6b · Write the filter](#step-6b) (extension) | write the predict step and the Kalman update yourself | 30 min |

Steps 0–5 fill the 90 minutes. Steps 6a and 6b are for whoever finishes early, or for home.

**The scene.** Every step uses `Lecture7.LeadCarScene`: a straight road, your car at a constant
15 m/s, and a lead car that starts 64 m ahead at the same speed. The lead car brakes at 1.5 m/s²
from 2 s, accelerates from 8 s, cruises from 20 s and brakes again from 24 s. The gap closes to
10 m at 14 s and opens to 100 m at 30 s. Your car does not react: there is no cruise control yet,
that is Lecture 8. The scene outputs the true `gap` and its rate `gap_rate`, which is negative
while the gap closes.

**The sensors.** Each samples on its own clock, adds seeded Gaussian noise, and outputs the same
three bookkeeping ports: `range`, `sample_time` (when the sample was taken) and `valid` (1 for a
usable sample, 0 for a missing one).

| Sensor | Rate | Measures | Noise |
| --- | --- | --- | --- |
| `Lecture7.RadarSensor` | 20 Hz | `range`, and `range_rate` from Doppler | σ<sub>r</sub> = 0.4 m, σ<sub>v</sub> = 0.1 m/s |
| `Lecture7.CameraSensor` | 30 Hz | `pixel_row` of the lead car's wheels below the horizon; `range` from it | 1 px |
| `Lecture7.LidarSensor` | 10 Hz | `range` | 0.05 m |

**The trackers.** The trackers are given, in `Lecture7`: `RadarTracker` (radar range only),
`RadarCameraTracker` (adds the camera), `RadarCameraRangeRateTracker` (adds Doppler) and
`RadarCameraLidarTracker` (adds the lidar). Each runs every 10 ms and outputs its belief: `gap`,
`gap_rate` and `p11`, the variance of the gap, which says how sure it is. Each also outputs the
gain of every update it makes, such as `radar_k1` and `camera_k1`: how far that sample pulled the
gap. A gain is zero on ticks without a fresh sample from its sensor.

**Starters.** Each step opens a starter model in `HandsOn07`, each with its analysis (the model's
name followed by `Transient`), so you do not create one:

| Step | Starter | Reference |
| --- | --- | --- |
| 1 | `Step1RadarScene` | `RadarScene` |
| 2 | `Step2CameraScene` | `CameraScene` |
| 3 | `Step3RadarCameraTracking` | `RadarCameraTracking` |
| 4 | `Step4RadarCameraRangeRateTracking` | `RadarCameraRangeRateTracking` |
| 5 | `Step5RadarCameraDropoutTracking` | `RadarCameraDropoutTracking` |
| 6a | `Step6aRadarCameraLidarTracking` | `RadarCameraLidarTracking` |
| 6b | `Step6WriteFilter` | `RadarTracking` |

Your finished starter gives the reference's checkpoint. The starters do not depend on each other:
step 3 uses the library's `Lecture7.CameraSensor`, so you can go on without finishing step 2.

**Working in Studio.**

- Open a model: in COMPONENTS, double-click it (or click it once and press Enter). Double-click a
  block on the canvas to open what is inside it.
- Code view (⇄) shows a block's equations. Step 2 and step 6b are equations, so you work in code
  view. Steps 3, 4 and 6a are wires: in code view, delete the `placeholder = …` line and the
  `connect(placeholder.y, …)` line and type the `connect` lines the step gives. On the canvas
  instead, delete the `placeholder` block and drag each wire from output to input.
- After a code-view edit, close the diagram and reopen it before you touch the canvas again;
  otherwise later canvas edits draw but are not saved.
- Save (Ctrl+S) and wait for compilation to finish before you run.
- Run: with the starter's diagram focused, press ▷ (Run Analysis) and click the step's analysis,
  the second row. Enter on the highlighted first row creates a new analysis instead.
- Each run takes about a minute, most of it compiling. Each run first prints a screenful of
  `WARNING: import of … conflicts with an existing identifier; ignored.` lines; they are harmless.

::: warning Three clocked-model pitfalls

The sensors and the tracker run on clocks, and the compiler is strict about clocks. Three mistakes
cost the most time:

1. **One clock source, one sampler path.** Connecting one `PeriodicClock`'s `y` to two
   `Sampler` paths fails with "two inner output connectors in the same connection set". Fan the
   clock out through a `DiscreteComponents.ClockPropagator` instead; the sensor blocks do this
   inside.
2. **Every clocked equation must read a clocked input.** An equation such as
   `n@clk = n@(clk-1) + 1` that reads nothing on the clock forms its own partition with no clock,
   and the compiler stops with "Found a clock partition that must be discrete … but does not have
   any associated clock". If you see it, an equation you wrote has lost its link to the inputs.
3. **Clocked models run only through a Dyad transient analysis.** Every starter comes with one;
   run that, not a plain simulation from the REPL.

In equations, also give an `initial x@(clk-1) = …` for every value you read one tick back. The
starters already have them.

:::

**Reading results in the REPL.** `solution` always holds the most recent run; keep a run you want
to compare later under its own name, such as `r3 = solution`. Paste this into the REPL once; it
defines the checkpoint measures. Paste code blocks rather than typing them: the REPL closes
brackets for you, and a typed line break submits half a call.

```julia
using DyadInterface: symbolic_container
using Plots
using Statistics: mean
rms(x) = sqrt(mean(abs2, x))
"Each `sensor` sample taken in 2–30 s: the true gap when it was taken, and the range error"
function sensor_errors(r, sensor, period)
    s, m = r.sol, symbolic_container(r)
    held = collect(2.0:period:(30 - period / 2)) .+ period / 2
    taken = s(held, idxs=getproperty(m, sensor).sample_time).u
    gap = s(taken, idxs=m.scene.gap).u
    (gap = gap, error = s(held, idxs=getproperty(m, sensor).range).u .- gap)
end
radar_rms(r) = rms(sensor_errors(r, :radar, 0.05).error)
"The tracker's errors on every 10 ms filter tick in 2–30 s, with the tick and the true gap"
function tracker_errors(r)
    s, m = r.sol, symbolic_container(r)
    t = collect(2.0:0.01:29.99)
    gap = s(t, idxs=m.scene.gap).u
    (t = t, gap = gap, error = s(t .+ 0.005, idxs=m.tracker.gap).u .- gap,
     rate_error = s(t .+ 0.005, idxs=m.tracker.gap_rate).u .- s(t, idxs=m.scene.gap_rate).u)
end
tracker_rms(r) = rms(tracker_errors(r).error)
"A tracker gain on its own update ticks in 2–30 s (the zeros between them dropped)"
function gain_ticks(r, port)
    s, m = r.sol, symbolic_container(r)
    t = collect(2.0:0.01:29.99)
    k = s(t .+ 0.005, idxs=getproperty(m.tracker, port)).u
    on = k .> 0
    (t = t[on], gap = s(t, idxs=m.scene.gap).u[on], k = k[on])
end
"Mean of a gain over its update ticks with the true gap in [lo, hi)"
gain_mean(g, lo, hi) = mean(g.k[lo .<= g.gap .< hi])
```

A sample is held until the next one, so the helpers read each held value half a period after it
was taken and compare it with the truth at the moment it was taken. The tests check every RMS
below to within 1 mm.

## 0 · Setup — 10 min {#step-0}

Start this before the talk ends: the first compile and the first REPL start take several minutes.
Today you edit the starters inside the course repository itself, at the tag
`lecture-07-dyad-3.5-r1`: the Lecture 7 version for Dyad 3.5.

1. In Studio, press F1 › **Git: Clone**, paste `https://github.com/dr14-make/16ESPD`, pick an
   empty folder, and click **Open** when asked. At the trust prompt, choose "Yes, I trust the
   authors".
2. Press F1 › **Git: Create Branch From…**, type `handson-07`, and pick the tag
   `lecture-07-dyad-3.5-r1` from the list.

   From a terminal instead, then open the `16ESPD` folder in Studio and trust it the same way:

   ```sh
   git clone --branch lecture-07-dyad-3.5-r1 https://github.com/dr14-make/16ESPD
   cd 16ESPD && git switch -c handson-07
   ```

3. Open the Dyad sidebar (its icon in the left activity bar). COMPONENTS lists
   `VehicleSystemsComponents`.
4. Press F1 › **Dyad: Compile** and wait until it finishes.
5. Press F1 › **Dyad: Open Julia REPL**. Leave it loading while you start step 1, then paste the
   block above.

To put one starter back as shipped, discard your changes to that file: **Source Control** ›
right-click it › **Discard Changes**, or from a terminal
`git restore dyad/HandsOn07/Step2CameraScene.dyad`.

::: tip Checkpoint 0

COMPONENTS shows `HandsOn07` with the starters `Step1RadarScene`, `Step2CameraScene`,
`Step3RadarCameraTracking`, `Step4RadarCameraRangeRateTracking`,
`Step5RadarCameraDropoutTracking`, `Step6aRadarCameraLidarTracking` and `Step6WriteFilter`, and
`Lecture7` with `LeadCarScene`, `RadarSensor`, `CameraSensor`, `LidarSensor` and the four
trackers. The REPL panel shows a `julia>` prompt.

:::

## 1 · Radar against the true gap — 10 min {#step-1}

Lecture deck: [our radar against the truth](../../lecture-07/index.html#/our-radar){target="_self"}

#### Goal

See what a noisy measurement looks like before you filter it: how far each radar sample misses,
and that the same seed gives the same noise on every run.

#### Given

`HandsOn07 › Step1RadarScene`: the scene's `gap` and `gap_rate` wired to the radar's
`target_range` and `target_range_rate`.

::: info Screenshot placeholder: `step01-scene-canvas.png`

The `Step1RadarScene` diagram as it opens: `scene` on the left, `radar` on the right, two wires.

:::

#### Do this

1. Run `Step1RadarSceneTransient`.
2. Plot four seconds around the closest point, the true gap as a line and the radar samples as
   dots:

   ```julia
   r1 = solution; s, m = r1.sol, symbolic_container(r1)
   tc = 12:0.005:16; tk = 12:0.05:16
   plot(tc, s(tc, idxs=m.scene.gap).u, label="true gap", lw=2, xlabel="time [s]", ylabel="gap [m]")
   scatter!(tk, s(tk .+ 0.025, idxs=m.radar.range).u, label="radar")
   ```

3. Read the spread as a number: `radar_rms(r1)`.
4. Plot the range rate the same way, `m.scene.gap_rate` against `m.radar.range_rate`, over the
   whole run (`tc = 0:0.01:30; tk = 0:0.05:29.95`). Compare its spread with the range's.
5. Open `radar` with Edit Parameters, set `seed` to `2`, save and run again. Read `radar_rms`
   again and plot: the dots move, the spread stays. Set `seed` back to `1`.

::: info Screenshot placeholder: `step01-radar-plot.png`

The plot of step 2 above: the gray-blue true-gap curve dipping to 10 m at 14 s, the radar dots
scattered about it.

:::

::: tip Checkpoint 1

| Run | Radar range RMS error, 2–30 s |
| --- | --- |
| `seed = 1` (as shipped) | **0.406 m** |
| `seed = 2` | about 0.4 m, different dots |

Each sample misses by about σ<sub>r</sub> = 0.4 m, independently of the one before. The range rate
misses by only about 0.1 m/s: the radar measures the closing speed directly, from the Doppler
shift, and well. Two runs with the same seed give the same samples, bit for bit, so your plot
matches your neighbor's.

:::

#### Fell behind?

`HandsOn07.RadarScene` is the same model; run `RadarSceneTransient`.

## 2 · Camera projection and range — 20 min {#step-2}

Lecture deck: [how a camera sees distance](../../lecture-07/index.html#/camera-theory){target="_self"}
· [our camera against the truth](../../lecture-07/index.html#/our-camera){target="_self"}

#### Goal

Write what the camera computes: where the lead car's wheels land in the image, and the range read
back from that pixel. Then see why a camera's range is good near and poor far, while the radar's
is the same everywhere.

#### Given

`HandsOn07 › Step2CameraScene`: the scene, the radar and `camera`, a `Step2Camera`, all wired.
Double-click `camera` to open it: a `front_end` samples the true gap at 30 Hz, `pixel_noise`
draws 1 px of seeded noise per frame, and `core` (`Step2CameraCore`) turns them into the outputs.
`core` has the camera's focal length `f = 1100` px and its height above the road `h = 1.22` m.

As shipped, `core`'s two equations are placeholders: the pixel row is only the noise, and the
range is that row read as meters. Every camera range misses by more than 5 m.

::: info Screenshot placeholder: `step02-camera-canvas.png`

The inside of `camera` (`Step2Camera`): `front_end` and `pixel_noise` on the left feeding `core`,
and `core`'s four outputs `pixel_row`, `range`, `sample_time` and `valid` on the right.

:::

#### Do this

1. Open `Step2CameraScene.dyad` in code view and find `Step2CameraCore`. Replace the two
   equations under the two `# TODO` lines with:

   ```dyad
   pixel_row@clk = f * h / max(target_range@clk, 0.1) + pixel_noise@clk
   range@clk = f * h / max(pixel_row@clk, 1.0)
   ```

   The first is the projection: on a flat road, a car at range d puts its wheels f·h/d pixels
   below the horizon, and the frame adds its noise. The second is the inverse, and it reads the
   **noisy** row, as a real camera must. The `max` terms keep both denominators away from zero.
   The given `valid` equation marks rows at or below 1 px invalid.
2. Save, wait for the compile, and run `Step2CameraSceneTransient`.
3. Plot each sensor's range error against the true gap, each sample once, at the true gap when it
   was taken:

   ```julia
   r2 = solution
   cam = sensor_errors(r2, :camera, 1/30); rad = sensor_errors(r2, :radar, 0.05)
   scatter(cam.gap, cam.error, ms=2, label="camera", xlabel="true gap [m]", ylabel="range error [m]")
   scatter!(rad.gap, rad.error, ms=2, label="radar")
   ```

4. Read both errors near and far:

   ```julia
   near(e) = rms(e.error[e.gap .< 20]); far(e) = rms(e.error[e.gap .> 40])
   (camera = (near(cam), far(cam)), radar = (near(rad), far(rad)))
   ```

::: info Screenshot placeholder: `step02-camera-code.png`

`Step2CameraCore` in code view with the projection and the inverse written in.

:::

::: info Screenshot placeholder: `step02-error-vs-gap.png`

The plot of step 3: the radar's errors a flat band of the same width at every gap; the camera's
errors a tight band below 20 m that fans out to several meters beyond 40 m.

:::

::: tip Checkpoint 2

| Range RMS error | True gap < 20 m | True gap > 40 m |
| --- | ---: | ---: |
| Camera | **0.159 m** | **4.449 m** |
| Radar | 0.383 m | 0.407 m |

Near, the camera beats the radar by more than two to one; far, it is more than ten times worse. A far car's
wheels sit just below the horizon, where one pixel spans many meters: for a fixed pixel noise the
camera's range error grows roughly with the gap squared. The radar's stays about the same at every
gap.

:::

#### Fell behind?

`HandsOn07.CameraScene` is the finished step, with `Lecture7.CameraSensor`; run
`CameraSceneTransient`.

## 3 · Fuse the camera — 20 min {#step-3}

Lecture deck: [a belief, and how sure it is](../../lecture-07/index.html#/belief){target="_self"}
· [the gain is trust](../../lecture-07/index.html#/gain-as-trust){target="_self"}
· [fusion by gain](../../lecture-07/index.html#/fusion-by-gain){target="_self"}

#### Goal

Give the tracker a second sensor and let it decide how much to trust each one. Nobody tells it to
trust the camera near and the radar far: watch it follow from each sensor's noise.

#### Given

`HandsOn07 › Step3RadarCameraTracking`: the scene feeding the radar and `camera`, a
`Lecture7.CameraSensor`, and the radar feeding `tracker`, a `Lecture7.RadarCameraTracker`. The
tracker's three camera inputs, `pixel_row`, `camera_sample_time` and `camera_valid`, are wired to
`placeholder`, which only ever says "no sample". The tracker takes the camera's pixel row rather
than its range, and knows how that row's noise turns into range error at each gap.

Run `Step3RadarCameraTrackingTransient` once as shipped: `camera_k1` is zero throughout and
`tracker_rms(solution)` is **0.226 m**, the radar-only tracker's.

::: info Screenshot placeholder: `step03-starter-canvas.png`

The `Step3RadarCameraTracking` diagram as it opens: `scene` top left, `radar` above `camera` in
the middle, the tall `tracker` on the right with three radar wires in, and `placeholder` wired to
its three camera inputs.

:::

#### Do this

1. Delete the `placeholder` block and its connection, then wire the camera to the tracker:

   ```dyad
   connect(camera.pixel_row, tracker.pixel_row)
   connect(camera.sample_time, tracker.camera_sample_time)
   connect(camera.valid, tracker.camera_valid)
   ```

2. Save and run `Step3RadarCameraTrackingTransient`. Keep the run, `r3 = solution`, and read
   `tracker_rms(r3)`.
3. Run `HandsOn07.RadarTracking` (`RadarTrackingTransient`), the same scene with the radar-only
   `RadarTracker`, and keep it as `r0 = solution`. Compare both below 20 m:

   ```julia
   close_rms(r) = (e = tracker_errors(r); rms(e.error[e.gap .< 20]))
   (radar_only = close_rms(r0), radar_camera = close_rms(r3))
   ```

4. Plot both gains against the true gap, each on its own update ticks:

   ```julia
   cam = gain_ticks(r3, :camera_k1); rad = gain_ticks(r3, :radar_k1)
   scatter(cam.gap, cam.k, ms=2, label="camera k1", xlabel="true gap [m]", ylabel="gap gain")
   scatter!(rad.gap, rad.k, ms=2, label="radar k1")
   ```

5. Read the camera's gain at three ranges:
   `gain_mean(cam, 10, 11), gain_mean(cam, 20, 21), gain_mean(cam, 40, Inf)`.

::: info Screenshot placeholder: `step03-gains-vs-gap.png`

The plot of step 4: the camera's gain high at 10 m and falling toward zero past 40 m, the radar's
gain low near and rising with the gap, the two clouds crossing in the low twenties.

:::

::: tip Checkpoint 3

| Gap RMS error | Overall, 2–30 s | True gap < 20 m |
| --- | ---: | ---: |
| radar only (`RadarTracking`) | 0.226 m | 0.225 m |
| **radar and camera** | **0.183 m** | **0.073 m** |

| True gap | 10–11 m | 20–21 m | > 40 m |
| --- | ---: | ---: | ---: |
| mean camera gap gain | **0.32** | **0.14** | **0.005** |

The camera's and the radar's mean gains cross near **23 m**. Below that the tracker leans on the
camera and the gap error near the car drops to a third; above it the camera's gain fades to almost
nothing, and the radar carries the estimate. The tracker computes each gain from how unsure it is
and how noisy that sensor is at this gap: that is fusion by gain.

:::

#### Fell behind?

`HandsOn07.RadarCameraTracking` is the finished step; run `RadarCameraTrackingTransient`.

## 4 · Radar Doppler — 15 min {#step-4}

Lecture deck: [Doppler changes the trust](../../lecture-07/index.html#/doppler){target="_self"}

#### Goal

Give the tracker the radar's directly measured closing speed and see what it does to the camera's
share.

#### Given

`HandsOn07 › Step4RadarCameraRangeRateTracking`: the step-3 wiring, finished, with the tracker
swapped for `Lecture7.RadarCameraRangeRateTracker`. It has two more inputs, `range_rate` and
`rate_valid`, wired to `placeholder`, which marks Doppler invalid. As shipped, the starter
reproduces step 3.

#### Do this

1. Delete the `placeholder` block and its connection, then wire the radar's range rate and its
   valid flag:

   ```dyad
   connect(radar.range_rate, tracker.range_rate)
   connect(radar.valid, tracker.rate_valid)
   ```

2. Save and run `Step4RadarCameraRangeRateTrackingTransient`; keep it as `r4 = solution`.
3. Compare with step 3 (`r3`; if you no longer have it, run `RadarCameraTrackingTransient` again):

   ```julia
   e3, e4 = tracker_errors(r3), tracker_errors(r4)
   (gap = (rms(e3.error), rms(e4.error)), rate = (rms(e3.rate_error), rms(e4.rate_error)))
   c3, c4 = gain_ticks(r3, :camera_k1), gain_ticks(r4, :camera_k1)
   (gain_mean(c3, 10, 20), gain_mean(c4, 10, 20))
   ```

4. Plot `camera_k1` against the gap for both runs on one plot, as in step 3.
5. Plot how much weight the filter gives Doppler: `g = gain_ticks(r4, :rate_k2)`, then
   `scatter(g.t, g.k, ms=2)`.

::: info Screenshot placeholder: `step04-camera-gain.png`

The plot of step 4: step 3's camera gain falling from about 0.3 at 10 m, and step 4's far below
it at every gap.

:::

::: tip Checkpoint 4

| | Step 3 | **Step 4, with Doppler** |
| --- | ---: | ---: |
| gap RMS error | 0.183 m | **0.040 m** |
| gap-rate RMS error | 0.586 m/s | **0.094 m/s** |
| mean camera gap gain, true gap 10–20 m | 0.257 | **0.042** |

The camera's gain drops about **6.2×**. Once the radar measures the closing speed directly, the
tracker's prediction is so good that a camera sample adds little. That is why radar runs adaptive
cruise control, and it is what a camera-only car gives up (Lecture 9).

:::

#### Fell behind?

`HandsOn07.RadarCameraRangeRateTracking` is the finished step; run
`RadarCameraRangeRateTrackingTransient`.

## 5 · Camera dropout — 15 min {#step-5}

Lecture deck: [when a sensor drops out](../../lecture-07/index.html#/camera-dropout){target="_self"}

#### Goal

Blind the camera where it matters most, at the closest approach, and watch the tracker know that
it knows less.

#### Given

`HandsOn07 › Step5RadarCameraDropoutTracking`: the step-3 model, fully wired, with the
`Lecture7.RadarCameraTracker`. Doppler is left out, so the missing camera updates show clearly in
the tracker's uncertainty; the radar range still updates it throughout. `camera` has a dropout
window, `drop_start` to `drop_stop`, empty as shipped: inside it `valid` is 0.

#### Do this

1. Open `camera` with Edit Parameters and set `drop_start = 12.0` and `drop_stop = 14.5`.
2. Save and run `Step5RadarCameraDropoutTrackingTransient`; keep it as `r5 = solution`.
3. Plot the tracker's own standard deviation, √p11, and the camera's gain against time:

   ```julia
   s, m = r5.sol, symbolic_container(r5); tc = 10:0.005:18
   plot(tc, sqrt.(s(tc, idxs=m.tracker.p11).u), label="√p11", xlabel="time [s]", ylabel="gap σ [m]")
   g = gain_ticks(r5, :camera_k1); w = 10 .<= g.t .< 18
   scatter!(twinx(), g.t[w], g.k[w], ms=2, color=:orange, label="camera k1")
   ```

4. Read σ just before, at the end of, and after the dropout, and the gap error inside it:

   ```julia
   σ(t) = sqrt(s(t, idxs=m.tracker.p11))
   (σ(11.995), σ(14.495), σ(16.505))
   in_window(r) = (e = tracker_errors(r); rms(e.error[12 .<= e.t .< 14.5]))
   (in_window(r5), in_window(r3))
   ```

::: info Screenshot placeholder: `step05-sigma.png`

The plot of step 3: √p11 flat near 0.07 m, climbing through the dropout from 12 to 14.5 s, then
falling back within two seconds; the camera's gain dots stopping at 12 s and resuming at 14.5 s.

:::

::: tip Checkpoint 5

The camera's gain is zero throughout **[12.0, 14.5) s**, while the true gap is about **10–13 m**.

| | Gap σ, √p11 |
| --- | ---: |
| just before the dropout (11.995 s) | **0.071 m** |
| just before it ends (14.495 s) | **0.201 m** |
| the 16.50 s filter tick | **0.073 m** |

| Gap RMS error in [12.0, 14.5) s | |
| --- | ---: |
| step 3, camera on | 0.041 m |
| **dropout** | **0.193 m** |

Without the camera the tracker falls back to the radar alone, and says so: its σ nearly triples,
and its real error follows. When the camera returns, its first samples get a larger gain than
usual, and σ is back down two seconds later. A driver assistance system reads √p11 to decide whether
the belief is good enough to act on.

:::

#### Fell behind?

`HandsOn07.RadarCameraDropoutTracking` is the finished step; run
`RadarCameraDropoutTrackingTransient`.

## 6a · Lidar (extension) — 10 min {#step-6a}

Lecture deck: [the tracker in Dyad](../../lecture-07/index.html#/kalman-in-dyad){target="_self"}

#### Goal

Add a third sensor to the step-4 tracker and see the gain share out again.

#### Given

`HandsOn07 › Step6aRadarCameraLidarTracking`: the scene feeding radar, camera and `lidar`, a
10 Hz `Lecture7.LidarSensor` with 0.05 m noise. The radar (with Doppler and its valid flag) and
the camera already feed `tracker`, a `Lecture7.RadarCameraLidarTracker`. Its three lidar inputs
are wired to `placeholder`; as shipped, the starter reproduces step 4.

#### Do this

1. Delete the `placeholder` block and its connection, then wire the lidar:

   ```dyad
   connect(lidar.range, tracker.lidar_range)
   connect(lidar.sample_time, tracker.lidar_sample_time)
   connect(lidar.valid, tracker.lidar_valid)
   ```

2. Save and run `Step6aRadarCameraLidarTrackingTransient`; keep it as `r6 = solution`.
3. Read `tracker_rms(r6)` and `rms(tracker_errors(r6).rate_error)`, and the lidar's mean gain,
   `mean(gain_ticks(r6, :lidar_k1).k)`. Plot `lidar_k1` on its update ticks as in step 3.

::: info Screenshot placeholder: `step06a-lidar-gain.png`

`lidar_k1` against time on its 10 Hz update ticks, scattered about its mean of 0.14.

:::

::: tip Checkpoint 6a

| | Step 4 | **With lidar** |
| --- | ---: | ---: |
| gap RMS error | 0.0404 m | **0.0212 m** |
| gap-rate RMS error | 0.0942 m/s | about **0.0942 m/s** |

The lidar's mean gain on its update ticks is **0.143**. A sensor eight times more precise than the
radar halves the gap error, but leaves the rate alone: the lidar measures no speed, and Doppler
already sets the rate.

:::

#### Fell behind?

`HandsOn07.RadarCameraLidarTracking` is the finished step; run
`RadarCameraLidarTrackingTransient`.

## 6b · Write the filter (extension) — 30 min {#step-6b}

Lecture deck: [a belief, and how sure it is](../../lecture-07/index.html#/belief){target="_self"}
· [the gain is trust](../../lecture-07/index.html#/gain-as-trust){target="_self"}
· [the belief beats the radar](../../lecture-07/index.html#/tracking-result){target="_self"}

#### Goal

Write the two steps of a Kalman filter for the gap and its rate, the core of every tracker you
wired above, and beat the raw radar with it.

#### Given

`HandsOn07 › Step6WriteFilter`: the scene and the radar from step 1, and `tracker`, a
`Step6Tracker`. Double-click `tracker` to open it:

- `clock` ticks every 10 ms: the filter runs at 100 Hz, the radar at 20 Hz.
- `latest_range`, `latest_time` and `latest_valid` hand the most recent radar sample to the
  filter's clock.
- `predict` (`Step6Predict`) feeds `radar_update` (`Step6RangeUpdate`), whose result goes back
  into `predict`, read one tick later, and out through the holds to `gap`, `gap_rate` and `p11`.

The five wires between the two blocks carry the state: `gap`, `rate`, and the covariance as
`p11`, `p12` and `p22`. As shipped, `predict` only holds the previous estimate, and `radar_update`
uses fixed gains, `k1_fixed = 1` and `k2_fixed = 0`: the estimate jumps to each radar sample and
stays there. Run `Step6WriteFilterTransient` once as shipped: `tracker_rms(solution)` is
**0.430 m**, worse than the radar itself, because the held sample is up to 50 ms old.

::: info Screenshot placeholder: `step06b-tracker-canvas.png`

The inside of `tracker` (`Step6Tracker`): the three `Latest` blocks and the clock at the bottom
left, `predict` and `radar_update` side by side with five wires between them and five back, the
three holds on the right.

:::

#### Do this

1. Open `Step6Predict` in code view. Replace the five equations under
   `# Step 6b: replace these five equations with the predict step.` with:

   ```dyad
   gap@clk = gap_in@(clk-1) + Ts * rate_in@(clk-1)
   rate@clk = rate_in@(clk-1)
   p11@clk = p11_in@(clk-1) + 2 * Ts * p12_in@(clk-1) + Ts^2 * p22_in@(clk-1) + q * Ts^3 / 3
   p12@clk = p12_in@(clk-1) + Ts * p22_in@(clk-1) + q * Ts^2 / 2
   p22@clk = p22_in@(clk-1) + q * Ts
   ```

   `Ts` is the filter tick, taken from the clock, and `q` the process noise, 1 m²/s³. The
   `*_in` inputs are the estimate after the last update, so `@(clk-1)` reads the previous tick.
2. Open `Step6RangeUpdate` in code view. Above `relations`, next to `variable s::Real`, declare
   the innovation variance and the two gains:

   ```dyad
   variable S::Real
   variable k1::Real
   variable k2::Real
   ```

3. Replace the five equations under
   `# Step 6b: replace the fixed gains in these five equations with the Kalman gains.` with:

   ```dyad
   S@clk = p11_in@clk + sigma^2
   k1@clk = s@clk * p11_in@clk / S@clk
   k2@clk = s@clk * p12_in@clk / S@clk
   gap@clk = gap_in@clk + k1@clk * (z@clk - gap_in@clk)
   rate@clk = rate_in@clk + k2@clk * (z@clk - gap_in@clk)
   p11@clk = (1 - k1@clk) * p11_in@clk
   p12@clk = (1 - k1@clk) * p12_in@clk
   p22@clk = p22_in@clk - k2@clk * p12_in@clk
   ```

   The update reads the prediction at the same tick, `@clk`. The gate `s` is given: 1 on a tick
   with a fresh, valid radar sample, 0 otherwise, so on four ticks out of five both gains are 0
   and the prediction passes through.
4. Save, wait for the compile, and run `Step6WriteFilterTransient`.
5. Read `tracker_rms(solution)` and `radar_rms(solution)`, then plot the estimate over the radar:

   ```julia
   r6b = solution; s, m = r6b.sol, symbolic_container(r6b)
   tc = 12:0.002:14; tk = 12:0.05:14
   plot(tc, s(tc, idxs=m.scene.gap).u, label="true gap", lw=2, xlabel="time [s]", ylabel="gap [m]")
   scatter!(tk, s(tk .+ 0.025, idxs=m.radar.range).u, label="radar")
   plot!(tc, s(tc, idxs=m.tracker.gap).u, label="Kalman", lw=2)
   ```

6. Plot the filter's own standard deviation, `sqrt.(s(tc, idxs=m.tracker.p11).u)`, over the same
   two seconds.

If the compile stops with "does not have any associated clock", one of your equations reads no
clocked input: compare it with the block above, character by character.

::: info Screenshot placeholder: `step06b-predict-code.png`

`Step6Predict` in code view with the five predict equations written in.

:::

::: info Screenshot placeholder: `step06b-tracker-plot.png`

The plot of step 5: the true gap, the radar dots and the Kalman estimate close to the curve.

:::

::: tip Checkpoint 6b

| | Gap RMS error, 2–30 s |
| --- | --- |
| radar samples (`radar_rms`) | 0.406 m |
| starter as shipped, the held radar sample | 0.430 m |
| **your Kalman tracker** (`tracker_rms`) | **0.226 m** |
| the filter's own σ, √mean(p11) | 0.193 m |

Your filter matches `Lecture7.RadarTracker`. The estimate misses by about half as much as a single
radar sample. √p11 is a sawtooth: it grows on every 10 ms predict and drops at each radar sample.
The radar's gain `k1` starts near 1 and settles at about 0.21 within a second; that settled value
is the α of an alpha-beta filter.

The real error, 0.226 m, is a little larger than the 0.193 m the filter believes, because the lead
car brakes at 1.5 m/s², harder than `q = 1` expects, and the estimate lags while the gap closes.

The trackers of steps 3–6a are this filter with one more update block per sensor in the chain.

:::

#### Fell behind?

`HandsOn07.RadarTracking` is the finished step, with `Lecture7.RadarTracker`; run
`RadarTrackingTransient`.
