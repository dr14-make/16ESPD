---
routeAlias: no-sensor-sees-everything
layout: section
---

###### Section 07

# No sensor sees everything

The five side by side; then fusion and tracking: one belief about the world, and how sure the car
is of it.

<!--
Section seven. We have seen five sensors. Now we put them side by side, and see that none of them
covers everything. Then we turn to the step that combines them: tracking. The tracker keeps one
belief about the world, and how sure it is. And here you build.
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

Range. Ultrasonic reaches a few meters. Radar, thermal and lidar reach a few hundred. The camera
sees far, but it has to infer the distance.

Distance. Ultrasonic, radar and lidar measure it, and lidar is the most accurate. The camera infers
it, with an error that grows with the square of the distance.

Speed. Only the radar measures it directly, by Doppler.

Weather. Radar barely notices it. Lidar breaks down in fog. The camera suffers.

Darkness and glare. The thermal camera sees heat in the dark, better than our eyes. The lidar
brings its own light. The camera suffers.

Angular resolution. The camera is the finest, lidar is close, radar is coarse.

What it is. The camera is the best by far.

Cost. Ultrasonic is the cheapest. Thermal and lidar are the dearest, and lidar is falling fast.

Read down any column and you find a weakness. Read across any row and another sensor covers it.
The box at the bottom says it: radar is the only one that measures speed directly, and the camera
the only one that reads meaning. That is the case for fusion: combining sensors so that each covers
what another misses.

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
This is the radar block you use today, on our scene. The road is straight. We drive at fifteen
meters per second. The car in front starts sixty-four meters ahead. It brakes, then speeds up and
pulls away. The gap shrinks to ten meters at fourteen seconds, and opens to one hundred meters at
thirty seconds.

Top panel, the whole run. At this scale the radar looks perfect.

Middle panel, four seconds zoomed in. Every sample misses, by about zero point four meters. Each
miss is independent of the one before. That is the noise we gave the radar. It comes from the
Continental ARS 408 datasheet: plus or minus zero point four meters at far range.

Bottom panel, the range rate, from Doppler. It has only zero point one meters per second of noise.
Radar measures speed directly, and well.

The box at the bottom is build one. Run this model, plot the radar against the true gap, and change
the noise seed to see different noise of the same size.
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

On the left, the two lines you write. Forward: a lead car at a given gap puts its wheels f times h
over the gap, in pixels, below the horizon. Each frame adds a pixel of noise. Backward: from that
noisy row, the range is f times h over the row. That is all a mono camera knows about distance.

The table under it is the result. Near the car, below twenty meters, the camera misses by sixteen
centimeters. That is better than the radar's thirty-eight. Beyond forty meters it misses by four
and a half meters. That is ten times worse than the radar, which stays at zero point four
everywhere.

The plot on the right shows why. The radar's errors are a flat band at every gap. The camera's
errors are tight near and fan out with the gap. One pixel near the horizon is many meters, so the
error grows with the square of the distance.

The box at the bottom is build two: write the projection and its inverse, and plot both errors
against the gap.

So which sensor should the car believe? Near, the camera. Far, the radar. The next slides show how a
tracker makes that choice by itself.
-->

---
routeAlias: why-a-tracker
---

## Why not use each sample directly?

<div class="grid grid-cols-[1fr_1.35fr] gap-6 items-start">
<div class="tight">

- **range**: each sample misses by σ<sub>r</sub> = 0.4 m, and that jitter goes straight into the
  ACC
- **speed by differencing** two samples Δt = 50 ms apart:
  $\sigma_v = \sqrt{2}\,\sigma_r / \Delta t \approx 11$ m/s. Subtracting adds the noise of
  both; dividing by a small Δt magnifies it, so sampling faster makes it worse
- **dropouts, ghosts, outliers**: raw samples cannot bridge a gap or say "I don't know"
- **just average?** A 10-sample moving average is half a second of samples: it lags, here by over
  a meter while the gap closes. A tracker smooths with a motion model instead, without the lag

</div>
<img src="/figures/07-raw-vs-belief.svg" alt="Two panels over one second while the lead car brakes, from the hands-on reference RadarTracking. Top: the true gap falls from 52 to 45 m; the radar samples scatter about 0.4 m around it; a 10-sample moving average runs as a staircase more than a meter above the truth; the updated belief with its narrow plus-or-minus sigma band stays on the truth. Bottom: the gap rate; two samples differenced scatter from minus 24 to plus 14 m/s around the true minus 6 to minus 8 m/s, while the belief's gap rate follows the truth."/>
</div>

<div class="caption text-left">Moving average: fixed weights, no motion model. Alpha-beta: fixed gain plus a
constant-speed model. Kalman: a gain that adapts, <Link to="gain-as-trust">the gain is trust</Link>.</div>

<!--
Why do we need a tracker at all? Why not hand each radar sample straight to the adaptive cruise
control?

The left column has four reasons. First, the range. Every sample misses by about zero point four
meters. If the cruise control reads it directly, that jitter goes straight into the throttle and
the brake.

Second, the speed. The cruise control needs the closing speed. The obvious way is to difference
two samples: subtract the ranges, and divide by the fifty milliseconds between them. Subtracting
two noisy numbers adds their noise: root two times zero point four. Dividing by a small time makes
it bigger, by twenty times. That gives a noise of about eleven meters per second. Look at the
bottom panel on the right. The orange dots jump between minus twenty-four and plus fourteen, while
the truth sits near minus seven. And it gets worse, not better, if the radar samples faster.

Third, a raw stream of samples has no memory. A sample may be missing. A ghost from a guardrail may
appear. One sample may simply be wrong. Using samples directly gives no way to bridge the gap, and
no way to say: I am not sure right now.

Fourth: so why not just average? Top panel, the green line. A moving average of the last ten
samples is smooth. But it covers half a second, so it is old. While the lead car brakes, it runs
more than a meter behind the truth. The blue line is the tracker's updated belief, with its band
of plus or minus one sigma. It is about as smooth, but it stays on the truth. That is because it
also knows how the gap moves. It predicts with the rate, and only corrects with each sample.

The caption at the bottom is the map for the next slides. A moving average uses fixed weights and
no model of motion. An alpha-beta filter adds a constant-speed model, but keeps its gain fixed. A
Kalman filter adapts its gain. The link jumps to that slide, the gain is trust, two slides on.
-->

---
routeAlias: belief
---

## Tracking: a belief, and how sure it is

<div class="diagram-band">

<img src="/diagrams/07-predict-update.svg" alt="The gap along a horizontal axis. Left: the belief, a narrow bell. An arrow labeled predict moves it ahead with the rate to a wider dashed bell, the predicted belief. Right: the predicted belief and a radar sample's bell side by side; the updated belief is a narrower solid bell between them, closer to whichever of the two is narrower."/>

</div>

<div class="grid grid-cols-2 gap-8 items-start">
<div>

A tracker keeps a **belief**: the gap, its rate, and how unsure it is about them. One belief per
object is a **track**. Every 10 ms:

1. **Predict**: move the belief ahead with the rate: the **predicted belief**. The lead car may
   brake without telling us, so it grows wider.
2. **Update**: when a sample arrives, pull the predicted belief toward it by the **gain**. The
   **updated belief** is narrower than either.

</div>
<div>

How far to pull is the **gain**:

- unsure belief, or a good sensor → move most of the way to the sample
- confident belief, or a noisy sensor → barely move
- no sample, or one marked invalid → predict only; the belief keeps widening

</div>
</div>

<!--
A tracker keeps a belief. The picture at the top draws it as a bell. The peak is the best guess of
the gap. The width is how unsure the tracker is. A car tracks every object it sees this way, one
belief per object. That is what the word track means. Today we follow just one: the car in front.

Left column, the two steps. Every ten milliseconds, a hundred times a second, the tracker first
predicts. The bell slides ahead by the rate. The lead car may brake without telling us, so the bell
also gets wider. That is the predicted belief, the dashed bell in the picture.

Then, when a radar sample arrives, it updates. The sample is a bell too, as wide as the radar's
noise. The update puts the two bells together. The updated belief lies between them, closer to
the narrower one. And it is narrower than both. Two unsure opinions that agree make a surer one.

The right column: how far to pull is the gain. If the belief is unsure, or the sensor is good, move
most of the way to the sample. If the belief is confident, or the sensor is noisy, barely move. If
there is no sample, or the sample is marked invalid, only predict, and the bell keeps getting
wider. That rule, done the best possible way, is the Kalman filter. You do not derive it today. The
trackers in the build are given.

In textbooks you will meet other names for the same things. The belief is the estimate: a state x
and its covariance P. The predicted belief is the prior, x minus and P minus. The updated belief is
the posterior. The difference between the sample and the predicted belief is the innovation, nu.
The gain is K. On these slides we say belief, predicted belief, updated belief, innovation and gain.

The equations behind the trackers follow, in case students ask. Students write them in extension
six b of the guide.

The state is the gap d and its rate d dot. The covariance P is kept as three numbers: p one one, p
one two, p two two.

Predict over one tick T, with process noise of intensity q, a continuous white acceleration:

- d minus equals d plus T d dot.
- d dot minus equals d dot.
- p one one minus equals p one one, plus two T p one two, plus T squared p two two, plus q T
  cubed over three.
- p one two minus equals p one two, plus T p two two, plus q T squared over two.
- p two two minus equals p two two, plus q T.

Update with a range sample z of variance R, which is sigma r squared. The gate s is one on a
fresh, valid sample, and zero otherwise.

- nu, the innovation, equals z minus d minus.
- S equals p one one minus, plus R.
- k one equals s times p one one minus, over S.
- k two equals s times p one two minus, over S.
- d equals d minus, plus k one nu.
- d dot equals d dot minus, plus k two nu.
- p one one equals one minus k one, times p one one minus.
- p one two equals one minus k one, times p one two minus.
- p two two equals p two two minus, minus k two times p one two minus.

q is about the target: how much its motion departs from constant speed. R is about the sensor.

The alpha-beta filter, DiscreteComponents.AlphaBetaFilter in the library, is the same predict and
update with fixed gains. d grows by alpha nu, and d dot grows by beta over T, times nu. Kalata
showed in nineteen eighty-four that a Kalman filter with one sensor at one rate settles to exactly
such fixed gains. The library's default beta is two times two minus alpha, minus four times the
root of one minus alpha. That is Kalata's relation. A fixed gain cannot weigh two sensors by how
good each one is right now. It cannot skip a missing sample. And it cannot say how sure it is.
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
The belief slide said how far the update pulls is the gain. Here it is in numbers. The gain is the
belief's uncertainty as a share of the belief's and the sensor's uncertainty together. If the
belief is unsure, the gain gets close to one: trust the sample. If the sensor is noisy, the gain
gets close to zero: trust the predicted belief. The gain is trust. In symbols, k equals P over P
plus R. P is the belief's variance, and R is the sensor's.

The figure is the gain of the radar-only tracker at each radar sample. At the start, the tracker
knows nothing. So it takes the first sample nearly as it is: a gain of one. Each sample makes it
surer, and the gain falls through zero point five and zero point three. After about a second, it
settles at zero point two one. Theory for our numbers predicts zero point two one one. The model
gives zero point two zero eight.

The text under the figure: that settled value is the alpha of an alpha-beta filter. An alpha-beta
filter is a Kalman filter that stopped adapting. The Kalman gain moves again as soon as something
changes. A second sensor at another rate. A camera whose noise grows with distance. A sensor that
drops out. That is what the build shows from step three on.
-->

---
routeAlias: tracking-result
class: big-figure
---

## The belief beats the radar

<img src="/figures/07-tracker.svg" alt="Top: two seconds near the closest point, the true gap curving down to 10 m, the radar samples scattered around it, and the updated belief as a fine staircase with its plus-or-minus sigma band close to the curve, a little below it while the gap closes. Bottom: the belief's standard deviation, the square root of p11, a sawtooth between 0.18 and 0.20 m that drops at every radar sample, far below the radar's 0.4 m."/>

| over 2–30 s | radar sample | belief | belief's own σ |
|---|---:|---:|---:|
| gap RMS error | 0.406 m | **0.226 m** | 0.193 m |

<!--
And this is the result of the radar-only tracker, Perception.RadarTracker, on our scene. Build
three starts from it, as the baseline the camera has to beat.

Top: two seconds near the closest point. Gray is the true gap, orange the radar samples, and blue
the updated belief, with its band of plus or minus one sigma. It follows the truth far more
closely than any single sample.

Bottom: the belief's own uncertainty, the square root of p one one. It is a sawtooth. It grows at
every ten-millisecond predict, and drops at each radar sample. It stays between zero point one
eight and zero point two meters, about half the radar's zero point four.

The table. The raw radar misses by zero point four zero six meters RMS, the root mean square
error. The belief misses by zero point two two six. And the belief's own sigma says zero point one
nine three. Why is the real error a bit larger than the belief claims? While the gap closes, the
belief lags slightly below the truth. The lead car brakes at one point five meters per second
squared. That is harder than the tracker's process noise expects.
-->

---
routeAlias: kalman-in-dyad
---

## The tracker in Dyad: one update per sensor

<div class="diagram-wide">

<img src="/diagrams/07-filter-chain.svg" alt="Block chain on the filter clock: predict, then the radar range update fed by the 20 Hz radar's sample, sample time and valid flag, then a dashed box for the next sensor's update; the updated belief goes to ACC and back to predict, read one tick later."/>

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
What the tracker looks like inside, in the chain at the top. It runs on its own clock, at one
hundred hertz. Each sensor runs on its own clock too: the radar at twenty hertz, the camera at
thirty. A sensor's samples cross over to the tracker's clock together with their sample time and
their valid flag. The update turns those into a gate. A fresh, valid sample pulls the belief.
Anything else leaves the predicted belief alone. The chain is: predict, then one update per
sensor. The updated belief goes to the cruise control, and back into predict, read one tick later.

The left column. A second sensor is just one more update block in the chain. The library has the
chain built four ways: radar only, radar and camera, plus Doppler, plus lidar. In the build you
wire your sensors into them. You do not write the filter.

The right column: three pitfalls that cost time with clocked models. You already met them in build
two's camera. One: a clock source connected to two sampler paths does not compile. Fan it out with
a ClockPropagator. Two: an equation on a clock must read at least one clocked input, or it loses
its clock. Three: a model with clocks only runs through a Dyad transient analysis. So every model
today comes with one.

The box at the bottom is for those who finish early. Extension six a adds the lidar as a third
sensor. Extension six b has you write the predict and the radar update yourself, with the
equations given in the guide.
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
Now the camera joins the radar. The picture at the top shows both as bells around the predicted
belief. The radar's bell has the same width at every gap. The camera's bell is very narrow near,
and spreads out far, because its error grows with the square of the gap.

Left panel, near, at ten meters. The camera's bell is the narrowest thing in the picture, so the
update moves the belief most of the way to it. Right panel, far, at fifty meters. The camera's
bell is nearly flat, and the radar carries the update.

Bottom left: nobody programmed the rule "trust the camera near, the radar far". The tracker knows
each sensor's noise, and for the camera, how that noise grows with the gap. The gain does the rest.
The table: below twenty meters, the radar-only tracker misses by zero point two two five meters,
and the fused one by zero point zero seven three. That is a third.

Bottom right: the camera gain is zero point three two at ten to eleven meters, about a third. It
is zero point one four at twenty meters, and zero point zero zero five beyond forty, half a
percent. The camera's gain and the radar's gain cross near twenty-three meters.

The box at the bottom is build three. Wire the camera's three outputs into the given
RadarCameraTracker, and plot both gains against the gap yourself.
-->

---
routeAlias: doppler
---

## Doppler changes the trust

<div class="grid grid-cols-[1fr_1.2fr] gap-8 items-start">
<div>

Give the tracker the radar's measured closing speed, and its predicted belief becomes so good that
a camera sample adds little.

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
One more update: the radar's range rate, from the Doppler shift. It has only zero point one meters
per second of noise. The tracker no longer has to guess the closing speed from changing ranges. It
is told.

The predicted belief becomes so good that a camera sample adds little. Its bell is now narrower
than the camera's, even near the car.

The table on the left. The gap error falls from zero point one eight three meters to zero point
zero four. The error in the closing speed falls from zero point five eight six meters per second
to zero point zero nine four. And between ten and twenty meters, the camera's gain drops about six
times, from zero point two five seven to zero point zero four two. That is from a quarter to four
percent.

The plot on the right shows the camera's gain against the gap. Without Doppler, it starts near a
third at ten meters. With Doppler, it starts near zero point zero seven, and is almost zero beyond
thirty meters.

The box under the table is the lesson of build four. Radar measures speed directly. That is why
radar runs adaptive cruise control, and it is the sensor a camera-only car gives up. Lecture nine
comes back to that.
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
The last main build step: what happens when a sensor stops. We blind the camera for two and a half
seconds, from twelve to fourteen and a half seconds. The lead car is then ten to thirteen meters
away. That is exactly where the camera carried the most weight. Doppler is left out here, so the
effect shows.

The camera's valid flag goes to zero, so its gain goes to zero. The tracker carries on with the
radar alone. It does not pretend. Look at the table and the top of the plot: its own standard
deviation, the width of the belief, nearly triples. It goes from zero point zero seven one meters
to zero point two zero one.

The bottom of the plot is the camera's gain. When the camera comes back, the first samples get the
highest gain, near zero point three nine, and pull hard. The belief narrows again within two
seconds: zero point zero seven three meters at sixteen and a half seconds.

That width is what driver assistance reads in Lecture eight. Emergency braking uses it to judge
whether the belief is good enough to act on.

The box at the bottom is build five: set the camera's dropout window, and plot the square root of p
one one.
-->
