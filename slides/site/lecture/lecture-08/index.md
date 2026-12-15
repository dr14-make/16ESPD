---
title: Lecture 8 — adaptive cruise control and emergency braking
---

[← Vehicle Systems & Components](../../index.html) · [Lecture deck →](../../lecture-08/index.html){target="_self"}

# Lecture 8: adaptive cruise control and emergency braking

Written for Dyad Studio 3.5.1.

**What you do.** You design two controllers from requirements, as a supplier does, and a scoring
notebook tells you whether they pass. First adaptive cruise control (ACC): hold the set speed on an
empty road, and a time gap behind a slower car, without ever going faster than the driver asked or
braking harder than is comfortable. Then autonomous emergency braking (AEB): warn, brake in stages
and hold the car at a standstill in the three Euro NCAP car-to-car rear tests, without touching the
brakes while ACC follows normally. If you finish early, swap the ideal sensor for the Lecture 7
tracker and see which tests still pass, or steer the car around a curved road. The half car and
the active suspension at the end are demonstrations: you run them, you do not edit them.

| Step | What you do | Time |
| --- | --- | --- |
| [0 · Setup](#step-0) | add the course library to your `MyCar` at its tag, compile, start the Julia REPL | 10 min |
| [1 · ACC](#step-1) | write the speed and gap requests; run the constant, slow-and-recover and mode-switch leads | 30 min |
| [2 · AEB](#step-2) | write the staged TTC braking and its hand-over with ACC; run CCRs, CCRm, CCRb and follow | 35 min |
| [3 · Score](#step-3) | score both controllers against every limit | 15 min |
| [4 · Tracker swap](#step-4) (extension) | rerun the tests with the Lecture 7 tracker instead of the ideal sensor | 10 min |
| [5 · Lane keeping](#step-5) (extension) | write the look-ahead steering law; score it on the curved road | 25 min |
| [6 · Half car and belt](#step-6) (demonstration) | run the stop and the rough road; no edits | 5 min |
| [7 · Active suspension](#step-7) (demonstration) | run the four controllers; no edits | 5 min |

Steps 0–3 fill the 90 minutes. The controllers are the core: ACC first, then AEB, whose follow
test runs your ACC. Steps 4 and 5 are for whoever finishes early, or for home; steps 6 and 7 are
demonstrations that need no edits.

**The scene.** Steps 1, 2 and 4 use `HandsOn08.ACCScene`: the planar battery-electric car starts at
20 m/s on a straight road. A scripted lead starts at the same speed, with 42 m between bumpers. The
ideal sensor reports that gap and its rate (lead speed minus ego speed), with zero range variance. A
negative rate means the cars are closing. Below the controller sits a given lower level: it turns
an acceleration request into throttle and brake.

**Starters.** Each step starts from starters in the course library's `HandsOn08`: the block you
write, and the scene that runs it. You duplicate both into your own `MyCar`, point your scene at
your block, give the scene an analysis, and work on the copies (step 0 shows how):

| Step | Block you write | Scene that runs it | Analysis type | Reference |
| --- | --- | --- | --- | --- |
| 1 | `StarterACC` | `StarterFollow` | `ACCSceneTransient` | `ReferenceACC` |
| 2 | `StarterAEB` | `StarterAEBRun` | `AEBSceneTransient` | `ReferenceAEB`, `ReferenceAEBRun` |
| 5 | `StarterLaneKeeper` | `StarterLaneScene` | `LaneSceneTransient` | `ReferenceLaneKeeper` |

The references are in the same library, in `References.dyad`. Each analysis type runs your scene
with the lecture's stop time and solver: 62 s for ACC, one 20 s trial for AEB, 64 s for the curved
road.

**Working in Studio.**

- Open a model: in COMPONENTS, double-click it (or click it once and press Enter). If nothing
  opens, click another component first, then this one again.
- Open what is inside a block on the canvas: right-click it › **Go to definition**. Double-click
  only selects it. The definition replaces the diagram in its preview tab; open your copy from
  COMPONENTS again to go back.
- Code view (⇄) shows a block's equations. Every edit today is an equation or a line in code view.
- After a code-view edit, close the diagram and reopen it before you touch the canvas again;
  otherwise later canvas edits draw but are not saved.
- Save (Ctrl+S) and wait for the compile it starts to finish.
- Run: ▷ (Run Analysis) sits at the top right of the editor, next to ⇄. With your scene's diagram
  focused, press it and click your analysis, below **+ Create New Analysis**; Enter on that
  highlighted first row creates a new analysis instead. On the analysis's own tab, ▷ runs it
  directly.
- **After each edit:** Save, then press ▷ on any of your diagrams (or F1 › Dyad: Compile, then
  restart the REPL). Only then will the REPL see your changes. Repeat the helper `include` after a
  restart.
- End every REPL line that assigns a large value with `;`, as the snippets do, or the REPL prints
  the whole solution.
- If the Julia REPL tab disappears without a message, it ran out of memory. Close the Julia Plots
  tabs, press F1 › **Dyad: Open Julia REPL**, and repeat the helper `include`.

**Reading results in the REPL.** Every run, plot and checkpoint number in this guide is one
function call from the course library's
[`scripts/handson08.jl`](https://github.com/dr14-make/16ESPD/blob/lecture-08-dyad-3.5-r1/scripts/handson08.jl). Load it once per REPL:

```julia
using VehicleSystemsComponents, MyCar
include(joinpath(pkgdir(VehicleSystemsComponents), "scripts", "handson08.jl"))
```

Each run function takes your own block and runs it in the lecture's scenarios, such as
`acc_run(:follow; controller = MyCar.StarterACC)`. Leave out `controller` and the same call runs
the reference. Open the file to see how a plot or a number is computed: each function is a few
lines of plain Julia.

## 0 · Setup — 10 min {#step-0}

Start this before the talk ends: adding the library, the first compile and the first REPL start
take several minutes. You work in your own `MyCar`, with the course library as a dependency at the
tag `lecture-08-dyad-3.5-r1`: the Lecture 8 version for Dyad 3.5.

1. In Studio, open the `MyCar` folder you finished Lecture 7 with. Today needs nothing of your
   own car: every block and scene comes from the course library. No `MyCar` of your own, or yours
   does not compile? Fork the course's as in [Lecture 3's setup](../lecture-03/#step-00), but in
   its step 3 branch from `origin/lecture-07-rehearsal`, the course's car at the end of Lecture 7,
   instead of the tag `lecture-03-start`; then come back here.
2. Press F1 › **Dyad: Open Julia REPL** and point `MyCar` at this lecture's library:

   ```julia
   using Pkg
   Pkg.add(url = "https://github.com/dr14-make/16ESPD", rev = "lecture-08-dyad-3.5-r1")
   ```

   Wait until it stops printing; the download takes a few minutes. Then close the REPL tab and
   press F1 › **Dyad: Open Julia REPL** again: the open REPL still has the old library loaded and
   hangs on `using VehicleSystemsComponents`.
3. Press F1 › **Dyad: Compile** and wait until it finishes. A diagram you open before then stays
   blank until the compile ends. A "Compilation issues" notice from before the add is stale: close
   it.
4. Open the Dyad sidebar (its icon in the left activity bar) and check COMPONENTS (checkpoint
   below). Then load the guide's functions into the REPL with the two lines under **Reading
   results in the REPL**.

**Starting a step.** Steps 1, 2 and 5 start this way, with the block and the scene from the
starters table:

1. In COMPONENTS, open `VehicleSystemsComponents › HandsOn08`, right-click the block, such as
   `StarterACC`, › **Duplicate**. A name box at the top holds the block's name: press Enter. Studio
   writes your copy, `MyCar.StarterACC`, and opens its diagram. Duplicate the scene, such as
   `StarterFollow`, the same way.
2. Duplicate copies only the component you pick, so your scene still uses the library's block.
   Open your scene copy in code view (⇄). In the block's line, such as the one that starts
   `acc =`, change `VehicleSystemsComponents.HandsOn08.StarterACC(` to `StarterACC(` and leave the
   rest of the line as it is. Save.
3. The scene copy comes without an analysis, so make its run: with its diagram focused, press ▷ ›
   **+ Create New Analysis**, pick the step's analysis type, such as **ACCSceneTransient**, under
   Choose Analysis Type, and name it: the box holds `<scene>Analysis`, selected, so type the
   scene's name with `Transient` added over it, such as `StarterFollowTransient`, and press Enter.
   Studio opens the analysis in place of your copy: open the copy again from COMPONENTS › `MyCar`
   before you edit it.
4. Run it: ▷ › your analysis. If ▷ does nothing after you created an analysis, close the
   **Task: Dyad Compile** terminal and press ▷ again.

Your copies start as the library's starters: a zero request, no braking, no steering. The
library's starters and references stay as shipped. ▷ does not run an analysis of the library from
`MyCar`; the REPL can, such as `H08.ACCFollowTransient();` for the reference ACC.

To start a fresh REPL, close the REPL tab first: while one is open, **Dyad: Open Julia REPL** only
brings it to the front.

::: tip Checkpoint 0

COMPONENTS lists your `MyCar` and `VehicleSystemsComponents`. In the library, `HandsOn08` holds
the blocks `StarterACC`, `StarterAEB` and `StarterLaneKeeper`, the scenes `StarterFollow`,
`StarterAEBRun` and `StarterLaneScene`, and the references `ReferenceACC`, `ReferenceAEB` and
`ReferenceLaneKeeper`. The REPL panel shows a `julia>` prompt, and `H08` prints
`VehicleSystemsComponents.HandsOn08`.

:::

## 1 · ACC — 30 min {#step-1}

Lecture deck: [the gap law](../../lecture-08/index.html#/gap-law){target="_self"}
· [practical, step 1: your ACC](../../lecture-08/index.html#/acc-requirements){target="_self"}

#### Goal

Follow the lead without exceeding the set speed: a speed request on an empty road, a time-gap
request behind a slower car, and whichever is smaller wins.

#### Given

`HandsOn08 › StarterFollow`: the scene with `acc`, a `StarterACC`, between the sensor and the
lower level. Its zero acceleration request is not zero throttle: the given lower level compensates
for drag and rolling resistance. It maps positive force to throttle and negative force to the car's
regenerative and friction brake blend.

`StarterACC` keeps the ports: `gap` in meters, `gap_rate`, `v` and `v_set` in m/s, and `a_req` in
m/s². As shipped, its one equation is `a_req = 0.0`.

[![Your StarterFollow copy as it opens: lead, sensor, acc, pedals and ego in a row; the sensor's gap and gap-rate wires and the ego speed wire run into acc, whose a_req output feeds the pedals, which drive ego.](/lecture/lecture-08/img/step01-follow-canvas.png)](/lecture/lecture-08/img/step01-follow-canvas.png)

#### Do this

Duplicate `StarterACC` and `StarterFollow` into your `MyCar`, point your `StarterFollow` at your
`StarterACC`, and create its analysis, `StarterFollowTransient`, with **ACCSceneTransient**
(step 0).

1. Open your `StarterACC` in code view and replace `a_req = 0.0` with your law. Try a speed
   request proportional to `v_set − v`. For the gap request, combine the error from `2 + 1.8 v`
   meters with the signed gap rate. Choose the smaller request and limit it to −3.5 through +2
   m/s². Name the intermediate variables `a_speed` and `a_gap` so the helper can find them: declare
   them, and your gains, above `relations`. Tune your gains; keep the car and the lead unchanged.
2. Save, then press ▷ on your `StarterFollow` › `StarterFollowTransient`. It runs the constant
   lead.
3. Run the slow-and-recover lead, plot it and read its checkpoint:

   ```julia
   x = acc_trace(acc_run(:follow; controller = MyCar.StarterACC));
   acc_follow_plot(x)
   acc_checkpoint(x, :follow)
   ```

4. Use `acc_mode_plot(x)` to compare the two requests.
5. Repeat with `:constant` and `:switch`. Leave out `controller = MyCar.StarterACC` to run
   `ReferenceACC`.

[![StarterACC in code view with the gains and the a_speed, a_gap and desired_gap variables declared above relations, and the speed request, the gap request and the limited minimum written in.](/lecture/lecture-08/img/step01-acc-code.png)](/lecture/lecture-08/img/step01-acc-code.png)

The set speed is 24 m/s. The constant lead stays at 20 m/s. The follow lead slows to 16 and
recovers to 20; the switch lead accelerates to 26. In the switch run, look for the speed request to
take over and the gap to open, rather than expecting continued time-gap tracking.

::: tip Checkpoint 1

These gaps are reference measurements; the avoidance tests require no collision, not a specific
stopping distance.

| Reference checkpoint | Constant | Slow and recover | Mode switch |
|---|---:|---:|---:|
| Worst settled gap error (m) | <0.000004 | 0.222 | 0.228 |
| Maximum ego speed (m/s) | 20.641 | 20.641 | 23.99999983 |
| Requested acceleration, min / max (m/s²) | −0.094 / +0.891 | −0.629 / +0.891 | −0.094 / +0.891 |
| Measured acceleration, min / max (m/s²) | −0.204 / +0.696 | −0.629 / +0.696 | −0.204 / +0.877 |

Score the last five seconds of the constant run, the last five seconds of the slow and recovered
plateaus, and the five seconds before the switch lead accelerates. Each must stay within 2 m of
desired gap. Speed and comfort checks use all saved solver samples. The switch gap opens by
10.00 m over the final five seconds.

Your gains need not match the reference's numbers: your ACC passes when every settled gap error is
within 2 m, the speed never exceeds 24 m/s and both accelerations stay inside −3.5 to +2 m/s².

:::

#### Fell behind?

Open `HandsOn08 › ReferenceACC` in code view and copy its parameters, variables and `relations`
into your `StarterACC`, keeping your block's name and its `extends` line. Save, press ▷, and go on
from item 3.

## 2 · AEB — 35 min {#step-2}

Lecture deck: [time to collision](../../lecture-08/index.html#/ttc){target="_self"}
· [staging](../../lecture-08/index.html#/staging){target="_self"}
· [required deceleration](../../lecture-08/index.html#/required-deceleration){target="_self"}
· [hand-over with ACC](../../lecture-08/index.html#/acc-aeb-handover){target="_self"}
· [practical, step 2](../../lecture-08/index.html#/aeb-requirements){target="_self"}

#### Goal

Brake for a rear-end hazard without interrupting normal following: warn, brake in stages, hold the
car once it has stopped, and stay silent while ACC follows normally.

#### Given

`HandsOn08 › StarterAEBRun`: the ACC scene with `acc`, a `StarterACC`, and `aeb`, a `StarterAEB`,
both reading the sensor. `StarterAEB` reads `gap` (m), `gap_rate` and own speed `v` (m/s). It returns
a negative `a_req` (m/s²) to brake, zero for no request, and a Boolean `warning`. As shipped it
requests nothing, and `StarterAEBRun` passes the ACC request straight to the pedals:

```dyad
pedals.emergency = 0.0
pedals.a_req = normal_request
```

The follow bench uses your `StarterACC`, once your scene copy points at it. In all three CCR
scenarios only the speed loop runs, set to ego start speed. Setting the speed alone would leave gap
regulation active and let ACC avoid the hazard before AEB is tested.

[![Your StarterAEBRun copy as it opens: the ACC scene with acc and, below it, aeb, both fed by the sensor's gap and gap-rate wires and the ego speed wire; acc's request reaches the pedals in code, not by a wire.](/lecture/lecture-08/img/step02-aebrun-canvas.png)](/lecture/lecture-08/img/step02-aebrun-canvas.png)

#### Do this

Duplicate `StarterAEB` and `StarterAEBRun` into your `MyCar`. In your `StarterAEBRun`, change two
lines, leaving the rest of each as it is: in the line that starts `acc =`, change
`VehicleSystemsComponents.HandsOn08.StarterACC(` to `StarterACC(`; in the line that starts
`aeb =`, change `VehicleSystemsComponents.HandsOn08.StarterAEB(` to `StarterAEB(`. Create its
analysis, `StarterAEBRunTransient`, with **AEBSceneTransient** (step 0).

1. Open your `StarterAEB` in code view and write the staged braking. First warn when projected
   contact is less than 2.6 s away. Try −4 m/s² below 1.6 s and −9 m/s² below 0.9 s. What should
   happen when the gap stops shrinking?
2. In your `StarterAEBRun`, replace the ACC pass-through, the two lines above: select the harder
   active request, not the minimum of ACC and an inactive zero. Raise `pedals.emergency` only when
   AEB wins so it gets the faster downward pedal-command ramp.
3. Save, press ▷ on your `StarterAEBRun` › `StarterAEBRunTransient`, then run CCRs at 50 km/h and
   read its checkpoint:

   ```julia
   x = aeb_trace(aeb_run(:ccrs50; bench = MyCar.StarterAEBRun));
   aeb_checkpoint(x)
   ```

4. Repeat for every case in `AEB_CASES` and for `:follow`. Leave out
   `bench = MyCar.StarterAEBRun` to run the reference.

Score all saved samples of **true bumper gap**, not the ideal or estimated range. A minimum ≤ 0
means contact. Stationary and moving target tests start at TTC 4 s; braking-lead tests start at
equal speed and the lead brakes from 1 s until stopped. Trials last 20 s; follow uses the original
62 s slowdown and recovery.

**Hold at a standstill.** For a first-order memory starting at zero, use
`der(m) = ifelse(cond, (1 - m)/τ_rise, -m/τ_decay)` and compare `m` with 0.632 to detect one rise
time constant.

After either braking trigger, a memory state (0.1 s rise, 2 s decay) freezes below 0.5 m/s ego
speed. If memory exceeds 0.01, the reference requests at least 2 m/s² of braking there. The pedal
command remains rate-limited. Hold releases at 0.5 m/s or when disabled (driver takeover); a
departing target alone does not release it. Matching the moving target at 20 km/h is not a stop.
CCRm50 engages four times; CCRm80 engages twice, including hold after stopping.

**The braking lead.** To pass CCRb 12/6, extend the TTC stages with a required-deceleration
trigger. Estimate lead acceleration by differentiating measured lead speed (`v + gap_rate`) with a
0.15 s first-order filter initialized at that speed. While closing, required braking is closing
speed squared divided by twice the gap (floored at 0.1 m), minus estimated lead acceleration,
clipped below at zero. While required braking exceeds 5.5 m/s² and estimated lead braking exceeds
1 m/s², a first-order memory builds toward one. From zero, it takes 0.1 s to trigger the warning
and −9 m/s² request; when the condition drops, the memory decays with a 0.01 s time constant.

Either full stage latches its request. An opening gap only clears it if the estimate is ready and
inferred lead braking is below 1 m/s²; otherwise full braking continues to standstill
(|v| < 0.02 m/s), where the existing hold applies. TTC-only mode latches its own full stage in the
same way. Compare with the reference's TTC stages alone,
`aeb_checkpoint(aeb_trace(aeb_run(:ccrb12_6; use_required = false)))`: TTC alone reaches −1.937 m.

[![StarterAEBRun in code view: acc and aeb point at your StarterACC and StarterAEB, and the last two relations raise pedals.emergency only when AEB wins and pass the harder active request to pedals.a_req.](/lecture/lecture-08/img/step02-aebrun-code.png)](/lecture/lecture-08/img/step02-aebrun-code.png)

::: tip Checkpoint 2

These gaps are reference measurements; the avoidance tests require no collision, not a specific
stopping distance.

| Reference checkpoint | Minimum true gaps (m), in order |
|---|---|
| CCRs, ego 10/20/30/40/50 km/h | 3.125 / 3.932 / 3.870 / 1.834 / 3.072 |
| CCRm, ego 50/80 km/h | 2.450 / 1.491 |
| CCRb, 12 m then 40 m, each at 2/6 m/s² | 0.965 / 8.663; 4.252 / 36.511 |
| Follow | 30.917; no warning or brake request |

Compare the request, continuous command and measured acceleration. From the first full request to
95% of 9 m/s², command/measured delays are 0.099/0.161 s in CCRs50 and 0.102/0.352 s in CCRm80.

Your AEB passes when no minimum true gap reaches zero and the follow run has no warning and no
brake request.

:::

#### Fell behind?

Open `HandsOn08 › ReferenceAEB` in code view and copy its parameters, variables and `relations`
into your `StarterAEB`, keeping your block's name and its `extends` line. From
`HandsOn08 › ReferenceAEBRun`, copy the two `pedals.emergency` and `pedals.a_req` lines over the
pass-through in your `StarterAEBRun`. Save, press ▷, and go on from item 3.

## 3 · Score — 15 min {#step-3}

Lecture deck: [how it is scored](../../lecture-08/index.html#/scoring){target="_self"}

#### Goal

Run every scenario on your controllers at once and see each requirement as a number against its
limit, with pass or fail.

#### Do this

1. Save and press ▷ on any of your diagrams, so the REPL has your latest copies.
2. Load the scoring functions and score your ACC and your AEB bench:

   ```julia
   include(joinpath(pkgdir(VehicleSystemsComponents), "scripts", "handson08_score.jl"))
   result = PracticalScore.score_all(acc = MyCar.StarterACC, aeb_bench = MyCar.StarterAEBRun);
   PracticalScore.scorecard(result)
   ```

3. For each failing run, `result.failures` holds a plot: `last(result.failures[1])()` draws the
   first.

The table compares true gaps, settled following error, overspeed, acceleration, and normal-follow
AEB interventions with their limits. Add `tracked = true` to change longitudinal sensing (step 4),
or `lane = true, keeper = MyCar.StarterLaneKeeper` to score steering and lateral comfort (step 5).
`result.seconds` is the elapsed scenario and scoring time.

**The scoring notebook** shows the same table with one click and plots every failing run. Copy it
into your `MyCar` folder once, from the REPL:

```julia
write("08-scoring.pluto.jl", read(joinpath(pkgdir(VehicleSystemsComponents), "notebooks", "lecture08", "08-scoring.pluto.jl")))
```

Studio 3.5.1 does not open Pluto notebooks itself: its NOTEBOOKS list shows Jupyter notebooks
only. Start Pluto from Studio's REPL instead, so the notebook runs on the Dyad Julia. Close the REPL
tab, press F1 › **Dyad: Open Julia REPL** for a fresh one, and run:

```julia
using Pkg; Pkg.activate(temp = true); Pkg.add("Pluto")
import Pluto; Pluto.run(notebook = "08-scoring.pluto.jl")
```

Pluto opens the notebook in your web browser; if it does not, open the `localhost:1234` link it
prints. The notebook runs in the project that holds it, your `MyCar`, and scores your `StarterACC`,
`StarterAEBRun` and `StarterLaneKeeper` by those names; the line under its title says which it
found. Opening it runs every cell once, scoring Student without extras, which takes several minutes.
To change that, choose Student or Reference and press **Run all**. Enable the tracker to change
longitudinal sensing or lane keeping to score steering and lateral comfort. Failed scenarios with
traces have diagnostic plots; the notebook reports elapsed scenario and scoring time. The notebook
runs in a second Julia process beside the REPL. When you are done, press Ctrl+C in the REPL to stop
Pluto, then close that REPL tab and open a fresh one for the steps that follow.

::: tip Checkpoint 3

Every row shows ✓. With the reference controllers, `PracticalScore.score_all(student = false)`
gives 35 rows, all passing.

:::

## 4 · Tracker swap (extension) — 10 min {#step-4}

Lecture deck: [track confirmation](../../lecture-08/index.html#/track-confirmation){target="_self"}

#### Goal

Swap the ideal sensor for the Lecture 7 tracker, change nothing else, and see which tests your
controllers still pass with real sensing.

#### Do this

`ACCScene`, which your scene copies extend, declares `sensor = IdealGapSensor()`. The helpers swap
it for `TrackedGapSensor()` when you add `tracked = true`; ACC and AEB inherit this line, so one
keyword changes both. Lecture 7 step 4 uses `RadarCameraRangeRateTracker` because radar Doppler
measures gap rate directly. No AEB setting changes. Do not change the controller gains, tracker
prior, or sensor noise seeds.

```julia
x = acc_trace(acc_run(:follow; controller = MyCar.StarterACC, tracked = true));
acc_checkpoint(x, :follow)
x = aeb_trace(aeb_run(:ccrs50; bench = MyCar.StarterAEBRun, tracked = true));
aeb_checkpoint(x)
```

Leave out `controller` and `bench` to run the reference with the tracker, as in the tables below.
The course repository's `handson08_tracked` regression group runs the full comparison and prints
estimate-minus-truth errors; it takes about 40 minutes, so run single cases here.

Swapping the sensor alone keeps confirmation enabled. The tracked AEB column below shows what
happens if you then disable it (`confirm_track = false`, on the reference). Compare with
`aeb_run(case; tracked = true)`: the lead-speed filter runs during acquisition, but the AEB ignores
its acceleration estimate until the track has settled. TTC warning and braking remain available
throughout.

::: tip Checkpoint 4

| Case | Checkpoint | Ideal | Tracked | Result |
|---|---|---:|---:|---|
| ACC constant | settled gap error (m) | <0.001 | 0.056 | pass |
| ACC slow–recover | settled gap errors (m) | 0.222 / 0.019 | 0.236 / 0.068 | pass |
| ACC mode switch | settled gap error (m) | 0.228 | 0.245 | pass |
| ccrs10 | minimum true gap (m) | 3.125 | 10.074 | clearance passes; premature full braking |
| ccrs20 | minimum true gap (m) | 3.932 | 19.355 | clearance passes; premature full braking |
| ccrs30 | minimum true gap (m) | 3.870 | 27.771 | clearance passes; premature full braking |
| ccrs40 | minimum true gap (m) | 1.834 | 35.290 | clearance passes; premature full braking |
| ccrs50 | minimum true gap (m) | 3.072 | 40.861 | clearance passes; premature full braking |
| ccrm50 | minimum true gap (m) | 2.450 | 27.153 | clearance passes; premature full braking |
| ccrm80 | minimum true gap (m) | 1.491 | 47.586 | clearance passes; premature full braking |
| ccrb12_2 | minimum true gap (m) | 0.965 | 0.957 | clearance passes |
| ccrb12_6 | minimum true gap (m) | 8.663 | 5.499 | clearance passes |
| ccrb40_2 | minimum true gap (m) | 4.252 | 4.030 | clearance passes |
| ccrb40_6 | minimum true gap (m) | 36.511 | 29.848 | clearance passes |
| follow | minimum true gap (m) | 30.917 | 30.898 | pass; zero brake and warning samples |

With 0.8 s confirmation, stage times are measured from initialization. A dash means the request
never reached that stage; there is no first-full TTC in that case.

| Case | Warning (s) | −4 (s) | −9 (s) | True TTC at first −9 (s) | Minimum true gap (m) |
|---|---:|---:|---:|---:|---:|
| CCRs 10 | 1.400 | 2.500 | — | — | 3.107 |
| CCRs 20 | 1.400 | 2.420 | — | — | 4.109 |
| CCRs 30 | 1.410 | 2.420 | — | — | 3.977 |
| CCRs 40 | 1.410 | 2.420 | 4.090 | 0.945 | 2.910 |
| CCRs 50 | 1.410 | 2.410 | 3.580 | 0.892 | 2.980 |
| CCRm 50 | 1.400 | 2.420 | — | — | 2.709 |
| CCRm 80 | 1.410 | 2.410 | 3.420 | 0.895 | 1.445 |
| CCRb 12/2 | 2.840 | 3.250 | — | — | 0.957 |
| CCRb 12/6 | 1.674 | — | 1.674 | 2.657 | 5.499 |
| CCRb 40/2 | 5.250 | 5.950 | 6.264 | 1.314 | 4.030 |
| CCRb 40/6 | 1.943 | — | 1.943 | 6.641 | 29.848 |
| follow | — | — | — | — | 30.898 |

For CCRb and follow, turning confirmation off leaves all entries unchanged to the precision shown.

Clearance alone misses the failure. Each CCRs and CCRm run starts at 4 s true TTC. Without
confirmation, warning and full braking arrive together after 0.100 s (3.90–3.92 s true TTC),
without partial braking. Inspect `sensor.gap_rate`, `lead.gap_rate`, `aeb.raw_lead_accel`, and
`aeb.required` at the first radar update. The filter starts at zero relative speed. In CCRs50, the
first Doppler update looks like −93.36 m/s² of lead acceleration, although the lead is parked.
Without the plausibility limit, required deceleration would reach 95.10 m/s². Even with the
−10 m/s² clamp, it exceeds the 5.5 m/s² threshold long enough to trigger full braking. In normal
following, the initial relative speed is zero: rate error reaches 0.264 m/s in magnitude, but
neither a warning nor a brake request occurs.

:::

## 5 · Lane keeping (extension) — 25 min {#step-5}

Lecture deck: [the look-ahead law](../../lecture-08/index.html#/look-ahead-law){target="_self"}
· [lane keeping requirements](../../lecture-08/index.html#/lane-keeping-requirements){target="_self"}

#### Goal

Steer the car around a curved road on the lane offset measured ahead of it, within the band, without
weaving, and within the comfort limits.

#### Given

`HandsOn08 › StarterLaneScene`: the car on the curved road with the reference ACC holding the gap,
an ideal lane sensor, and `keeper`, a `StarterLaneKeeper`. It commands zero steering-wheel angle
(radians, before the car's actuator). The lead integrates a constant 80 km/h along the route,
initially 42 m bumper to bumper. ACC compares its station with the ego's projected station, not its
world x position.

Station is distance along the lane center. From the entry straight, curvature ramps up at
350–400 m, holds left at 400–470 m, ramps through zero at 470–570 m, and holds right at
570–760 m. It ramps back through zero at 760–860 m, holds left at 860–930 m, and ramps to zero at
930–980 m. The final straight continues to 1,400 m. With 247 m plateau radius at 80 km/h, the
ideal centerline demands about 2 m/s² laterally (v²/R); score the actual car, not this geometric
estimate.

[![Your StarterLaneScene copy as it opens: lead, the gap sensor, acc and pedals along the top as in the ACC scene; below them the lane sensor feeds the look-ahead offset and heading error into keeper, whose steer output runs to ego.](/lecture/lecture-08/img/step05-lane-canvas.png)](/lecture/lecture-08/img/step05-lane-canvas.png)

#### Do this

Duplicate `StarterLaneKeeper` and `StarterLaneScene` into your `MyCar`, point your
`StarterLaneScene` at your `StarterLaneKeeper` (the line that starts `keeper =`), and create its
analysis, `StarterLaneSceneTransient`, with **LaneSceneTransient** (step 0).

1. In your `StarterLaneKeeper`, replace `steer = 0.0`. Steer = −K · y_L, where y_L is the
   measured look-ahead offset. On a straight lane at small angles, y_L ≈ y + Lψ with both errors at
   the car. Do not add heading to the sensor offset again. The reference uses K = 0.65 rad/m without
   curvature feed-forward.
2. Save, press ▷ on your `StarterLaneScene` › `StarterLaneSceneTransient`. If the solve reports
   `Success`, the automatic plot error `lane normal projection did not converge` is harmless.
3. Score the saved solution instead:

   ```julia
   include(joinpath(pkgdir(VehicleSystemsComponents), "scripts", "handson08_lane.jl"))
   score_lane(solution)
   ```

   Or run your keeper from the REPL without ▷:
   `score_lane(lane_run(; controller = MyCar.StarterLaneKeeper))`. `lane_run(4.0)` runs the
   reference at another preview.

Grade the chassis center (zero preview), regardless of the controller's look-ahead. Over the full
road, allow ±0.5 m, at most 12 reversals, and at most 90°/s. These are exercise limits. Count a
reversal after 0.5° of travel back from a running wheel extreme; the first motion establishes
direction. Rate uses successive saved actuator samples.

UN R79 addresses steering equipment. For continuously assisting steering (ACSF B1), its
passenger-car lateral acceleration limit is 3 m/s² and its lateral jerk limit is 5 m/s³ averaged
over 0.5 s. We use these as classroom benchmarks, not a type-approval test. Use the peak absolute
lateral acceleration. For jerk, take the largest magnitude of the change in lateral acceleration
across any full 0.5 s window, divided by 0.5 s (not the peak instantaneous jerk).

::: tip Checkpoint 5

| Preview | Offset (m) | Reversals | Rate (°/s) | Accel. (m/s²) | Jerk (m/s³) |
|---|---:|---:|---:|---:|---:|
| 4 m | 0.545 | 32 | 23.9 | 2.924 | 3.043 |
| 12 m | 0.164 | 4 | 7.5 | 2.115 | 1.058 |
| 30 m | 1.269 | 3 | 6.0 | 1.993 | 0.863 |

At 4 m, the chassis crosses both edges of the band. Even on the exit straight, it swings more than
0.18 m to alternating sides of center nine times. The wheel reverses 32 times over the full road.
At 30 m, it cuts inside the right bend. Only the 12 m preview meets all five limits.

:::

#### Fell behind?

Open `HandsOn08 › ReferenceLaneKeeper` in code view and copy its parameter and equation into your
`StarterLaneKeeper`. Save, press ▷, and go on from item 3.

## 6 · Half car and belt (demonstration) — 5 min {#step-6}

Lecture deck: [the half car](../../lecture-08/index.html#/half-car-intro){target="_self"}
· [pretensioner on the half car](../../lecture-08/index.html#/pretensioner-half-car){target="_self"}

Demonstration only: **no edits here**. Run the stop and the rough road in the REPL, and compare stop
pitch and belt tension with seat acceleration on the road:

```julia
stop_run = H08.HalfCarStopTransient();
road_run = H08.HalfCarRoadTransient();
```

The half car reads the CCRs 50 km/h reference stop. Positive pitch raises the nose; braking gives
negative pitch. The half car does not send suspension forces or belt tension to the planar car.

| Quantity | Value | Basis |
|---|---:|---|
| Reference mass | 1500 kg | `Vehicle/Planar/PlanarBEVDrive.dyad`, `m` |
| CG to front / rear axle | 1.2 / 1.5 m | `Vehicle/Planar/PlanarCar.dyad`, `a` and `b` |
| Wheelbase | 2.7 m | Sum of the two CG distances |
| Effective CG height | 0.55 m | `Lecture3/PlanarOpenLoop.dyad`, `steady_4_lt` |

Only the half car uses this CG height. The planar model retains its `h_cg = 0` default. At 50 km/h
the road takes 0.1944 s to travel one wheelbase.

Seat comfort is the RMS of vertical acceleration after ISO 2631-1 Wk weighting. The four sections
use the ISO 8041-1 Wk frequency-weighting parameters: 0.4 Hz high-pass and 100 Hz low-pass
(Butterworth), 12.5/12.5 Hz acceleration-to-velocity transition (Q = 0.63), and 2.37/3.35 Hz upward
step (both Q = 0.91). The regression drives the digital filter with sines and compares settled RMS
gains to the nominal ISO values, independently of the suspension.

| Half-car parameter | Value | Modeling basis |
|---|---:|---|
| Pitch inertia | 2400 kg·m² | Sprung-body radius of gyration 1.37 m |
| Axle masses (front/rear) | 75/70 kg | Lumped unsprung pairs |
| Suspension rates | 72/58.5 kN/m | Front-biased support; loaded body near 1.5 Hz |
| Suspension damping | 4500/4000 N·s/m | Body damping ratio near 0.30 |
| Tire rates | 400 kN/m per axle | Axle hop near 12 Hz |
| Seat | 75 kg, 0.35 m ahead of CG | Occupied seat at the driver's station |
| Seat rate and damping | 60 kN/m, 900 N·s/m | 4.5 Hz isolated seat mode |
| Longitudinal torso | 40 kg | Upper-body share of driver mass |
| Postural support | 1800 N/m, 150 N·s/m | Compliant return to upright |
| Seated friction | 245 N; 0.5 mm/s smoothing | Supports partial braking before full AEB |
| Belt | 18 kN/m, 300 N·s/m | Compliant, damped, tension only |
| Slack and take-up | 60 mm; 5 ms time constant | 95% taken up in 15 ms at full AEB |

The pretensioner follows `aeb.full_active`. The braking moment uses the full 1500 kg; subtracting
the two axles and occupied seat leaves 1280 kg for the sprung body. The passive scenarios bind both
axle forces to zero; the active benches connect actuator outputs instead. Equal and opposite
actuator forces act on body and axle.

The rough road sums 32 log-spaced spatial bands from 0.02 to 4 cycles/m, with fixed phases
(seed 320). Each cosine has amplitude √(2 Gd Δn), with ISO 8608 slope 2 and class B/C reference PSD
64/256 × 10⁻⁶ m³ at 0.1 cycles/m. Both axles see the same surface at different positions. Over
12 s from rest at 50 km/h, Wk RMS is 0.480/0.959 m/s² (B/C). On a separate 0.5 m long cosine bump
the unsprung displacement peaks are 0.194 s apart. The bump height is limited to 20 mm to keep both
tires loaded at 50 km/h.

## 7 · Active suspension (demonstration) — 5 min {#step-7}

Lecture deck: [the half-car model](../../lecture-08/index.html#/half-car-model){target="_self"}
· [scoring the suspension](../../lecture-08/index.html#/suspension-scoring){target="_self"}

Teaching demonstration: **no edits here**. Run the `RoadTransient` and `StopTransient` analyses for
each prefix, `Passive`, `Skyhook`, `AntiDive` and `Preview`, in the REPL, and compare pitch and seat
acceleration. For example:

```julia
preview = H08.PreviewRoadTransient();
```

Each axle uses the same `AxleControl` interface (body velocity at the axle, braking request,
arrival-aligned road height → commanded force). The actuator tracks `4000 tanh(command/4000)` N
with a 6 ms lag. Passive commands zero; skyhook opposes body velocity with 8.5 kN·s/m per axle.
Anti-dive commands a front/rear couple of ∓(1500 × 0.55 / 2.7) times the signed AEB request. The
request fades linearly over the last 1 m/s so standstill brake hold commands no pitch moment.
Preview predicts wheel displacement and speed from the tire spring and unsprung mass. It commands
−0.60(kz + cv) using the respective axle rates, leaving 40% of the suspension impedance in the
predictor. At 50 km/h the camera sees 1 m (72 ms) ahead; the rear follows the front by 2.7 m
(194 ms). Replay the stored spatial profile one actuator time constant before arrival.

| Controller | Peak stop pitch (°) | Class B + 20 mm bump, seat Wk RMS (m/s²) | Peak front / rear force (kN) |
|---|---:|---:|---:|
| Passive | 2.774 | 0.479 | 0 / 0 |
| Skyhook | 2.157 | **0.462** | 1.380 / 1.523 |
| Anti-dive | **1.069** | 0.479 | 2.385 / 2.385 |
| Preview | 2.774 | **0.239** | 2.400 / 2.322 |

From 5 s onward both anti-dive forces are below 0.001 N, and final pitch is within 0.001° of level.
Forces are absolute maxima across both scenarios. During rear-wheel passage over the bump, preview
lowers peak body acceleration above the rear axle from 4.88 to 3.30 m/s².
