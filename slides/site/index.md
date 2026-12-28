---
layout: home
title: Vehicle Systems & Components
hero:
  name: Vehicle Systems & Components
  tagline: Course materials — slides, notebooks and models
---

## The course at a glance {#overview}

Theory is the lecture deck; practice is what the students build in Dyad Studio, along with the
lecture or in its own session. A topic links to its section below, which jumps into the deck.

| Topic | Theory | Practice | Readout |
| --- | --- | --- | --- |
| Introduction | [Slides](./intro/index.html){target="_self"} | | |
| [1 · Control systems: PID](#lecture-01) | [Slides](./lecture-01/index.html){target="_self"} | [Hands-on: build the car](./handson/lecture-01/) ([projector](./handson-01/index.html){target="_self"}, [tutor](./handson/lecture-01/tutor.html))<br>[Build guide: the cruise controller](./lecture/lecture-01/) | |
| [2 · Engine control](#lecture-02) | [Slides](./lecture-02/index.html){target="_self"} | [Hands-on: drive a mapped engine](./handson/lecture-02/) ([projector](./handson-02/index.html){target="_self"}, [tutor](./handson/lecture-02/tutor.html)) | |
| [3 · Brakes and stability control](#lecture-03) | [Slides](./lecture-03/index.html){target="_self"} | [Build guide: an ABS of your own](./lecture/lecture-03/) | |
| [4 · The battery-electric car](#lecture-04) | [Slides](./lecture-04/index.html){target="_self"} | [Build guide: a battery-electric car](./lecture/lecture-04/) | |
| [5 · Hybrids](#lecture-05) | [Slides](./lecture-05/index.html){target="_self"} | [Build guide: a P2 hybrid](./lecture/lecture-05/)<br>[Homework: a series hybrid](./lecture/lecture-05/homework) | |
| [Extra · Energy on board](#extra-session) | [Slides](./extra-session/index.html){target="_self"} | — theory only | |
| [6 · CAN bus](#lecture-06) | [Slides](./lecture-06/index.html){target="_self"} | [Build guide: the electric car on one CAN bus](./lecture/lecture-06/) | |
| [7 · Sensors and tracking](#lecture-07) | [Slides](./lecture-07/index.html){target="_self"} | [Build guide: track the car in front](./lecture/lecture-07/) | |
| [8 · Driver assistance](#lecture-08) | [Slides](./lecture-08/index.html){target="_self"} | [Build guide: ACC and AEB from requirements](./lecture/lecture-08/) | |
| [9 · Autonomy](#lecture-09) | [Slides](./lecture-09/index.html){target="_self"} | | |


## Lecture 1, in two sessions {#lecture-01}

One car throughout: learned and built first, then controlled. Run them in this order.

Students follow the [hands-on guide](./handson/lecture-01/), which holds every instruction and the
theory, each derivation in a box at the step that needs it. Put the
[projector deck](./handson-01/index.html){target="_self"} on the wall, one slide per step with its
goal, the finished model and the checkpoint. The [tutor guide](./handson/lecture-01/tutor.html)
carries what to say, the time per part, where students get stuck, and the answer models.

In the lecture the students build the cruise controller on that car as you go. They follow the
[build guide](./lecture/lecture-01/); each build slide links to its step.

## Jump straight to a section

Section number is notebook number. Each link opens the deck at that point rather than at the
beginning.

1. [**The car**](./lecture-01/index.html#/the-car){target="_self"} — the step test: read K, τ and θ off the car you built
2. [**Open vs closed loop**](./lecture-01/index.html#/open-vs-closed-loop){target="_self"} — feedforward is right until the hill
3. [**Proportional**](./lecture-01/index.html#/proportional){target="_self"} — error shrinks with k but never reaches zero
4. [**Proportional-integral**](./lecture-01/index.html#/proportional-integral){target="_self"} — the integrator finds notebook 02's answer by itself
5. [**PID**](./lecture-01/index.html#/pid){target="_self"} — three terms, three jobs: present, past, future
6. [**Integral windup**](./lecture-01/index.html#/windup){target="_self"} — the hill the engine cannot climb
7. [**Derivative and noise**](./lecture-01/index.html#/derivative-and-noise){target="_self"} — small noise, steep slope, ruined command
8. [**Tuning**](./lecture-01/index.html#/tuning){target="_self"} — a gain set from one step test, without a model
9. [**Discretization**](./lecture-01/index.html#/discretization){target="_self"} — the strobe light slows down
10. [**Wheel and slip**](./lecture-01/index.html#/wheel-and-slip){target="_self"} — cruise control meets black ice

## Lecture 2: engines and their control systems {#lecture-02}

The theory deck carries the lecturer's engine slides; the notebooks will regenerate its plots from
models, one notebook at a time.

1. [**Vehicle energy**](./lecture-02/index.html#/vehicle-energy){target="_self"} — drag, rolling, slope, acceleration and the auxiliaries
2. [**Engine and cycles**](./lecture-02/index.html#/engine-and-cycles){target="_self"} — Otto and Diesel, and the stoichiometric 14.6
3. [**Engine control system**](./lecture-02/index.html#/engine-control-system){target="_self"} — sensors, ECU, actuators and the control strategies
4. [**Sensors**](./lecture-02/index.html#/sensors){target="_self"} — throttle position, temperature and air mass
5. [**Fuel injection**](./lecture-02/index.html#/fuel-injection){target="_self"} — pulse width = base × factors
6. [**Ignition**](./lecture-02/index.html#/ignition){target="_self"} — spark advance, the coil and the dwell
7. [**Emissions and lambda control**](./lecture-02/index.html#/emissions-and-lambda){target="_self"} — the λ loop and the catalyst
8. [**The mapped engine**](./lecture-02/index.html#/mapped-engine){target="_self"} — what the hands-on builds

The hands-on that follows the lecture builds that engine into the car. Students follow the
[hands-on guide](./handson/lecture-02/), which holds every instruction and the theory. Put the
[projector deck](./handson-02/index.html){target="_self"} on the wall, one slide per step with its
goal, the finished model and the checkpoint. The [tutor guide](./handson/lecture-02/tutor.html)
carries what to say, the time per part, where students get stuck, and the answer models.

## Lecture 3: brakes and stability control {#lecture-03}

1. [**Friction and stopping**](./lecture-03/index.html#/friction-and-stopping){target="_self"} — μ, the slip curve and v²/2gμ
2. [**How the brakes work**](./lecture-03/index.html#/brakes){target="_self"} — lever, booster, master cylinder and two circuits
3. [**Anti-lock braking**](./lecture-03/index.html#/abs){target="_self"} — sensors, modulator, the cycle and the model
4. [**Traction control**](./lecture-03/index.html#/tcs){target="_self"} — brake and engine on a spinning wheel
5. [**Electronic stability program**](./lecture-03/index.html#/esp){target="_self"} — intention against motion, one wheel braked

As in Lecture 1, the students build along with the lecture: a brake system from pedal to wheel,
a slip ABS of their own, and an ABS on the wheel speed alone, each checked against the lecture's
result slides. They
follow the [build guide](./lecture/lecture-03/); each build slide links to its step.

## Lecture 4: the battery-electric car {#lecture-04}

1. [**Why electric**](./lecture-04/index.html#/why-electric){target="_self"} — the energy chain, both ways
2. [**The DC machine**](./lecture-04/index.html#/dc-machine){target="_self"} — T = KΦI, E = KΦω, the losses
3. [**Machines in real EVs**](./lecture-04/index.html#/machines){target="_self"} — PMSM under field-oriented control, induction, SRM
4. [**The envelope**](./lecture-04/index.html#/envelope){target="_self"} — base speed, field weakening, the efficiency map
5. [**Batteries, simply**](./lecture-04/index.html#/batteries){target="_self"} — V = E − IR, A·h and W·h
6. [**Power electronics**](./lecture-04/index.html#/power-electronics){target="_self"} — choppers, H-bridge, PWM, the three-phase bridge
7. [**The car and regen**](./lecture-04/index.html#/car-and-regen){target="_self"} — three ceilings, series blending, the hard stop
8. [**The energy bill**](./lecture-04/index.html#/energy-bill){target="_self"} — WLTC link by link, MJ against the engine

The students build the chain along with the lecture, one link per step: the machine, the
converter, the battery, the car, regen and the bill. They follow the
[build guide](./lecture/lecture-04/); each build slide links to its step.

## Lecture 5: hybrids {#lecture-05}

1. [**Why hybridize**](./lecture-05/index.html#/why-hybridize){target="_self"} — where Lecture 2's engine spends the WLTC
2. [**Series and parallel**](./lecture-05/index.html#/series-and-parallel){target="_self"} — who drives the wheels, and other kinds of hybrid
3. [**Degree of hybridization**](./lecture-05/index.html#/degree-of-hybridization){target="_self"} — micro, mild 48 V, full, plug-in, and the cost
4. [**P0 to P4**](./lecture-05/index.html#/p-positions){target="_self"} — the clutch matters more than the machine's power
5. [**Moving the operating point**](./lecture-05/index.html#/operating-point){target="_self"} — the best-BSFC line, the CVT, the power split
6. [**Energy management**](./lecture-05/index.html#/energy-management){target="_self"} — five rules, hysteresis, charge sustaining, ECMS
7. [**Results**](./lecture-05/index.html#/results){target="_self"} — three powertrains, and the positions against the studies

The students build a P2 hybrid along with the lecture, one step per section from 04 on: the
powertrain, the operating line, the energy manager and the charge-sustaining WLTC. They follow the
[build guide](./lecture/lecture-05/); each build slide links to its step. The
[homework](./lecture/lecture-05/homework) is a series hybrid on prepared ground, with the targets
it has to meet.

## Extra session: energy on board {#extra-session}

Extra material that closes the electric and hybrid block: a theory deck with no build. The
90-minute version is the same deck with some slides skipped; the handout keeps them all.

1. [**Cells and chemistries**](./extra-session/index.html#/cells-and-chemistries){target="_self"} — LFP, NMC, sodium-ion, and what a kWh costs
2. [**The Thevenin cell**](./extra-session/index.html#/thevenin-cell){target="_self"} — OCV(SoC), R₀ and one RC pair
3. [**The BMS**](./extra-session/index.html#/bms){target="_self"} — SoC drift, the OCV reset, balancing, limits
4. [**Charging**](./extra-session/index.html#/charging){target="_self"} — CC-CV, measured curves, 400 V vs 800 V, losses, the network
5. [**Fuel cells**](./extra-session/index.html#/fuel-cells){target="_self"} — the polarization curve, the stack, balance of plant
6. [**Hydrogen**](./extra-session/index.html#/hydrogen){target="_self"} — 700 bar fueling, the station chain, counts, price, AFIR
7. [**The fuel-cell car**](./extra-session/index.html#/fuel-cell-car){target="_self"} — a series hybrid; 69 % vs 26 % to the wheel

## Lecture 6: CAN bus {#lecture-06}

1. [**Multiplexing**](./lecture-06/index.html#/multiplexing){target="_self"} — three ways to share a medium, and what a shared one saves
2. [**The OSI model**](./lecture-06/index.html#/osi-layers){target="_self"} — seven layers, of which CAN fills three
3. [**Networks in a car**](./lecture-06/index.html#/networks-in-a-car){target="_self"} — high- and low-speed CAN, LIN, gateways, and what came after
4. [**Physical layer**](./lecture-06/index.html#/physical-layer){target="_self"} — CAN_H and CAN_L, dominant and recessive, the 120 Ω ends
5. [**Frame and arbitration**](./lecture-06/index.html#/frame-and-arbitration){target="_self"} — the fields, bit stuffing, the lowest ID wins
6. [**Signals**](./lecture-06/index.html#/signals){target="_self"} — a physical value to bits: the DBC file, factor and offset, byte order
7. [**Errors**](./lecture-06/index.html#/errors){target="_self"} — five checks, the error frame, the counters and bus-off
8. [**Timing**](./lecture-06/index.html#/timing){target="_self"} — period, latency, bus load, and what a late frame costs the ABS
9. [**Diagnostics**](./lecture-06/index.html#/diagnostics){target="_self"} — a broken wire, OBD-II, UDS and ISO-TP
10. [**Wrap-up**](./lecture-06/index.html#/wrap-up){target="_self"} — a real Škoda Fabia cluster on the simulated bus

The students move the battery-electric car's ECUs onto one CAN bus along with the lecture and
measure what the bus costs the ABS in a hard stop. They follow the
[build guide](./lecture/lecture-06/).

## Lecture 7: sensors and tracking {#lecture-07}

1. [**What the car must know**](./lecture-07/index.html#/what-the-car-must-know){target="_self"} — the spectrum each sensor works in, and where it sits on the car
2. [**Ultrasonic**](./lecture-07/index.html#/ultrasonic){target="_self"} — sound echoes for the last meters
3. [**Radar**](./lecture-07/index.html#/radar){target="_self"} — range and closing speed at 76–81 GHz; the range–Doppler map and CFAR
4. [**Infrared**](./lecture-07/index.html#/infrared){target="_self"} — thermal night vision; the rain and light sensor
5. [**Lidar**](./lecture-07/index.html#/lidar){target="_self"} — point clouds to objects, and localization against an HD map
6. [**Camera**](./lecture-07/index.html#/camera){target="_self"} — object detection and lane detection, with distance inferred
7. [**No sensor sees everything**](./lecture-07/index.html#/no-sensor-sees-everything){target="_self"} — the five compared; tracking as a belief and its uncertainty
8. [**Wrap-up**](./lecture-07/index.html#/wrap-up){target="_self"} — what Lecture 8 does with the belief

The students build along with section 7: the radar against the true gap, the camera's projection,
then the camera, the radar's Doppler and a camera dropout wired into a given tracker. They follow
the [build guide](./lecture/lecture-07/).

## Lecture 8: driver assistance {#lecture-08}

1. [**What perception hands to control**](./lecture-08/index.html#/recap){target="_self"} — the signals the controllers read; ideal sensors
2. [**The function map**](./lecture-08/index.html#/function-map){target="_self"} — which function does what; what EU law makes mandatory
3. [**From cruise control to ACC**](./lecture-08/index.html#/acc){target="_self"} — two control levels, the constant time gap, ISO 15622
4. [**String stability**](./lecture-08/index.html#/string-stability){target="_self"} — why the gap grows with speed: five cars in a row
5. [**Emergency braking**](./lecture-08/index.html#/aeb){target="_self"} — time to collision, staging, the Euro NCAP rear tests
6. [**Brake or steer**](./lecture-08/index.html#/brake-or-steer){target="_self"} — stopping distance against swerve distance
7. [**Pre-crash**](./lecture-08/index.html#/pre-crash){target="_self"} — the reversible belt pretensioner
8. [**Active suspension**](./lecture-08/index.html#/active-suspension){target="_self"} — skyhook, anti-dive, preview
9. [**Lane departure and lane keeping**](./lecture-08/index.html#/lane-keeping){target="_self"} — warning, then steering: the look-ahead law
10. [**When it all fails**](./lecture-08/index.html#/crash){target="_self"} — belts, airbags, eCall and the event data recorder
11. [**Speed limits and wrap-up**](./lecture-08/index.html#/wrap-up){target="_self"} — intelligent speed assistance; how the practical is scored

In the practical the students get requirements and tests instead of a given law, and design an
ACC, then an emergency brake, that pass them. They follow the
[build guide](./lecture/lecture-08/).

## Lecture 9: autonomy {#lecture-09}

1. [**Levels as a ladder**](./lecture-09/index.html#/levels){target="_self"} — who drives, who watches, who pays; a real car per rung
2. [**Two stacks**](./lecture-09/index.html#/two-stacks){target="_self"} — modular against end-to-end: no box to open
3. [**The sensor bet**](./lecture-09/index.html#/sensor-bet){target="_self"} — five cars, cheap lidar, the HD map, weather
4. [**Tesla**](./lecture-09/index.html#/tesla){target="_self"} — the timeline, the argument, the costs
5. [**Planning**](./lecture-09/index.html#/planning){target="_self"} — cut-ins, the state machine, brake or swerve
6. [**Takeover**](./lecture-09/index.html#/takeover){target="_self"} — Uber in Tempe, UN R157, the degradation rule
7. [**Proving it's safe**](./lecture-09/index.html#/proving-safe){target="_self"} — the miles problem, Waymo against humans, scenarios
8. [**Close**](./lecture-09/index.html#/close){target="_self"} — the bet answered, the car in one picture, CARLA

## For the lecturer

**Two screens.** Deck on the projector, Jupyter on the laptop. Open presenter mode from the
deck's nav bar, bottom left — notes, timer and next slide.

**Every demo slide is executable.** Each one names the notebook file and the cell heading,
carries the code, and has a copy button.

**Handout.** Each deck's `handout.pdf` is published beside it: one slide per page, speaker notes
excluded.

**No network needed.** The handout PDF is the offline copy: keep it on a memory stick in case
the network or the laptop fails.

::: info All thirty-two figures are in

Every figure in the Lecture 1 deck is an executed notebook plot, saved by `save_figure` into
`slides/decks/lecture-01/public/figures/`. `npm run check` in `slides/` fails on any image a deck
references that does not exist.

:::

---

The decks are built with [Slidev](https://sli.dev), this page and the hands-on guide with
[VitePress](https://vitepress.dev).
