---
routeAlias: function-map
layout: section
---

###### Section 02

# The function map

What each assistance function does, and which ones every new car in the EU must carry.

<!--
Section 02. Before we go deep on three functions, the whole map: what exists, and what the law now
requires.
-->

---
routeAlias: functions
---

## Warn, assist, intervene

<div class="tight">

| | Longitudinal (speed and gap) | Lateral (lane) | Other |
|---|---|---|---|
| **warn** | forward collision warning | lane departure warning, blind-spot warning | driver drowsiness and attention warning, distraction warning |
| **assist** (driver chooses it, can override) | cruise control, adaptive cruise control (ACC), intelligent speed assistance | lane keeping assist, lane centering | parking assist |
| **intervene** (acts in an emergency) | autonomous emergency braking (AEB) | emergency lane keeping (ELKS), evasive steering support | emergency stop signal, pre-crash belt |

</div>

> Today: **ACC**, **AEB** and **lane keeping** in depth; the rest in a line each.

<!--
Sort the functions two ways. Across: longitudinal, which controls speed and gap; lateral, which
controls the position in the lane; and everything else. Down: how much the system does. A warning
only tells the driver. An assist function is switched on by the driver, works continuously, and the
driver can always override it. An intervention acts by itself, in an emergency, when the driver has
not reacted.

We take one function from each corner that matters most: adaptive cruise control, emergency
braking, and lane keeping. The others are close relatives: a forward collision warning is the first
stage of AEB, lane departure warning the first stage of lane keeping.
-->

---
routeAlias: gsr
---

## What EU law requires: Regulation (EU) 2019/2144

<div class="tight">

| Function | New types from | All new cars from |
|---|---|---|
| intelligent speed assistance (ISA) | 6 Jul 2022 | 7 Jul 2024 |
| AEB, vehicles and stationary obstacles | 6 Jul 2022 | 7 Jul 2024 |
| AEB, pedestrians and cyclists | 7 Jul 2024 | 7 Jul 2026 |
| emergency lane keeping (ELKS) | 6 Jul 2022 | 7 Jul 2024 |
| drowsiness and attention warning | 6 Jul 2022 | 7 Jul 2024 |
| advanced driver distraction warning | 7 Jul 2024 | 7 Jul 2026 |
| emergency stop signal, reversing detection, event data recorder | 6 Jul 2022 | 7 Jul 2024 |

</div>

<div class="caption">Regulation (EU) 2019/2144, Arts. 6–7 and Annex II, for passenger cars (M1) and vans (N1).
Adaptive cruise control is not required.</div>

<!--
The General Safety Regulation, 2019/2144, made a set of these functions mandatory in two steps:
first for newly approved types, two years later for every new car registered.

Today all of the first wave is in force for every new car: speed assistance, emergency braking for
cars and standing obstacles, emergency lane keeping, drowsiness warning, the emergency stop signal
that flashes the brake lights in a hard stop, reversing detection and an event data recorder. AEB
for pedestrians and cyclists and the distraction warning, which needs a camera watching the
driver, apply to every new car since July 2026.

Note what is not on the list: adaptive cruise control. It is comfort, not safety, so the law leaves
it to the market. AEB and ELKS are mandatory; ACC sells cars.
-->

---
routeAlias: three-functions
---

## Three functions, one car

| Function | Reads | Outputs | Tested by |
|---|---|---|---|
| ACC | gap, gap rate, own speed, set speed | acceleration request | ISO 15622 |
| AEB | gap, gap rate, own speed | deceleration request, warning | Euro NCAP, GSR |
| lane keeping | lane offset and heading at look-ahead | steering-wheel angle | UN R79, GSR (ELKS) |

All three run on the planar car from Lectures 3–4.

<div class="handson">Practical: you write ACC and AEB from requirements and pass/fail tests;
lane keeping is the second extra step.</div>

<!--
The three functions we go deep on, side by side: what each reads, what it outputs, and which
standard or test decides whether it is good enough.

ACC and AEB read the same three signals from the tracker. ACC outputs a gentle acceleration
request, AEB a hard deceleration. Lane keeping reads the lane and outputs a steering angle.

All three run on the car you already have: the planar car with its electric drive, ABS and ESP.
In the practical you write ACC and AEB yourselves, scored against tests; lane keeping is an extra
step for those who finish.
-->
