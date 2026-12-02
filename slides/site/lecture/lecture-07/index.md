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
| [0 · Setup](#step-0) | add the course library to your `MyCar` at its tag, compile, start the Julia REPL | 10 min |
| [1 · Radar against the true gap](#step-1) | run the scene, plot the radar against the truth, change the seed | 15 min |
| [2 · Camera projection and range](#step-2) | write the camera's projection and its inverse; plot both sensors' errors against the gap | 20 min |
| [3 · Fuse the camera](#step-3) | wire the camera into the given tracker; plot both gains against the gap | 15 min |
| [4 · Radar Doppler](#step-4) | wire the radar's range rate; watch the camera's gain collapse | 15 min |
| [5 · Camera dropout](#step-5) | set a dropout window; plot the tracker's uncertainty | 15 min |
| [6a · Lidar](#step-6a) (extension) | wire a third sensor into the tracker | 10 min |
| [6b · Write the filter](#step-6b) (extension) | write the predict step and the Kalman update yourself | 30 min |

Steps 0–5 fill the 90 minutes. Every save compiles for 20–70 s, the first run takes about 3.5
minutes and later ones under 2, so each step has one run, step 1 two; where a step needs a number
from another run, the guide quotes it. Steps 6a and 6b are for
whoever finishes early, or for home.

**The scene.** Every step uses `Perception.LeadCarScene`: a straight road, your car at a constant
15 m/s, and a lead car that starts 64 m ahead at the same speed. The lead car brakes at 1.5 m/s²
from 2 s, accelerates from 8 s, cruises from 20 s and brakes again from 24 s. The gap closes to
10 m at 14 s and opens to 100 m at 30 s. Your car does not react: there is no cruise control yet,
that is Lecture 8. The scene outputs the true `gap` and its rate `gap_rate`, which is negative
while the gap closes.

**The sensors.** Each samples on its own clock, adds seeded Gaussian noise, and outputs the same
three bookkeeping ports: `range`, `sample_time` (when the sample was taken) and `valid` (1 for a
usable sample, 0 for a missing one).

- A **clock** ticks at a fixed rate. A sampled signal changes only on its clock's ticks and holds
  its value in between.
- **Gaussian noise** is a random error around zero. About two thirds of the errors fall within
  ±σ, the **standard deviation**, and the **variance** is σ².
- The noise is pseudo-random. An integer, the **seed**, starts the random-number generator, so the
  same seed replays the same noise. Every run is therefore reproducible: your numbers match the
  checkpoints, and two models can be compared on identical noise.
- **Doppler:** a moving target shifts the frequency of the radar's echo in proportion to its
  speed toward or away from the radar. So the radar measures `range_rate` directly, instead of
  differencing two ranges.

| Sensor | Rate | Measures | Noise σ |
| --- | --- | --- | --- |
| `Perception.RadarSensor` | 20 Hz | `range`, and `range_rate` from Doppler | σ<sub>r</sub> = 0.4 m, σ<sub>v</sub> = 0.1 m/s |
| `Perception.CameraSensor` | 30 Hz | `pixel_row` of the lead car's wheels below the horizon; `range` from it | 1 px |
| `Perception.LidarSensor` | 10 Hz | `range` | 0.05 m |

The camera is level, so the horizon is a fixed image row. `pixel_row` counts the pixels [px] from
the horizon down to the lead car's wheels: the nearer the car, the larger the row.

**The trackers.** The trackers are given, in `Vehicle.Perception`: `RadarTracker` (radar range
only), `RadarCameraTracker` (adds the camera), `RadarCameraRangeRateTracker` (adds Doppler) and
`RadarCameraLidarTracker` (adds the lidar). Each runs every 10 ms and outputs its belief: `gap`,
`gap_rate` and `p11`, the variance of the gap [m²], which says how sure it is. Its square root,
√p11 [m], is the tracker's σ for the gap. The trackers that fuse several sensors also output the
gain of every update they make, such as `radar_k1` and `camera_k1`. A gain is zero on ticks
without a fresh sample from its sensor.

**A gain** is the share of the miss that the tracker accepts. With `camera_k1 = 0.32`, the gap
estimate moves 32 % of the way from its prediction to the camera's sample. A gain near 1 trusts the
sample; a gain near 0 trusts the prediction. The tracker computes it as k1 = p11 / (p11 + R), where
R is the sensor's own variance at that moment. So a noisy sensor, or a tracker that is already
sure, gives a small gain. Gains named `k1` correct the gap, and gains named `k2` correct the rate.

**Starters.** Each step starts from a starter model in the course library's `HandsOn07`. You
duplicate the starter into your own `MyCar`, give the copy an analysis, and work on the copy
(step 0 shows how):

| Step | Starter | Reference |
| --- | --- | --- |
| 1 | `Step1RadarScene` | `RadarScene` |
| 2 | `Step2CameraScene` | `CameraScene` |
| 3 | `Step3RadarCameraTracking` | `RadarCameraTracking` |
| 4 | `Step4RadarCameraRangeRateTracking` | `RadarCameraRangeRateTracking` |
| 5 | `Step5RadarCameraDropoutTracking` | `RadarCameraDropoutTracking` |
| 6a | `Step6aRadarCameraLidarTracking` | `RadarCameraLidarTracking` |
| 6b | `Step6WriteFilter` | `RadarTracking` |

Your finished copy gives the reference's checkpoint. The starters do not depend on each other:
step 3 uses the library's `Perception.CameraSensor`, so you can go on without finishing step 2.

**Working in Studio.**

- Open a model: in COMPONENTS, double-click it (or click it once and press Enter).
- Open what is inside a block on the canvas: right-click it › **Go to definition**. Double-click
  only selects it. The definition replaces the diagram in its preview tab; open the starter from
  COMPONENTS again to go back.
- Change a block's parameters: select it and click **Edit Parameters**, the sliders icon second
  right of **+** in the diagram toolbar. The icon directly right of **+**, **Edit diagram layer**,
  swaps the canvas for an icon editor; click it again to leave.
- Code view (⇄) shows a block's equations. Step 2 and step 6b are equations, so you work in code
  view.
- Steps 3, 4 and 6a are wires, and start by removing `placeholder`. In code view, delete the
  `placeholder = …` line and replace the `connect(placeholder.y, …)` line with the `connect`
  lines the step gives. On the canvas instead, right-click `placeholder` › **Remove**. That
  leaves wires joining the tracker's inputs to each other, drawn as dotted stubs: click one and
  press Delete (its right-click menu offers only "Add label"), and repeat until no dotted line
  remains; a stub joining three inputs takes two deletes. Then drag each wire from output to
  input, and check in code view that no `connect(tracker.…, tracker.…)` line remains.
- After a code-view edit, close the diagram and reopen it before you touch the canvas again;
  otherwise later canvas edits draw but are not saved.
- Save (Ctrl+S) and wait for the compile it starts, 20–70 s, to finish before you run.
- Run: ▷ (Run Analysis) sits at the top right of the editor, next to ⇄. With your copy's diagram
  focused, press it and click your analysis, below **+ Create New Analysis**; Enter on that
  highlighted first row creates a new analysis instead. On the analysis's own tab, ▷ runs it
  directly.
- The first run takes about 3.5 minutes, later ones under 2. Runs and the REPL take turns: while
  a run is going the REPL cannot plot, so finish reading one run before you start the next.
- End every REPL line that assigns a large value with `;`, as the snippets do, or the REPL prints
  the whole solution.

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

In equations, `x@clk` is the value of `x` at the current tick of the clock `clk`, and `x@(clk-1)`
its value one tick earlier. Give an `initial x@(clk-1) = …` for every value you read one tick back,
since the first tick has no tick before it. The starters already have them.

:::

**Reading results in the REPL.** `solution` always holds the most recent run; keep a run you want
to compare later under its own name, such as `r3 = solution`. Paste this into the REPL once; it
defines the checkpoint measures. Paste code blocks rather than typing them: the REPL closes
brackets for you, and a typed line break submits half a call.

```julia
using VehicleSystemsComponents
H07 = VehicleSystemsComponents.HandsOn07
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
was taken and compare it with the truth at the moment it was taken.

Every checkpoint is an **RMS (root mean square) error**: square each error, average the squares,
take the square root. It is a typical miss in meters, and for noise around zero it equals the
noise's σ. The tests check every RMS below to within 1 mm.

## 0 · Setup — 10 min {#step-0}

Start this before the talk ends: adding the library, the first compile and the first REPL start
take several minutes. You work in your own `MyCar`, with the course library as a dependency at the
tag `lecture-07-dyad-3.5-r1`: the Lecture 7 version for Dyad 3.5.

1. Open your `MyCar` folder in Studio. No `MyCar` of your own, or yours does not compile? Fork
   the course's as in [Lecture 3's setup](../lecture-03/#step-00), then come back here.
2. Press F1 › **Dyad: Open Julia REPL** and point `MyCar` at this lecture's library:

   ```julia
   using Pkg
   Pkg.add(url = "https://github.com/dr14-make/16ESPD", rev = "lecture-07-dyad-3.5-r1")
   ```

   Wait until it stops printing; the download takes a few minutes. Then close the REPL tab and
   press F1 › **Dyad: Open Julia REPL** again: the open REPL still has the old library loaded and
   hangs on `using VehicleSystemsComponents`.
3. Press F1 › **Dyad: Compile** and wait until it finishes. A diagram you open before then stays
   blank until the compile ends.
4. Open the Dyad sidebar (its icon in the left activity bar) and check COMPONENTS (checkpoint
   below). Then paste the helper block from **Reading results in the REPL**, the one that starts
   `using VehicleSystemsComponents`, into the REPL.

**Starting a step.** Every step starts this way:

1. In COMPONENTS, open `VehicleSystemsComponents › HandsOn07`, right-click the starter ›
   **Duplicate**. A name box at the top holds the starter's name: press Enter. Studio writes your
   copy, `MyCar.<starter>`, and opens its diagram.
2. The copy comes without an analysis, so make its run: with the copy's diagram focused, press ▷ ›
   **+ Create New Analysis**, pick **LeadCarTransient** under Choose Analysis Type, and name it:
   the box holds `<starter>Analysis`, selected, so type the starter's name with `Transient` added
   over it, such as `Step1RadarSceneTransient`, and press Enter. It runs your copy on the
   lecture's scene. Studio opens the analysis in place of your copy: open the copy again from
   COMPONENTS › `MyCar` before you edit it.
3. Run it: ▷ › your analysis. If ▷ does nothing after you created an analysis, close the
   **Task: Dyad Compile** terminal and press ▷ again.

Steps 2 and 6b first duplicate the block you write as well, and change one line in the starter
copy to use it; those steps say which.

To start a step over, duplicate the starter again under a new name, such as
`Step3RadarCameraTracking2`, and give it an analysis; Studio refuses a name that already exists,
so to reuse the old name, delete your copy first. The library's starters and references stay as
shipped.

The references live in the course library, and ▷ does not run an analysis there from `MyCar`. Run
a reference in the REPL instead, as each step's "Fell behind?" shows, such as
`r3 = H07.RadarCameraTrackingTransient();`, and use that run where a snippet reads `solution`.

To start a fresh REPL, close the REPL tab first: while one is open, **Dyad: Open Julia REPL** only
brings it to the front.

Harmless noise you will see: a compile may end "COMPLETED WITH WARNINGS", with
`invalid-clock-usage` warnings. Studio may also show a red invalid-clock-usage toast, and a
problem badge on your copy of a starter, even one you have not edited. None of these stop a
run.

::: tip Checkpoint 0

COMPONENTS lists your `MyCar` and `VehicleSystemsComponents`. In the library, `HandsOn07` holds
the starters `Step1RadarScene`, `Step2CameraScene`, `Step3RadarCameraTracking`,
`Step4RadarCameraRangeRateTracking`, `Step5RadarCameraDropoutTracking`,
`Step6aRadarCameraLidarTracking` and `Step6WriteFilter`, and the blocks you write in steps 2 and
6b, `Step2CameraCore`, `Step6Predict` and `Step6RangeUpdate`. `Vehicle › Perception` holds
`LeadCarScene`, `RadarSensor`, `CameraSensor`, `LidarSensor` and the four trackers. The REPL
panel shows a `julia>` prompt, and `H07` prints `VehicleSystemsComponents.HandsOn07`.

:::

## 1 · Radar against the true gap — 15 min {#step-1}

Lecture deck: [our radar against the truth](../../lecture-07/index.html#/our-radar){target="_self"}

#### Goal

See what a noisy measurement looks like before you filter it: how far each radar sample misses,
and that the same seed gives the same noise on every run.

#### Given

`HandsOn07 › Step1RadarScene`: the scene's `gap` and `gap_rate` wired to the radar's
`target_range` and `target_range_rate`.

[![The Step1RadarScene diagram as it opens: scene on the left, radar on the right, the gap and gap-rate wires between them.](/lecture/lecture-07/img/step01-scene-canvas.png)](/lecture/lecture-07/img/step01-scene-canvas.png)

#### Do this

Duplicate `Step1RadarScene` into your `MyCar` and create its analysis first (step 0).

1. Run `Step1RadarSceneTransient`.
2. Plot four seconds around the closest point, the true gap as a line and the radar samples as
   dots:

   ```julia
   r1 = solution; s, m = r1.sol, symbolic_container(r1);
   tc = 12:0.005:16; tk = 12:0.05:16;
   plot(tc, s(tc, idxs=m.scene.gap).u, label="true gap", lw=2, xlabel="time [s]", ylabel="gap [m]")
   scatter!(tk, s(tk .+ 0.025, idxs=m.radar.range).u, label="radar")
   ```

3. Read the spread as a number: `radar_rms(r1)`.
4. Plot the range rate over the same four seconds, and read its spread as a number:

   ```julia
   plot(tc, s(tc, idxs=m.scene.gap_rate).u, label="true gap rate", lw=2, xlabel="time [s]", ylabel="gap rate [m/s]")
   scatter!(tk, s(tk .+ 0.025, idxs=m.radar.range_rate).u, label="radar Doppler")
   held = collect(2.0:0.05:29.95) .+ 0.025; taken = s(held, idxs=m.radar.sample_time).u;
   rms(s(held, idxs=m.radar.range_rate).u .- s(taken, idxs=m.scene.gap_rate).u)
   ```

   The true gap rate is a straight line from −3 m/s at 12 s to +3 m/s at 16 s, crossing zero at
   the closest point, 14 s. The Doppler dots sit in a tight band around it, much tighter than the
   range dots around the gap.

5. Select `radar`, click Edit Parameters (the sliders icon second right of **+**), set `seed` to
   `2`, save and run `Step1RadarSceneTransient` again.
6. When the second run ends, paste the item-2 block again, which now keeps the seed-2 run as
   `r1`, and read `radar_rms(r1)`. Compare the new range plot with the seed-1 one, for example the
   dots near 13 s: the dots move, the spread stays. Set `seed` back to `1`.

[![Step 1, item 2: the true gap as a line dipping to 10 m at 14 s, the radar samples scattered about it by about 0.4 m.](/lecture/lecture-07/img/step01-radar-plot.png)](/lecture/lecture-07/img/step01-radar-plot.png)

You should see the true gap dip to 10 m at 14 s, with the radar dots scattered about it by roughly
±0.4 m, a few as far as 0.6 m off.

::: tip Checkpoint 1

| Run | Radar range RMS error, 2–30 s |
| --- | --- |
| `seed = 1` (as shipped) | **0.406 m** |
| `seed = 2` | about 0.4 m, different dots |

Each sample misses by about σ<sub>r</sub> = 0.4 m, independently of the one before. The range rate
misses by only 0.097 m/s (the RMS of item 4): the radar measures the closing speed directly,
from the Doppler shift, and well. Two runs with the same seed give the same samples, bit for bit,
so your plot matches your neighbor's.

:::

#### Fell behind?

`HandsOn07.RadarScene` is the same model. Run it in the REPL, `r1 = H07.RadarSceneTransient();`,
and skip `r1 = solution` in item 2.

## 2 · Camera projection and range — 20 min {#step-2}

Lecture deck: [how a camera sees distance](../../lecture-07/index.html#/camera-theory){target="_self"}
· [our camera against the truth](../../lecture-07/index.html#/our-camera){target="_self"}

#### Goal

Write what the camera computes: where the lead car's wheels land in the image, and the range read
back from that pixel. Then see why a camera's range is good near and poor far, while the radar's
is the same everywhere.

#### Given

`HandsOn07 › Step2CameraScene`: the scene and the radar, and the camera's three blocks, all
wired. `front_end` samples the true gap at 30 Hz, `pixel_noise` draws 1 px of seeded noise per
frame, and `camera` (`Step2CameraCore`) turns them into the outputs. `camera` has the camera's
focal length `f = 1100` px and its height above the road `h = 1.22` m. Its icon labels its inputs
`gap` (the port `target_range`), `t` (`time_in`) and `noise` (`pixel_noise`); its outputs read
`pixel row`, `range`, `sample time` and `valid`, the ports `pixel_row`, `range`, `sample_time` and
`valid`.

As shipped, `Step2CameraCore`'s two equations are placeholders: the pixel row is only the noise,
and the range is that row read as meters. Every camera range misses by more than 5 m.

[![The Step2CameraScene diagram as it opens: scene and radar; front_end, fed from the scene's gap wire, feeding camera; pixel_noise wired into camera's bottom noise input; camera's four outputs on the right, unwired.](/lecture/lecture-07/img/step02-camera-canvas.png)](/lecture/lecture-07/img/step02-camera-canvas.png)

#### Do this

Duplicate twice. The starter's `camera` is the library's `Step2CameraCore`, and Duplicate copies
only the component you pick, so you copy the block you write as well and point the starter at it.

1. In COMPONENTS › `VehicleSystemsComponents` › `HandsOn07`, right-click `Step2CameraCore` ›
   **Duplicate** › Enter. Then duplicate `Step2CameraScene` the same way and create its analysis,
   `Step2CameraSceneTransient` (step 0).
2. In your `Step2CameraScene`, switch to code view (⇄). In the line that starts `camera =`, change
   `VehicleSystemsComponents.HandsOn07.Step2CameraCore(` to `Step2CameraCore(` and leave the rest
   of the line as it is. Save.
3. Open your `Step2CameraCore` (COMPONENTS › `MyCar`) in code view. Replace the two equations
   under the two `# TODO` lines with:

   ```dyad
   pixel_row@clk = f * h / max(target_range@clk, 0.1) + pixel_noise@clk
   range@clk = f * h / max(pixel_row@clk, 1.0)
   ```

   The first is the projection: on a flat road, a car at range d [m] puts its wheels
   f·h/d pixels below the horizon, and the frame adds its noise. Here f [px] is the focal length
   expressed in pixels and h [m] the camera's height, so f·h/d is in pixels. The second is the
   inverse, and it reads the **noisy** row, as a real camera must. The `max` terms keep both
   denominators away from zero.
   The given `valid` equation marks rows at or below 1 px invalid.
4. Save, wait for the compile, and run `Step2CameraSceneTransient`. If the camera still misses by
   more than 5 m everywhere, your starter copy still uses the library's block: check item 2.
5. Plot each sensor's range error against the true gap, each sample once, at the true gap when it
   was taken:

   ```julia
   r2 = solution;
   cam = sensor_errors(r2, :camera, 1/30); rad = sensor_errors(r2, :radar, 0.05);
   scatter(cam.gap, cam.error, ms=2, label="camera", xlabel="true gap [m]", ylabel="range error [m]")
   scatter!(rad.gap, rad.error, ms=2, label="radar")
   ```

6. Read both errors near and far:

   ```julia
   near(e) = rms(e.error[e.gap .< 20]); far(e) = rms(e.error[e.gap .> 40])
   (camera = (near(cam), far(cam)), radar = (near(rad), far(rad)))
   ```

[![Step2CameraCore in code view with the projection and its inverse written in under the two TODO lines.](/lecture/lecture-07/img/step02-camera-code.png)](/lecture/lecture-07/img/step02-camera-code.png)

[![Step 2, item 5: range error against true gap. The radar's errors form a band of the same width at every gap; the camera's are tight below 20 m and fan out with the gap, to about ±7 m by 60 m and ±15 m near 100 m.](/lecture/lecture-07/img/step02-error-vs-gap.png)](/lecture/lecture-07/img/step02-error-vs-gap.png)

You should see the radar's errors as a band of the same width at every gap, and the camera's as a
tight band below 20 m that fans out with the gap: about ±7 m by 60 m and ±15 m near 100 m.

::: tip Checkpoint 2

| Range RMS error | True gap < 20 m | True gap > 40 m |
| --- | ---: | ---: |
| Camera | **0.159 m** | **4.449 m** |
| Radar | 0.383 m | 0.407 m |

Near, the camera beats the radar by more than two to one; far, it is more than ten times worse. A far car's
wheels sit just below the horizon, where one pixel spans many meters. Differentiating
d = f·h / row gives Δd ≈ d² / (f·h) · Δrow: for a fixed pixel noise the camera's range error grows
with the gap squared. With f·h = 1342 px·m, one pixel is 7 cm at 10 m and 1.2 m at 40 m. The
radar's error stays about the same at every gap.

:::

#### Fell behind?

`HandsOn07.CameraScene` is the finished step, with `Perception.CameraSensor`. Run it in the REPL,
`r2 = H07.CameraSceneTransient();`, and skip `r2 = solution` in item 5.

## 3 · Fuse the camera — 15 min {#step-3}

Lecture deck: [a belief, and how sure it is](../../lecture-07/index.html#/belief){target="_self"}
· [the gain is trust](../../lecture-07/index.html#/gain-as-trust){target="_self"}
· [fusion by gain](../../lecture-07/index.html#/fusion-by-gain){target="_self"}

#### Goal

Give the tracker a second sensor and let it decide how much to trust each one. Nobody tells it to
trust the camera near and the radar far: watch it follow from each sensor's noise.

#### Given

`HandsOn07 › Step3RadarCameraTracking`: the scene feeding the radar and `camera`, a
`Perception.CameraSensor`, and the radar feeding `tracker`, a `Perception.RadarCameraTracker`. The
tracker's three camera inputs, `pixel_row`, `camera_sample_time` and `camera_valid`, are wired to
`placeholder`, which only ever says "no sample". The tracker takes the camera's pixel row rather
than its range, and knows how that row's noise turns into range error at each gap: it uses the
camera variance R = (σ<sub>px</sub> · d² / (f·h))², with σ<sub>px</sub> = 1 px. R grows with the
fourth power of the gap, so the camera's gain falls fast with distance. As shipped, `camera_k1`
is zero throughout and the starter scores the radar-only tracker's overall gap RMS error,
**0.226 m**; you need not run it to see that.

The icons use short labels. `camera` has none: its four outputs, top to bottom, are `pixel_row`,
`range`, `sample_time` and `valid`, about 6 px apart at Reset view, so zoom in (magnifier **+**)
before you wire. On `tracker`:

| Label on the icon | Port in code |
| --- | --- |
| radar `range`, `t`, `valid` | `range`, `sample_time`, `valid` |
| camera `row`, `t`, `valid` | `pixel_row`, `camera_sample_time`, `camera_valid` |
| `gap`, `rate`, `p11` | `gap`, `gap_rate`, `p11` |
| `k1 radar`, `k1 cam` | `radar_k1`, `camera_k1` |

[![The Step3RadarCameraTracking diagram as it opens: scene and radar along the top, camera below radar, the tall tracker on the right with the radar's range, sample time and valid wired in, and placeholder wired to its three camera inputs. The radar's range-rate output is unwired.](/lecture/lecture-07/img/step03-starter-canvas.png)](/lecture/lecture-07/img/step03-starter-canvas.png)

#### Do this

Duplicate `Step3RadarCameraTracking` into your `MyCar` and create its analysis first (step 0).

1. Remove `placeholder`: right-click it › **Remove**, then click a dotted stub it leaves between
   the tracker's camera inputs and press Delete, until none is left (two deletes for three
   inputs). Wire the camera to the tracker:

   ```dyad
   connect(camera.pixel_row, tracker.pixel_row)
   connect(camera.sample_time, tracker.camera_sample_time)
   connect(camera.valid, tracker.camera_valid)
   ```

   Check in code view that these three lines are there and that no
   `connect(tracker.…, tracker.…)` line remains, such as
   `connect(tracker.camera_sample_time, tracker.camera_valid, tracker.pixel_row)`.
2. Save and run `Step3RadarCameraTrackingTransient`. Keep the run, `r3 = solution;`, and read
   `tracker_rms(r3)`.
3. Compare the gap error below 20 m with the radar-only tracker's, **0.225 m** (from
   `HandsOn07.RadarTracking`, the same scene with `Perception.RadarTracker`):

   ```julia
   close_rms(r) = (e = tracker_errors(r); rms(e.error[e.gap .< 20]))
   close_rms(r3)
   ```

4. Plot both gains against the true gap, each on its own update ticks:

   ```julia
   cam = gain_ticks(r3, :camera_k1); rad = gain_ticks(r3, :radar_k1);
   scatter(cam.gap, cam.k, ms=2, label="camera k1", xlabel="true gap [m]", ylabel="gap gain")
   scatter!(rad.gap, rad.k, ms=2, label="radar k1")
   ```

5. Read the camera's gain at three ranges:
   `gain_mean(cam, 10, 11), gain_mean(cam, 20, 21), gain_mean(cam, 40, Inf)`.
6. Find where the two gains cross: compare their means in adjacent 1 m bins.

   ```julia
   [(gap = lo, camera = gain_mean(cam, lo, lo + 1), radar = gain_mean(rad, lo, lo + 1)) for lo in 20:25]
   ```

[![Step 3, item 4: gap gains against true gap. The camera's gain is about 0.34 at 10 m and falls toward zero past 40 m; the radar's is low near and rises with the gap; the two clouds cross at about 23 m.](/lecture/lecture-07/img/step03-gains-vs-gap.png)](/lecture/lecture-07/img/step03-gains-vs-gap.png)

You should see the camera's gain at about 0.34 at 10 m, falling toward zero past 40 m, and the
radar's gain low near and rising with the gap. The two clouds cross at about 23 m.

::: tip Checkpoint 3

| Gap RMS error | Overall, 2–30 s | True gap < 20 m |
| --- | ---: | ---: |
| radar only (`RadarTracking`) | 0.226 m | 0.225 m |
| **radar and camera** | **0.183 m** | **0.073 m** |

| True gap | 10–11 m | 20–21 m | > 40 m |
| --- | ---: | ---: | ---: |
| mean camera gap gain | **0.32** | **0.14** | **0.005** |

The camera's and the radar's mean gains cross near **23 m** (item 6). Below that the tracker
leans on the camera and the gap error near the car drops to a third; above it the camera's gain
fades to almost nothing, and the radar carries the estimate. The tracker computes each gain from
how unsure it is and how noisy that sensor is at this gap: that is fusion by gain.

:::

#### Fell behind?

`HandsOn07.RadarCameraTracking` is the finished step. Run it in the REPL,
`r3 = H07.RadarCameraTrackingTransient();`, and go on from item 3.

## 4 · Radar Doppler — 15 min {#step-4}

Lecture deck: [Doppler changes the trust](../../lecture-07/index.html#/doppler){target="_self"}

#### Goal

Give the tracker the radar's directly measured closing speed and see what it does to the camera's
share. The closing speed is −`gap_rate`: positive while the gap shrinks.

#### Given

`HandsOn07 › Step4RadarCameraRangeRateTracking`: the step-3 wiring, finished, with the tracker
swapped for `Perception.RadarCameraRangeRateTracker`. It has two more inputs, `range_rate` and
`rate_valid`, wired to `placeholder`, which marks Doppler invalid. As shipped, the starter
reproduces step 3. On the icon, the two new inputs read `Doppler` (`range_rate`) and `Doppler ok`
(`rate_valid`), and the new output `k2 Doppler` is `rate_k2`; the other labels are step 3's.

#### Do this

Duplicate `Step4RadarCameraRangeRateTracking` into your `MyCar` and create its analysis first
(step 0).

1. Remove `placeholder` (right-click › **Remove**), then click the dotted stub it leaves between
   the tracker's `Doppler` and `Doppler ok` inputs and press Delete, until no dotted line remains.
   Wire the radar's range rate and its valid flag:

   ```dyad
   connect(radar.range_rate, tracker.range_rate)
   connect(radar.valid, tracker.rate_valid)
   ```

   Check in code view that no `connect(tracker.…, tracker.…)` line remains.
2. Save and run `Step4RadarCameraRangeRateTrackingTransient`; keep it as `r4 = solution;`.
3. Compare with step 3 (`r3`; if you no longer have it, the step-3 numbers are in the checkpoint
   below, or run `r3 = H07.RadarCameraTrackingTransient();` in the REPL):

   ```julia
   e3, e4 = tracker_errors(r3), tracker_errors(r4);
   (gap = (rms(e3.error), rms(e4.error)), rate = (rms(e3.rate_error), rms(e4.rate_error)))
   c3, c4 = gain_ticks(r3, :camera_k1), gain_ticks(r4, :camera_k1);
   (gain_mean(c3, 10, 20), gain_mean(c4, 10, 20))
   ```

4. Plot the camera's gain against the gap without and with Doppler:

   ```julia
   scatter(c3.gap, c3.k, ms=2, label="step 3", xlabel="true gap [m]", ylabel="camera gap gain")
   scatter!(c4.gap, c4.k, ms=2, label="step 4, with Doppler")
   ```

5. Plot how much weight the filter gives Doppler, on the radar's update ticks:

   ```julia
   g = gain_ticks(r4, :rate_k2);
   scatter(g.t, g.k, ms=2, label="rate k2", xlabel="time [s]", ylabel="Doppler rate gain")
   ```

[![Step 4, item 4: camera gap gain against true gap. Step 3's starts at about 0.34 at 10 m; step 4's, with Doppler, starts at about 0.07; both reach almost zero beyond about 60 m.](/lecture/lecture-07/img/step04-camera-gain.png)](/lecture/lecture-07/img/step04-camera-gain.png)

You should see step 4's camera gain far below step 3's at short range, about 0.07 against 0.34 at 10
m. Beyond about 60 m both are almost zero.

[![Step 4, item 5: the Doppler rate gain k2 against time, three flat bands at about 0.83, 0.85 and 0.87 from 2 s to 30 s.](/lecture/lecture-07/img/step04-rate-gain.png)](/lecture/lecture-07/img/step04-rate-gain.png)

You should see `rate_k2` stay between 0.83 and 0.87 for the whole run, in three flat bands. The
filter takes about 85 % of each Doppler miss into its rate: Doppler, with σ<sub>v</sub> = 0.1 m/s,
is far more precise than anything the filter could derive from ranges, so the rate follows it
closely.

::: tip Checkpoint 4

| | Step 3 | **Step 4, with Doppler** |
| --- | ---: | ---: |
| gap RMS error | 0.183 m | **0.040 m** |
| gap-rate RMS error | 0.586 m/s | **0.094 m/s** |
| mean camera gap gain, true gap 10–20 m | 0.257 | **0.042** |

The camera's gain drops about **6.2×**. Once the radar measures the closing speed directly, the
tracker's prediction is so good that a camera sample adds little. With the rate known to about
0.1 m/s, p11 barely grows between samples, and a small p11 makes k1 = p11 / (p11 + R) small for
every sensor, the camera included. That is why radar runs adaptive
cruise control, and it is what a camera-only car gives up (Lecture 9).

:::

#### Fell behind?

`HandsOn07.RadarCameraRangeRateTracking` is the finished step. Run it in the REPL,
`r4 = H07.RadarCameraRangeRateTrackingTransient();`, and go on from item 3.

## 5 · Camera dropout — 15 min {#step-5}

Lecture deck: [when a sensor drops out](../../lecture-07/index.html#/camera-dropout){target="_self"}

#### Goal

Blind the camera where it matters most, at the closest approach, and watch the tracker know that
it knows less.

#### Given

`HandsOn07 › Step5RadarCameraDropoutTracking`: the step-3 model, fully wired, with the
`Perception.RadarCameraTracker`. Doppler is left out, so the missing camera updates show clearly in
the tracker's uncertainty; the radar range still updates it throughout. `camera` has a dropout
window, `drop_start` to `drop_stop`, empty as shipped: inside it `valid` is 0.

#### Do this

Duplicate `Step5RadarCameraDropoutTracking` into your `MyCar` and create its analysis first
(step 0).

1. Select `camera`, click Edit Parameters (the sliders icon second right of **+**) and set
   `drop_start = 12.0` and `drop_stop = 14.5`.
2. Save and run `Step5RadarCameraDropoutTrackingTransient`; keep it as `r5 = solution;`.
3. Plot the tracker's own standard deviation, √p11, above the camera's gain, both against time:

   ```julia
   s, m = r5.sol, symbolic_container(r5); tc = 10:0.005:18;
   g = gain_ticks(r5, :camera_k1); w = 10 .<= g.t .< 18;
   p1 = plot(tc, sqrt.(s(tc, idxs=m.tracker.p11).u), legend=false, title="√p11", ylabel="gap σ [m]");
   p2 = scatter(g.t[w], g.k[w], ms=2, legend=false, title="camera k1", xlabel="time [s]", ylabel="gain");
   plot(p1, p2; layout = (2, 1))
   ```

4. Read σ just before, at the end of, and after the dropout, and the gap error inside it:

   ```julia
   σ(t) = sqrt(s(t, idxs=m.tracker.p11))
   (σ(11.995), σ(14.495), σ(16.505))
   in_window(r) = (e = tracker_errors(r); rms(e.error[12 .<= e.t .< 14.5]))
   (in_window(r5), in_window(r3))
   ```

   No `r3`? Run `r3 = H07.RadarCameraTrackingTransient();` first, or take step 3's number from the
   checkpoint below.

[![Step 5, item 3. Top: √p11 against time, a sawtooth band falling from about 0.125 m at 10 s to 0.071 m at 12 s, jumping to about 0.20 m within half a second of the dropout and staying there, dropping to about 0.05 m right after 14.5 s and climbing back to about 0.12 m by 18 s. Bottom: the camera's gain dots stopping at 12 s and resuming at 14.5 s with a first gain near 0.85.](/lecture/lecture-07/img/step05-sigma.png)](/lecture/lecture-07/img/step05-sigma.png)

You should see √p11 as a sawtooth band: about 0.07 m at 12 s, up to about 0.20 m within half a
second of the dropout and flat there, then down to about 0.05 m just after 14.5 s. The camera's gain
dots stop at 12 s; when they resume at 14.5 s the first gain is near 0.85, then about 0.5 and 0.4,
and they decay from there.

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

`HandsOn07.RadarCameraDropoutTracking` is the finished step. Run it in the REPL,
`r5 = H07.RadarCameraDropoutTrackingTransient();`, and go on from item 3.

## 6a · Lidar (extension) — 10 min {#step-6a}

Lecture deck: [the tracker in Dyad](../../lecture-07/index.html#/kalman-in-dyad){target="_self"}

#### Goal

Add a third sensor to the step-4 tracker and see the gain share out again.

#### Given

`HandsOn07 › Step6aRadarCameraLidarTracking`: the scene feeding radar, camera and `lidar`, a
10 Hz `Perception.LidarSensor` with 0.05 m noise. The radar (with Doppler and its valid flag) and
the camera already feed `tracker`, a `Perception.RadarCameraLidarTracker`. Its three lidar inputs
are wired to `placeholder`; as shipped, the starter reproduces step 4. On the icon, the lidar
inputs at the bottom read `range`, `t` and `valid` (`lidar_range`, `lidar_sample_time`,
`lidar_valid`), and the output `k1 lidar` is `lidar_k1`; the radar's `Doppler ok` sits below its
`valid` here.

#### Do this

Duplicate `Step6aRadarCameraLidarTracking` into your `MyCar` and create its analysis first (step 0).

1. Remove `placeholder` (right-click › **Remove**), then click a dotted stub it leaves between
   the tracker's lidar inputs and press Delete, until none is left (two deletes for three
   inputs). Wire the lidar:

   ```dyad
   connect(lidar.range, tracker.lidar_range)
   connect(lidar.sample_time, tracker.lidar_sample_time)
   connect(lidar.valid, tracker.lidar_valid)
   ```

   Check in code view that no `connect(tracker.…, tracker.…)` line remains.
2. Save and run `Step6aRadarCameraLidarTrackingTransient`; keep it as `r6 = solution;`.
3. Read `tracker_rms(r6)` and `rms(tracker_errors(r6).rate_error)`, and the lidar's mean gain,
   `mean(gain_ticks(r6, :lidar_k1).k)`.
4. Plot `lidar_k1` on its update ticks against time:

   ```julia
   g = gain_ticks(r6, :lidar_k1);
   scatter(g.t, g.k, ms=2, label="lidar k1", xlabel="time [s]", ylabel="lidar gap gain")
   ```

[![Step 6a, item 4: the lidar's gap gain on its 10 Hz ticks, in two bands near 0.150 and 0.155, dipping from about 9.5 s to 19.5 s to a minimum of about 0.10 at 14 s.](/lecture/lecture-07/img/step06a-lidar-gain.png)](/lecture/lecture-07/img/step06a-lidar-gain.png)

You should see the lidar's gain in two bands near 0.15 for most of the run, dipping from about 9.5 s
to 19.5 s to a minimum of about 0.10 at 14 s.

::: tip Checkpoint 6a

| | Step 4 | **With lidar** |
| --- | ---: | ---: |
| gap RMS error | 0.0404 m | **0.0212 m** |
| gap-rate RMS error | 0.0942 m/s | about **0.0942 m/s** |

The lidar's mean gain on its update ticks is **0.143**. A sensor eight times more precise than the
radar halves the gap error, but leaves the rate alone: the lidar measures no speed, and Doppler
already sets the rate. The lidar's gain dips near 14 s because the camera is at its best there,
at the closest gap, and has already shrunk p11, so the lidar's share falls.

:::

#### Fell behind?

`HandsOn07.RadarCameraLidarTracking` is the finished step. Run it in the REPL,
`r6 = H07.RadarCameraLidarTrackingTransient();`, and go on from item 3.

## 6b · Write the filter (extension) — 30 min {#step-6b}

Lecture deck: [a belief, and how sure it is](../../lecture-07/index.html#/belief){target="_self"}
· [the gain is trust](../../lecture-07/index.html#/gain-as-trust){target="_self"}
· [the belief beats the radar](../../lecture-07/index.html#/tracking-result){target="_self"}

#### Goal

Write the two steps of a Kalman filter for the gap and its rate, the core of every tracker you
wired above, and beat the raw radar with it.

#### Given

`HandsOn07 › Step6WriteFilter`: the scene and the radar from step 1 feeding a tracker's parts,
wired as `Perception.RadarTracker` is inside:

- `clock` ticks every 10 ms: the filter runs at 100 Hz, the radar at 20 Hz.
- `latest_range`, `latest_time` and `latest_valid` hand the most recent radar sample to the
  filter's clock.
- `predict` (`Step6Predict`) feeds `radar_update` (`Step6RangeUpdate`), whose result goes back
  into `predict`, read one tick later, and out through the holds `hold_gap`, `hold_rate` and
  `hold_p11`, whose outputs `y` are the estimate.

The five wires between the two blocks carry the state: `gap`, `rate`, and the covariance as
`p11`, `p12` and `p22`. As shipped, `predict` only holds the previous estimate, and `radar_update`
uses fixed gains, `k1_fixed = 1` and `k2_fixed = 0`: the estimate jumps to each radar sample and
stays there. As shipped, the estimate's gap RMS error is **0.430 m**, worse than the radar
itself, because the held sample is up to 50 ms old.

The icons of `predict` and `radar_update` label each state port by name, `gap`, `rate`, `p11`,
`p12`, `p22`: on the left these are the `*_in` inputs (`gap_in`, …), on the right the outputs.
`radar_update`'s bottom inputs `z`, `t` and `valid` are `z` (the measured range), `sample_time`
and `valid`.

**The Kalman filter in words.** The filter keeps a belief: the gap d [m] and its rate ḋ [m/s],
and how unsure it is about them, the covariance matrix P = [p11 p12; p12 p22].

- p11 is the gap's variance [m²] and p22 the rate's [m²/s²].
- p12 [m²/s] says how gap and rate errors move together: a rate that is too high makes the gap
  drift too high.

Every tick it runs two steps:

- **Predict** assumes the rate stays constant over one tick of Ts = 0.01 s: the gap moves by
  Ts · rate, and P grows, because the lead car may change speed. The process noise `q` [m²/s³]
  sets how much it grows. With q = 1, the filter expects the rate to drift by about √(q·t), so
  about 1 m/s in one second.
- **Update**, on a tick with a fresh radar sample, compares the measured range `z` with the
  predicted gap. The miss, z − gap, is the **innovation**. The filter moves the gap by k1 times
  the innovation and the rate by k2 times it, and P shrinks.

[![The Step6WriteFilter diagram as it opens: scene and radar at the bottom left; the radar's outputs through the small Latest blocks latest_range, latest_time and latest_valid, with the clock beside them, into radar_update's z, t and valid; predict and radar_update side by side above with five wires between them and five looping back over the top; the three holds on the right.](/lecture/lecture-07/img/step06b-tracker-canvas.png)](/lecture/lecture-07/img/step06b-tracker-canvas.png)

#### Do this

Duplicate three times. The starter's `predict` and `radar_update` are the library's blocks, and
Duplicate copies only the component you pick, so you copy the two blocks you write as well and
point the starter at them.

1. In COMPONENTS › `VehicleSystemsComponents` › `HandsOn07`, right-click `Step6Predict` ›
   **Duplicate** › Enter, and the same for `Step6RangeUpdate`. Then duplicate `Step6WriteFilter`
   and create its analysis, `Step6WriteFilterTransient` (step 0).
2. In your `Step6WriteFilter`, switch to code view (⇄) and change two lines, leaving the rest of
   each as it is: in the line that starts `predict =`, change
   `VehicleSystemsComponents.HandsOn07.Step6Predict(` to `Step6Predict(`; in the line that starts
   `radar_update =`, change `VehicleSystemsComponents.HandsOn07.Step6RangeUpdate(` to
   `Step6RangeUpdate(`. Save.

Items 3–5 edit your copies of the two blocks; open each from COMPONENTS › `MyCar`.

3. Open `Step6Predict` in code view. Replace the five equations under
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
4. Open `Step6RangeUpdate` in code view. Above `relations`, next to `variable s::Real`, declare
   the innovation variance and the two gains:

   ```dyad
   variable S::Real
   variable k1::Real
   variable k2::Real
   ```

5. Replace the five equations under
   `# Step 6b: replace the fixed gains in these five equations with the Kalman gains.` with
   these eight lines, three new and five replaced:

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

   The update reads the prediction at the same tick, `@clk`. `z` is the radar range [m], and
   `sigma` the radar's noise σ<sub>r</sub>, 0.4 m, so `sigma^2` is its variance R.
   `z - gap_in` is the innovation, and `S` = p11 + R its variance [m²]. Capital `S` is not the
   gate `s`. k1 = p11/S is the share of the innovation added to the gap, between 0 and 1. k2 [1/s]
   corrects the rate through p12. The gate `s` is given: 1 on a tick with a fresh, valid radar
   sample, 0 otherwise. So on four ticks out of five both gains are 0, and the prediction passes
   through.
6. Save, wait for the compile, and run `Step6WriteFilterTransient`. If the gap error is still
   0.430 m, your starter copy still uses the library's blocks: check item 2.
7. Keep the run, name the held estimate, and read the filter's and the radar's gap RMS error:

   ```julia
   r6b = solution; s, m = r6b.sol, symbolic_container(r6b);
   gap_est, p11_est = m.hold_gap.y, m.hold_p11.y;
   t = collect(2.0:0.01:29.99);
   (filter = rms(s(t .+ 0.005, idxs=gap_est).u .- s(t, idxs=m.scene.gap).u), radar = radar_rms(r6b))
   ```

8. Plot the estimate over the radar:

   ```julia
   tc = 12:0.002:14; tk = 12:0.05:14;
   plot(tc, s(tc, idxs=m.scene.gap).u, label="true gap", lw=2, xlabel="time [s]", ylabel="gap [m]")
   scatter!(tk, s(tk .+ 0.025, idxs=m.radar.range).u, label="radar")
   plot!(tc, s(tc, idxs=gap_est).u, label="Kalman", lw=2)
   ```

9. Plot the filter's own standard deviation over the same two seconds, and read its mean over
   the run:

   ```julia
   plot(tc, sqrt.(s(tc, idxs=p11_est).u), label="√p11", xlabel="time [s]", ylabel="gap σ [m]")
   sqrt(mean(s(t .+ 0.005, idxs=p11_est).u))
   ```

If the compile stops with "does not have any associated clock", one of your equations reads no
clocked input: compare it with the block above, character by character.

[![Step6Predict in code view with the five predict equations written in.](/lecture/lecture-07/img/step06b-predict-code.png)](/lecture/lecture-07/img/step06b-predict-code.png)

[![Step 6b, item 8: from 12 s to 14 s, the true gap, the radar dots and the Kalman estimate as a staircase slightly below the true gap while it closes.](/lecture/lecture-07/img/step06b-tracker-plot.png)](/lecture/lecture-07/img/step06b-tracker-plot.png)

You should see the Kalman estimate as a staircase that runs through the middle of the radar dots, a
little below the true gap while the gap closes, up to about 0.5 m: it lags, as Checkpoint 6b
explains.

::: tip Checkpoint 6b

| | Gap RMS error, 2–30 s |
| --- | --- |
| radar samples (`radar_rms`) | 0.406 m |
| starter as shipped, the held radar sample | 0.430 m |
| **your Kalman tracker** (item 7's `filter`) | **0.226 m** |
| the filter's own σ, √mean(p11) | 0.193 m |

Your filter matches `Perception.RadarTracker`. The estimate misses by about half as much as a
single radar sample. √p11 is a sawtooth: it grows on every 10 ms predict and drops at each radar
sample. The radar's gain `k1` starts near 1 and settles at about 0.21 within a second. An
alpha-beta filter is the same predict and update with fixed gains, α for the gap and β/Ts for the
rate. The settled k1 is its α. The deck's
[gain is trust](../../lecture-07/index.html#/gain-as-trust){target="_self"} slide plots k1 settling
over the first three seconds.

The real error, 0.226 m, is a little larger than the 0.193 m the filter believes, because the lead
car brakes at 1.5 m/s², harder than `q = 1` expects, and the estimate lags while the gap closes.

The trackers of steps 3–6a are this filter with one more update block per sensor in the chain.

:::

#### Fell behind?

`HandsOn07.RadarTracking` is the finished step, with `Perception.RadarTracker`, whose outputs
are the estimate. Run it in the REPL and name them in place of the holds, then go on from item 7
without its first two lines:

```julia
r6b = H07.RadarTrackingTransient(); s, m = r6b.sol, symbolic_container(r6b);
gap_est, p11_est = m.tracker.gap, m.tracker.p11;
```
