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

> Today: **ACC**, **AEB** and **lane keeping** in depth; the rest only on this map.

<!--
Sort the functions two ways. Across: longitudinal, which controls speed and gap; lateral, which
controls the position in the lane; and everything else. Down: how much the system does. A warning
only tells the driver. An assist function is switched on by the driver, works continuously, and the
driver can always override it. An intervention acts by itself, in an emergency, when the driver has
not reacted.

We take one function from each corner that matters most: adaptive cruise control (ACC), autonomous
emergency braking (AEB), and lane keeping. The others are close relatives: a forward collision
warning is the first stage of AEB, lane departure warning the first stage of lane keeping.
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
The General Safety Regulation (GSR), 2019/2144, made a set of these functions mandatory in two
steps: first for newly approved types, two years later for every new car registered.

Today all of the first wave is in force for every new car: speed assistance, emergency braking for
cars and standing obstacles, emergency lane keeping, drowsiness warning, the emergency stop signal
that flashes the brake lights in a hard stop, reversing detection and an event data recorder. AEB
for pedestrians and cyclists and the distraction warning, which needs a camera watching the
driver, apply to every new car since July 2026.

Note what is not on the list: adaptive cruise control. It is comfort, not safety, so the law leaves
it to the market. AEB and emergency lane keeping (ELKS) are mandatory; ACC sells cars.

Intelligent speed assistance (ISA) comes back in section 10, AEB in section 05 and ELKS in section
09.

Background, if asked; not covered today:
- Driver drowsiness and attention warning (DDAW): estimates how alert the driver is from vehicle
  signals such as steering behavior and lane position; no driver camera is required, and the rule
  forbids biometric identification. It must warn at the latest at level 8 of the Karolinska
  Sleepiness Scale (KSS), 9 being extremely sleepy, and suggests a break. Delegated Regulation
  (EU) 2021/1341.
- Advanced driver distraction warning (ADDW): watches where the driver looks, in practice with a
  camera on the face and eyes, and warns when the gaze stays off the road too long, for example on
  a phone. It switches on automatically above 20 km/h. Delegated Regulation (EU) 2023/2590.
- Emergency stop signal (ESS): in a hard stop the brake lights flash at about 4 Hz instead of
  glowing steadily, so drivers behind react sooner. UN Regulation No. 48 allows it only above
  50 km/h; UN R13-H sets the trigger at a deceleration of at least 6 m/s², or the anti-lock braking
  system (ABS) fully cycling above 50 km/h. Many cars also switch on the hazard lights once
  stopped.
- Reversing detection: a reversing camera or rear sensors that let the driver see or hear people
  and objects behind the car; the GSR points straight to UN Regulation No. 158.
- Event data recorder (EDR): a "black box" that keeps only key crash data, such as speed, braking,
  belt use and airbag deployment, from shortly before to shortly after a collision; it is not a
  driving logger. Delegated Regulation (EU) 2022/545, based on UN Regulation No. 160.

The table is a selection: the GSR also requires, for example, tire-pressure monitoring and a
standard connection point for fitting an alcohol interlock.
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

<div class="handson">Practical: ACC and AEB, then lane keeping as an extra; scoring in section 10.</div>

<!--
This is the one place that says what each function reads, what it outputs, and which standard or
test decides whether it is good enough.

Adaptive cruise control (ACC) and autonomous emergency braking (AEB) read the same signals from
the tracker: the gap, the gap rate and our own speed. Only ACC also needs the driver's set speed.
ACC outputs a gentle acceleration request, AEB a hard deceleration and a warning. Lane keeping
reads the lane offset and heading from the camera and outputs a steering-wheel angle.

Tested by: ACC against ISO 15622, the international standard for ACC. AEB against Euro NCAP, the
European New Car Assessment Programme's consumer tests, and the General Safety Regulation (GSR).
Lane keeping against UN Regulation No. 79 on steering equipment and, for emergency lane keeping
(ELKS), the GSR.

All three run on the planar car you already know from Lectures 3–4, with its electric drive and
its brake control unit, the electronic stability control (ESC) with the anti-lock braking system
(ABS) inside it. The practical is described in full in section 10.
-->
