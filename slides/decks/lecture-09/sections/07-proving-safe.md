---
routeAlias: proving-safe
layout: section
---

###### Section 07

# Proving it's safe

How many miles would it take? More than anyone can drive.

<!--
Section 07, eight minutes. One calculation you can do in your head, Waymo's numbers, and why the industry
tests scenarios instead.
-->

---
routeAlias: miles-problem
---

## The miles problem

<div class="grid grid-cols-2 gap-8 items-start">
<div>

In the US, human drivers have about **one death per 91 million miles** (2025).

To show with 95 % confidence that a car is **no worse**, it must drive with zero deaths for about
**190–275 million miles**.

To show it is **20 % better**: **4–11 billion miles**.

</div>
<div v-click>

100 test cars, 24 hours a day, at 25 mph: about **22 million miles a year**.

11 billion miles: **500 years**.

</div>
</div>

<!--
**Say:** one calculation. US human drivers in 2025: 1.10 deaths per 100 million miles, so one every
91 million miles. A death is rare. To show your car is at least as good, with 95 percent confidence,
you need hundreds of millions of miles without a single death. RAND's 2016 report said 275 million;
its December 2026 update, with newer data and an exact model, says 190 million.

And to show it is better, say 20 percent better: 11 billion miles in 2016's numbers, 4.4 to 8.9
billion in the 2026 update depending on the statistical power.

Click: 100 cars driving around the clock at 25 mph cover about 22 million miles a year. 11 billion
miles is 500 years. RAND's conclusion: test driving alone cannot prove an autonomous car is safe.

Sources: NHTSA DOT HS 813 800 (2025 rate); RAND RR-1478 (2016) and RR-1478-2 (Dec 2026); all
primary.
-->

---
routeAlias: waymo-numbers
---

## Waymo against human drivers

339 million rider-only miles, to September 2026, against human drivers on the same roads:

| | Fewer crashes than humans |
|---|---|
| serious injury or worse | **95 %** fewer |
| airbag deployed | 83 % fewer |
| any injury | 84 % fewer |
| pedestrian injured | 93 % fewer |

<div v-click class="mt-4">

What Waymo says itself: few motorway miles, no snow cities, and **not yet enough miles to compare
deaths**.

</div>

<!--
**Say:** the one company with real numbers. 339 million miles with nobody in the driver's seat.
Against human drivers in the same cities, 95 percent fewer crashes with serious injury or worse,
and big reductions everywhere else. An insurer's study, Swiss Re over 220 million miles, found
about 95 percent fewer bodily injury claims.

But read Waymo's own caveats. Mostly city streets, few freeway miles, no snow. And no comparison of
deaths yet, because 339 million miles is just past the zero-deaths line from the last slide and far
short of the billions needed to compare.

Waymo safety hub, data through Sep 2026; Swiss Re blog 10 Dec 2026 (primary).
-->

---
routeAlias: scenarios
---

## So test scenarios, not miles

- drive the rare, dangerous moments on purpose: the cut-in, the child behind the parked car, the
  low sun, in simulation and on test tracks
- **SOTIF** (ISO 21448): a car can fail with **nothing broken**, by meeting a situation it was not
  built for
- the questions become: which scenarios exist, did we test them, and does the car notice when it is
  outside them?

<div v-click class="mt-6">

Tesla's glare crashes are a SOTIF failure: every camera worked, the car met a situation it could
not handle, and did not notice.

</div>

<!--
**Say:** if you cannot drive enough miles, you choose which ones to drive. Scenario-based testing:
collect the situations that matter, cut-ins, pedestrians stepping out, glare, and test each one, in
simulation, thousands of variations, then on a track.

And a second idea, from the standard ISO 21448, safety of the intended functionality, SOTIF: a car
can be dangerous with nothing broken. ISO 26262, functional safety, asks what happens when a part
fails. SOTIF asks what happens when every part works and the situation is one the design did not
foresee. Germany's approval ordinance for Level 4 names both as the state of the art.

Click: the glare crashes in section 04 are exactly that. Nothing broke.

For the curious: UL 4600, a safety-case standard for autonomous products, and the ISO 34502 family
on scenario-based safety evaluation. Name only, not on the slide.
-->

---
routeAlias: simulation
---

## Simulation: where scenarios are cheap

- a scenario costs nothing to repeat, and nobody gets hurt
- but a simulator is a model too: it is only as good as what it models

<div v-click class="question">CARLA's fog makes the camera image foggy. What does it do to the lidar?</div>

<!--
**Say:** simulation is where the scenarios get run. Free to repeat, nobody gets hurt, any weather.
But a simulator is a model, and it is only as good as its model.

Ask the question, let them guess, then answer: nothing. In CARLA, fog, rain and night change only
the rendered camera image. The ray-cast lidar and the radar ignore the weather, and so do the
tires. That is why the weather comparison lives in the demo in section 03, not in CARLA. A
simulator test is only as good as what the simulator models.

The CARLA source, 0.9.16 and ue5-dev, per the plan.
-->
