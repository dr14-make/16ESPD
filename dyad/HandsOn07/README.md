# Hands-on 07: radar and camera tracking

Open `VehicleSystemsComponents.HandsOn07`. Every step builds on `Lecture7.LeadCarScene`: a
straight road, the ego car at 15 m/s, and a lead car that starts 64 m ahead, brakes at 1.5 m/s²
from 2 s, accelerates from 8 s, cruises from 20 s and brakes again from 24 s. The gap closes to
10 m at 14 s and opens to 100 m at 30 s.

`Lecture7.RadarSensor` samples the gap and its rate at 20 Hz with seeded Gaussian noise
(σ_r = 0.4 m, σ_v = 0.1 m/s, `seed = 1`). Its outputs are `range`, `range_rate`, `sample_time`
and `valid`.

Checkpoints are RMS errors over 2–30 s: each sensor sample against the true gap at its sample
time, and the tracker's estimate on every 10 ms filter tick against the true gap at that tick.
The tests check each to within 1 mm.

## 1: radar against the true gap

Starter: `Step1RadarScene`, analysis `Step1RadarSceneTransient`. Plot `radar.range` against
`scene.gap`, then change `radar.seed` and run again.

Reference: `RadarScene`, analysis `RadarSceneTransient`. Radar range RMS error **0.406 m**.

## 2: camera projection and range

Open `Step2CameraScene`; the scene, radar and `Step2Camera` are already wired. In
`Step2CameraScene.dyad`, replace only the two TODO equations in `Step2CameraCore`:

```dyad
pixel_row@clk = f * h / max(target_range@clk, 0.1) + pixel_noise@clk
range@clk = f * h / max(pixel_row@clk, 1.0)
```

The camera samples at 30 Hz with `f = 1100` px, `h = 1.22` m and seeded 1 px noise. The
`max` terms guard the denominators near zero; the inverse uses the **noisy** row. Run
`Step2CameraSceneTransient` and plot `camera.range - scene.gap` against `scene.gap`, using each
sample once and evaluating the true gap at `camera.sample_time`. Overlay the radar error the
same way, at `radar.sample_time`. For fixed pixel noise, the camera's range error spread grows
roughly with gap squared; the radar's stays roughly constant.

Reference: `CameraScene`, analysis `CameraSceneTransient`, with `Lecture7.CameraSensor`.

| Range RMS error | True gap < 20 m | True gap > 40 m |
| --- | ---: | ---: |
| Camera | 0.159 m | 4.449 m |
| Radar | 0.383 m | 0.407 m |

## 3: camera range update

| Reference | Checkpoints (2–30 s) |
| --- | --- |
| `VehicleSystemsComponents.HandsOn07.RadarCameraTracking`, analysis `RadarCameraTrackingTransient` | Fused gap RMS **0.183 m** overall; **0.073 m** below 20 m vs **0.225 m** radar-only. Camera gap gain is about **0.32** near 10 m, **0.14** near 20 m, and averages **0.005** above 40 m. Mean gains cross near **23 m**. |

Plot `tracker.camera_k1` and `tracker.radar_k1` against `scene.gap`. Compare each sensor's gain
on its own update ticks, not the zeros between samples.

## 4: radar range-rate update

| Reference | Checkpoints (2–30 s) |
| --- | --- |
| `VehicleSystemsComponents.HandsOn07.RadarCameraRangeRateTracking`, analysis `RadarCameraRangeRateTrackingTransient` | With Doppler, mean camera gap gain from 10 to 20 m drops from **0.257** to **0.042** (6.2× lower, on camera update ticks). Gap RMS drops from **0.183 m** to **0.040 m** and gap-rate RMS from **0.586 m/s** to **0.094 m/s**. |

Plot `tracker.camera_k1` against `scene.gap` for both steps. Plot `tracker.rate_k2` on radar
update ticks to see how much weight the filter gives Doppler, which measures gap rate directly.

## 5: camera dropout

| Reference | Checkpoints |
| --- | --- |
| `VehicleSystemsComponents.HandsOn07.RadarCameraDropoutTracking`, analysis `RadarCameraDropoutTrackingTransient` | Camera gain is zero during **[12.0, 14.5) s** (true gap **10–13 m**). Gap σ rises from **0.071 m** just before the dropout to **0.201 m** just before it ends, then falls to **0.073 m** at the 16.50 s filter tick. Gap RMS during the window is **0.193 m** vs **0.041 m** in step 3. |

Plot `sqrt(tracker.p11)` and `tracker.camera_k1`. Use the step-3 tracker: radar range still
updates it during the dropout, but radar Doppler is left out so the missing camera updates are
visible in the uncertainty trace.

## 6a: lidar fusion (optional)

| Reference | Checkpoints (2–30 s) |
| --- | --- |
| `VehicleSystemsComponents.HandsOn07.RadarCameraLidarTracking`, analysis `RadarCameraLidarTrackingTransient` | Gap RMS drops from **0.0404 m** in step 4 to **0.0212 m** with lidar. Gap-rate RMS stays near **0.0942 m/s**. Mean lidar gap gain is **0.143** on lidar update ticks. |

Replace the step-4 tracker with `RadarCameraLidarTracker`, keeping the radar and camera wires.
Connect `scene.gap` to `lidar.target_range`, then connect `lidar.range`, `lidar.sample_time` and
`lidar.valid` to the tracker's `lidar_range`, `lidar_sample_time` and `lidar_valid`. Plot
`tracker.lidar_k1` on its update ticks. Set the lidar's `drop_stop` past the end of the run
(with `drop_start = 0`) to compare against step 4 without removing the lidar wiring.

## 6b: write the filter (optional)

Open `Step6WriteFilter` and run `Step6WriteFilterTransient`. As shipped, the predict step holds
its state and the update uses `k1_fixed = 1`, `k2_fixed = 0`; the estimate is the last radar sample,
held. Its gap RMS error is **0.430 m**.

In `Step6WriteFilter.dyad`, replace the five hold equations in `Step6Predict` with the
constant-rate state and covariance prediction. In `Step6RangeUpdate`, replace the fixed gains
with the Kalman gains computed from the predicted covariance and radar range variance `sigma^2`.
Keep the given gate `s` so only fresh, valid radar samples correct the estimate.

Compare `tracker.gap`, `tracker.gap_rate` and `tracker.p11` with `RadarTracking`, analysis
`RadarTrackingTransient`, which uses `Lecture7.RadarTracker`. The completed filter should match it:
gap RMS **0.226 m** against the radar's **0.406 m**, with √mean(p11) **0.193 m**.

Run the `handson07` and `lecture07` test groups after compiling to check the tracking checkpoints.
