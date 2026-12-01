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
  infrared, smart sensors) and the inverse-perspective slide (26), plus three perception slides
  from the rest: adaptive high beam (4/37), the rain sensor (5/8), occupant classification (4/16–17).
- **L8** takes cruise control, ACC, LDW/LKS and ISA (5/19–27), and the pretensioner (4/7) as the
  pre-crash handover from AEB.
- **Dropped:** headlamp optics and light physics (4/23–36, 38), HVAC and auxiliary heaters (5/3–7),
  airbag and seatbelt mechanics (4/2–15, 18–22).

Deck 5's sensor slides (10–18) come from a roadside traffic-detection course: the sensors look
down from a gantry, not out of a car. They carry the physics (time of flight, Doppler) and need
the car's view and bands put back (76–81 GHz radar; the 24 GHz band is closed to new cars).
The audit lists the errors to correct.

The decks have no lidar, no FMCW radar, no camera geometry beyond one slide, no detection and no
tracking. Those are the lecture, from the sources in the audit.

## Thesis

**No sensor sees the world. Each measures one slice of it with its own errors, and tracking is how
the car turns noisy slices into a belief it can act on.**

Radar measures range and closing speed directly, works in rain and fog, and is poor at what and
where laterally. Lidar gives exact geometry, no speed in one scan, at a price. The camera gives
meaning (lanes, signs, classes) but no depth; depth is inferred through the projection, and its
error grows with distance squared. Students build the filter that fuses them and watch the gain
move between sensors with range. L9's argument — Tesla bets the missing depth can be learned —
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

**S3 — Students build the sensors; the tracker is given.** The lesson is what each sensor sees
and how fusion weighs it, not the filter algebra. Students write the camera's projection and read
its error against distance; the 2-state Kalman filter (scalar states `gap`, `rate`, `p11`, `p12`,
`p22`, sequential scalar updates, each gain multiplied by its sensor's valid flag, camera
`R = (σ_px·d²/(f·h))²`) comes as finished blocks they wire and switch. The deck explains predict
and update in pictures. Writing the predict step and the range update is an extension for
students who want the algebra.

**S3a — Range rate comes in after fusion, as its own step.** Radar's range rate is so precise
that once it is in the filter the camera's gain falls to about 0.01 at every range
(`research_notes/Lecture 7 theory/detection-tracking.md`). Step 3 therefore fuses radar range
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

**S7 — Old perception slides survive as one slide each**: adaptive high beam, rain sensor and
occupant classification as "sensors the car already has". Everything else from deck 4 is dropped
(see Source and scope).

**S8 — CARLA builds on dyad-carla and stays out of the critical path.** The CARLA work reuses
`~/Projects/carla` (CarlaLink through PythonCall, CameraGeometry, LaneDetection, the UE5
`ue5-dev` nightly, the Cockpit). For L7 it is a sensor showcase in the Cockpit's own browser tab,
linked from the deck: camera with lidar points projected, radar returns, YOLOX boxes, the
tracker against CARLA's ground truth. The end state — the Dyad car running in real time with
CARLA only rendering and sensing — is in `lecture-09-plan.md` § CARLA. The lecture does not
depend on it. The ZMQ link proposed in the detector note is superseded by CarlaLink.

## Live build (students, about 90 minutes, starters in `dyad/HandsOn07/`)

| Step | Students do | Checkpoint |
|---|---|---|
| 1 | open the starter (lead-car scene, radar wired); plot raw radar range against the true gap | radar error spread, by eye |
| 2 | write the camera's projection (pixel row from distance) and its inverse (distance from pixel row); plot the camera's distance error against the gap | error grows with distance squared |
| 3 | wire the radar and their camera into the given tracker; radar alone, then radar plus camera; plot both gains against range | camera gain high up close, near zero far out |
| 4 | switch on the radar's range-rate (Doppler) update | camera gain collapses at every range |
| 5 | set the camera dropout window inside 25 m | `p11` grows during the dropout and recovers after |
| 6 (extension) | wire the lidar in, or write the predict step and radar update into an empty filter | RMS with three sensors; own filter matches the given one |

Checkpoint numbers are measured on the reference model during the build and written here then.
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

A Slidev deck in `slides/decks/lecture-07/`, build steps interleaved.

1. What the car must know: the gap, the closing speed, the lane; why one sensor is not enough.
2. Sensors the car already has: adaptive high beam, rain sensor, occupant classification (S7).
3. Radar: time of flight, Doppler, FMCW, range-Doppler; what it cannot say (deck 5/14–15
   corrected). → step 1
4. Ultrasonic and infrared, briefly (deck 5/16–18).
5. Lidar: time of flight, scanning, point clouds, cost. → step 6
6. Camera: the pinhole chain, calibration, flat-ground depth and its d² error (→ step 2), inverse
   perspective mapping, surround-view stitching (notebook 1).
7. Detection: features to CNNs, what the detector hands over (notebook 2).
8. Tracking: predict and update in pictures, fusion by gain, uncertainty that grows without
   data. → steps 3–5
9. CARLA showcase (link to the Cockpit tab) and wrap-up: what L8 does with the belief.

## Open for the build

- Ego car in L7: a scripted speed profile is enough for tracking; whether it is the L4 planar car
  or a kinematic point is decided when the starter is built.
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
