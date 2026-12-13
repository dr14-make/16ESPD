---
routeAlias: aeb
layout: section
---

###### Section 05

# Emergency braking

When to warn and when to brake: time to collision, staging, and the Euro NCAP rear-end tests.

<!--
Section 05, fifteen minutes. Adaptive cruise control (ACC) is comfort and may only brake gently.
When that is not enough, a second function takes over, autonomous emergency braking (AEB), and it
may brake as hard as the tires allow.
-->

---
routeAlias: aeb-what
---

## What AEB does

<div class="grid grid-cols-2 gap-8 items-start">
<div>

- watches the same gap and gap rate as ACC, independently of ACC
- first **warns** the driver: sound, a light, a brake jerk
- if the driver does not react, **brakes** by itself: partly, then fully
- UN R152: the driver can interrupt warning and braking by a positive action
- if the driver brakes too softly, adds the missing pressure (brake assist)

</div>
<div>

### Why it is mandatory

- rear-end collisions are among the most frequent crashes
- most are caused by a late reaction, not by a lack of grip
- GSR 2019/2144: every new car since July 2024 (vehicles and standing obstacles); pedestrians and
  cyclists since July 2026
- **US, FMVSS 127** (2024): warning, AEB and pedestrian AEB, required from Sep 2029; *no contact*
  with a stopped lead in tests up to 80 km/h
- **proposal, Nov 2026** (not yet law): delay to Sep 2031, because "no contact" risks false braking

</div>
</div>

<div class="caption">Status December 2026. FMVSS 127: 89 FR 39686 (final rule, 2024); proposal 91 FR
76683, comments until 26 Jan 2027.</div>

<!--
AEB reads the same signals as ACC, but it is always on: ACC is a comfort function the driver
switches on; AEB watches in the background whatever the driver does. When a collision is coming, it
first warns: a sound, a light, sometimes a short brake jerk you feel. If the driver still does
nothing, it brakes by itself, first partly, then fully. If the driver brakes but too softly, it
adds the pressure that is missing. Under UN Regulation No. 152 (UN R152), the type-approval rule
for AEB, a positive action such as
kick-down or using the turn indicator can interrupt the warning and emergency braking.

Why the law requires it: rear-end crashes are among the most frequent, and most happen because the
driver reacted late, not because the car could not stop. A machine that never looks away fixes
exactly that.

The United States. FMVSS No. 127, a Federal Motor Vehicle Safety Standard from the National Highway
Traffic Safety Administration (NHTSA), final rule of May 2024, requires forward collision warning,
AEB and pedestrian AEB on every new light vehicle built from 1 September 2029; small-volume makers
a year later. AEB must work from 10 to 145 km/h. In the tests against a stopped lead car without
the driver braking, from 10 to 80 km/h, the car must not touch it at all; that 80 km/h is the
no-contact test speed, not the operating range. Congress mandated the rule in the 2021
Infrastructure Investment and Jobs Act; industry petitioned against it, mainly over "no contact" at
high speed.

On 27 November 2026 NHTSA proposed to move the dates by two years, to September 2031, and 2032 for
small-volume makers. Its reason: makers need lead time to meet "no contact" without false
activations, hard braking for nothing. Comments close on 26 January 2027; status as of December
2026, the proposal may still change or become final.

A teaching point: the US rule demands no contact, while the EU's UN R152 accepts a reduced impact
speed in some cases. Demanding more means braking earlier, and braking earlier means more false
brakes: exactly the trade-off of the next slides.

Sources: Federal Register 89 FR 39686 (9 May 2024, final rule) and 91 FR 76683 (27 Nov 2026,
proposal).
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
The key quantity is the time to collision (TTC): the gap divided by the closing speed. It answers:
if nothing changes, neither car brakes nor accelerates, how many seconds until we hit?

When the gap is opening or steady, it is infinite: no collision coming.

Why time and not distance? Because what matters is whether the driver, or the car, still has time
to react. Twenty meters closing at ten meters per second leaves two seconds; the same twenty meters
at twenty meters per second leaves one. A trigger on TTC means the same time to act at every speed.

Our stationary and moving target runs start at a TTC of 4 seconds; the braking-lead test, CCRb
(car-to-car rear, braking), starts at equal speeds, where TTC is infinite.
-->

---
routeAlias: staging
---

## Typical stages, not prescribed TTC thresholds

| Stage | When | What the car does |
|---|---|---|
| warning | TTC below about **2.6 s** | sound and light; the driver can still brake or steer |
| partial braking | TTC below about **1.6 s** | about **4 m/s²** to reduce closing speed |
| full braking | TTC below about **0.9 s** | up to tire grip (about 9 m/s² on dry asphalt) |

> UN R152: warn at least 0.8 s before emergency braking when the threat is foreseeable that early.
> Emergency braking means a demand of at least 5 m/s².

<!--
These stages illustrate one calibration. UN R152 instead requires
a collision warning at least 0.8 s before emergency braking when the collision can be anticipated
that early, and an emergency braking demand of at least 5 m/s² in the car-to-car case. The 0.8 s
is measured to the start of braking, not to impact; it is not a TTC threshold.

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
- **brake threat number (BTN)** = required / available deceleration (both magnitudes); at 1,
  avoidance needs all available braking

<!--
Is TTC enough? Ask how hard the car must brake to avoid the collision. To match the lead's speed
before the gap runs out, the car needs the closing speed squared over twice the gap. Written with
TTC, that is the closing speed over twice the TTC.

Two consequences. First, at the same TTC, a higher closing speed needs a harder stop. Without the
partial stage: at 50 km/h toward a standing car, full braking at 0.9 seconds needs about 7.7 m/s²,
which the tires can give. At 80 km/h the same 0.9 seconds needs about 12, which no tire can. That is
why the partial stage matters: it takes speed off before the last second.

Second, if the car in front is itself braking, we must brake as hard as it does just to keep the
gap, and the closing term comes on top. TTC assumes the lead keeps its speed, so it misjudges a lead
that is already braking: the TTC still looks comfortable while the required deceleration is already
high. That is exactly the situation of the hardest Euro NCAP test (the European New Car Assessment
Programme), the braking lead. A good AEB looks at the required deceleration too, not at TTC alone.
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
routeAlias: track-confirmation
---

## Don't brake on the tracker's first guess

<p class="!-mt-2 opacity-70">TTC can be used at once; inferred lead braking must be confirmed</p>

<div class="grid grid-cols-[2.1fr_1fr] gap-5 items-start">
<div>

<img src="/figures/05-track-confirmation.svg"
  alt="CCRs, a parked target, ego 50 km/h, the track starting at TTC 4 s. Top: the tracker's
  estimate of the parked car's acceleration; the truth is 0, the first Doppler update drives the
  estimate to about −93 m/s², off scale, then it settles. Bottom: the AEB request. Unconfirmed,
  full braking of −9 m/s² starts at 0.100 s with 3.903 s of true TTC left. Confirmed, the track
  is confirmed at 0.8 s, then warning at 1.410 s, partial braking at 2.410 s and full braking at
  3.580 s; both runs end in the −2 m/s² standstill hold.">

</div>
<div class="text-sm">

- the car ahead is **parked** (CCRs); we drive at 50 km/h
- the tracker first assumes it moves at our speed; one Doppler update later it learns it stands:
  that jump reads as the lead braking at −93 m/s²
- **orange** believes it and brakes fully at 0.1 s, 3.9 s before impact: a false brake
- **green** ignores inferred braking until the track is 0.8 s old, then stages on TTC

<div class="question">The radar measures Doppler directly. How could the tracker avoid this
transient in the first place?</div>

</div>
</div>

<!--
This is the practical's first extra step: the same autonomous emergency braking (AEB), with the
ideal sensor swapped for the Lecture 7 radar, camera and tracker. The test is Euro NCAP CCRs,
car-to-car rear stationary: we drive at 50 km/h toward a parked car, and the track starts 56 m
away, at a time to collision (TTC) of 4 seconds.

What the figure shows. Top: the tracker's estimate of the parked car's acceleration; the truth is
zero, the dashed line. Bottom: the deceleration the AEB requests, for two runs that differ in one
switch, confirm_track. Off is orange, on, the default, is green.

Walk the timeline.
At t = 0 the radar picks up the car. The tracker, a Kalman filter, starts with a relative speed of
zero: it assumes the car ahead moves at our speed, 50 km/h.
The first radar Doppler update, a direct measurement of closing speed, says we close at 14 m/s:
the car stands. The estimate of the lead's speed drops from 50 to 0 km/h in one update, and the
lead's acceleration, the derivative of that estimate, plunges to about −93 m/s², far off the plot.
Orange takes that at face value. The required deceleration looks huge, and after 0.1 s of
sustained braking evidence it commands full braking, −9 m/s², at 0.100 s, with 3.9 s still to go.
That is a false emergency stop: it stops 40-odd meters short of the parked car.
Green ignores the inferred acceleration until the track is 0.8 s old, the track-confirmation
period; after that it uses the estimate, which has settled into noise of a meter or two per
second squared. Meanwhile it stages on TTC, the gap divided by the closing speed, which needs no
derivative and is trustworthy from the first update: warning at 1.41 s, which requests no
deceleration and so shows only as a diamond, partial braking at about −4 m/s² from 2.41 s, full
braking from 3.58 s, at 0.89 s of true TTC.

So confirm_track means two things: wait 0.8 s before using inferred lead acceleration at all, and
then, like the unconfirmed run, require 0.1 s of continuous braking evidence. The two 0.1 values
are a coincidence: one is the evidence window, the other the time orange happens to fire.

Both requests end at −2 m/s². That is the standstill hold: once the car is below 0.5 m/s after
braking, the model keeps at least 2 m/s² of brake request so the stopped car does not roll. Orange
reaches it at about 1.9 s, because it stopped early; green at about 4.7 s.

The question: ask it, wait. Answer: start the track's relative speed from the first Doppler
measurement instead of from zero; the Lecture 7 tracker starts it at zero. Even then, do not act
on a derivative of the estimate, the acceleration, until the track has settled. Real AEB also
checks that the motion is physically possible before acting on inferred braking.
-->


---
routeAlias: euro-ncap-ccr
---

## Euro NCAP car-to-car rear tests

<div class="tight">

| Test | Target car | Ego car | What it probes |
|---|---|---|---|
| **CCRs**, stationary | standing | 10–50 km/h for AEB | detecting a stopped queue |
| **CCRm**, moving | 20 km/h | 30–80 km/h | catching up with a slow car |
| **CCRb**, braking | 50 km/h; brakes at 2 or 6 m/s² | 50 km/h, gap 12 or 40 m | TTC's blind spot |

</div>

<div class="caption">Practical: 2023–25 protocol (v4.3), with CCRb as shown. In 2026, CCRb uses
30–130 km/h, 1.0 s headway and −4 m/s² lead braking. CCRm also uses 30–130 km/h; CCRs AEB scoring
stays at 10–50 km/h.</div>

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
- our ACC may brake to about −3.5 m/s²; Euro NCAP 2026 credits ACC braking up to 5 m/s²
- full braking still **ramps in**: no step in brake force

<!--
On the car, both functions run together, and the same trick as between speed and gap mode works
again: take the smaller request. As long as AEB has nothing to say, ACC drives. When AEB's request
is harder, it wins.

In a normal follow, AEB must request nothing. That is the false-brake test in the practical: a
normal ACC run in which AEB never gets control.

Euro NCAP's 2026 assessment can credit ACC for avoiding a conflict before AEB has to intervene.
That rating incentive is not a requirement to have ACC switched on for AEB to work.

ACC is limited to its comfort band. Beyond that, AEB. And full braking still ramps in over a few
tenths of a second, as a real brake does: in our model, a step in brake force at speed would stop
the solver, and in a real car it would lock the wheels before the anti-lock braking system (ABS)
catches them.
-->

---
routeAlias: aeb-ccrs
class: big-figure
---

## AEB against a standing car

<img src="/figures/05-aeb-ccrs.svg"
  alt="Stationary target, 50 km/h approach: gap, TTC and its three stage thresholds,
  acceleration request and ego speed. The car stops after about 4.7 s with 3.072 m left.">

<!--
Read the thresholds on the TTC axis, not the elapsed-time axis: 2.6 s for warning,
1.6 s for partial and 0.9 s for full braking. These first occur at elapsed times of 1.41, 2.41 and
3.57 s. Follow the request and measured acceleration
through the stop at about 4.7 s. Even after TTC becomes infinite, the holding request keeps the car
stopped through 20 s at 3.072 m.
-->

---
routeAlias: aeb-ccrb
---

## AEB when the car in front brakes

<div class="grid grid-cols-[2.4fr_1fr] gap-5 items-start">
<div>

<img src="/figures/05-aeb-ccrb.svg"
  alt="CCRb: both cars at 50 km/h, 12 m apart; the lead brakes at 6 m/s² from t = 1 s. Four
  panels, gap, speed, AEB request and measured acceleration, with the lead in grey. TTC only
  triggers late and makes contact; TTC plus required deceleration brakes early and stops with
  8.663 m of clearance.">

</div>
<div class="text-sm">

- **CCRb**: both at 50 km/h, 12 m apart; the lead brakes at 6 m/s² from t = 1 s
- the speeds are equal, so TTC starts infinite and stays large
- **TTC only** waits for the stages and hits the lead
- **TTC + required deceleration** sees the lead braking, needs over 5.5 m/s², and brakes at once

</div>
</div>

<!--
The test is Euro NCAP CCRb, car-to-car rear braking. Both cars drive at 50 km/h, 12 m apart. At
t = 1 s the lead brakes at 6 m/s² to a stop. This is the blind spot of the time to collision (TTC):
at equal speeds the closing speed is zero, so TTC is infinite, and it stays large while the gap
only slowly starts to shrink.

What the figure shows: four panels on one time axis, the true gap, the speeds, the deceleration
the autonomous emergency braking (AEB) requests, and the measured deceleration. The lead car is
grey. Two AEB variants differ only in one trigger.

The red dashed car uses TTC only. It waits for TTC to fall through the stages, so it brakes late,
and the gap reaches zero: contact. After contact the trace stops; the model has no crash, so any
gap below zero would be meaningless.

The blue car also estimates the lead's acceleration from the radar gap rate plus our own speed,
and from it the required deceleration, the lead's deceleration plus closing speed squared over
twice the gap. Once that exceeds 5.5 m/s² for 0.1 s while the lead brakes harder than 1 m/s², it
brakes fully, early, and stops with 8.663 m left.

Read the end of the request panel: both runs settle at −2 m/s². That is the standstill hold, the
same as on the track-confirmation slide: after a stop the model keeps 2 m/s² of brake request so
the car does not roll.

The measured deceleration runs past the −9 m/s² request, to about −9.8: in an emergency the given
lower level raises its feedback gain and its integral keeps pushing the brakes, and near the grip
limit the wheel and tire dynamics make the trace ripple. Measured beyond requested is the lower
level overshooting, not AEB asking for more.

So TTC alone misses a braking lead; the required deceleration, which includes the lead's braking,
catches it. That is why the confirmed lead-acceleration estimate from two slides back matters.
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
- replace the ACC pass-through: select the harder active request and flag an AEB takeover

</div>
<div>

### Passes when

- positive clearance through 20 s; hold after a stop **for this practical**
- no braking in a normal ACC follow run
- full braking ramps in without stopping the solver

</div>
</div>

**Minimum gap in the reference runs (m)**

| Scenario | Test conditions, in order | Minimum gaps (m) |
|---|---|---|
| CCRs | Ego 10, 20, 30, 40, 50 km/h | 3.125, 3.932, 3.870, 1.834, 3.072 |
| CCRm | Ego 50, 80 km/h | 2.450, 1.491 |
| CCRb | 12 m; lead braking at 2, 6 m/s² | 0.965, 8.663 |
| CCRb | 40 m; lead braking at 2, 6 m/s² | 4.937, 37.560 |

<!--
The second step of the practical. An empty block: gap, gap rate and own speed in; a deceleration
request and a warning flag out. You also wire the hand-over to your ACC.

It passes when it avoids every collision in the three Euro NCAP scenarios and does not brake in a
normal follow run. The staging slide is a starting point, not the answer; the braking-lead test
will tell you whether TTC alone is enough.

No regulation requires braking to standstill or a hold; the tests end when the car stops closing.
Toyota and Kia examples release after about 2 s. Volvo City Safety reportedly holds until the
driver acts (secondary source). Our model holds until driver takeover, not for a fixed time.

The smallest margin here is 0.965 m in CCRb at 12 m and 2 m/s². These are
simulated clearances for the listed tests, not margins guaranteed at other speeds.
-->
