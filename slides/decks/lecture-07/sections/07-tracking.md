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
routeAlias: belief
---

## Tracking: a belief, and how sure it is

<div class="grid grid-cols-2 gap-8 items-start">
<div>

Using each sample as it comes is noisy, and differencing two samples for speed is hopeless:
√2·0.4 m / 0.05 s ≈ 11 m/s of noise.

A tracker keeps a **belief** instead: the gap, its rate, and its **uncertainty** about both. Every
filter tick it does two things:

1. **Predict**: move the belief ahead with the rate; the uncertainty grows.
2. **Update**: when a sample arrives, pull the belief toward it, by a fraction; the uncertainty
   shrinks.

</div>
<div>

### What the fraction should be

- an unsure belief, or a good sensor → lean on the sample
- a confident belief, or a noisy sensor → lean on the prediction
- no sample this tick, or a sensor marked invalid → predict only, uncertainty keeps growing

That rule is the **Kalman filter**. The alpha-beta filter is the same idea with the fraction fixed.

</div>
</div>

<!--
Why not use each sample as it comes? It misses by 0.4 meters. And the closing speed from two
samples 50 milliseconds apart has a noise of root 2 times 0.4 divided by 0.05: 11 meters per
second. Useless.

A tracker keeps a belief instead: the gap, its rate, and how unsure it is about both. Every filter
tick, 100 times a second, it predicts: it moves the gap ahead by the rate, and since the lead car
may brake without telling us, its uncertainty grows. When a radar sample arrives it updates: it
pulls the belief toward the sample by a fraction, and its uncertainty shrinks.

The right column is the whole intelligence of the filter: how big the fraction is. Unsure belief or
good sensor: lean on the sample. Confident belief or noisy sensor: lean on the prediction. No
sample, or a sample marked invalid: predict only, and the uncertainty keeps growing. That rule,
done optimally, is the Kalman filter.

For the record, the equations students write in build 02, also in the guide. The state is the gap
d and its rate d-dot; the covariance P is kept as three numbers p11, p12, p22. Predict over one tick
T, with continuous white-acceleration process noise of intensity q:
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

$$k = \frac{P}{P + R}$$

*P*: how unsure the belief is · *R*: how unsure the sensor is. With one sensor at a steady rate the
gain settles, here at 0.21: that fixed value is the alpha-beta filter's α.

<!--
The fraction from the last slide has a name, the gain, and one formula: the belief's uncertainty P
divided by the belief's plus the sensor's uncertainty R. If the belief is unsure, P is large and
the gain approaches one: trust the sample. If the sensor is noisy, R is large and the gain
approaches zero: trust the prediction. The gain is trust.

The figure is the gain of our filter at each radar sample. At the start the filter knows nothing,
its P is huge, and it takes the first sample nearly as it is: gain one. Each sample shrinks P, and
the gain falls, until after about a second it settles at 0.21. Theory for our numbers predicts
0.211; the model gives 0.208.

That settled value is the alpha of an alpha-beta filter: an alpha-beta filter is a Kalman filter
that stopped adapting. The Kalman gain moves again as soon as something changes: a second sensor
at another rate, a camera whose noise grows with distance, a sensor that drops out. That is fusion
by gain: nobody writes "trust the radar far away"; it falls out of each sensor's R.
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
And this is the result, from the reference model of build 02.

Top: two seconds near the closest point. Gray is the true gap, orange the radar samples, blue the
Kalman estimate. It follows the truth far more closely than any single sample.

Bottom: the belief's own uncertainty, the square root of p11. A sawtooth: it grows at every 10
millisecond predict and drops at each radar sample, around 0.19 meters, half the radar's 0.4.

The table: the raw radar misses by 0.406 meters RMS, the estimate by 0.226, and the filter believes
0.193. Why is the real error a bit larger than the belief? While the gap closes, the estimate lags
slightly below the truth: the lead car brakes at 1.5 meters per second squared, harder than the
filter's process noise expects. Tuning that is a later step.
-->

---
routeAlias: kalman-in-dyad
---

## Build 02: the filter in Dyad

<div class="diagram-wide">

<img src="/diagrams/07-filter-chain.svg" alt="Block chain on the filter clock: predict, then the radar range update fed by the 20 Hz radar's sample, sample time and valid flag, then a dashed box for the next sensor's update; the estimate goes to ACC and back to predict, read one tick later."/>

</div>

<div class="grid grid-cols-2 gap-8 tight">
<div>

- you write the **predict** and the **radar update** as equations; the guide has them
- a second sensor is one more update block in the chain
- check: your gap RMS against **0.226 m**

</div>
<div>

**Three clocked-model pitfalls**

1. one `clock.y` into two sampler paths does not compile: use a `ClockPropagator`
2. a clocked equation that reads no clocked input gets no clock
3. clocked models run only through a Dyad `TransientAnalysis`

</div>
</div>

<div class="handson">Build 02: write the predict and the radar update.
<a href="../lecture/lecture-07/#step-2">page: step 2</a> · reference <code>HandsOn07.RadarTracking</code></div>

<!--
Build 02. The filter runs on its own clock, 100 hertz; the radar on its own, 20 hertz. Radar samples
cross to the filter's clock through Latest blocks, together with their sample time and valid flag,
which the update turns into the gate. The chain: predict, then the radar update, and the result
goes back into predict, read one tick later. The dashed box is where the next sensor goes: adding
the camera later is one more update block in the chain.

You write the predict and the radar update into the starter's two blocks; the guide gives the
equations line by line. You check your result against 0.226 meters.

On the right, three pitfalls that cost time. One: a clock source connected to two sampler paths
does not compile; fan it out with a ClockPropagator. Two: an equation on a clock must read at least
one clocked input, or it loses its clock. Three: a model with clocks only runs through a Dyad
transient analysis, so every model today comes with one.
-->
