# Hands-on 08: adaptive cruise control

Open `VehicleSystemsComponents.HandsOn08`. The planar battery-electric car starts at 20 m/s on a straight road. A scripted lead starts at the same speed, with 42 m between bumpers. The ideal sensor reports that gap and its rate (lead speed minus ego speed), with zero range variance. A negative rate means the cars are closing.

## 1: follow the lead without exceeding the set speed

Starter: `StarterFollow`, analysis `StarterFollowTransient`. Edit **only `StarterACC`** in `StarterACC.dyad`. Its zero acceleration request is not zero throttle: the given lower level compensates for drag and rolling resistance. It maps positive force to throttle and negative force to the car's regenerative and friction brake blend.

Keep the ports: `gap` in meters, `gap_rate`, `v` and `v_set` in m/s, and `a_req` in m/s². Try a speed request proportional to `v_set − v`. For the gap request, combine the error from `2 + 1.8 v` meters with the signed gap rate. Choose the smaller request and limit it to −3.5 through +2 m/s². Tune your gains; keep the car and the lead unchanged.

After compiling, run from the project root in Julia:

```julia
include("scripts/handson08.jl")
x = acc_trace(acc_run(:follow; student = true))
acc_follow_plot(x)
acc_checkpoint(x, :follow)
```

Repeat with `:constant` and `:switch`. Omit `student = true` to run `ReferenceACC` (`References.dyad`). The set speed is 24 m/s. The constant lead stays at 20 m/s. The follow lead slows to 16 and recovers to 20; the switch lead accelerates to 26. In the switch run, look for the speed request to take over and the gap to open, rather than expecting continued time-gap tracking.

| Reference checkpoint | Constant | Slow and recover | Mode switch |
|---|---:|---:|---:|
| Worst settled gap error (m) | <0.000004 | 0.222 | 0.228 |
| Maximum ego speed (m/s) | 20.641 | 20.641 | 23.99999983 |
| Requested acceleration, min / max (m/s²) | −0.094 / +0.891 | −0.629 / +0.891 | −0.094 / +0.891 |
| Measured acceleration, min / max (m/s²) | −0.204 / +0.696 | −0.629 / +0.696 | −0.204 / +0.877 |

Score the last five seconds of the constant run, the last five seconds of the slow and recovered plateaus, and the five seconds before the switch lead accelerates. Each must stay within 2 m of desired gap. Speed and comfort checks use all saved solver samples. The switch gap opens by 10.00 m over the final five seconds.
## 2: brake for a rear-end hazard without interrupting normal following

Starter: `StarterAEBRun`, analysis `AEBTransient` with `student = true` in the helper below.
Edit `StarterAEB` in `StarterAEB.dyad`. Read `gap` (m), `gap_rate` and own speed `v` (m/s).
Return a negative `a_req` (m/s²) to brake, zero for no request, and a Boolean `warning`.
First warn when projected contact is less than 2.6 s away. Try −4 m/s² below 1.6 s and
−9 m/s² below 0.9 s. What should happen when the gap stops shrinking?

Replace the ACC pass-through in `StarterAEBRun` (`AEB.dyad`): select the harder active request, not the minimum of
ACC and an inactive zero. Raise `pedals.emergency` only when AEB wins so it gets the faster downward pedal-command ramp.
The follow bench uses your `StarterACC` or the reference `ReferenceACC`.
In all three CCR scenarios only the speed loop runs, set to ego start speed. Setting the speed alone would
leave gap regulation active and let ACC avoid the hazard before AEB is tested.

```julia
include("scripts/handson08.jl")
x = aeb_trace(aeb_run(:ccrs50; student = true))
aeb_checkpoint(x)
```

Repeat for `AEB_CASES` and `:follow`; omit `student = true` for the reference. Score all saved
samples of **true bumper gap**, not the ideal or estimated range. A minimum ≤ 0 means contact.
Stationary and moving target tests start at TTC 4 s; braking-lead tests start at equal speed and the lead brakes from
1 s until stopped. Trials last 20 s; follow uses the original 62 s slowdown and recovery.
After TTC braking, a memory state (0.1 s rise, 2 s decay) freezes below 0.5 m/s ego speed.
If memory exceeds 0.01, the reference requests at least 2 m/s² of braking there. The pedal
command remains rate-limited. Hold releases at 0.5 m/s or when disabled (driver takeover);
a departing target alone does not release it. Matching the moving target at 20 km/h is not
a stop. CCRm50 engages four times; CCRm80 engages twice, including hold after stopping.

TTC staging avoids contact in three CCRb runs. At 12 m and 6 m/s² it brakes too late. Required deceleration in the figure uses
the scripted braking magnitude to explain the hazard; it is not fed to the controller.

| Reference checkpoint | Minimum true gaps (m), in order |
|---|---|
| CCRs, ego 10/20/30/40/50 km/h | 3.125 / 3.932 / 3.870 / 1.834 / 3.069 |
| CCRm, ego 50/80 km/h | 2.450 / 1.493 |
| CCRb, 12 m then 40 m, each at 2/6 m/s² | 0.965 / −1.937 (contact); 2.003 / 3.062 |
| Follow | 30.917; no warning or brake request |

Compare the request, continuous command and measured acceleration. From the first full request
to 95% of 9 m/s², command/measured delays are 0.099/0.163 s in CCRs50 and 0.102/0.352 s in CCRm80.
