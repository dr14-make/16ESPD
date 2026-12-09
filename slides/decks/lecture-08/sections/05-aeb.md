---
routeAlias: aeb
layout: section
---

###### Section 05

# Emergency braking

When to warn and when to brake: time to collision, staging, and the Euro NCAP rear-end tests.

<!--
Section 05, fifteen minutes. ACC is comfort and may only brake gently. When that is not enough, a
second function takes over, and it may brake as hard as the tires allow.
-->

---
routeAlias: aeb-what
---

## What AEB does

<div class="grid grid-cols-2 gap-8 items-start">
<div>

- watches the same gap and gap rate as ACC, **always**, whether ACC is on or not
- first **warns** the driver: sound, a light, a brake jerk
- if the driver does not react, **brakes** by itself: partly, then fully
- if the driver brakes too softly, adds the missing pressure (brake assist)

</div>
<div>

### Why it is mandatory

- rear-end collisions are among the most frequent crashes
- most are caused by a late reaction, not by a lack of grip
- GSR 2019/2144: every new car since July 2024 (vehicles and standing obstacles); pedestrians and
  cyclists since July 2026

</div>
</div>

<!--
AEB reads the same signals as ACC, but it is always on: ACC is a comfort function the driver
switches on; AEB watches in the background whatever the driver does. When a collision is coming, it
first warns: a sound, a light, sometimes a short brake jerk you feel. If the driver still does
nothing, it brakes by itself, first partly, then fully. If the driver brakes but too softly, it
adds the pressure that is missing.

Why the law requires it: rear-end crashes are among the most frequent, and most happen because the
driver reacted late, not because the car could not stop. A machine that never looks away fixes
exactly that.
-->

---
routeAlias: ttc
---

## Time to collision

$$
\text{TTC} = \frac{d}{-\dot d} \qquad \text{while closing, } \dot d < 0
$$

- how long until the gap is zero, **if nothing changes**: neither car brakes or accelerates
- infinite when the gap is opening or steady
- the same TTC at every speed means the same time to react: a natural trigger

| Gap | Closing at | TTC |
|---|---|---|
| 40 m | 10 m/s | 4.0 s |
| 20 m | 10 m/s | 2.0 s |
| 20 m | 20 m/s | 1.0 s |

<!--
The key quantity is the time to collision: the gap divided by the closing speed. It answers: if
nothing changes, neither car brakes nor accelerates, how many seconds until we hit?

When the gap is opening or steady, it is infinite: no collision coming.

Why time and not distance? Because what matters is whether the driver, or the car, still has time
to react. Twenty meters closing at ten meters per second leaves two seconds; the same twenty meters
at twenty meters per second leaves one. A trigger on TTC means the same time to act at every speed.

Euro NCAP starts its test runs at a TTC of 4 seconds.
-->

---
routeAlias: staging
---

## Staging on time to collision

| Stage | When | What the car does |
|---|---|---|
| warning | TTC below about **2.6 s** | sound and light; the driver can still brake or steer |
| partial braking | TTC below about **1.6 s** | about **4 m/s²**: slows the closing, buys time, wakes the driver |
| full braking | TTC below about **0.9 s** | as hard as the tires allow, about 9 m/s² on dry asphalt |

> Each stage leaves the driver a chance first. Brake too early and the car brakes for things the
> driver had under control.

<!--
Real systems act in stages, each at a shorter time to collision. These numbers are typical of
Euro NCAP-rated cars; every manufacturer tunes its own.

Below about 2.6 seconds: a warning. The driver still has time to brake or steer, and most of the
time does.

Below about 1.6 seconds: partial braking, about 4 m/s², a firm stop. It slows the closing and buys
time, and it wakes up the driver like nothing else.

Below about 0.9 seconds: full braking, as hard as the tires allow.

Why not brake fully at the first sign? Because at 2.6 seconds most drivers will still react, by
braking or by changing lanes. A system that brakes hard there brakes for situations the driver had
under control, and the driver behind does not expect it.
-->

---
routeAlias: required-deceleration
---

## How hard must it brake?

To match the lead's speed before the gap is gone, with closing speed $v_c = -\dot d$:

$$
a_\text{req} = \frac{v_c^2}{2\,d} = \frac{v_c}{2\,\text{TTC}} \qquad \text{lead at constant speed}
$$

$$
a_\text{req} = a_\text{lead} + \frac{v_c^2}{2\,d} \qquad \text{lead braking at } a_\text{lead}
$$

- the same TTC needs **more** deceleration at a higher closing speed
- a braking lead needs its own deceleration on top: TTC alone does not see it

<!--
Is TTC enough? Ask how hard the car must brake to avoid the collision. To match the lead's speed
before the gap runs out, the car needs the closing speed squared over twice the gap. Written with
TTC, that is the closing speed over twice the TTC.

Two consequences. First, at the same TTC, a higher closing speed needs a harder stop. Without the
partial stage: at 50 km/h toward a standing car, full braking at 0.9 seconds needs about 7.7 m/s²,
which the tires can give. At 80 km/h the same 0.9 seconds needs about 12, which no tire can. That is
why the partial stage matters: it takes speed off before the last second.

Second, if the car in front is itself braking, we must brake as hard as it does just to keep the
gap, and the closing term comes on top. TTC assumes the lead keeps its speed, so it misjudges a
lead that is already braking: the TTC still looks comfortable while the required deceleration is
already high. That is exactly the situation of the hardest Euro NCAP test, the braking lead. A good
AEB looks at the required deceleration too, not at TTC alone.
-->

---
routeAlias: missed-vs-false
---

## Missed brakes and false brakes

<div class="grid grid-cols-2 gap-8 items-start">
<div>

### Missed brake

- the car should have braked and did not
- a collision the system was meant to prevent

</div>
<div>

### False brake

- the car brakes for nothing: a bridge, a sign, a car in the next lane
- the driver behind does not expect it; the driver in front loses trust and switches it off

</div>
</div>

> Every threshold trades one against the other. The tracker's uncertainty $\sqrt{p_{11}}$ is how a
> system decides whether a belief is good enough to brake on.

<!--
Every AEB can fail in two ways.

A missed brake: the car should have braked and didn't. That is the crash the system exists to
prevent.

A false brake, sometimes called phantom braking: the car brakes hard for nothing. A bridge the
radar sees as an obstacle, a sign, a car parked at the side in a curve. It is dangerous in its own
right, because the driver behind does not expect it, and it destroys trust: drivers switch the
system off.

Every threshold moves the balance: trigger earlier and you miss less but brake falsely more. This
is where Lecture 7 comes back. The tracker's uncertainty tells the system how sure its belief is,
and a real AEB needs a confident track, often confirmed by two sensors, before it brakes fully.
The practical tests both failures: it must avoid every collision, and it must not brake in a
normal follow run.
-->

---
routeAlias: euro-ncap-ccr
---

## Euro NCAP car-to-car rear tests

<div class="tight">

| Test | Target car | Ego car | What it probes |
|---|---|---|---|
| **CCRs**, stationary | standing | 10–50 km/h for AEB | the end of a queue; the stationary-object problem |
| **CCRm**, moving | 20 km/h | 30–80 km/h | catching up with a slow car |
| **CCRb**, braking | 50 km/h, then brakes at 2 or 6 m/s² | 50 km/h, 12 or 40 m behind | the car in front brakes: TTC's blind spot |

</div>

<div class="caption">Euro NCAP AEB Car-to-Car test protocol v4.3; the 2026 frontal collisions
protocol keeps the three scenarios. Speeds the practical runs:
CCRs: 20, 30, 40 and 50 km/h; CCRm: 50 and 80 against 20 km/h; CCRb: both at 50 km/h.</div>

<!--
Euro NCAP rates cars, and how it tests AEB shapes how every manufacturer tunes it. The three
car-to-car rear tests are the ones the practical uses.

CCRs, the target car is standing still. This is the end of a traffic queue, and the hard case for
radar, which has to tell a standing car from a bridge.

CCRm, the target moves slowly, at 20 km/h, and the test car catches up from higher speeds.

CCRb, both drive at 50 km/h, 12 or 40 meters apart, and the car in front brakes, gently at 2 or
hard at 6 m/s². This is the test where TTC alone misleads, as on the previous slide.

A run passes when there is no collision, or a collision at a reduced speed scores partially. In
the practical, the rule is simpler: no collision at all.
-->

---
routeAlias: acc-aeb-handover
---

## ACC and AEB on one car

$$
a_\text{req} = \min\left(a_\text{ACC},\ a_\text{AEB}\right)
$$

- AEB is in control only while its request is **harder** than ACC's
- in a normal follow, AEB requests nothing: $a_\text{AEB} = +\infty$, or simply "no request"
- ACC may brake to about −3.5 m/s²; beyond that is AEB's job
- full braking still **ramps in**: no step in brake force

<!--
On the car, both functions run together, and the same trick as between speed and gap mode works
again: take the smaller request. As long as AEB has nothing to say, ACC drives. When AEB's request
is harder, it wins.

In a normal follow, AEB must request nothing. That is the false-brake test in the practical: a
normal ACC run in which AEB never gets control.

ACC is limited to its comfort band. Beyond that, AEB. And full braking still ramps in over a few
tenths of a second, as a real brake does: in our model, a step in brake force at speed would stop
the solver, and in a real car it would lock the wheels before ABS catches them.
-->

---
routeAlias: aeb-ccrs
class: big-figure
---

## AEB against a standing car

<img src="/figures/05-aeb-ccrs.svg" alt="Stationary target, 50 km/h approach: gap, TTC and its three stage thresholds, acceleration request and ego speed. The car stops after about 4.7 s with 3.065 m left.">

<!--
Read the thresholds on the TTC axis, not the elapsed-time axis: 2.6 s for warning,
1.6 s for partial and 0.9 s for full braking. These first occur at elapsed times of 1.41, 2.41 and
3.57 s. Follow the request and measured acceleration
through the stop at about 4.7 s. Even after TTC becomes infinite, the holding request keeps the car
stopped through 20 s at 3.065 m.
-->

---
routeAlias: aeb-ccrb
class: big-figure
---

## AEB when the car in front brakes

<img src="/figures/05-aeb-ccrb.svg" alt="Braking target, 12 m initial gap: gap falls to 2.692 m; TTC is still infinite at 1.2 s while required deceleration is 6 m/s². The request and measured acceleration panel shows partial braking.">

<!--
At 1.2 seconds, TTC is still infinite, but the required deceleration is already 6 m/s². TTC
extrapolates
that small closing speed, while the required-deceleration curve already includes the scripted
lead braking. That curve is a diagnostic, not a sensor input. TTC staging alone passes this
case with partial braking. After the stop, ACC would close toward 2 m, but the hold wins: the final
gap is 2.692 m at 20 s; the run illustrates TTC's delayed response, not a collision.
-->

---
routeAlias: aeb-requirements
---

## Practical, step 2: your AEB

<div class="grid grid-cols-2 gap-8 items-start">
<div>

### The block

- **in**: gap $d$, gap rate $\dot d$, own speed $v$
- **out**: deceleration request, warning flag
- combined with your ACC: the harder request wins

</div>
<div>

### Passes when

- positive clearance through 20 s; hold after an emergency stop
- no braking in a normal ACC follow run
- full braking ramps in without stopping the solver

</div>
</div>

**Minimum gap in the reference runs (m)**

| Scenario | Test conditions, in order | Minimum gaps (m) |
|---|---|---|
| CCRs | Ego 20, 30, 40, 50 km/h | 3.932, 3.870, 1.834, 3.065 |
| CCRm | Ego 50, 80 km/h | 2.450, 1.494 |
| CCRb | 12 m; lead braking at 2, 6 m/s² | 2.126, 2.692 |
| CCRb | 40 m; lead braking at 2, 6 m/s² | 2.736, 2.096 |

<!--
The second step of the practical. An empty block: gap, gap rate and own speed in; a deceleration
request and a warning flag out. You also wire the hand-over to your ACC.

It passes when it avoids every collision in the three Euro NCAP scenarios and does not brake in a
normal follow run. The staging slide is a starting point, not the answer; the braking-lead test
will tell you whether TTC alone is enough.

The smallest margin here is 1.494 m against the moving target at 80 km/h. These are
simulated clearances for the listed tests, not margins guaranteed at other speeds.
-->
