---
routeAlias: lane-keeping
layout: section
---

###### Section 09

# Lane departure and lane keeping

First warn, then steer: what the driver feels, what the law requires, and a steering law that looks
ahead.

<!--
Section 09, fifteen minutes. From longitudinal to lateral: the car keeps its lane.
-->

---
routeAlias: ldw-lka
---

## Four lane functions

<div class="tight">

| Function | What it does | Who steers |
|---|---|---|
| lane departure warning (LDW) | warns when a wheel crosses the line without the indicator | the driver |
| lane keeping assist (LKA) | nudges the car back near the line | the driver, with a nudge |
| lane centering | holds the car in the middle, continuously | the car, driver supervises |
| emergency lane keeping (ELKS) | steers back when the car would leave the road or hit oncoming traffic | the car, in an emergency |

</div>

> EU rules require emergency intervention, not continuous lane centering.

<!--
Lane functions are often lumped together as warning and keeping. Today there are four, from least
to most.

Lane departure warning only warns: a wheel crosses the line and the indicator is off. Lane keeping
assist nudges the car back when it gets close to the line, and otherwise leaves the steering to the
driver. Lane centering steers all the time and keeps the car in the middle; with adaptive cruise
control (ACC), that is what most people call a highway assistant. Emergency lane keeping intervenes
only when the car is about to leave the road or drift into oncoming traffic.

In Euro NCAP, the European New Car Assessment Programme, lane keeping assist (LKA) corrects near
the line. Even continuous B1 assistance only has to prevent a lane
marking crossing up to the declared lateral acceleration; it need not track the center.
Emergency lane keeping (ELKS) is the one the law makes mandatory.
-->

---
routeAlias: lane-sensors
---

## How the car sees the lane

<div class="grid grid-cols-2 gap-8 items-start">
<div>

### Then, 2004

- infrared sensors **under the bumper**, looking at the line directly below (Citroën)
- saw the line only when already on it: warning, no steering

</div>
<div>

### Now

- the **windshield camera** from Lecture 7, with learned lane detection
- gives offset, heading and curvature **ahead** of the car
- maps and the lidar help where lines are worn or missing

</div>
</div>

<!--
The first lane departure warnings used lasers, video, or infrared sensors under the vehicle. The
under-bumper infrared sensors were in Citroën cars around 2004, and they saw the line only when
the car was already on it. Good enough to warn, useless to steer.

Today it is the windshield camera from Lecture 7. Its lane detection, now done with neural
networks, gives the car's offset, its heading relative to the lane, and the lane's curvature,
tens of meters ahead. Where lines are worn or covered by snow, maps and the lidar help in cars that
have them.
-->

---
routeAlias: lane-feedback
---

## What the driver feels

<div class="grid grid-cols-2 gap-8 items-start">
<div>

### Warning

- **sound**, often from the side the car drifts to
- **visual**: the lane symbol in the cluster
- **haptic**: the steering wheel or the seat vibrates

</div>
<div>

### Intervention

- **steering torque** through the electric power steering, a few N·m
- Euro NCAP Lane Support (2026): override torque ≤3 N·m
- **one-sided braking** through the ESC, which yaws the car back, in cars without electric steering

</div>
</div>

<!--
A warning can be heard, seen or felt. Sound, often from the side the car is drifting toward, so the
driver knows which way to correct. The lane symbol in the instrument cluster. Or a vibration in the
steering wheel or the seat, imitating the rumble strip.

To intervene, the car either adds torque through the electric power steering, a few newton meters
the driver can easily overrule, or, in cars without electric steering, brakes the wheels on one
side through the electronic stability control (ESC), which yaws the car back toward the lane. You
know that mechanism from Lecture 3, where the same unit was called ESP.
-->

---
routeAlias: lane-rules
---

## What the rules say

- **UN R79 Rev.4 (2018), B1:** lateral acceleration ≤3 m/s²; jerk ≤5 m/s³ (0.5 s average)
- Optical hands-on warning within 15 s; steering override force ≤50 N
- **EU 2019/2144 and 2021/646**: emergency lane keeping for applicable new cars and vans
- **ISO 11270**: performance and tests for lane keeping assistance, not an EU mandate

<!--
UN Regulation No. 79 (UN R79) addresses steering equipment. For continuously assisting steering,
the automatically commanded steering function of category B1 (ACSF B1), its
passenger-car lateral acceleration limit is 3 m/s² and its lateral jerk limit is 5 m/s³
averaged over 0.5 s. We use these as classroom benchmarks, not a type-approval test.

At 12 m preview the model peaks at 2.115 m/s² and 1.058 m/s³, below those two limits.
R79's corrective steering function acts only for a limited duration, unlike B1. Euro NCAP Lane
Support (2026) allows at most 0.1 m of front wheel past the road edge at 50–100 km/h.

The EU emergency lane keeping system (ELKS) rules distinguish a departure warning from a corrective
intervention; they do not require the continuous centering used here. The general EU phase-in dates
were July 2022 for new types and July 2024 for new vehicles, subject to exceptions.
-->

---
routeAlias: look-ahead-geometry
---

## The error at the look-ahead point

<div class="grid grid-cols-2 gap-8 items-start">
<div>

- $y$: the car's offset from the lane center
- $\psi$: the angle between the car and the lane
- on a **straight lane**, these errors at the car give the preview offset

$$
y_L = y + L\,\sin\psi \;\approx\; y + L\,\psi
$$

</div>
<div>

### Why look ahead

- $y$ alone reacts when the car is already off; it steers too late and overshoots
- $\psi$ tells where the car **is going**
- $L$ weighs the two: a short $L$ watches the offset, a long $L$ the heading
- it is also where the camera actually measures

</div>
</div>

<!--
On a straight lane, the car is off the center by y, and points at an angle psi to the lane. If
nothing changes, at a distance L ahead it will be off by y plus L times psi, for small angles.

Why not just steer on y? Because y only tells where the car is, not where it is going. A car right
on the center line but pointing toward the edge looks perfect to a controller that sees only y,
and it will steer only once the car has drifted off, then overshoot. Psi tells where the car is
going. The look-ahead combines both into one number, and L sets the weights: a short L mostly
watches the offset, a long one mostly the heading.

And L is where the camera measures anyway: it sees the lane tens of meters ahead, not under the
car.
-->

---
routeAlias: look-ahead-law
---

## A look-ahead law to start from

$$
\delta_\text{sw} = -K\,y_L \qquad (y_L = \text{measured look-ahead offset})
$$

- one gain $K$ and one look-ahead $L$; $\delta_\text{sw}$ is the steering-wheel angle
- the minus sign: offset to the left, steer to the right
- in a curve the car needs a steady angle; a feed-forward from the lane's curvature $\kappa$ adds
  it: $\delta_\text{sw,ff} = i_s\,\ell\,\kappa$ ($i_s$ steering ratio, $\ell$ wheelbase)

> A starting point. Pure pursuit and Stanley are the classic alternatives; Stanley gets a slide in
> Lecture 9.

<!--
The block uses the measured offset directly. The straight-lane approximation uses errors at the
car, not the two preview ports; adding the heading term here would count heading twice. The
reference needs no curvature feed-forward.

The simplest law: steer proportional to the error at the look-ahead point, the other way. One gain,
one look-ahead.

On a straight road that is enough. In a curve the car needs a steady steering angle just to follow
the lane, and a pure feedback law needs an error to produce it, so it sits off-center through the
curve. A feed-forward from the lane's curvature fixes that: the angle a kinematic car needs for
that curvature, times the steering ratio.

This is a starting point. Pure pursuit, which steers toward the lane point at the look-ahead on a
circle, is the classic alternative, and Stanley, from the 2005 DARPA challenge, gets a slide in
Lecture 9.
-->

---
routeAlias: tuning-look-ahead
---

## Tuning the look-ahead

| Look-ahead | Behavior |
|---|---|
| too short | reacts to the offset alone; overshoots; the car **weaves** in the lane |
| too long | smooths everything; in a curve it aims at the inside: **cuts the corner** |
| in between | settles without weaving, follows the curve |

- the right $L$ grows with speed: think of it as a **preview time**, $L = t_p\,v$
- humans look about one to two seconds ahead

<!--
L is the knob. Too short, and the controller reacts to the offset alone: it steers back, the car
crosses the center with some heading, steers back again, and weaves from side to side. Too long,
and it looks so far ahead that the measured preview offset drives the chassis toward the inside
of the bend.

In between, it settles without weaving and follows the curve. The right L grows with speed, so it
is natural to think of it as a time: how many seconds ahead the controller looks. Drivers do the
same: we look one to two seconds ahead, further on a highway than in town.
-->

---
routeAlias: lane-keeping-figure
class: big-figure
---

## Three look-aheads on the curved road

<img src="/figures/09-lane-keeping.svg"
     alt="Chassis-center offset from the lane center, positive to the left, against distance along
          the curved road; zero is the lane center, the target. The 4 m look-ahead drifts to the
          outside and weaves beyond both band edges (0.545 m peak). The 12 m look-ahead, the
          practical's default, stays inside (0.164 m). The 30 m look-ahead cuts every corner to the
          inside, most in the right bend (1.269 m peak)." />

<!--
What the figure shows, in three parts. Top: the road from above, with the three car paths drawn on
it and their sideways deviation exaggerated ten times; at the middle of the left and the right bend,
each car is drawn with a line to the lane-center point it aims at, 4, 12 or 30 m ahead. Middle: the
road's curvature along the distance, plus for a left bend, minus for a right one; the ramps are the
clothoid transitions. Bottom: one row per look-ahead, how far the center of the car is from the lane
center, plus to the left. Zero is the lane center, which is the target: a perfect follow would be a
flat line at zero, even through the bends. "12 m" is the practical's default look-ahead, not a
reference path.

What the controller measures: the camera's lateral offset and heading error, combined into the
offset of the look-ahead point from the lane center. The steering law drives that look-ahead offset
to zero, not the car's own offset.

Three behaviors, before the numbers:
- 30 m, long, cuts the corner. In a bend the lane center 30 m ahead lies well to the inside, and
  zeroing the offset of that point steers the car inside, like a driver who straightens the bend.
  So it sits left in the left bends, up to about +1.2 m, and right in the right bend, −1.27 m: it
  mirrors the road's curvature.
- 4 m, short, reacts late and drifts to the outside of each bend; it is also badly damped, so it
  weaves, and it keeps weaving on the straight after the bends.
- 12 m balances the two and stays inside the band.

Station is distance along the lane center. From the entry straight, curvature ramps up at
350–400 m, holds left at 400–470 m, ramps through zero at 470–570 m, and holds right at
570–760 m. It ramps back through zero at 760–860 m, holds left at 860–930 m, and ramps to
zero at 930–980 m. The final straight continues to 1,400 m. With 247 m plateau radius at
80 km/h, the ideal centerline demands about 2 m/s² laterally (v²/R); score the actual car, not
this geometric estimate.
Real roads ease into bends with clothoids; the gray spans show those transitions. At 4 m the car
weaves beyond both edges of the band and keeps weaving on the exit straight. The wheel reverses
32 times (23.9°/s peak). At 30 m it cuts inside every bend, most in the right one (1.269 m), with
three reversals (6.0°/s peak).
-->

---
routeAlias: lane-keeping-requirements
---

## Practical, extra step 2: your lane keeper

<div class="grid grid-cols-2 gap-8 items-start">
<div>

### The block

- **in**: measured offset $y_L$ and heading error $\psi_L$ at your look-ahead $L$
- **out**: steering-wheel angle
- on the curved road, behind the same scripted lead, so your ACC keeps working

</div>
<div>

### Passes when, at 80 km/h

- chassis-center offset ≤ **0.5 m** in magnitude
- ≤12 wheel reversals; peak wheel rate ≤90°/s
- peak lateral acceleration ≤3 m/s²
- lateral jerk averaged over 0.5 s: magnitude ≤5 m/s³

</div>
</div>

<div class="handson">12 m reference: 0.164 m offset, 4 reversals, 7.5°/s peak wheel rate.</div>

<!--
Grade the chassis, not the point the controller looks at. The first three bounds are exercise
choices. Count a reversal after 0.5° of travel back from a running steering-wheel extreme.
Euro NCAP Lane Support (2026) limits wheel speed to 20–40°/s for lane-line corrections, depending
on lateral speed. The practical's 90°/s is looser: it grades continuous winding-road following.
For jerk compare lateral acceleration half a second apart, then divide by the elapsed time.
-->
