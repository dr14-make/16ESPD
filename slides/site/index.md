---
layout: home
title: Vehicle Systems & Components
hero:
  name: Vehicle Systems & Components
  tagline: Course materials — slides, notebooks and models
features:
  - title: Introduction
    details: "Week 1 · 20 min<br>Lecturers, how you pass, what the course covers, the Dyad tool, the schedule, what to install, GitHub and Git basics, and the books."
    link: /intro/index.html
    target: _self
  - title: "Hands-on: understand the car, then build it in Dyad Studio"
    details: "Session 1 · about 210 min<br>Why a controller needs a model, then the car one part at a time: each step opens with its physics — the engine's delay and lag, torque to force, drag and the force balance, top speed on paper, slip and the friction curve — then builds it and checks the predicted number. Ends with a wheel spinning on snow."
    link: /handson/lecture-01/
  - title: "Control Systems: Introduction and PID"
    details: "Session 2 · 180 min<br>The car you built, ten notebooks. The step test, open loop and closed loop, P, PI and PID, integral windup, heuristic tuning, discretization, and what happens to cruise control on ice."
    link: /lecture-01/index.html
    target: _self
  - title: "Lecture 1 build guide: the cruise controller, block by block"
    details: "Session 2 · alongside the lecture<br>What you build on your own car while the lecture runs: the loop, then P, PI and PID, the limiter and clamping anti-windup, a noisy speedometer, and the loop on ice. Each step lists its blocks, wires and the plot to expect, with two catch-up checkpoints."
    link: /lecture/lecture-01/
  - title: "Engine Control Systems: the engine and its control unit"
    details: "Session 3<br>The theory: where the vehicle's energy goes, the Otto and Diesel cycles and the stoichiometric mixture, the engine control system and its sensors, fuel injection and the pulse-width formula, ignition timing and the coil, and the λ loop around the catalyst. Ends with the mapped engine you build in the hands-on."
    link: /lecture-02/index.html
    target: _self
  - title: "Hands-on: drive a mapped engine"
    details: "Session 4 · about 90 min<br>Read measured engine maps at speed and manifold pressure, build the manifold and a map engine of your own, put the course engine in your car, and read its fuel in L/100 km and its CO₂ in g/km at 50, 90 and 130 km/h. Ends with fuel cut on a coast-down and the vacuum the brake booster draws on."
    link: /handson/lecture-02/
  - title: "Brakes and Stability Control: ABS, TCS and ESP"
    details: "180 min, built along in Dyad Studio<br>Friction and the tire's slip curve, braking distance, the brake system from pedal to master cylinder, ABS with its sensors, modulator and control cycle, traction control, and ESP and its reference model. Ties to the ABS and brake-hydraulics notebooks."
    link: /lecture-03/index.html
    target: _self
  - title: "Lecture 3 build guide: an ABS of your own"
    details: "Alongside the lecture<br>What you build on your own car while the lecture runs: a brake system from pedal to wheel that locks the wheel when pressed hard, a slip ABS that leads the brake's 30 ms lag, then an ABS on the wheel speed alone that dumps, holds and builds. Ends with braking distances on dry, wet and snowy roads, the a_ref trap, and traction control as a take-home bonus."
    link: /lecture/lecture-03/
  - title: "The Battery-Electric Car: machine, converter, battery, regen"
    details: "180 min, built along in Dyad Studio<br>Why electric, the DC machine and its losses, PMSM under field-oriented control, induction and SRM, the envelope and the efficiency map, choppers, H-bridge and PWM, batteries simply, regen blended onto the brakes, and the WLTC energy bill against Lecture 2's engine."
    link: /lecture-04/index.html
    target: _self
  - title: "Lecture 4 build guide: a battery-electric car of your own"
    details: "Alongside the lecture<br>A DC-equivalent machine on a dyno, an average converter whose voltage limit gives field weakening, a V = E − IR battery, the Leaf-class planar car on WLTC, regen blended onto the Lecture 3 brakes, and the energy bill in kWh/100 km."
    link: /lecture/lecture-04/
  - title: "Hybrids: engine, clutch, machine, energy manager"
    details: "180 min, built along in Dyad Studio<br>Why hybridize, series and parallel, the degree of hybridization, P0 to P4 and the decoupling clutch, the best-BSFC line on a CVT and the power split, a rule-based energy manager with hysteresis and ECMS in one slide, and the WLTC for three powertrains against the ICCT studies."
    link: /lecture-05/index.html
    target: _self
  - title: "Lecture 5 build guide: a P2 hybrid of your own"
    details: "Alongside the lecture<br>The library's P2 powertrain with the K0 clutch, wired into the planar car and driven through the full WLTC three times: engine-only, with the engine held on its best-BSFC line by a speed-commanded CVT, and under a rule-based energy manager, compared at equal charge in L/100 km and MJ/100 km."
    link: /lecture/lecture-05/
  - title: "Lecture 5 homework: a series hybrid"
    details: "After the lecture<br>Wire a series hybrid on prepared ground: the library's engine-generator and traction drive on one battery bus, the engine on its best-BSFC line, and an SoC thermostat of your own. Charge-sustaining on WLTC, against the conventional car in L/100 km."
    link: /lecture/lecture-05/homework
  - title: "Extra session: energy on board — batteries in depth, charging and hydrogen"
    details: "Extra material · 180 min, with a 90-min cut · theory only<br>LFP, NMC and sodium-ion, the Thevenin cell, the BMS with SoC drift and balancing, CC-CV and measured DC curves for the Leaf, a 400 V and an 800 V car, charging losses, ISO 15118 and the Czech and EU networks; the PEM polarization curve and the stack, 700 bar fueling and the station chain, hydrogen prices per 100 km, and the fuel-cell car as a series hybrid against the BEV."
    link: /extra-session/index.html
    target: _self
  - title: "CAN bus: one pair of wires, every ECU"
    details: "180 min, built along in Dyad Studio<br>A bus trades wires for time. Multiplexing, the OSI layers CAN fills, the networks in a car, the physical layer, the frame and arbitration, signals and the DBC file, errors and bus-off, timing and what it costs the ABS, and diagnostics. Ends with a real Škoda Fabia instrument cluster driven from the simulation."
    link: /lecture-06/index.html
    target: _self
  - title: "Lecture 6 build guide: the electric car on one CAN bus"
    details: "Alongside the lecture<br>The Lecture 4 car's ECUs moved from wires onto one CAN bus, with the pedal, wheel-speed and caliper loops kept local. Build the regen message by hand, repair two transmitters on one slot, then measure what the message period costs the ABS stopping distance and how full the bus is at two bitrates."
    link: /lecture/lecture-06/
  - title: "Sensors and tracking: radar, camera and fusion"
    details: "Built along in Dyad Studio<br>No sensor sees the world. Where each sensor sits on the spectrum and on the car, then ultrasonic, radar, infrared, lidar and the camera one by one: how each works, its kinds, what it is good and bad at, where it is used. Then the five compared, and tracking as a belief with its uncertainty."
    link: /lecture-07/index.html
    target: _self
  - title: "Lecture 7 build guide: track the car in front with radar and camera"
    details: "Alongside the lecture<br>A lead car brakes and pulls away in front of a 20 Hz radar and a 30 Hz camera with seeded noise. Plot the radar against the true gap, write the camera's projection and its inverse, then wire both into a given tracker and watch the gain move between them with range, with Doppler, and through a camera dropout."
    link: /lecture/lecture-07/
  - title: "Driver assistance: ACC, emergency braking and lane keeping"
    details: "Built along in Dyad Studio<br>The car acts on Lecture 7's belief. Adaptive cruise control with two control levels and a time gap, string stability, emergency braking from time to collision to the Euro NCAP rear-end tests, brake or steer, the pretensioner and active suspension on a half car, lane keeping with a look-ahead, and intelligent speed assistance."
    link: /lecture-08/index.html
    target: _self
  - title: "Lecture 8 build guide: design ACC and AEB from requirements"
    details: "Alongside the lecture<br>Write an adaptive cruise control that follows a lead without exceeding the set speed, then an emergency brake that stages, holds and hands over with it in the Euro NCAP CCRs, CCRm and CCRb tests, and score both in one notebook. Extensions swap in the Lecture 7 tracker and steer around a curved road."
    link: /lecture/lecture-08/
---

## Lecture 1, in two sessions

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

## Lecture 2: engines and their control systems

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

## Lecture 3: brakes and stability control

1. [**Friction and stopping**](./lecture-03/index.html#/friction-and-stopping){target="_self"} — μ, the slip curve and v²/2gμ
2. [**How the brakes work**](./lecture-03/index.html#/brakes){target="_self"} — lever, booster, master cylinder and two circuits
3. [**Anti-lock braking**](./lecture-03/index.html#/abs){target="_self"} — sensors, modulator, the cycle and the model
4. [**Traction control**](./lecture-03/index.html#/tcs){target="_self"} — brake and engine on a spinning wheel
5. [**Electronic stability program**](./lecture-03/index.html#/esp){target="_self"} — intention against motion, one wheel braked

As in Lecture 1, the students build along with the lecture: a brake system from pedal to wheel,
a slip ABS of their own, and an ABS on the wheel speed alone, each checked against the lecture's
result slides. They
follow the [build guide](./lecture/lecture-03/); each build slide links to its step.

## Lecture 4: the battery-electric car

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

## Lecture 5: hybrids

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

## Extra session: energy on board

Extra material that closes the electric and hybrid block: a theory deck with no build. The
90-minute version is the same deck with some slides skipped; the handout keeps them all.

1. [**Cells and chemistries**](./extra-session/index.html#/cells-and-chemistries){target="_self"} — LFP, NMC, sodium-ion, and what a kWh costs
2. [**The Thevenin cell**](./extra-session/index.html#/thevenin-cell){target="_self"} — OCV(SoC), R₀ and one RC pair
3. [**The BMS**](./extra-session/index.html#/bms){target="_self"} — SoC drift, the OCV reset, balancing, limits
4. [**Charging**](./extra-session/index.html#/charging){target="_self"} — CC-CV, measured curves, 400 V vs 800 V, losses, the network
5. [**Fuel cells**](./extra-session/index.html#/fuel-cells){target="_self"} — the polarization curve, the stack, balance of plant
6. [**Hydrogen**](./extra-session/index.html#/hydrogen){target="_self"} — 700 bar fueling, the station chain, counts, price, AFIR
7. [**The fuel-cell car**](./extra-session/index.html#/fuel-cell-car){target="_self"} — a series hybrid; 69 % vs 26 % to the wheel

## Lecture 6: CAN bus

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

## Lecture 7: sensors and tracking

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

## Lecture 8: driver assistance

1. [**What perception hands to control**](./lecture-08/index.html#/recap){target="_self"} — what Lecture 7's tracker hands to the controllers
2. [**The function map**](./lecture-08/index.html#/function-map){target="_self"} — what each assistance function does, and which ones the EU requires
3. [**From cruise control to ACC**](./lecture-08/index.html#/acc){target="_self"} — two control levels, a gap that grows with speed, and the limits of ISO 15622
4. [**String stability**](./lecture-08/index.html#/string-stability){target="_self"} — five cars in a row, and one brake tap at the front
5. [**Emergency braking**](./lecture-08/index.html#/aeb){target="_self"} — time to collision, staging, and the Euro NCAP rear-end tests
6. [**Brake or steer**](./lecture-08/index.html#/brake-or-steer){target="_self"} — where swerving clears the obstacle sooner than braking stops the car
7. [**Pre-crash**](./lecture-08/index.html#/pre-crash){target="_self"} — the reversible pretensioner while AEB brakes
8. [**Active suspension**](./lecture-08/index.html#/active-suspension){target="_self"} — skyhook, anti-dive and preview on the half car
9. [**Lane departure and lane keeping**](./lecture-08/index.html#/lane-keeping){target="_self"} — first warn, then steer, with a law that looks ahead
10. [**When it all fails**](./lecture-08/index.html#/crash){target="_self"} — the next tenth of a second, and the call for help
11. [**Speed limits and wrap-up**](./lecture-08/index.html#/wrap-up){target="_self"} — intelligent speed assistance, and how the practical is scored

The students design an ACC and then an AEB from requirements, against the lecture's scenarios and
the Euro NCAP rear-end tests, and score both in one notebook. They follow the
[build guide](./lecture/lecture-08/).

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
