# Hands-on 07: radar and camera tracking

Open `VehicleSystemsComponents.HandsOn07`. Every step builds on `Perception.LeadCarScene`: a
straight road, the ego car at 15 m/s, and a lead car that starts 64 m ahead, brakes at 1.5 m/s²
from 2 s, accelerates from 8 s, cruises from 20 s and brakes again from 24 s. The gap closes to
10 m at 14 s and opens to 100 m at 30 s.

`Perception.RadarSensor` samples the gap and its rate at 20 Hz with seeded Gaussian noise
(σ_r = 0.4 m, σ_v = 0.1 m/s, `seed = 1`). Its outputs are `range`, `range_rate`, `sample_time`
and `valid`.

In Dyad Studio, start each step in your own `MyCar`: right-click the starter in COMPONENTS ›
**Duplicate**, then create a `LeadCarTransient` analysis on the copy (▷ › **+ Create New
Analysis**). Duplicate copies one component, so in steps 2 and 6b also duplicate the block you
write and, in the starter copy, drop the `VehicleSystemsComponents.HandsOn07.` prefix from that
block's instance line so it uses your copy.

Checkpoints are RMS errors over 2–30 s: each sensor sample against the true gap at its sample
time, and the tracker's estimate on every 10 ms filter tick against the true gap at that tick.
The tests check each to within 1 mm.

## 1: radar against the true gap

Starter: `Step1RadarScene`, analysis `Step1RadarSceneTransient`. Plot `radar.range` against
`scene.gap`, then change `radar.seed` and run again.

Reference: `RadarScene`, analysis `RadarSceneTransient`. Radar range RMS error **0.406 m**.

## 2: camera projection and range

Open `Step2CameraScene`; the scene and the radar are wired, and so is the camera: `front_end`
samples the gap at 30 Hz, `pixel_noise` adds seeded 1 px noise, and `camera`, a
`Step2CameraCore`, turns them into its outputs. Replace only the two TODO equations in
`Step2CameraCore`:

```dyad
pixel_row@clk = f * h / max(target_range@clk, 0.1) + pixel_noise@clk
range@clk = f * h / max(pixel_row@clk, 1.0)
```

The camera samples at 30 Hz with `f = 1100` px, `h = 1.22` m and seeded 1 px noise. The
`max` terms guard the denominators near zero; the inverse uses the **noisy** row. Rows at or
below 1 px are marked invalid. Run `Step2CameraSceneTransient` and plot `camera.range - scene.gap`
against `scene.gap`, using each sample once and evaluating the true gap at `camera.sample_time`.
Overlay the radar error the same way, at `radar.sample_time`. For fixed pixel noise, the camera's
range error spread grows roughly with gap squared; the radar's stays roughly constant.

Reference: `CameraScene`, analysis `CameraSceneTransient`, with `Perception.CameraSensor`.

| Range RMS error | True gap < 20 m | True gap > 40 m |
| --- | ---: | ---: |
| Camera | 0.159 m | 4.449 m |
| Radar | 0.383 m | 0.407 m |

## 3: camera range update

Open [`Step3RadarCameraTracking.dyad`](Step3RadarCameraTracking.dyad) and run
`Step3RadarCameraTrackingTransient`. The radar already feeds `RadarCameraTracker`; the scene
feeds both sensors. The camera is `Perception.CameraSensor`, so you can continue without finishing
step 2. Delete the `placeholder` block and its connection, then add:

```dyad
connect(camera.pixel_row, tracker.pixel_row)
connect(camera.sample_time, tracker.camera_sample_time)
connect(camera.valid, tracker.camera_valid)
```

Compare with `RadarTrackingTransient`, which uses `RadarTracker` alone. Plot `tracker.camera_k1`
and `tracker.radar_k1` against `scene.gap`, using each gain's own update ticks rather than the
zeros between samples.

**Reference:** `RadarCameraTracking` (`RadarCameraTrackingTransient`). Fused gap RMS is
**0.183 m** overall and **0.073 m** below 20 m, vs **0.225 m** below 20 m for radar alone. Mean
camera gap gain is about **0.32** at 10–11 m, **0.14** at 20–21 m, and **0.005** above 40 m.
The mean camera and radar gains cross near **23 m** (compare adjacent 1 m gap bins).

## 4: radar range-rate update

Open [`Step4RadarCameraRangeRateTracking.dyad`](Step4RadarCameraRangeRateTracking.dyad) and run
`Step4RadarCameraRangeRateTrackingTransient`. The starter has already swapped in
`RadarCameraRangeRateTracker` and kept the step-3 wires. Delete the `placeholder` block and its
connection, then wire `radar.range_rate` to `tracker.range_rate` and `radar.valid` to
`tracker.rate_valid`. Until then the placeholder marks Doppler invalid, so the unedited starter
reproduces step 3.

**Reference:** `RadarCameraRangeRateTracking` (`RadarCameraRangeRateTrackingTransient`). On
camera update ticks at gaps from 10 to 20 m, mean camera gap gain drops from **0.257** to
**0.042** (about **6.2×** lower). Gap RMS drops from **0.183 m** to **0.040 m** and gap-rate RMS
from **0.586 m/s** to **0.094 m/s**. Plot `tracker.camera_k1` against `scene.gap` for both steps;
plot `tracker.rate_k2` on radar update ticks to see how much weight the filter gives Doppler.

## 5: camera dropout

Open [`Step5RadarCameraDropoutTracking.dyad`](Step5RadarCameraDropoutTracking.dyad). All wires
are in place. On `camera`, set `drop_start = 12.0` and `drop_stop = 14.5`. Run
`Step5RadarCameraDropoutTrackingTransient` and plot `sqrt(tracker.p11)` and `tracker.camera_k1`
against time. This uses the step-3 tracker: radar range still updates it during the dropout, but
Doppler is left out so the missing camera updates are visible in the uncertainty trace.

**Reference:** `RadarCameraDropoutTracking` (`RadarCameraDropoutTrackingTransient`). Camera gain
is zero during **[12.0, 14.5) s**, when the true gap is about **10–13 m**. Gap σ rises from
**0.071 m** just before dropout to **0.201 m** just before it ends, then falls to **0.073 m** at
the **16.50 s** filter tick. Gap RMS during the window is **0.193 m** vs **0.041 m** in step 3.

## 6a: lidar fusion (optional)

Open [`Step6aRadarCameraLidarTracking.dyad`](Step6aRadarCameraLidarTracking.dyad) and run
`Step6aRadarCameraLidarTrackingTransient`. The scene already feeds the lidar, and the radar
(including Doppler validity) and camera already feed `RadarCameraLidarTracker`. Delete the
`placeholder` block and its connection, then add the three lidar output wires:

```dyad
connect(lidar.range, tracker.lidar_range)
connect(lidar.sample_time, tracker.lidar_sample_time)
connect(lidar.valid, tracker.lidar_valid)
```

**Reference:** `RadarCameraLidarTracking` (`RadarCameraLidarTrackingTransient`). Gap RMS drops
from **0.0404 m** in step 4 to **0.0212 m** with lidar. Gap-rate RMS stays near **0.0942 m/s**.
Plot `tracker.lidar_k1`: its mean on lidar update ticks is **0.143**.

## 6b: write the filter (optional)

Open `Step6WriteFilter` and run `Step6WriteFilterTransient`. The scene and the radar feed the
filter's parts, wired as `Perception.RadarTracker`: a 100 Hz `clock`, three `Latest` blocks that
hand the radar sample to it, `predict` (`Step6Predict`) and `radar_update` (`Step6RangeUpdate`),
and the holds `hold_gap`, `hold_rate` and `hold_p11`. As shipped, the predict step holds its
state and the update uses `k1_fixed = 1`, `k2_fixed = 0`; the estimate is the last radar sample,
held. Its gap RMS error is **0.430 m**.

Replace the five hold equations in `Step6Predict` with the constant-rate state and covariance
prediction. In `Step6RangeUpdate`, replace the fixed gains with the Kalman gains computed from
the predicted covariance and radar range variance `sigma^2`. Keep the given gate `s` so only
fresh, valid radar samples correct the estimate.

Compare `hold_gap.y`, `hold_rate.y` and `hold_p11.y` with `tracker.gap`, `tracker.gap_rate` and
`tracker.p11` of `RadarTracking`, analysis `RadarTrackingTransient`, which uses
`Perception.RadarTracker`. The completed filter should match
it: gap RMS **0.226 m** against the radar's **0.406 m**, with √mean(p11) **0.193 m**.

Run the `handson07` and `lecture07` test groups after compiling to check the tracking checkpoints.
