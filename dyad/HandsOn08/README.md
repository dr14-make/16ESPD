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
