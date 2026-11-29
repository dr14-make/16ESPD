---
title: Lecture 7 — track the car in front with a radar
---

[← Vehicle Systems & Components](../../index.html) · [Lecture deck →](../../lecture-07/index.html){target="_self"}

# Lecture 7: track the car in front with a radar

Written for Dyad Studio 3.5.1.

**What you do.** A radar tells the car how far away the car in front is, twenty times a second,
and every answer is a little wrong. You look at those answers against the truth, then write the
two steps of a Kalman filter yourself, in plain Dyad equations, and watch its estimate beat the
raw radar. Later lectures put the camera and the lidar into the same filter, and Lecture 8's
adaptive cruise control reads its output.

| Step | What you do | Time |
| --- | --- | --- |
| [0 · Setup](#step-0) | clone the course repository at its tag, compile, start the Julia REPL | 10 min |
| [1 · Radar against the true gap](#step-1) | run the scene, plot the radar against the truth, change the seed | 15 min |
| [2 · Predict and the radar update](#step-2) | write the predict step and the Kalman update; run | 35 min |

**The scene.** Every step uses `Lecture7.LeadCarScene`: a straight road, your car at a constant
15 m/s, and a lead car that starts 64 m ahead at the same speed. The lead car brakes at 1.5 m/s²
from 2 s, accelerates from 8 s, cruises from 20 s and brakes again from 24 s. The gap closes to
10 m at 14 s and opens to 100 m at 30 s. Your car does not react: there is no cruise control yet,
that is Lecture 8. The scene outputs the true `gap` and its rate `gap_rate`, which is negative
while the gap closes.

**The radar.** `Lecture7.RadarSensor` samples the gap and its rate on its own 20 Hz clock and adds
seeded Gaussian noise: σ<sub>r</sub> = 0.4 m on the range, σ<sub>v</sub> = 0.1 m/s on the range
rate. Its four outputs are the ports every later sensor block keeps:

| Port | Meaning |
| --- | --- |
| `range` | measured gap [m] |
| `range_rate` | measured rate of the gap [m/s] |
| `sample_time` | when the sample was taken [s] |
| `valid` | 1 for a usable sample, 0 for a missing one |

**Starters.** Each step opens a starter model in `HandsOn07`, `Step1RadarScene` and
`Step2RadarTracking`, each with its analysis (`Step1RadarSceneTransient`,
`Step2RadarTrackingTransient`), so you do not create one. Each step names a reference model; your
finished starter gives the same checkpoint. The starters do not depend on each other.

**Working in Studio.**

- Open a model: in COMPONENTS, double-click it (or click it once and press Enter). Double-click a
  block on the canvas to open what is inside it.
- Code view (⇄) shows a block's equations. Today's edits are equations, so you work in code view.
- Save (Ctrl+S) and wait for compilation to finish before you run.
- Run: with the starter's diagram focused, press ▷ (Run Analysis) and click the step's analysis,
  the second row. Enter on the highlighted first row creates a new analysis instead.
- Each run takes about a minute, most of it compiling. Each run first prints a screenful of
  `WARNING: import of … conflicts with an existing identifier; ignored.` lines; they are harmless.

::: warning Three clocked-model pitfalls

The radar and the filter run on clocks, and the compiler is strict about clocks. Three mistakes
cost the most time:

1. **One clock source, one sampler path.** Connecting one `PeriodicClock`'s `y` to two
   `Sampler` paths fails with "two inner output connectors in the same connection set". Fan the
   clock out through a `DiscreteComponents.ClockPropagator` instead; the radar block does this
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

**Reading results in the REPL.** `solution` always holds the most recent run. Paste this into the
REPL once; it defines the two checkpoint measures and a plot helper. Paste code blocks rather than
typing them: the REPL closes brackets for you, and a typed line break submits half a call.

```julia
using DyadInterface: symbolic_container
using Plots
rms(x) = sqrt(sum(abs2, x) / length(x))
"RMS error of the radar samples taken in 2–30 s, each against the true gap when it was taken"
function radar_rms(r)
    s, m = r.sol, symbolic_container(r)
    t = collect(2.0:0.05:29.95) .+ 0.025
    taken = s(t, idxs=m.radar.sample_time).u
    rms(s(t, idxs=m.radar.range).u .- s(taken, idxs=m.scene.gap).u)
end
"RMS error of the tracker's gap on every 10 ms filter tick in 2–30 s"
function tracker_rms(r)
    s, m = r.sol, symbolic_container(r)
    t = collect(2.0:0.01:29.99)
    rms(s(t .+ 0.005, idxs=m.tracker.gap).u .- s(t, idxs=m.scene.gap).u)
end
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
`git restore dyad/HandsOn07/Step2RadarTracking.dyad`.

::: tip Checkpoint 0

COMPONENTS shows `HandsOn07` with `Step1RadarScene` and `Step2RadarTracking`, and `Lecture7` with
`LeadCarScene`, `RadarSensor` and `RadarTracker`. The REPL panel shows a `julia>` prompt.

:::

## 1 · Radar against the true gap — 15 min {#step-1}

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

## 2 · Predict and the radar update — 35 min {#step-2}

Lecture deck: [a belief, and how sure it is](../../lecture-07/index.html#/belief){target="_self"}
· [the gain is trust](../../lecture-07/index.html#/gain-as-trust){target="_self"}
· [the belief beats the radar](../../lecture-07/index.html#/tracking-result){target="_self"}

#### Goal

Write the two steps of a Kalman filter for the gap and its rate, and beat the raw radar with it.

#### Given

`HandsOn07 › Step2RadarTracking`: the scene and the radar from step 1, and `tracker`, a
`Step2Tracker`. Double-click `tracker` to open it:

- `clock` ticks every 10 ms: the filter runs at 100 Hz, the radar at 20 Hz.
- `latest_range`, `latest_time` and `latest_valid` hand the most recent radar sample to the
  filter's clock.
- `predict` (`Step2Predict`) feeds `radar_update` (`Step2RangeUpdate`), whose result goes back
  into `predict`, read one tick later, and out through the holds to `gap`, `gap_rate` and `p11`.

The five wires between the two blocks carry the state: `gap`, `rate`, and the covariance as
`p11`, `p12` and `p22`. As shipped, `predict` only holds the previous estimate, and `radar_update`
uses fixed gains, `k1_fixed = 1` and `k2_fixed = 0`: the estimate jumps to each radar sample and
stays there. Run `Step2RadarTrackingTransient` once as shipped: `tracker_rms(solution)` is
**0.430 m**, worse than the radar itself, because the held sample is up to 50 ms old.

::: info Screenshot placeholder: `step02-tracker-canvas.png`

The inside of `tracker` (`Step2Tracker`): the three `Latest` blocks and the clock at the bottom
left, `predict` and `radar_update` side by side with five wires between them and five back, the
three holds on the right.

:::

#### Do this

1. Open `Step2Predict` in code view. Replace the five equations under
   `# Step 2: replace these five equations with the predict step.` with:

   ```dyad
   gap@clk = gap_in@(clk-1) + Ts * rate_in@(clk-1)
   rate@clk = rate_in@(clk-1)
   p11@clk = p11_in@(clk-1) + 2 * Ts * p12_in@(clk-1) + Ts^2 * p22_in@(clk-1) + q * Ts^3 / 3
   p12@clk = p12_in@(clk-1) + Ts * p22_in@(clk-1) + q * Ts^2 / 2
   p22@clk = p22_in@(clk-1) + q * Ts
   ```

   `Ts` is the filter tick, taken from the clock, and `q` the process noise, 1 m²/s³. The
   `*_in` inputs are the estimate after the last update, so `@(clk-1)` reads the previous tick.
2. Open `Step2RangeUpdate` in code view. Above `relations`, next to `variable s::Real`, declare
   the innovation variance and the two gains:

   ```dyad
   variable S::Real
   variable k1::Real
   variable k2::Real
   ```

3. Replace the five equations under
   `# Step 2: replace the fixed gains in these five equations with the Kalman gains.` with:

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
4. Save, wait for the compile, and run `Step2RadarTrackingTransient`.
5. Read `tracker_rms(solution)` and `radar_rms(solution)`, then plot the estimate over the radar:

   ```julia
   r2 = solution; s, m = r2.sol, symbolic_container(r2)
   tc = 12:0.002:14; tk = 12:0.05:14
   plot(tc, s(tc, idxs=m.scene.gap).u, label="true gap", lw=2, xlabel="time [s]", ylabel="gap [m]")
   scatter!(tk, s(tk .+ 0.025, idxs=m.radar.range).u, label="radar")
   plot!(tc, s(tc, idxs=m.tracker.gap).u, label="Kalman", lw=2)
   ```

6. Plot the filter's own standard deviation, `sqrt.(s(tc, idxs=m.tracker.p11).u)`, over the same
   two seconds.

If the compile stops with "does not have any associated clock", one of your equations reads no
clocked input: compare it with the block above, character by character.

::: info Screenshot placeholder: `step02-predict-code.png`

`Step2Predict` in code view with the five predict equations written in.

:::

::: info Screenshot placeholder: `step02-tracker-plot.png`

The plot of step 5: the true gap, the radar dots and the Kalman estimate close to the curve.

:::

::: tip Checkpoint 2

| | Gap RMS error, 2–30 s |
| --- | --- |
| radar samples (`radar_rms`) | 0.406 m |
| starter as shipped, the held radar sample | 0.430 m |
| **your Kalman tracker** (`tracker_rms`) | **0.226 m** |
| the filter's own σ, √mean(p11) | 0.193 m |

The estimate misses by about half as much as a single radar sample. √p11 is a sawtooth: it grows
on every 10 ms predict and drops at each radar sample. The radar's gain `k1` starts near 1 and
settles at about 0.21 within a second; that settled value is the α of an alpha-beta filter.

The real error, 0.226 m, is a little larger than the 0.193 m the filter believes, because the lead
car brakes at 1.5 m/s², harder than `q = 1` expects, and the estimate lags while the gap closes.

:::

#### Fell behind?

`HandsOn07.RadarTracking` is the finished step, with `Lecture7.RadarTracker`; run
`RadarTrackingTransient`.
