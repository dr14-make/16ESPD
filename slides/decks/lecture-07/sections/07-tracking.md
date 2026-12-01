---
routeAlias: no-sensor-sees-everything
layout: section
---

###### Section 07

# No sensor sees everything

The five side by side; then fusion and tracking: one belief about the world, and how sure the car
is of it.

<!--
Section 07. We have seen five sensors. Now we put them side by side, see that none of them covers
everything, and turn to the step that combines them: tracking. And here you build.
-->

---
routeAlias: sensor-comparison
---

## The five, side by side

<div class="tight">

| | Ultrasonic | Radar | Infrared (thermal) | Lidar | Camera |
|---|---|---|---|---|---|
| **range** | < 5.5 m | up to 300 m | ≈ 300 m | 200–250 m (10 % target) | far, but distance inferred |
| **distance** | measured | measured, ±0.4 m | — | measured, ±5 cm | inferred, error ∝ d² |
| **speed measured directly** | no | **yes**, Doppler | no | no (yes for FMCW) | no |
| **rain, fog, snow** | dirt and ice on the bumper | **barely affected** | reduced | breaks down in fog | reduced; dirty glass |
| **darkness, glare** | unaffected | unaffected | **sees heat in the dark** | own light | suffers |
| **angular resolution** | none per sensor | coarse, 1–4° | low | fine, 0.1° | **finest**, 0.05° |
| **what it is** | no | poor | warm or not | shape | **best**: classes, signs, lanes |
| **cost** | lowest | low | high | high, falling | low |

</div>

> Radar is the only one that measures speed directly; the camera the only one that reads meaning.
> Each covers what another misses: that is the case for **fusion**.

<!--
Here are the five side by side, row by row.

Range: ultrasonic a few meters, radar, thermal and lidar a few hundred, the camera sees far but has
to infer the distance. Distance: measured by ultrasonic, radar and lidar, with lidar the most
accurate; inferred by the camera, with an error growing as the square of distance. Speed: only the
radar measures it directly, by Doppler. Weather: radar barely notices it; lidar breaks down in
fog; the camera suffers. Darkness: the thermal camera even sees better at night than by eye; the
lidar brings its own light; the camera suffers. Angular resolution: the camera is finest, lidar
close, radar coarse. Classification, what the object is: the camera is best by far. Cost: from
ultrasonic, the cheapest, to thermal and lidar, the dearest, with lidar falling fast.

Read down any column and you find a weakness. Read across any row and another sensor covers it.
Radar is the only one that measures speed directly, and the camera the only one that reads meaning.
That is the case for fusion: combining sensors so each covers what another misses.

Fusion needs one more idea: a belief about the world that every sensor can correct. That is
tracking.
-->

---
routeAlias: our-radar
class: big-figure
---

## One sensor, honestly: our radar against the truth

<img src="/figures/07-radar-samples.svg" alt="Three panels from the hands-on reference. Top: the true gap over 30 s, from 64 m down to 10 m at 14 s and up to 100 m, with the radar's 20 Hz samples on it. Middle: four seconds zoomed in, the samples scattered about 0.4 m around the curve. Bottom: the radar's range rate against the true gap rate, a tight band around the curve from minus 9 to plus 9 m/s."/>

<div class="handson">Build 01: run the radar on the scene and plot it against the true gap.
<a href="../lecture/lecture-07/#step-1">page: step 1</a> · reference <code>HandsOn07.RadarScene</code></div>

<!--
This is the radar block you use today, on our scene. A straight road; we drive at 15 meters per
second; the car in front starts 64 meters ahead, brakes, then accelerates and pulls away. The gap
shrinks to 10 meters at 14 seconds and opens to 100 meters at 30.

Top, the whole run: at this scale the radar looks perfect. Middle, four seconds zoomed in: every
sample misses, by about 0.4 meters, independently from one sample to the next. That is the noise
we gave the radar, from the Continental ARS 408 datasheet's plus or minus 0.4 meters at far range.
Bottom: the range rate, from Doppler, with only 0.1 meters per second of noise. Radar measures
speed directly and well.

Build 01 starts here: run this model, plot the radar against the true gap, and change the noise
seed to see different noise of the same size.
-->
---
routeAlias: our-camera
---

## Our camera against the truth

<div class="grid grid-cols-[1fr_1.2fr] gap-8 items-start">
<div>

You write the camera's two lines: where the wheels land in the image, and the range read back from
that pixel, noise and all.

```text
pixel_row = f * h / gap + noise
range = f * h / pixel_row
```

<div class="tight">

| range RMS error | gap < 20 m | gap > 40 m |
|---|---:|---:|
| camera | **0.159 m** | **4.449 m** |
| radar | 0.383 m | 0.407 m |

</div>

</div>
<img src="/figures/07-camera-error-vs-gap.svg" alt="Range error against the true gap from 10 to 100 m, from the hands-on reference CameraScene. The radar's errors are a flat band about half a meter wide at every gap. The camera's errors are tighter than the radar's below 20 m and fan out with the gap, reaching more than 10 m either way near 100 m."/>
</div>

<div class="handson">Build 02: write the camera's projection and its inverse; plot both errors against the gap.
<a href="../lecture/lecture-07/#step-2">page: step 2</a> · reference <code>HandsOn07.CameraScene</code></div>

<!--
The second sensor of the build is the camera, with the flat-ground formula from the camera section.

You write it twice. Forward: a lead car at a given gap puts its wheels f times h over the gap pixels
below the horizon, and the frame adds a pixel of noise. Backward: from that noisy row, the range,
f times h over the row. That is all a mono camera knows about distance.

The table is the consequence. Near the car, below 20 meters, the camera misses by 16 centimeters,
better than the radar's 38. Beyond 40 meters it misses by four and a half meters, ten times worse
than the radar, which stays at 0.4 everywhere. One pixel near the horizon is many meters: the error
grows with the square of the distance.

So which sensor should the car believe? Near, the camera; far, the radar. The next slides are how a
tracker makes that choice by itself.
-->

---
routeAlias: belief
---

## Tracking: a belief, and how sure it is

<div class="diagram-band">

<img src="/diagrams/07-predict-update.svg" alt="The gap along a horizontal axis. Left: the belief, a narrow bell. An arrow labeled predict moves it ahead with the rate to a wider dashed bell. Right: the predicted bell and a radar sample's bell side by side; the new belief is a narrower bell between them, closer to whichever of the two is narrower."/>

</div>

<div class="grid grid-cols-2 gap-8 items-start">
<div>

A tracker keeps a **belief**: the gap, its rate, and how unsure it is about them. Every 10 ms:

1. **Predict**: move the belief ahead with the rate. The lead car may brake without telling us,
   so the belief grows wider.
2. **Update**: when a sample arrives, pull the belief toward it. The new belief is narrower than
   either.

</div>
<div>

How far to pull is the **gain**:

- unsure belief, or a good sensor → move most of the way to the sample
- confident belief, or a noisy sensor → barely move
- no sample, or one marked invalid → predict only; the belief keeps widening

</div>
</div>

<!--
Why not use each sample as it comes? It misses by 0.4 meters. And the closing speed from two
samples 50 milliseconds apart has a noise of root 2 times 0.4 divided by 0.05: 11 meters per
second. Useless.

A tracker keeps a belief instead. Draw it as a bell: its peak is the best guess of the gap, its
width how unsure the tracker is. Every filter tick, 100 times a second, it predicts: the bell
slides ahead by the rate, and since the lead car may brake without telling us, it gets wider. When
a radar sample arrives, the sample is a bell too, as wide as the radar's noise. The update puts the
two together: the new belief lies between them, closer to the narrower one, and it is narrower than
both. Two uncertain opinions that agree make a more certain one.

How far the belief moves toward the sample is the gain, the right column. Unsure belief or good
sensor: move most of the way. Confident belief or noisy sensor: barely move. No sample, or a sample
marked invalid: predict only, and the bell keeps widening. That rule, done optimally, is the
Kalman filter. You do not derive it today; the trackers in the build are given.

For the record, the equations behind them, which the guide's extension 6b has students write. The
state is the gap d and its rate d-dot; the covariance P is kept as three numbers p11, p12, p22.
Predict over one tick T, with continuous white-acceleration process noise of intensity q:
d-minus = d + T d-dot; d-dot-minus = d-dot;
p11-minus = p11 + 2 T p12 + T squared p22 + q T cubed over 3;
p12-minus = p12 + T p22 + q T squared over 2;
p22-minus = p22 + q T.
Update with a range sample z of variance R = sigma_r squared and the gate s, 1 on a fresh valid
sample: nu = z - d-minus; S = p11-minus + R; k1 = s p11-minus / S; k2 = s p12-minus / S;
d = d-minus + k1 nu; d-dot = d-dot-minus + k2 nu; p11 = (1 - k1) p11-minus;
p12 = (1 - k1) p12-minus; p22 = p22-minus - k2 p12-minus.
q is about the target, how much its motion departs from constant speed; R is about the sensor.

The alpha-beta filter, DiscreteComponents.AlphaBetaFilter in the library, is the same predict and
update with the gains fixed: d += alpha nu, d-dot += (beta / T) nu. Kalata showed in 1984 that a
Kalman filter with one sensor at one rate converges to exactly such fixed gains; the default beta
in the library, 2 (2 - alpha) - 4 root(1 - alpha), is that relation. What a fixed gain cannot do is
weigh two sensors by how good each one is right now, skip a missing sample, or say how sure it is.
-->

---
routeAlias: gain-as-trust
class: big-figure
---

## The gain is trust

<img src="/figures/07-gain-settles.svg" alt="The radar update's gap gain k1 at each radar sample over the first 3 s of the reference run: 1 at the first sample, then falling through 0.5 and 0.3 to settle at about 0.21 after one second."/>

**gain** = how unsure the belief is, as a share of the belief's and the sensor's unsureness
together. With one sensor at a steady rate it settles, here at 0.21: that fixed value is the
alpha-beta filter's α.

<!--
The fraction from the last slide has a name, the gain. It is the belief's uncertainty as a share of
the belief's plus the sensor's. If the belief is unsure, the gain approaches one: trust the sample.
If the sensor is noisy, the gain approaches zero: trust the prediction. The gain is trust. In
symbols, k = P over P plus R, with P the belief's variance and R the sensor's.

The figure is the gain of the radar-only tracker at each radar sample. At the start the filter
knows nothing, and it takes the first sample nearly as it is: gain one. Each sample makes it surer,
and the gain falls, until after about a second it settles at 0.21. Theory for our numbers predicts
0.211; the model gives 0.208.

That settled value is the alpha of an alpha-beta filter: an alpha-beta filter is a Kalman filter
that stopped adapting. The Kalman gain moves again as soon as something changes: a second sensor
at another rate, a camera whose noise grows with distance, a sensor that drops out. That is what
the build shows from step 3 on.
-->

---
routeAlias: tracking-result
class: big-figure
---

## The belief beats the radar

<img src="/figures/07-tracker.svg" alt="Top: two seconds near the closest point, the true gap curving down to 10 m, the radar samples scattered around it, and the Kalman estimate as a fine staircase close to the curve, a little below it while the gap closes. Bottom: the filter's own standard deviation, the square root of p11, a sawtooth between 0.18 and 0.20 m that drops at every radar sample, far below the radar's 0.4 m."/>

| over 2–30 s | radar sample | Kalman estimate | filter's own σ |
|---|---:|---:|---:|
| gap RMS error | 0.406 m | **0.226 m** | 0.193 m |

<!--
And this is the result of the radar-only tracker, Perception.RadarTracker, on our scene. It is
where build 03 starts.

Top: two seconds near the closest point. Gray is the true gap, orange the radar samples, blue the
Kalman estimate. It follows the truth far more closely than any single sample.

Bottom: the belief's own uncertainty, the square root of p11. A sawtooth: it grows at every 10
millisecond predict and drops at each radar sample, around 0.19 meters, half the radar's 0.4.

The table: the raw radar misses by 0.406 meters RMS, the estimate by 0.226, and the filter believes
0.193. Why is the real error a bit larger than the belief? While the gap closes, the estimate lags
slightly below the truth: the lead car brakes at 1.5 meters per second squared, harder than the
filter's process noise expects.
-->

---
routeAlias: kalman-in-dyad
---

## The tracker in Dyad: one update per sensor

<div class="diagram-wide">

<img src="/diagrams/07-filter-chain.svg" alt="Block chain on the filter clock: predict, then the radar range update fed by the 20 Hz radar's sample, sample time and valid flag, then a dashed box for the next sensor's update; the estimate goes to ACC and back to predict, read one tick later."/>

</div>

<div class="grid grid-cols-2 gap-8 tight">
<div>

- the trackers are **given** in `Vehicle.Perception`; you wire the sensors into them
- each sensor adds one update block to the chain: radar, camera, Doppler, lidar
- each sensor's `valid` flag gates its update; no sample, no pull

</div>
<div>

**Three clocked-model pitfalls**

1. one `clock.y` into two sampler paths does not compile: use a `ClockPropagator`
2. a clocked equation that reads no clocked input gets no clock
3. clocked models run only through a Dyad `TransientAnalysis`

</div>
</div>

<div class="handson">Extensions: 6a wires the lidar as a third sensor; 6b writes the predict and the
radar update yourself. <a href="../lecture/lecture-07/#step-6a">page: step 6a</a> ·
<a href="../lecture/lecture-07/#step-6b">step 6b</a> · references <code>HandsOn07.RadarCameraLidarTracking</code>,
<code>HandsOn07.RadarTracking</code></div>

<!--
What the tracker looks like inside. It runs on its own clock, 100 hertz; each sensor on its own,
the radar at 20 hertz, the camera at 30. A sensor's samples cross to the filter's clock together
with their sample time and valid flag, which the update turns into a gate: a fresh, valid sample
pulls the belief; anything else leaves the prediction alone. The chain: predict, then one update
per sensor, and the result goes back into predict, read one tick later.

So a second sensor is one more block in the chain. The library has the chain built four ways:
radar only, radar and camera, plus Doppler, plus lidar. In the build you wire your sensors into
them; you do not write the filter. If you finish early, extension 6a adds the lidar, and 6b has
you write the predict and the radar update yourself, equations given in the guide.

On the right, three pitfalls that cost time with clocked models, already in step 2's camera. One: a
clock source connected to two sampler paths does not compile; fan it out with a ClockPropagator.
Two: an equation on a clock must read at least one clocked input, or it loses its clock. Three: a
model with clocks only runs through a Dyad transient analysis, so every model today comes with one.
-->

---
routeAlias: fusion-by-gain
---

## Fusion by gain: radar and camera

<div class="diagram-band">

<img src="/diagrams/07-fusion-by-gain.svg" alt="Two panels. Lead car near, 10 m: the predicted belief, a radar bell of medium width, and a very narrow camera bell; the camera wins. Lead car far, 50 m: the same prediction and radar bell, and the camera's bell spread almost flat across the panel; the radar carries the update."/>

</div>

<div class="grid grid-cols-2 gap-8 items-start tight">
<div>

Nobody writes "trust the camera near, the radar far". Each update's gain comes from that sensor's
noise **at this gap**, and the choice falls out.

| gap RMS error, gap < 20 m | |
|---|---:|
| radar only | 0.225 m |
| **radar and camera** | **0.073 m** |

</div>
<div>

| true gap | 10–11 m | 20–21 m | > 40 m |
|---|---:|---:|---:|
| camera gain | **0.32** | **0.14** | **0.005** |

The camera's and the radar's gains cross near **23 m**.

</div>
</div>

<div class="handson">Build 03: wire the camera into <code>RadarCameraTracker</code>; plot both gains against the gap.
<a href="../lecture/lecture-07/#step-3">page: step 3</a> · reference <code>HandsOn07.RadarCameraTracking</code></div>

<!--
Now the camera joins the radar. Picture both as bells around the prediction. The radar's bell has
the same width at every gap. The camera's is very narrow near and spreads out far, because its
error grows with the square of the gap.

Near, at 10 meters, the camera's bell is the narrowest thing on the slide, and the update moves the
belief most of the way to it: a camera gain of about a third. Far, at 50 meters, the camera's bell
is nearly flat; its gain is half a percent, and the radar carries the estimate.

Nobody programmed that rule. The tracker knows each sensor's noise, and for the camera how that
noise grows with distance, and the gain does the rest. The two gains cross near 23 meters. Below
20 meters the fused error is 7 centimeters, a third of the radar-only tracker's.

In build 03 you wire the camera's three outputs into the given RadarCameraTracker and plot both
gains against the gap yourself.
-->

---
routeAlias: doppler
---

## Doppler changes the trust

<div class="grid grid-cols-[1fr_1.2fr] gap-8 items-start">
<div>

Give the tracker the radar's measured closing speed, and its prediction becomes so good that a
camera sample adds little.

<div class="tight">

| | radar + camera | **+ Doppler** |
|---|---:|---:|
| gap RMS error | 0.183 m | **0.040 m** |
| gap-rate RMS error | 0.586 m/s | **0.094 m/s** |
| camera gain, gap 10–20 m | 0.257 | **0.042** |

</div>

> Radar measures speed directly: that is why radar runs ACC, and what a camera-only car gives up.

</div>
<img src="/figures/07-camera-gain-doppler.svg" alt="The camera's gap gain against the true gap. Without Doppler it falls from about 0.34 at 10 m through 0.14 at 20 m to almost zero past 50 m. With the radar's Doppler it starts near 0.07 at 10 m and is almost zero past 30 m."/>
</div>

<div class="handson">Build 04: wire the radar's range rate and valid flag into <code>RadarCameraRangeRateTracker</code>.
<a href="../lecture/lecture-07/#step-4">page: step 4</a> · reference <code>HandsOn07.RadarCameraRangeRateTracking</code></div>

<!--
One more update: the radar's range rate, from the Doppler shift, with only 0.1 meters per second of
noise. The tracker no longer has to guess the closing speed from changing ranges; it is told.

The prediction becomes so good that its bell is narrower than the camera's even near the car, so the
camera's gain drops about six times, from a quarter to four percent. The gap error falls from 18
centimeters to 4, and the error in the closing speed from 0.6 meters per second to under 0.1.

That is the lesson of build 04: radar measures speed directly, which is why radar runs adaptive
cruise control, and it is the sensor a camera-only car gives up. Lecture 9 comes back to that.
-->

---
routeAlias: camera-dropout
---

## When a sensor drops out

<div class="grid grid-cols-[1fr_1.2fr] gap-8 items-start">
<div>

Blind the camera from 12 to 14.5 s, at the closest approach. The tracker keeps going on the radar,
and **knows it knows less**: the belief widens.

<div class="tight">

| gap σ, √p11 | |
|---|---:|
| just before the dropout | 0.071 m |
| just before it ends | **0.201 m** |
| at 16.5 s | 0.073 m |

</div>

</div>
<img src="/figures/07-dropout-sigma.svg" alt="Top: the gap's standard deviation, the square root of p11, from 10 to 18 s; it falls to 0.07 m at 12 s, climbs to 0.20 m during the camera dropout from 12 to 14.5 s, and drops back to about 0.05 m when the camera returns. Bottom: the camera's gain, rising from 0.13 to 0.28 before the dropout, absent during it, and highest just after it, near 0.39."/>
</div>

<div class="handson">Build 05: set the camera's dropout window; plot √p11.
<a href="../lecture/lecture-07/#step-5">page: step 5</a> · reference <code>HandsOn07.RadarCameraDropoutTracking</code></div>

<!--
Last build step: what happens when a sensor stops. We blind the camera for two and a half seconds,
from 12 to 14.5, while the lead car is 10 to 13 meters away, exactly where the camera carried the
most weight. Doppler is left out here so the effect shows.

The camera's valid flag goes to zero, its gain goes to zero, and the tracker carries on with the
radar alone. It does not pretend: its own standard deviation, the width of the belief, nearly
triples, from 7 to 20 centimeters. When the camera comes back, the first samples pull hard and the
belief narrows again within two seconds.

That width is what driver assistance reads in Lecture 8: emergency braking uses it to judge whether
the belief is good enough to act on.
-->
