# Lecture 8 — Driver assistance: design

The design document for Lecture 8, the second of the three closing lectures. Lecture 7
(`lecture-07-plan.md`) builds the perception this lecture acts on; Lecture 9 (`lecture-09-plan.md`)
runs the same functions camera-only against fusion and adds a degradation rule.

| Document | Holds |
|---|---|
| `lecture-08-plan.md` (this file) | scope, thesis, settled decisions, model, practical, notebooks, deck |
| `research_notes/Active safety/pptx-audit.md` | slide-by-slide inventory of the two source decks, errors and gaps |
| `HANDOVER.md` | solver and compile pitfalls of the planar car |

Epic #311. Children: #312 this document, #313 ACC end to end, #169 scoring notebook, #314 AEB on the
Euro NCAP rear tests, #315 the Lecture 7 tracker swap, #316 curved road, #317 lane keeping,
#318 string-stability notebook, #319 brake-or-steer figure, #320 half car with driver and
pretensioner, #321 active-suspension demo, #322 deck.

## Source and scope

`materials/ActiveSafty/5. Driver comfort and assist system.pptx`, slides 9 and 19–27 (assistance
list, cruise control, ACC, lane departure warning and keeping, intelligent speed adaptation), and
`4. Active and Passive Safety systems.pptx`, slide 7 (pretensioner). Both are 2000s-era and wrong in
places; the audit lists every error.

The source has no AEB, no string stability, no control law for any function, and ACC time gaps of
"2, 3 or 4 seconds" that ISO 15622 contradicts. Those are the lecture, from the sources in the
audit's section 4. Students never see the source decks: the deck states the corrected facts and does
not refer to the old slides.

How the real functions behave (ISO 15622, UN R152 and R79, FMVSS 127, Euro NCAP 2023–25 and 2026,
owner's manuals), with a confidence tag on every number, is in
[`lecture-08-real-systems-research.md`](lecture-08-real-systems-research.md). The deck and the
practicals take their limits from it.

| Source slide | Deck slide (`slides/decks/lecture-08/`) |
|---|---|
| 5/9 assistance list | `functions`: warn, assist, intervene; `gsr`: what the law requires |
| 5/19 cruise control | `cruise-control`, with the patent dates corrected |
| 5/21 simple CCS structure | `speed-loop`: the request over CAN; the classic box only in the notes |
| 5/22 ACC | `acc-history`, `iso-15622`, `stop-and-go` |
| 5/23 Bosch ACC video | `acc-follow`: our own follow run (#313) |
| 5/24 LDW | `ldw-lka`, `lane-sensors` |
| 5/25 LDW feedback | `lane-feedback` |
| 5/27 ISA | `isa`, now mandatory |
| 4/7 pretensioner | `pretensioners`, tied to AEB full braking |

## Thesis

**The car follows, brakes and steers by itself, and every function is the same three steps: sense,
decide, act. Today is decide. A controller is good when it passes the tests it was written for, not
when it matches a formula.**

ACC holds a constant time gap because that is safe at speed and keeps a column of cars string
stable. AEB stages on time to collision but must look at the required deceleration, because TTC
misjudges a braking lead. Lane keeping steers on the error at a look-ahead, and the look-ahead is
the trade between weaving and cutting corners. Students design ACC and AEB from requirements and
pass/fail tests, the way a supplier does.

## Settled decisions

**S1 — Ego car: the planar BEV; lead car: a scripted point.** The ego is the planar battery-electric
car with motor lag, ABS and ESP on the brake path. It needs start position, heading and speed as
parameters; `RoadBEVDrive` defaults to the origin at rest. The lead car is a point that
follows a speed profile along the road, not a second planar car: gap = lead's distance along the
road − ego's − one car length. Nothing about the lead's dynamics is taught, so a second planar car
would only cost compile time. The five-car string-stability demo is a separate point-mass notebook
(S8).

**S2 — Ideal sensors to pass the tests; the Lecture 7 tracker is a swap.** The ideal sensor passes
the true gap and gap rate through on the same ports as the Lecture 7 trackers (`gap`, `gap_rate`,
`p11`), so extra step 1 replaces one block and changes nothing else (#315). The lane sensor gives
lateral offset and heading error at the look-ahead distance (#316, #317).

**S3 — Sign convention: gap rate, not closing speed.** Every law reads ḋ = v_lead − v, negative
while closing, as the Lecture 7 radar and trackers output it. The gap law on the deck's hint slide
is a = k₁·(d − d_des) + k₂·ḋ. Time to collision is d / (−ḋ) while ḋ < 0. Epic #311 writes
"+ k₂·closing speed"; with this convention that term is + k₂·ḋ.

**S4 — Students write the upper level; the lower level is given.** The student's ACC and AEB output
an acceleration request in m/s². A given block turns it into drive torque or brake pressure:
feed-forward from mass and road load, a small PI on measured acceleration, and a rate limit. The
rate limit also keeps torque steps away from the electric drive, which abort Rodas5P above base
speed (`HANDOVER.md`). Pedal-level output is kept in reserve in case the upper level alone proves
too easy.

**S5 — ACC holds a constant time gap.** d_des = d₀ + h·v with d₀ = 2 m and h = 1.8 s; the request is
the smaller of the speed-mode and gap-mode requests, limited to the comfort band. ISO 15622:2018
§6.2.3.1: the shortest selectable gap is at least 0.8 s, and at least one setting lies in 1.5–2.2 s.
The comfort band, about +2 / −3.5 m/s² at speed, is from the paid part of the standard and not
verified; the deck says "about". Constant distance appears only as the string-stability
counterexample.

**S6 — AEB: students design it; the deck gives staging as a reference.** Euro NCAP-style staging on
time to collision: warning below about 2.6 s, partial braking about 4 m/s² below 1.6 s, full braking
below 0.9 s. The deck also gives the required deceleration, a_req = a_lead + v_c²/(2d), and says why
TTC alone misjudges a braking lead, which is what makes CCRb the hard test. AEB is in control only
while its request is harder than ACC's. Full braking ramps in. Mandatory under GSR 2019/2144.

**S7 — AEB tests: Euro NCAP car-to-car rear, plus a false-brake run.** CCRs (stationary target,
10–50 km/h), CCRm (target at 20 km/h), CCRb (both at 50 km/h, 12 or 40 m, target braking at 2 or 6
m/s²), and a normal ACC follow run in which AEB must not brake. Pass means no collision.

**S8 — String stability: a point-mass notebook, not the planar car.** Five point masses, each behind
a first-order drive lag with its own ACC; the leader brakes; gap errors under constant distance grow
down the column and under constant time gap shrink (#318). It is the deck's buffer section: when
time runs short, show the two figures and move on.

**S9 — Brake or steer is a calculation.** Braking distance v²/(2a_x) against swerve distance
v·√(2w/a_y), dry and wet, with the crossover v* = 2a_x·√(2w/a_y) (#319). Planning a path around an
obstacle is Lecture 9.

**S10 — Half car of our own, driven one way.** Side view, in the spirit of Dyad's PassiveSuspension
example but not reusing it: body heave and pitch, two unsprung masses on tire springs, a seat at the
driver's position, and the driver's torso as one forward mass on a belt with slack. A reversible
pretensioner takes the slack out when AEB goes to full braking. Inputs are the planar car's
longitudinal acceleration, as a pitch moment m·a_x·h_cg, and an ISO 8608 road under the front axle
and one wheelbase later under the rear. Nothing feeds back into the planar car. If the driver and
belt grow past one mass and one belt element, they are dropped and the model keeps vertical motion
only (#320).

**S11 — Active suspension is a lecturer demo.** Force actuators on the half car, four runs of the
same AEB stop and road: passive, skyhook, anti-dive from the braking request, and preview (camera
for the front axle, the front axle for the rear). Scored on body pitch, seat acceleration and the
ISO 2631 frequency-weighted RMS. Built so a student step can be added later (#321).

**S12 — Lane keeping uses a look-ahead law, and is an extra step.** The reference steers from the
measured lateral offset at a look-ahead distance L, where the camera measures the lane; the deck
adds a curvature feed-forward. Too short an L weaves, too long cuts corners. Students choose the
law and L.
At 80 km/h, grade chassis-center offset (±0.5 m), wheel reversals (≤12 at 0.5° excursion),
and peak wheel rate (≤90°/s) as classroom thresholds. Also check peak lateral acceleration
(≤3 m/s²) and absolute lateral jerk averaged over 0.5 s (≤5 m/s³), using UN R79 ACSF B1 as
a benchmark, not claiming approval. ELKS is emergency correction, not continuous centering.

Clothoids ease the car into bends. Station is distance along the lane center. From the entry straight, curvature ramps up at
350–400 m, holds left at 400–470 m, ramps through zero at 470–570 m, and holds right at
570–760 m. It ramps back through zero at 760–860 m, holds left at 860–930 m, and ramps to
zero at 930–980 m. The final straight continues to 1,400 m. With 247 m plateau radius at
80 km/h, the ideal centerline demands about 2 m/s² laterally (v²/R); score the actual car, not
this geometric estimate.

**S13 — Scored by outcome in a Pluto notebook.** For lane keeping, score the full clothoid road,
including the final straight after 980 m. One click runs every scenario on the student's model
and shows a pass/fail table with the measured value next to each limit, plus plots of the
failing runs. Metrics are plain Julia functions on a solution, unit-tested and reused by the
plausibility tests (#169).

## Practical (students, about 90 minutes, starters in `dyad/HandsOn08/`)

Students start from empty blocks with fixed ports; the car, the scripted lead, the ideal sensors and
the lower level are given. The laws on the slides are starting points; only the tests count.

| Step | Students write (starter ports) | Passes when | Checkpoint (reference) |
|---|---|---|---|
| 1 | ACC (in: `gap`, `gap_rate`, `v`, `v_set`; out: `a_req`) | settles to 2 m + 1.8 s × v within 2 m; never above the set speed; inside the ISO 15622 comfort band | Worst settled gap error (constant / slow–recover / switch): 0.000004 / 0.222 / 0.228 m. Max speed 20.641 / 20.641 / 23.99999983 m/s (set 24); whole-run requests −0.629 to +0.891 and measured acceleration −0.629 to +0.877 m/s². |
| 2 | AEB and its hand-over with ACC (in: `gap`, `gap_rate`, `v`; out: deceleration request, `warning`) | no collision in CCRs, CCRm, CCRb; no braking in the follow run; full braking ramps in without stopping the solver | Minimum true gaps over 20 s (m); hold after an emergency stop: CCRs at 10/20/30/40/50 km/h: 3.125/3.932/3.870/1.834/3.072; CCRm at 50/80: 2.450/1.491; CCRb at 2/6 m/s²: 0.965/8.663 (12 m), 4.252/36.511 (40 m); TTC alone makes contact at 12 m and 6 m/s² (−1.937 m). |
| extra 1 | nothing: swap the ideal sensor for the Lecture 7 radar, camera and tracker | the same tests rerun; which fail | ACC settled errors ≤0.246 m; all AEB clearances positive, no follow warnings/brakes. CCRs/m brake fully after 0.100 s at 3.90–3.92 s true TTC without confirmation: the first Doppler update looks like lead deceleration (CCRs50: −93.36 m/s²), failing staged entry without confirmation. By default the 0.8 s track-age gate delays only inferred acceleration; both sensors use the same 0.1 s persistence check to reject brief inferred braking. TTC stays active throughout. See the [case table](../dyad/HandsOn08/README.md#extra-step-1-swap-in-the-lecture-7-tracker). |
| extra 2 | lane keeping on the clothoid road | five limits in S12 | checkpoints below |

Lane checkpoints at 80 km/h (jerk averaged over 0.5 s):

| Preview | Offset (m) | Reversals | Rate (°/s) | Accel. (m/s²) | Jerk (m/s³) |
|---|---:|---:|---:|---:|---:|
| 4 m | 0.545 | 32 | 23.9 | 2.924 | 3.043 |
| 12 m | 0.164 | 4 | 7.5 | 2.115 | 1.058 |
| 30 m | 1.269 | 3 | 6.0 | 1.993 | 0.863 |

The checkpoint column stays empty until each reference is measured (#313, #314, #315, #317).
`dyad/HandsOn08/README.md` becomes the source of truth for each step's edit and checkpoint, as
`dyad/HandsOn07/README.md` is for Lecture 7.

## Notebooks

1. **Scoring** — every scenario on the student's model, the pass/fail table and the failing runs'
   plots; `notebooks/lecture08/08-scoring.pluto.jl` reports elapsed time for the selected runs (#169).
2. **String stability** — five point-mass cars, constant distance against constant time gap, a
   time-gap slider; produces the two deck figures (#318).
3. **Brake or steer** — the two distances against speed, dry and wet, the crossover marked (#319).
4. **Active suspension** — the four runs on the half car, pitch, seat acceleration and ISO 2631 per
   run; can be run live (#321).

## Theory deck

A Slidev deck in `slides/decks/lecture-08/`, one file per section, 69 slides for 90 minutes (#322).
Built as a skeleton first: every figure or measured number that another child produces is a dashed
`TODO(#n)` box naming that child, and each child replaces its own boxes.

| # | Section | Min | Figures from |
|---|---|---|---|
| 01 | What perception hands to control: gap, gap rate, √p11, lane offset and heading; ideal sensors | 3 | |
| 02 | Function map: warn, assist, intervene; GSR 2019/2144 and its dates | 5 | |
| 03 | Cruise control to ACC: two levels, the given lower level, constant time gap, ISO 15622, stop-and-go, speed and gap mode, the gap law, practical step 1 | 20 | #313 |
| 04 | String stability: phantom jam, why constant distance cannot be stable, CACC in one slide | 8 | #318 |
| 05 | AEB: TTC, staging, required deceleration, missed and false brakes, Euro NCAP CCR tests, hand-over with ACC, practical step 2 | 15 | #314 |
| 06 | Brake or steer: two distances, the crossover, why cars brake and only assist steering | 7 | #319 |
| 07 | Pre-crash: pyrotechnic and reversible pretensioners; the driver in an AEB stop | 3 | #320: measured half-car figure |
| 08 | Active suspension: the passive trade-off, ISO 8608 and ISO 2631, the half car, skyhook, anti-dive, preview, cost | 8 | #321 |
| 09 | Lane departure and lane keeping: four functions, sensors, driver feedback, UN R79 and ELKS, the look-ahead law and its tuning, extra step 2 | 15 | #317 |
| 10 | ISA; take-home; the practical and its scoring | 6 | #169 |

## Open for the build

- **`optimize = OptimizationLevel.None()` on every planar-car analysis.** Otherwise the four tire
  corners share one buffer and read the last corner's force with no error (`HANDOVER.md`).
- **Torque steps abort Rodas5P above base speed.** The lower level's rate limit and AEB's ramp keep
  steps away from the electric drive.
- **Start state.** `RoadBEVDrive` exposes `x0`, `y0`, `heading0` and `v0`, all zero by default.
- **Structural parameters cannot be set from an analysis** (dyad 3.5.0, #233). Wrap them in a
  component that `extends` the bench.
- **Compile with dyad-cli 3.5.0** and check `generated/` changed after each `.dyad` edit.
- **Measured here, 62 s constant-lead scene:** library CLI compile 29.97 s; scene setup (symbolic
  simplification and problem construction) 50.46 s fresh, 9.67 s warm. After package import, first
  analysis 143.18 s; same-process rerun 23.78 s.

## Out of scope

- A second planar car, or the lead car running its own ACC.
- Half-car loads feeding back into the planar car's tires.
- Cut-ins, more than one target, and data association (Lecture 9).
- CARLA (`lecture-09-plan.md` § CARLA).
- Obstacle avoidance and path planning (Lecture 9); brake-or-steer stays a calculation.

## Known limits

- One lead, in the ego's lane; the lead's motion is scripted, not simulated.
- Ideal sensors in the graded steps: no noise, no latency, no dropout.
- The half car is driven one way: no load transfer back into the planar car's tires.
- The ISO 15622 comfort and jerk limits are round numbers, not the standard's paid text.
