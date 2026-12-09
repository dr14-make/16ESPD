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
## Extra step 2: lane keeping

Start with `StarterLaneKeeper` in `LaneKeeping.dyad`: it commands zero steering-wheel angle
(radians, before the car's actuator). Replace that equation and run `StarterLaneTransient()`.
The lead integrates a constant 80 km/h along the route, initially 42 m bumper to bumper.
ACC compares its station with the ego's projected station, not its world x position.

Steer = −K · y_L, where y_L is the measured look-ahead offset. On a straight lane at small
angles, y_L ≈ y + Lψ with both errors at the car. Do not add heading to the sensor offset again. The reference uses K = 0.65 rad/m without curvature
feed-forward. Score chassis-center offset at zero preview, independently of the sensor setting.

| Preview | Peak center offset | Wheel reversals | Peak wheel rate |
|---|---:|---:|---:|
| 6 m | 0.799 m | 23 | 51.4°/s |
| 12 m | 0.226 m | 11 | 43.8°/s |
| 30 m | 1.269 m | 3 | 28.2°/s |

Over the 1,400 m road, allow ±0.5 m, at most 12 reversals, and at most 90°/s (an assumed
exercise limit). Count a reversal after 0.5° of travel back from a running steering-wheel
extreme; the first motion establishes direction. Rate uses successive saved actuator samples.
At 6 m, the chassis swings to alternating sides by more than 0.05 m four times after the last bend.
At 30 m, it cuts inside the right bend (negative offset).

After editing your block, recompile with `npx -y @juliacomputing/dyad-cli@3.5.0 compile .`.
Run `julia +dyad-3.5.0 --project=. scripts/handson08_lane.jl` to score **your** scene against all three limits.
The separate `handson08_lane` regression group checks the untouched starter and the preview comparison.
