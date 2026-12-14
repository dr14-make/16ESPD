# Hands-on 08: adaptive cruise control

Open `VehicleSystemsComponents.HandsOn08`. The planar battery-electric car starts at 20 m/s on a straight road. A scripted lead starts at the same speed, with 42 m between bumpers. The ideal sensor reports that gap and its rate (lead speed minus ego speed), with zero range variance. A negative rate means the cars are closing.

**After each edit:** Save, then press ▷ on any of your diagrams (or F1 › Dyad: Compile, then restart the REPL). Only then will the REPL see your changes. Run snippets from the project root and repeat the helper include after a restart.

## Scoring

Open `notebooks/lecture08/08-scoring.pluto.jl` in Pluto with the Dyad Julia kernel. After compiling your controller, choose Student or Reference and press **Run all**. The table compares true gaps, settled following error, overspeed, acceleration, and normal-follow AEB interventions with their limits. Enable the tracker to change longitudinal sensing or lane keeping to score steering and lateral comfort. Failed scenarios with traces have diagnostic plots; the notebook reports elapsed scenario and scoring time.

## 1: follow the lead without exceeding the set speed

Starter: `StarterFollow`, analysis `StarterFollowTransient`. Edit **only `StarterACC`** in `StarterACC.dyad`. Its zero acceleration request is not zero throttle: the given lower level compensates for drag and rolling resistance. It maps positive force to throttle and negative force to the car's regenerative and friction brake blend.

Keep the ports: `gap` in meters, `gap_rate`, `v` and `v_set` in m/s, and `a_req` in m/s². Try a speed request proportional to `v_set − v`. For the gap request, combine the error from `2 + 1.8 v` meters with the signed gap rate. Choose the smaller request and limit it to −3.5 through +2 m/s². Tune your gains; keep the car and the lead unchanged.

Save, then press ▷ on any of your diagrams (or F1 › Dyad: Compile, then restart the REPL). Then run from the project root in Julia:

```julia
include("scripts/handson08.jl")
x = acc_trace(acc_run(:follow; student = true));
acc_follow_plot(x)
acc_checkpoint(x, :follow)
```

Use `acc_mode_plot(x)` to compare the two requests. Name the intermediate variables `a_speed` and `a_gap` so the helper can find them.

Repeat with `:constant` and `:switch`. Omit `student = true` to run `ReferenceACC` (`References.dyad`). The set speed is 24 m/s. The constant lead stays at 20 m/s. The follow lead slows to 16 and recovers to 20; the switch lead accelerates to 26. In the switch run, look for the speed request to take over and the gap to open, rather than expecting continued time-gap tracking.

These gaps are reference measurements; the avoidance tests require no collision, not a specific stopping distance.

| Reference checkpoint | Constant | Slow and recover | Mode switch |
|---|---:|---:|---:|
| Worst settled gap error (m) | <0.000004 | 0.222 | 0.228 |
| Maximum ego speed (m/s) | 20.641 | 20.641 | 23.99999983 |
| Requested acceleration, min / max (m/s²) | −0.094 / +0.891 | −0.629 / +0.891 | −0.094 / +0.891 |
| Measured acceleration, min / max (m/s²) | −0.204 / +0.696 | −0.629 / +0.696 | −0.204 / +0.877 |

Score the last five seconds of the constant run, the last five seconds of the slow and recovered plateaus, and the five seconds before the switch lead accelerates. Each must stay within 2 m of desired gap. Speed and comfort checks use all saved solver samples. The switch gap opens by 10.00 m over the final five seconds.
## 2: brake for a rear-end hazard without interrupting normal following

Starter: `StarterAEBRun`, analysis `StarterAEBTransient`. ▷ on `AEBTransient` runs the reference. Use `student = true` in the helper below.
Edit `StarterAEB` in `StarterAEB.dyad`. Read `gap` (m), `gap_rate` and own speed `v` (m/s).
Return a negative `a_req` (m/s²) to brake, zero for no request, and a Boolean `warning`.
First warn when projected contact is less than 2.6 s away. Try −4 m/s² below 1.6 s and
−9 m/s² below 0.9 s. What should happen when the gap stops shrinking?

Save, then press ▷ on any of your diagrams (or F1 › Dyad: Compile, then restart the REPL).

Replace the ACC pass-through in `StarterAEBRun` (`AEB.dyad`): select the harder active request, not the minimum of
ACC and an inactive zero. Raise `pedals.emergency` only when AEB wins so it gets the faster downward pedal-command ramp.
The follow bench uses your `StarterACC` or the reference `ReferenceACC`.
In all three CCR scenarios only the speed loop runs, set to ego start speed. Setting the speed alone would
leave gap regulation active and let ACC avoid the hazard before AEB is tested.

Save, then press ▷ on any of your diagrams (or F1 › Dyad: Compile, then restart the REPL).

```julia
include("scripts/handson08.jl")
x = aeb_trace(aeb_run(:ccrs50; student = true));
aeb_checkpoint(x)
```

Repeat for `AEB_CASES` and `:follow`; omit `student = true` for the reference. Score all saved
samples of **true bumper gap**, not the ideal or estimated range. A minimum ≤ 0 means contact.
Stationary and moving target tests start at TTC 4 s; braking-lead tests start at equal speed and the lead brakes from
1 s until stopped. Trials last 20 s; follow uses the original 62 s slowdown and recovery.
For a first-order memory starting at zero, use `der(m) = ifelse(cond, (1 - m)/τ_rise, -m/τ_decay)` and compare `m` with 0.632 to detect one rise time constant.

After either braking trigger, a memory state (0.1 s rise, 2 s decay) freezes below 0.5 m/s ego speed.
If memory exceeds 0.01, the reference requests at least 2 m/s² of braking there. The pedal
command remains rate-limited. Hold releases at 0.5 m/s or when disabled (driver takeover);
a departing target alone does not release it. Matching the moving target at 20 km/h is not
a stop. CCRm50 engages four times; CCRm80 engages twice, including hold after stopping.

To pass CCRb 12/6, extend the TTC stages with a required-deceleration trigger. Estimate lead
acceleration by differentiating measured lead speed (`v + gap_rate`) with a 0.15 s first-order
filter initialized at that speed. While closing, required braking is closing speed squared divided
by twice the gap (floored at 0.1 m), minus estimated lead acceleration, clipped below at zero.
While required braking exceeds 5.5 m/s² and estimated lead braking exceeds 1 m/s²,
a first-order memory builds toward one. From zero, it takes 0.1 s to trigger the warning
and −9 m/s² request; when the condition drops, the memory decays with a 0.01 s time constant.
Either full stage latches its request. An opening gap only clears it if the estimate is ready and inferred lead braking
is below 1 m/s²; otherwise full braking continues to standstill (|v| < 0.02 m/s), where the
existing hold applies. TTC-only mode latches its own full stage in the same way. Compare with
`aeb_run(:ccrb12_6; use_required = false)`: TTC alone reaches −1.937 m.

These gaps are reference measurements; the avoidance tests require no collision, not a specific stopping distance.

| Reference checkpoint | Minimum true gaps (m), in order |
|---|---|
| CCRs, ego 10/20/30/40/50 km/h | 3.125 / 3.932 / 3.870 / 1.834 / 3.072 |
| CCRm, ego 50/80 km/h | 2.450 / 1.491 |
| CCRb, 12 m then 40 m, each at 2/6 m/s² | 0.965 / 8.663; 4.252 / 36.511 |
| Follow | 30.917; no warning or brake request |

Compare the request, continuous command and measured acceleration. From the first full request
to 95% of 9 m/s², command/measured delays are 0.099/0.161 s in CCRs50 and 0.102/0.352 s in CCRm80.

## Extra step 1: swap in the Lecture 7 tracker

In `Scenarios.dyad`, change `sensor = IdealGapSensor()` to `sensor = TrackedGapSensor()` in
`ACCScene`. ACC and AEB inherit this line; the lane bench has its own sensor declaration.
Lecture 7 step 4 uses `RadarCameraRangeRateTracker` because radar Doppler measures gap rate directly.
No AEB setting changes. The helper makes the same structural swap with `aeb_run(case; tracked=true)`.
Do not change the controller gains, tracker prior, or sensor noise seeds.

Save, then press ▷ on any of your diagrams (or F1 › Dyad: Compile, then restart the REPL). Rerun the reference scenarios. To test the same substitution without editing the ideal benches, run `x = aeb_trace(aeb_run(:ccrs50; tracked=true));` in the REPL. For the full comparison, use ``run(`julia +dyad-3.5.0 --project=. test/runtests.jl handson08_tracked`)`` in Julia. The group prints estimate-minus-truth errors.

Swapping the sensor alone keeps confirmation enabled. The tracked AEB column below shows what
happens if you then disable it (`confirm_track=false`). Compare with `aeb_run(case; tracked=true)`:
the lead-speed filter runs during acquisition, but the AEB ignores its acceleration estimate until
the track has settled. TTC warning and braking remain available throughout.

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
`aeb.required` at the first radar update. The filter starts at zero relative speed. In CCRs50,
the first Doppler update looks like −93.36 m/s² of lead acceleration, although the lead is parked.
Without the plausibility limit, required deceleration would reach 95.10 m/s². Even with the
−10 m/s² clamp, it exceeds the 5.5 m/s² threshold long enough to trigger full braking. In normal
following, the initial relative speed is zero: rate error reaches 0.264 m/s in magnitude, but
neither a warning nor a brake request occurs.

## Extra step 2: lane keeping

Start with `StarterLaneKeeper` in `LaneKeeping.dyad`: it commands zero steering-wheel angle
(radians, before the car's actuator). Replace that equation. Save, then press ▷ on any of your diagrams (or F1 › Dyad: Compile, then restart the REPL). Run `HandsOn08.StarterLaneTransient()` as shown below.
The lead integrates a constant 80 km/h along the route, initially 42 m bumper to bumper.
ACC compares its station with the ego's projected station, not its world x position.

Steer = −K · y_L, where y_L is the measured look-ahead offset. On a straight lane at small
angles, y_L ≈ y + Lψ with both errors at the car. Do not add heading to the sensor offset again.
The reference uses K = 0.65 rad/m without curvature feed-forward. Grade the chassis center
(zero preview), regardless of the controller's look-ahead.

Station is distance along the lane center. From the entry straight, curvature ramps up at
350–400 m, holds left at 400–470 m, ramps through zero at 470–570 m, and holds right at
570–760 m. It ramps back through zero at 760–860 m, holds left at 860–930 m, and ramps to
zero at 930–980 m. The final straight continues to 1,400 m. With 247 m plateau radius at
80 km/h, the ideal centerline demands about 2 m/s² laterally (v²/R); score the actual car, not
this geometric estimate.

Over the full road, allow ±0.5 m, at most 12 reversals, and at most 90°/s. These are exercise
limits. Count a reversal after 0.5° of travel back from a running wheel extreme; the first motion
establishes direction. Rate uses successive saved actuator samples.

UN R79 addresses steering equipment. For continuously assisting steering (ACSF B1), its
passenger-car lateral acceleration limit is 3 m/s² and its lateral jerk limit is 5 m/s³
averaged over 0.5 s. We use these as classroom benchmarks, not a type-approval test.
Use the peak absolute lateral acceleration. For jerk, take the largest magnitude of the change in
lateral acceleration across any full 0.5 s window, divided by 0.5 s (not the peak instantaneous
jerk).

| Preview | Offset (m) | Reversals | Rate (°/s) | Accel. (m/s²) | Jerk (m/s³) |
|---|---:|---:|---:|---:|---:|
| 4 m | 0.545 | 32 | 23.9 | 2.924 | 3.043 |
| 12 m | 0.164 | 4 | 7.5 | 2.115 | 1.058 |
| 30 m | 1.269 | 3 | 6.0 | 1.993 | 0.863 |

At 4 m, the chassis crosses both edges of the band. Even on the exit straight, it swings more than
0.18 m to alternating sides of center nine times. The wheel reverses 32 times over the full road.
At 30 m, it cuts inside the right bend. Only the 12 m preview meets all five limits.

If the solve reports `Success`, the automatic plot error `lane normal projection did not converge` is harmless. Score the saved solution instead:

```julia
include("scripts/handson08_lane.jl")
import .VehicleSystemsComponents: HandsOn08
result = HandsOn08.StarterLaneTransient();
score_lane(result)
```

The `handson08_lane` regression group also checks the starter and preview comparison.

## Passive half car and belt

Demonstration only: **no edits here**. Press ▷ on `HalfCarStopTransient` and `HalfCarRoadTransient`. Compare stop pitch and belt tension with seat acceleration on the road. In the REPL:

```julia
isdefined(Main, :VehicleSystemsComponents) || @eval using VehicleSystemsComponents
stop_run = VehicleSystemsComponents.HandsOn08.HalfCarStopTransient();
road_run = VehicleSystemsComponents.HandsOn08.HalfCarRoadTransient();
```

The half car reads the CCRs 50 km/h reference stop. Positive pitch raises the nose; braking gives
negative pitch. The half car does not send suspension forces or belt tension to the planar car.

| Quantity | Value | Basis |
|---|---:|---|
| Reference mass | 1500 kg | `Vehicle/Planar/PlanarBEVDrive.dyad`, `m` |
| CG to front / rear axle | 1.2 / 1.5 m | `Vehicle/Planar/PlanarCar.dyad`, `a` and `b` |
| Wheelbase | 2.7 m | Sum of the two CG distances |
| Effective CG height | 0.55 m | `Lecture3/PlanarOpenLoop.dyad`, `steady_4_lt` |

Only the half car uses this CG height. The planar model retains its `h_cg = 0` default.
At 50 km/h the road takes 0.1944 s to travel one wheelbase.

Seat comfort is the RMS of vertical acceleration after ISO 2631-1 Wk weighting. The four
sections use the ISO 8041-1 Wk frequency-weighting parameters: 0.4 Hz high-pass and 100 Hz
low-pass (Butterworth), 12.5/12.5 Hz acceleration-to-velocity transition (Q = 0.63), and
2.37/3.35 Hz upward step (both Q = 0.91). The regression drives the digital filter with sines
and compares settled RMS gains to the nominal ISO values, independently of the suspension.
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

The pretensioner follows `aeb.full_active`. The braking moment uses the full 1500 kg;
subtracting the two axles and occupied seat leaves 1280 kg for the sprung body.
The passive scenarios bind both axle forces to zero; the active benches connect actuator outputs instead. Equal and opposite actuator forces act on body and axle.

The rough road sums 32 log-spaced spatial bands from 0.02 to 4 cycles/m, with fixed phases
(seed 320). Each cosine has amplitude √(2 Gd Δn), with ISO 8608 slope 2 and class B/C reference
PSD 64/256 × 10⁻⁶ m³ at 0.1 cycles/m. Both axles see the same surface at different positions.
Over 12 s from rest at 50 km/h, Wk RMS is 0.480/0.959 m/s² (B/C). On a separate 0.5 m long cosine bump the unsprung displacement peaks are 0.194 s apart.
The bump height is limited to 20 mm to keep both tires loaded at 50 km/h.
### Active suspension

Teaching demonstration: **no edits here**. Press ▷ on the `RoadTransient` and `StopTransient` analyses for each prefix: `Passive`, `Skyhook`, `AntiDive`, `Preview`. Compare pitch and seat acceleration. For example, in the same REPL run `preview = VehicleSystemsComponents.HandsOn08.PreviewRoadTransient();`.

Each axle uses the same `AxleControl` interface (body velocity at the axle, braking request,
arrival-aligned road height → commanded force). The actuator tracks `4000 tanh(command/4000)` N
with a 6 ms lag. Passive commands zero; skyhook opposes body velocity with 8.5 kN·s/m per axle.
Anti-dive commands a front/rear couple of ∓(1500 × 0.55 / 2.7) times the signed AEB request.
The request fades linearly over the last 1 m/s so standstill brake hold commands no pitch moment.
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
Forces are absolute maxima across both scenarios. During rear-wheel passage over the bump,
preview lowers peak body acceleration above the rear axle from 4.88 to 3.30 m/s².
For event traces, run `include("notebooks/lecture08/active_suspension_figures.jl")` then `ActiveSuspensionFigures.main()` in the REPL. Figures go to `figures-lecture08` unless `WRITE_DECK=1` is set before loading the script.
