---
routeAlias: wrap-up
layout: section
---

###### Section 11

# Speed limits and wrap-up

Intelligent speed assistance in one slide; what you take home; how the practical is scored.

<!--
Section 11, six minutes: one more mandatory function, the summary, and the practical.
-->

---
routeAlias: isa
---

## Intelligent speed assistance

- knows the **speed limit**: from traffic-sign recognition by the camera and from map data
- **advisory**: shows the limit; warns when the car is faster (sound, haptic pedal or display)
- or **intervening**: limits the drive's torque, so the car does not accelerate past the limit
- the driver can always **override** (press harder) and switch it off for the current drive

<div class="caption">Mandatory on every new EU car since July 2024: Regulation (EU) 2019/2144 Art. 6;
Delegated Regulation (EU) 2021/1958.</div>

<!--
Intelligent speed adaptation started as a research topic. It is now mandatory, and called
intelligent speed assistance (ISA).

The car knows the speed limit from two sources: the windshield camera reads the signs, and the
navigation map knows the limit of the road. It then either advises, showing the limit and warning
when you are faster, or intervenes, holding back the drive's torque so the car does not accelerate
beyond the limit. In every case the driver can override it by pressing the pedal harder, and
switch it off for the current drive; at the next start it is on again.

In terms of today's lecture, the intervening version is a cruise control with the set speed taken
from the road: the speed mode of adaptive cruise control (ACC), with the limit as an upper bound.
-->

---
routeAlias: take-home
---

## What you take home

<div class="grid grid-cols-2 gap-8 items-start">
<div>

- every function is **sense, decide, act**; today was decide
- ACC: two levels; a **constant time gap**, at least 0.8 s, typically 1.5–2.2 s; the smaller of
  speed and gap requests
- a constant time gap keeps a column **string stable**; a constant distance cannot
- AEB: **stages** on time to collision; check the **required deceleration** when the lead brakes

</div>
<div>

- above a crossover speed, swerving needs less distance than braking, **if the lane is free**
- the reversible pretensioner and an active suspension act on the same AEB signal
- lane keeping steers on the error at a **look-ahead**; $L$ trades weaving against corner cutting
- when it all fails: belt and airbags act within about **40 ms**; the event data recorder keeps
  what the assistance systems did
- ISA, AEB and ELKS are **mandatory**; ACC is not

</div>
</div>

<!--
To take home.

Every function is sense, decide, act, and today was decide.

Adaptive cruise control (ACC) works in two levels: traffic decides an acceleration, the car delivers
it. It holds a constant time gap, never shorter than 0.8 seconds, and takes the smaller of the speed
and the gap request. A constant time gap is also what keeps a column of cars string stable.

Autonomous emergency braking (AEB) acts in stages on the time to collision (TTC), and a good one
checks the required deceleration, because TTC alone misjudges a braking lead.

At high speed swerving needs less distance than braking, but only if the next lane is free, which
is why cars brake by themselves and only help the driver steer. The same AEB signal fires the belt
pretensioner and could level the body through an active suspension.

Lane keeping looks ahead, and the look-ahead distance is the trade between weaving and cutting
corners.

If the crash still happens, the belt and the airbags do their work in about forty milliseconds,
eCall calls for help, and the event data recorder keeps what the assistance systems did in the
five seconds before.

And three of these functions, intelligent speed assistance (ISA), emergency braking and emergency
lane keeping (ELKS), are now law.
-->

---
routeAlias: practical
---

## The practical: design from requirements

<div class="tight">

| Step | You write | Passes when |
|---|---|---|
| 1 | ACC | settles to 2 m + 1.8 s × v within 2 m; never above the set speed; ISO 15622 comfort limits |
| 2 | AEB, and its hand-over with ACC | no collision in CCRs, CCRm, CCRb; no braking in a normal follow run |
| extra 1 | nothing new: swap the ideal sensor for the Lecture 7 tracker | rerun the same tests; which fail now? |
| extra 2 | lane keeping on the curved road | ±0.5 m at 80 km/h; no weaving; steering rate within driver limits |

</div>

- starters in `dyad/HandsOn08/`: empty blocks with fixed ports, the planar car, a scripted lead,
  ideal sensors and the given lower level
- you choose the law and the gains; the slides' laws are starting points

<!--
The practical, about ninety minutes. You design two controllers yourself, from requirements and
tests, like a supplier does.

Step 1, adaptive cruise control (ACC), with the three requirements from section 03. Step 2,
autonomous emergency braking (AEB) and its hand-over with your ACC, against the three Euro NCAP
car-to-car rear tests, stationary, moving and braking (CCRs, CCRm, CCRb), and a follow run in which
it must stay quiet.

Two extra steps for those who finish. The first needs no new code: one switch swaps the ideal sensor
for the Lecture 7 radar, camera and tracker, and you rerun the tests to see which ones your
controllers still pass with real sensing. With the reference controllers, ACC stays within 0.25 m
and nothing collides. The reference AEB ignores the inferred lead acceleration for the first 0.8 s
of a track, while time-to-collision (TTC) braking works from the start. Switch that confirmation off
and CCRs 50 brakes fully almost at once, with 3.9 s still to go instead of 0.9 s: the tracker starts
at zero closing speed, and its first Doppler update looks like the lead braking hard. The second
extra step is lane keeping on a curved road.

The starters give you empty blocks with fixed ports, the car, the lead and the sensors. The laws on
the slides are starting points; you may use any law you like. Only the tests count.
-->

---
routeAlias: scoring
---

## How it is scored

<div class="grid grid-cols-[1.2fr_1fr] gap-6 items-start">
<div>

<img src="/figures/10-scoring.svg" alt="Worst measured result for each ACC and AEB limit, reference versus poor controller" />

</div>
<div>

- a notebook runs every scenario on **your** model with one click
- each row: the measured value, the limit, pass or fail
- plots of every failing run, so you see why
- scored by **outcome**, not by matching a reference signal

</div>
</div>

<!--
How you know you are done. A scoring notebook runs every scenario against your model, with one
click, and shows a table: one row per test, the number your controller achieved next to the limit,
and a tick or a cross. For every failing run it plots what happened, so you can see why.

What counts is the outcome: whether the car keeps the gap, avoids the crash, stays in the lane. Not
whether your signals look like ours.

All reference runs take about seven minutes on a Core Ultra 9 laptop. Look at the poor controller's
gap error: it holds 20 meters at every speed, so it settles eighteen meters away from the desired
gap, where two are allowed. Its late AEB hits the target in almost every Euro NCAP run.
-->
