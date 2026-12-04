# Lecture 7 — Sensors and tracking: design

The design document for Lecture 7, the first of the three closing lectures. Lecture 8
(`lecture-08-plan.md`) closes ACC, AEB and lane keeping on what this lecture builds; Lecture 9
(`lecture-09-plan.md`) runs the same car camera-only against fusion.

| Document | Holds |
|---|---|
| `lecture-07-plan.md` (this file) | scope, thesis, settled decisions, model, build, deck |
| `research_notes/lecture-07-dyad-feasibility.md` | clocked Kalman filter, multirate sensors, seeded noise and dropouts in plain Dyad, with a compiled probe |
| `research_notes/lecture-07-detector-feasibility.md` | YOLOX through ONNXRunTime.jl on CPU, effort, frame licensing |
| `research_notes/Active safety/pptx-audit.md` | slide-by-slide inventory of the two source decks, errors and gaps |

Spec #278. Build slices: #279 radar-only tracking, #280 camera fusion, #281 dropout, #282 lidar,
#283 camera geometry, #284 stitching, #285 detection, #286 tuning notebook, #287 deck completion,
#288 CARLA showcase.

## Source and scope

`materials/ActiveSafty/4. Active and Passive Safety systems.pptx` (38 slides) and
`5. Driver comfort and assist system.pptx` (27 slides). Both are 2000s-era. Lectures 7–9 use them
as follows:

- **L7** takes the sensor overview of deck 5 (10–18: microwave radar, Doppler, ultrasonic,
  infrared, smart sensors, the spectrum chart 11) and the inverse-perspective slide (26), plus two
  perception slides from the rest: adaptive high beam (4/37) and the rain sensor (5/8) (S7).
- **L8** takes cruise control, ACC, LDW/LKS and ISA (5/19–27), and the pretensioner (4/7) as the
  pre-crash handover from AEB.
- **Dropped:** headlamp optics and light physics (4/23–36, 38), HVAC and auxiliary heaters (5/3–7),
  airbag and seatbelt mechanics (4/2–15, 18–22).

Deck 5's sensor slides (10–18) come from a roadside traffic-detection course: the sensors look
down from a gantry, not out of a car. They carry the physics (time of flight, Doppler) and need
the car's view and bands put back (76–81 GHz radar; the 24 GHz wideband band is closed to new cars).
The audit lists the errors to correct.

The decks have no lidar, no FMCW radar, no camera geometry beyond one slide, no detection and no
tracking. Those are the lecture, from the sources in the audit.

## Thesis

**No sensor sees the world. Each measures one slice of it with its own errors, and tracking is how
the car turns noisy slices into a belief it can act on.**

Radar measures range and closing speed directly, works in rain and fog, and is poor at what and
where laterally. Lidar gives exact geometry, no speed in one scan, at a price. The camera gives
meaning (lanes, signs, classes) but no depth; depth is inferred through the projection, and its
error grows with distance squared. Students build the camera's projection, wire the sensors into
a given tracker that fuses them, and watch the gain move between sensors with range. L9's argument — Tesla bets the missing depth can be learned —
is the same trade, measured.

## Settled decisions

**S1 — Scene: straight road, one lead car, longitudinal only.** The lead car brakes and
accelerates on a script; the state is the gap and the closing speed. Lane lines and lateral
tracking belong to L8, cut-ins and data association to L9.

**S2 — Sensors are clocked Dyad blocks with seeded noise.** Radar gives range and range rate,
camera gives the pixel row of the lead car's bottom edge (`v = f·h/d + noise`, flat ground), each
on its own `PeriodicClock` with `DiscreteComponents` noise seeded for repeatable runs. Each sensor
also outputs its sample time and a valid flag. Lidar is an optional block: accurate range, about
10 Hz, no velocity. The ports are the contract CARLA's middle layer will honor later (S8).

**S3 — Students build the sensors; the tracker is given.** The trackers in `Vehicle.Perception`
are 2-state Kalman filters in plain Dyad: scalar states `gap`, `rate`, `p11`, `p12`, `p22`; sequential
scalar updates, so no matrix inverse; each update's gain is multiplied by its sensor's valid flag.
The camera's `R` grows as `(σ_px·d²/(f·h))²`. Students write the camera's projection and its
inverse, wire the sensors into the trackers and read the gains; the deck explains predict, update
and fusion by gain in pictures and words, without deriving the filter. Writing the predict and the
radar update is extension 6b. The `AlphaBetaFilter` in DiscreteComponents is the lead-in: a Kalman
filter that stopped adapting.

**S3a — Range rate comes in after fusion, as its own step.** Radar's range rate is so precise
that once it is in the filter the camera's gain collapses at every range: from 0.257 to 0.042
at 10–20 m on the reference model (`dyad/HandsOn07/README.md`). Step 3 therefore fuses radar range
with the camera, so the gains visibly shift with distance; step 4 adds range rate and the camera
gain collapses. The lesson: radar's Doppler measures speed directly, which is why radar runs ACC,
and it is the sensor a camera-only car gives up (Lecture 9). The camera dropout sits inside 25 m,
where the camera carries weight.

**S4 — Camera geometry: the full chain in the deck, one line in the model.** The deck and a
Pluto notebook teach intrinsics K, extrinsics (mounting height, pitch, yaw), projection of a 3D
point, checkerboard calibration, and inverse perspective mapping to the bird's-eye view. The Dyad
camera block uses only the flat-ground formula.

**S5 — Surround-view stitching from a synthetic scene.** The notebook builds a flat ground (a
checkerboard, two lane lines, a parking box) in code, renders it through four virtual pinhole
cameras, then maps each image back onto the ground and blends the four into one top view. A pose
slider puts one camera off its calibration and the seam tears. No download, no dataset. Real
surround cameras are fisheye; the deck says in one line that distortion correction comes first.
CARLA's four cameras replace the rendering step later; the stitching code stays.

**S6 — Object detection: theory plus a YOLOX notebook.** Hand-crafted features (HOG, the early
Mobileye era) to CNN detectors, ending on what a detector hands the tracker: a box, a class and a
score at frame rate. The notebook runs YOLOX-nano (Apache-2.0, official ONNX release) through
ONNXRunTime.jl on CPU, about 16 ms a frame. Ultralytics is out: AGPL, and a Python stack on every
machine. One CC0 dashcam still now; a CARLA sequence with ground truth once CARLA runs. The
`detect(model, img)` function is the one the CARLA chain calls.

**S7 — Old perception slides are folded into the sensor sections.** The rain and light sensor
(5/8) is the infrared section's worked example of an optical IR sensor. Adaptive high beam (4/37)
is a usage example in the camera section, not a slide of its own. Seat belt, buckle and occupant
classification (4/16–17) are dropped, as is everything else from deck 4 (see Source and scope).
The spectrum slide (5/11) is redrawn for the car's sensors and opens the deck.

**S8 — CARLA builds on dyad-carla and stays out of the critical path.** The CARLA work reuses
`~/Projects/carla` (CarlaLink through PythonCall, CameraGeometry, LaneDetection, the UE5
`ue5-dev` nightly, the Cockpit). For L7 it is a sensor showcase in the Cockpit's own browser tab,
linked from the deck: camera with lidar points projected, radar returns, YOLOX boxes, the
tracker against CARLA's ground truth. The end state — the Dyad car running in real time with
CARLA only rendering and sensing — is in `lecture-09-plan.md` § CARLA. The lecture does not
depend on it. The ZMQ link proposed in the detector note is superseded by CarlaLink.

**S9 — All perception in L7, all control in L8.** Every sensor section shows its chain from raw
data to objects as block diagrams without math: ultrasonic echo → threshold → cross-echo
trilateration → nearest obstacle; radar ADC samples → range FFT → Doppler FFT → range–Doppler map
→ CFAR → angle → clustering → object list; lidar point cloud → ground removal → clustering → box
fit → object list; camera image → lens correction → detector (YOLOX) → distance by flat ground or
stereo → object list. Object detection, lane detection (bird's-eye view → lane-line fit → lateral
offset and heading at the look-ahead) and lidar localization against an HD map (scan matching,
ICP/NDT) are taught here. L8 consumes these outputs as ideal sensors and opens with a one-slide
recap. Figures for the range–Doppler map with CFAR, lidar clustering, scan matching, the lane fit
and the detector's boxes come from notebooks under their own tickets; until then the deck uses
hand-made diagrams beside named figure slots.

## Live build (students, about 90 minutes, starters in `dyad/HandsOn07/`)

Students work in their own `MyCar`, with the course library added at the guide's tag. They start
each step with Studio's **Duplicate** on the library starter, which writes `MyCar.<Starter>` with
every library name fully qualified but leaves the analysis behind, so they create one from
`LeadCarTransient` on the copy. Duplicate copies one component, not the blocks beside it in the
file, so in steps 2 and 6b the block to write sits directly in the starter: students duplicate
that block too and repoint the one instance line at their copy. Every plot and checkpoint number
is one call into the library's `scripts/handson07.jl`, which students `include` once per REPL and
the `handson07` tests load the same way. A student who falls behind checks out that step's
finished files from the golden MyCar branch `lecture-07-rehearsal`; references run from the REPL
as `H07.<Reference>Transient()` only where a step compares with an earlier one, since ▷ does not
run an analysis of a dependency.

| Step | Students do (starter) | Checkpoint (reference) |
|---|---|---|
| 1 | run the lead-car scene with the radar wired; plot raw radar range against the true gap; change the seed (`Step1RadarScene`) | radar range RMS error 0.406 m, seed 1; range rate about 0.1 m/s (`RadarScene`) |
| 2 | write the camera's projection and its inverse, two equations in `Step2CameraCore`; plot camera and radar range error against the true gap (`Step2CameraScene`) | range RMS error below 20 m / above 40 m: camera 0.159 / 4.449 m, radar 0.383 / 0.407 m (`CameraScene`) |
| 3 | wire the camera's pixel row, sample time and valid flag into the given `RadarCameraTracker`; plot both gains against the gap (`Step3RadarCameraTracking`) | gap RMS 0.183 m overall, 0.073 m below 20 m vs 0.225 m radar alone; mean camera gain 0.32 at 10–11 m, 0.14 at 20–21 m, 0.005 above 40 m; gains cross near 23 m (`RadarCameraTracking`) |
| 4 | wire `radar.range_rate` and `radar.valid` → `tracker.rate_valid` into `RadarCameraRangeRateTracker` (`Step4RadarCameraRangeRateTracking`) | mean camera gain at 10–20 m 0.257 → 0.042 (about 6.2×); gap RMS 0.183 → 0.040 m; gap-rate RMS 0.586 → 0.094 m/s (`RadarCameraRangeRateTracking`) |
| 5 | set the camera dropout to [12.0, 14.5) s on the step-3 tracker; plot √p11 and the camera gain (`Step5RadarCameraDropoutTracking`) | camera gain zero in the window, true gap 10–13 m; σ 0.071 → 0.201 m, back to 0.073 m at 16.50 s; gap RMS in the window 0.193 m vs 0.041 m in step 3 (`RadarCameraDropoutTracking`) |
| 6a (extension) | wire the lidar into `RadarCameraLidarTracker` (`Step6aRadarCameraLidarTracking`) | gap RMS 0.0404 → 0.0212 m; gap-rate RMS stays near 0.0942 m/s; mean lidar gain 0.143 (`RadarCameraLidarTracking`) |
| 6b (extension) | write the predict step and the radar range update in `Step6Predict` and `Step6RangeUpdate` (`Step6WriteFilter`) | gap RMS 0.226 m against the radar's 0.406 m; √mean(p11) 0.193 m; k1 settles at 0.208 (`RadarTracking`) |

`dyad/HandsOn07/README.md` is the source of truth for each step's edit and checkpoint; the
`handson07` tests hold every number above. Errors are RMS over 2–30 s: each sensor sample against
the true gap at its sample time, the tracker on every 10 ms filter tick against the true gap at
that tick. Each wiring starter as shipped reproduces the step before it: step 3 the radar-only
tracker's 0.226 m, step 4 step 3, step 6a step 4. The step-6b starter as shipped scores 0.430 m
(the held radar sample). The radar-only filter's error exceeds its own σ because the lead car's
1.5 m/s² outruns q = 1 and the estimate lags while the gap closes; the filter's σ itself matches
the worked scenario's 0.18–0.19 m.
Pitfalls the probe hit, for the guide: one `clock.y` into two sampler paths fails to compile (use
`ClockPropagator`); a clocked equation that reads no clocked input gets no clock; clocked models
run only through a Dyad `TransientAnalysis`.

## Notebooks

1. **Camera geometry** — K, extrinsics, projection; pixel row to distance and its d² error;
   inverse perspective mapping; synthetic four-camera stitching with a pose slider (S4, S5).
2. **Detection** — YOLOX on the CC0 still, boxes drawn, per-frame scores plotted; the sequence
   version arrives with CARLA (S6).
3. **Filter** — consistency plots and a Q/R slider that reruns the Dyad analysis.

## Theory deck

A Slidev deck in `slides/decks/lecture-07/`, sensor by sensor, the build at the end. Each sensor
section follows one template so students can compare: **theory** (the physics in words and one
diagram, at most one formula, and only where it explains a behavior), **from raw data to objects**
(the processing chain as block diagrams, S9), **subtypes** (short, with the mode of operation),
**advantages and disadvantages** (two columns) and **where it is used** (named systems and cars).
Derivations (FMCW chirp and beat, the range–Doppler map's speed limits, the Kalman predict and
update, the alpha-beta link) live in the speaker notes and the hands-on guide, not on the slides.

1. What the car must know: the spectrum each sensor works in (deck 5/11 redrawn: ultrasonic as
   a separate acoustic strip, radar 76–81 GHz, far-IR thermal, near-IR lidar and rain sensor,
   visible camera), and a top-down car with where each sensor sits and what it is for.
2. Ultrasonic: echo time of flight (R = a·t/2, temperature); chain to the nearest obstacle with
   cross-echo trilateration; parking vs side park-assist sensors.
3. Radar: chirp and beat in words, two-way Doppler (the formula, per km/h with the factor 2);
   chain from ADC samples to the object list, the range–Doppler map and CFAR; long/short range,
   corner, 4-D imaging, 60 GHz in-cabin child presence, chirp settings; the 76–81 GHz band and
   the 24 GHz closure.
4. Infrared: active NIR vs passive FIR night vision; thermal chain to a pedestrian warning; the
   rain and light sensor as the worked example (S7); driver monitoring.
5. Lidar: pulsed time of flight and point clouds; chain to boxes (ground removal, clustering);
   localization against an HD map by scan matching, the Farnsworth frame joke, the cost of maps
   (forward to L9); beam steering subtypes; 905 vs 1550 nm; fog, cost; Waymo, DRIVE PILOT.
6. Camera: flat-ground depth (d ≈ f·h/Δv) and its d² error; chain through the detector to the
   object list (YOLOX, full detection notebook with #285); lane detection to lateral offset and
   heading, the two numbers L8's lane keeping uses; mono, stereo, surround fisheye, in-cabin;
   usage incl. adaptive high beam (S7).
7. No sensor sees everything: the five compared (range, distance, speed, weather, light,
   resolution, classification, cost); tracking as a belief and its uncertainty, the gain as trust
   (k = P/(P+R)), with the model's figures; fusion by gain, Doppler and a dropout. → steps 1–6b
8. Wrap-up: what L8 does with the belief and the lane. The CARLA showcase link joins here (#288).

## Open for the build

- **Ego car: a kinematic point at constant speed** (decided in #279). Tracking needs only the gap
  and its rate; the planar car would add a driver loop and compile time and teach nothing about
  sensors. `Perception.LeadCarScene`: ego at 15 m/s, lead car 64 m ahead, braking and accelerating
  at 1.5 m/s² so the gap runs 64 → 10 m (14 s) → 100 m (30 s), crossing every range once each
  way; the camera dropout can sit at 11–17 s, inside 25 m.
- **Radar ports** (the contract): inputs `target_range`, `target_range_rate`; outputs `range`,
  `range_rate` (positive while the gap opens), `sample_time`, `valid`; parameters `period`
  (structural, 0.05 s), `sigma_r`, `sigma_v`, `seed` (range-rate noise uses `seed + 1`),
  `drop_start`/`drop_stop` (empty by default). Inputs cannot be called `true_…`: the Dyad parser
  reads the prefix as the keyword `true`.
- **Filter as a chain of blocks**: `KalmanPredict` → `RangeUpdate` → feedback into the predict,
  read at `@(clk-1)`; `RadarTracker` wraps it with the 100 Hz clock, the `Latest` blocks and the
  holds (outputs `gap`, `gap_rate`, `p11`). Camera, range rate and lidar are further update
  blocks in the chain. The gate is sample freshness × `valid`.
- **Step-6b starter compiles as a fixed-gain filter** (`k1_fixed = 1`, `k2_fixed = 0`) with a
  hold-only predict. Pass-through placeholders such as `p22 = p22_in` read no clocked input and
  lose their clock (pitfall 2), so every placeholder state is routed through the gate.
- **Same seed, same run**: radar samples are bit-identical between runs; the filter output can
  differ by ~1e-13 because each run recompiles and may order the arithmetic differently. The test
  holds the filter to 1e-9.
- **Coinciding ticks**: a radar sample taken at a time that is also a filter tick is sometimes
  applied one filter tick (10 ms) later, as the two clocks' tick times round apart. Harmless for
  the estimate; visible as a slightly larger gain on those samples.
- **Deck**: sensor by sensor, one template per sensor (see Theory deck).
- **Tag**: the guide pins `lecture-07-dyad-3.5-r4`. `r3` spread and labeled the camera's output
  ports and `r4` moves the camera wires' bends to match; `r2` is the first tag with
  `scripts/handson07.jl`, and `r1` predates it.
- Sensor rates and noise levels start from the theory notes and are confirmed on the reference
  model: radar σ_r 0.4 m and σ_v 0.1 m/s at 20 Hz (Continental ARS 408 scale); camera
  f ≈ 1100 px, h = 1.22 m, σ_px 1 px at 30 Hz; lidar σ_r 0.05 m at 10 Hz; filter 100 Hz.
- The probes behind both feasibility notes live in a session scratchpad and are not kept; the
  notes quote the code that matters.

## Known limits

- One target, longitudinal only; no association, no clutter.
- Ideal pinhole, flat ground, no lens distortion, no pitch motion of the ego car.
- Noise is white and Gaussian; no multipath, no ghost targets, no weather.
- The detector is not in the Dyad loop; the camera block stands in for its output.
