---
routeAlias: tracking
layout: section
---

###### Section 08

# Tracking

From noisy samples to a belief: the alpha-beta filter, then the Kalman filter, predict and update.

<!--
Section 08, tracking. The radar gives us a range every 50 milliseconds, and every one is off by
about 0.4 meters. The car needs better than that, and it needs the closing speed, and it needs to
know how sure it is. This section builds the tool for that, the Kalman filter, starting from a
simpler one you may already know.
-->

---
routeAlias: why-filter
---

## Why not use the samples directly?

<div class="grid grid-cols-2 gap-8 items-start">
<div>

### The gap

Each sample is off by σ<sub>r</sub> = 0.4 m, independently. Averaging the last few helps, but
the gap moves meanwhile: an average of samples is **late**.

### The closing speed from two samples

$$\frac{z_k - z_{k-1}}{T} \quad\Rightarrow\quad \sigma = \frac{\sqrt{2}\cdot 0.4\ \text{m}}{0.05\ \text{s}} = 11\ \text{m/s}$$

Differentiating noise is hopeless.

</div>
<div>

### What a filter does instead

1. **Predict** where the target is now, from where it was and how fast it moved.
2. **Correct** the prediction toward the new sample, by a fraction.

The fraction is the whole question. Too large and the noise comes through; too small and the
estimate lags behind a braking car.

</div>
</div>

<!--
Why do we need a filter at all? Why not take each radar sample as it comes?

Left, top. Each sample is off by 0.4 meters, and each one independently. You could average the last
ten samples: the noise drops by the square root of ten. But the car in front keeps moving while you
average, so the average describes where it was a quarter of a second ago. It is late.

Left, bottom. The closing speed is worse. Take two samples 50 milliseconds apart and divide the
difference by the time. The noise of the difference is square root of 2 times 0.4 meters, divided by
0.05 seconds: 11 meters per second. That is useless. Differentiating noise is hopeless.

On the right is what every tracking filter does instead, in two steps. First predict: from where
the target was and how fast it was moving, say where it is now. Then correct: move the prediction
towards the new measurement, but only by a fraction of the difference.

That fraction is the whole question of this section. If it is large, the estimate jumps with every
noisy sample. If it is small, the estimate is smooth but lags behind a car that brakes.
-->

---
routeAlias: alpha-beta
---

## The alpha-beta filter: fixed fractions

<div class="grid grid-cols-[1.1fr_1fr] gap-8 items-start">
<div>

Predict with the rate, correct with fixed gains:

$$\hat d^- = \hat d + T\,\hat{\dot d}, \qquad \nu = z - \hat d^-$$

$$\hat d \leftarrow \hat d^- + \alpha\,\nu, \qquad \hat{\dot d} \leftarrow \hat{\dot d} + \frac{\beta}{T}\,\nu$$

ν is the **innovation**: what the sample says that the prediction did not.

</div>
<div>

- α ∈ (0, 1) trades smoothing against lag
- β sets how fast the rate follows
- `DiscreteComponents.AlphaBetaFilter` in the library, with β = 2(2 − α) − 4√(1 − α) by default

What it cannot do:

- weigh two sensors by how good each is **now**
- skip a missing sample correctly
- say how sure it is

</div>
</div>

<!--
The simplest filter that predicts and corrects is the alpha-beta filter. It is in the Dyad library
as AlphaBetaFilter.

The predict step on the left: the predicted gap is the last estimate plus the tick time times the
estimated rate. The difference between the new sample and the prediction is called the innovation,
nu. It is the part of the measurement the prediction did not already know.

The correction: add alpha times the innovation to the gap, and beta over T times the innovation to
the rate. Alpha between zero and one sets the fraction from the last slide. Beta sets how quickly
the rate estimate follows.

This works, and it was used in radar trackers for decades. But alpha and beta are fixed numbers.
The filter cannot weigh two sensors by how good each one is at the moment. It cannot handle a
missing sample properly. And it cannot tell you how sure it is. The Kalman filter can do all three,
because it keeps one more thing: the covariance.
-->

---
routeAlias: kalman-model
---

## The Kalman filter's model

<div class="grid grid-cols-2 gap-8 items-start">
<div>

State: the gap and its rate, with a covariance kept as three numbers.

$$x = \begin{bmatrix} d \\ \dot d \end{bmatrix} \qquad
P = \begin{bmatrix} p_{11} & p_{12} \\ p_{12} & p_{22} \end{bmatrix}$$

Over one filter tick *T* the rate stays, the gap moves:

$$x_{k+1} = \begin{bmatrix} 1 & T \\ 0 & 1 \end{bmatrix} x_k + w_k$$

</div>
<div>

**Q, the process noise**: how far the target's motion departs from a constant rate. White
acceleration of intensity *q*:

$$Q = q \begin{bmatrix} T^3/3 & T^2/2 \\ T^2/2 & T \end{bmatrix}$$

*q* = 1 m²/s³: "expect about 1 m/s of rate change per second".

**R, the measurement noise**: the radar, σ<sub>r</sub>² = 0.16 m².

> Q is about the **target**, R about the **sensor**.

</div>
</div>

<!--
The Kalman filter starts from a model. The state x holds two numbers: the gap d and its rate d-dot.
Next to the state, the filter keeps the covariance P: how unsure it is about each, and how the two
errors go together. P is symmetric, so three numbers are enough: p11, the variance of the gap, p22,
the variance of the rate, and p12, how they are linked.

The motion model at the bottom left is the same as in the alpha-beta filter: over one tick the
rate stays, and the gap moves by T times the rate. Plus w, the part of the motion the model does
not know: the lead car brakes or accelerates without telling us.

That unknown part is Q, the process noise, top right. We model it as white acceleration of
intensity q. The matrix comes from integrating that acceleration over one tick. A useful way to
read q: the square root of q times one second is the change in rate the filter expects within a
second without being told. q equal to 1 means about one meter per second per second, gentle
braking.

The second noise is R, the measurement noise of the radar: sigma_r squared, 0.16 square meters.

Remember the box. Q is about the target, R is about the sensor. Students mix them up all the time.
-->

---
routeAlias: kalman-predict
---

## Predict: the belief moves and spreads

On every filter tick (100 Hz), *P* ← *F P F*ᵀ + *Q*, written out:

$$
\begin{aligned}
\hat d^- &= \hat d + T\,\hat{\dot d}, & \hat{\dot d}^- &= \hat{\dot d}, \\
p_{11}^- &= p_{11} + 2T\,p_{12} + T^2 p_{22} + q\,T^3/3, \\
p_{12}^- &= p_{12} + T\,p_{22} + q\,T^2/2, \\
p_{22}^- &= p_{22} + q\,T .
\end{aligned}
$$

> With no measurement, *P* only grows: the filter knows it is guessing.

<div class="handson">Build 02: these five lines go into <code>Step2Predict</code>, each as an
equation at <code>@clk</code> reading the previous tick at <code>@(clk-1)</code>.</div>

<!--
Now the two steps, exactly as you will write them. First the predict step, every filter tick, 100
times a second.

The state moves as in the alpha-beta filter: the gap advances by T times the rate, and the rate
stays.

The covariance moves too. In matrix form it is F P F-transpose plus Q. Written out for our three
numbers you get the three lines below. Look at p11, the gap variance: it grows by twice T p12, by T
squared p22, because an unsure rate makes the gap unsure, and by the process noise. p22, the rate
variance, grows by q times T.

The box says what this means. Without a measurement, P only grows. The filter knows it is guessing,
and by how much.

In build 02 these five lines go into a block called Step2Predict. In Dyad each line is an equation
at the current tick, @clk, that reads the previous tick, @(clk-1).
-->

---
routeAlias: kalman-update
---

## Update: lean on the sample by how much you trust it

For a range measurement *z* (*H* = [1 0]), with *s* = 1 on a tick with a fresh, valid sample and
0 otherwise:

<div class="grid grid-cols-2 gap-8 items-start">
<div>

$$
\begin{aligned}
\nu &= z - \hat d^-, \qquad S = p_{11}^- + R, \\
k_1 &= s\,p_{11}^- / S, \qquad k_2 = s\,p_{12}^- / S, \\
\hat d &= \hat d^- + k_1 \nu, \qquad \hat{\dot d} = \hat{\dot d}^- + k_2 \nu, \\
p_{11} &= (1 - k_1)\,p_{11}^-, \qquad p_{12} = (1 - k_1)\,p_{12}^-, \\
p_{22} &= p_{22}^- - k_2\,p_{12}^- .
\end{aligned}
$$

</div>
<div>

- the gain *k*<sub>1</sub> = *p*<sub>11</sub> / (*p*<sub>11</sub> + *R*): unsure prediction or a good
  sensor → large gain
- *s* = 0: both gains vanish, the estimate passes through, *P* keeps growing
- a scalar update needs no matrix inverse; more sensors are more updates in a row

</div>
</div>

<div class="handson">Build 02: these lines go into <code>Step2RangeUpdate</code>, in place of its
fixed gains.</div>

<!--
The second step, the update, runs when a radar sample has arrived. The radar is at 20 hertz and the
filter at 100, so that is every fifth tick.

The gate s handles that. It is one on a tick with a fresh, valid sample and zero otherwise. You get
it ready-made in the build.

Read the equations from the top. The innovation nu is the sample minus the predicted gap. S is how
unsure that innovation is: the prediction's variance plus the radar's. The gains k1 and k2 are the
fractions from earlier, but now computed: k1 is p11 over p11 plus R.

That one ratio is the heart of the filter, on the right. If the prediction is unsure, p11 is large
and the gain goes towards one: trust the sample. If the sensor is noisy, R is large and the gain
goes towards zero: trust the prediction.

Then the state moves by the gains times the innovation, and the covariance shrinks. If s is zero
both gains are zero, nothing changes, and P keeps growing. That is the whole mechanism for missing
samples.

Last point: this is a scalar update. S is a number, so there is no matrix to invert. A second
sensor is simply a second update after this one.

In build 02 these lines go into Step2RangeUpdate. As shipped, that block uses fixed gains, like an
alpha-beta filter. You replace them with the Kalman gains.
-->

---
routeAlias: gain-settles
class: big-figure
---

## The gain settles: alpha-beta is a Kalman filter that stopped adapting

<img src="/figures/08-gain-settles.svg" alt="The radar update's gap gain k1 at each radar sample over the first 3 s of the reference run: 1 at the first sample, then falling through 0.5 and 0.3 to settle at about 0.21 after one second."/>

With one sensor at a fixed rate, *P* and the gains converge. The settled *k*<sub>1</sub> is α, and
*k*<sub>2</sub>·*T* is β (Kalata 1984). The Kalman filter keeps adapting when the rates, the noise or
the sensors change; the alpha-beta filter cannot.

<!--
Here is the gain k1 of our reference filter at each radar sample, over the first three seconds.

At the first sample the filter knows nothing. Its starting p11 is 100 square meters, so the gain is
almost one: it takes the first sample nearly as it is. With each sample P shrinks, and the gain
falls. After about one second it settles at 0.21.

That settled value is alpha. With one sensor at a fixed rate, the Kalman filter converges to a
fixed gain, and that fixed gain is exactly an alpha-beta filter. Kalata showed in 1984 how alpha and
beta follow from the ratio of process noise to measurement noise. The theory for our numbers
predicts 0.21, and the model gives 0.208.

So the alpha-beta filter is a Kalman filter that stopped adapting. The difference shows when
something changes: a sensor drops out, a second sensor arrives at another rate, or a sensor's noise
changes with range, as the camera's does. Then the Kalman gains move, and the alpha-beta gains
cannot.
-->

---
routeAlias: tracking-result
class: big-figure
---

## The estimate beats the radar

<img src="/figures/08-tracker.svg" alt="Top: two seconds near the closest point, the true gap curving down to 10 m, the radar samples scattered around it, and the Kalman estimate as a fine staircase close to the curve, a little below it while the gap closes. Bottom: the filter's own standard deviation, the square root of p11, a sawtooth between 0.18 and 0.20 m that drops at every radar sample, far below the radar's 0.4 m."/>

| over 2–30 s | radar sample | Kalman estimate | filter's own √mean *p*<sub>11</sub> |
|---|---:|---:|---:|
| gap RMS error | 0.406 m | **0.226 m** | 0.193 m |

<div class="handson">Build 02: write the predict and the radar update; check your RMS against
0.226 m. <a href="../lecture/lecture-07/#step-2">page: step 2</a> · reference
<code>HandsOn07.RadarTracking</code></div>

<!--
And this is the result, from the reference model of build 02.

Top: two seconds near the closest point. Gray is the true gap, orange the radar samples, blue the
Kalman estimate, updated 100 times a second. It follows the truth far more closely than any single
sample.

Bottom: the filter's own estimate of how unsure it is, the square root of p11. It is a sawtooth: it
grows on every predict tick and drops at every radar sample. It sits around 0.19 meters, half the
radar's 0.4.

The table has the numbers over the run. The raw radar misses by 0.406 meters RMS. The Kalman
estimate misses by 0.226. The filter itself believes 0.193. The theory for a steady target predicts
0.18 to 0.19.

Why is the real error a bit larger than the filter believes? Look at the top panel again: while the
gap closes, the estimate sits slightly below the truth. The lead car brakes at 1.5 meters per second
squared, harder than our q of 1 expects, so the filter lags. That is the trade from earlier, too
small a gain against a maneuvering car. You can tune q in a later step.

Build 02 starts here: you write the predict and the radar update yourself and check your RMS
against 0.226 meters.
-->

---
routeAlias: kalman-in-dyad
---

## The filter in Dyad

<div class="diagram-wide">

<img src="/diagrams/08-filter-chain.svg" alt="Block chain on the filter clock: predict, then the radar range update fed by the 20 Hz radar's sample, sample time and valid flag, then a dashed box for the next sensor's update; the estimate goes to ACC and back to predict, read one tick later."/>

</div>

<div class="grid grid-cols-2 gap-8 tight">
<div>

- the filter runs on its own `PeriodicClock` (10 ms); radar samples reach it through `Latest`
- `KalmanPredict` → `RangeUpdate` → back to `KalmanPredict`, read at `@(clk-1)`
- a second sensor is one more update block in the chain

</div>
<div>

**Three clocked-model pitfalls**

1. one `clock.y` into two sampler paths does not compile: use a `ClockPropagator`
2. a clocked equation that reads no clocked input gets no clock
3. clocked models run only through a Dyad `TransientAnalysis`

</div>
</div>

<!--
Finally, how the filter looks in Dyad, so the build makes sense.

The filter has its own clock, 100 hertz. The radar has another, 20 hertz. Radar samples cross from
the radar's clock to the filter's through Latest blocks, which hand on the most recent sample. The
sample time and the valid flag cross the same way, and the update turns them into the gate s.

The chain in the picture: KalmanPredict, then RangeUpdate, and the result goes back into
KalmanPredict, which reads it one tick later. The dashed box is where the next sensor goes. Adding
the camera later is one more update block in the chain, nothing else changes.

On the right, three pitfalls that cost time in the build. One: a clock source connected to two
sampler paths does not compile; fan it out with a ClockPropagator. The radar block already does
this inside. Two: an equation on a clock must read at least one clocked input, or it loses its
clock. Three: a model with clocks only runs through a Dyad transient analysis, so every model today
comes with one.
-->
