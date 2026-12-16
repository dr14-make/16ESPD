---
routeAlias: active-suspension
layout: section
---

###### Section 08

# Active suspension

The same half car, now with force actuators: skyhook, anti-dive and preview against the passive
suspension.

<!--
Section 08, eight minutes, a demo. The half car from section 07, with an actuator at each axle.
What can a suspension do if it can push, not only resist?
-->

---
routeAlias: suspension-tradeoff
---

## Passive vs active suspension

<div class="tight">

| Goal | Passive, soft | Passive, stiff | Active |
|---|---|---|---|
| **comfort**: body still on a rough road | ✓ good | ✗ harsh | ✓ skyhook, preview |
| **road holding**: tire pressed on the road | ✗ wheel hop | ✓ | ✓ |
| **attitude**: no dive when braking, no roll in a corner | ✗ dives and rolls | ✓ | ✓ anti-dive |
| **cost**: energy, weight, price | ✓ | ✓ | ✗ |

</div>

> A passive suspension picks one compromise for every road and speed. An active one adds a force
> that depends on what is happening: body speed, braking, the road ahead.

<!--
A suspension has three jobs that pull against each other. Read the table row by row.

Comfort: keep the body still while the wheels follow a rough road. A soft spring and damper do
that well; a stiff one passes every bump into the cabin.

Road holding: keep each tire pressed onto the road, so it can brake and steer. A soft setting
lets the wheel hop, bouncing on its tire; a stiff one keeps it down.

Attitude: keep the body level when the car brakes or corners. Soft dives and rolls, stiff
doesn't.

So a passive suspension picks one compromise for every road and every speed. An active one adds a
force that depends on what is happening right now, and the column on the right says how: skyhook,
anti-dive and preview, the three strategies of the coming slides. The last row is the price, which
closes the section.
-->

---
routeAlias: suspension-kinds
---

## Three kinds of suspension

<div class="grid grid-cols-[1.15fr_1fr] gap-6 items-start">
<div>

- **passive**: fixed spring and damper; force $= -c\,\dot z_\text{rel}$; no control, no power
- **semi-active**: an adjustable damper, $c_\text{min} \le c(t) \le c_\text{max}$, changed many
  times a second; it can only **resist**, harder or softer; a few watts
- **fully active**: a force actuator beside the spring, hydraulic or 48 V electric; it can
  **push and pull**; kilowatts on a rough road

<div class="tight">

| Strategy | Semi-active enough? |
|---|---|
| skyhook | mostly: soft whenever it would need to push |
| anti-dive | no: it must push the nose up before it moves |
| preview | partly: it can set the damping, not lift the wheel |

</div>
</div>
<div>

<img src="/diagrams/08-force-velocity.svg" alt="Damper force against relative velocity. Passive is
one straight line through the origin. Semi-active is a wedge between the slopes c_min and c_max,
only in the two quadrants where the force opposes the motion. Fully active covers the whole plane,
including the quadrants where the force pushes with the motion.">

</div>
</div>

<!--
Three kinds of hardware, and the picture on the right tells them apart: damper force against the
relative velocity across the suspension.

Passive: one fixed spring and one fixed damper. The damper force is one straight line through the
origin, its slope the damping coefficient. No control, no power.

Semi-active: a damper whose valves change its coefficient many times a second, anywhere between a
soft and a hard setting; continuous damping control with solenoid valves, or magnetorheological
fluid whose viscosity a magnetic field changes. In the picture it is the blue wedge between the
two slopes, and only in the two quadrants where the force opposes the motion. It can resist harder
or softer, but it can never push. A few watts.

Fully active: a force actuator in parallel with the spring, hydraulic or electromechanical on a
48-volt supply. It can push and pull in any direction, the whole plane, including the two
quadrants where the force pushes with the motion. Kilowatts on a rough road.

The table follows from the picture. Skyhook mostly needs dissipative force; when it would have to
push, a semi-active damper simply goes soft, clipped skyhook, and that works surprisingly well.
Anti-dive must push the nose up before the body moves: a force with the motion, so fully active.
Preview can pre-set the damping before a bump, which a semi-active damper can do, but lifting the
wheel over the bump needs an actuator.

Examples, if asked. Semi-active: GM's MagneRide, magnetorheological, first on the 2002 Cadillac
Seville STS, and many continuous damping systems; Genesis Preview ECS, from the 2020 GV80, sets
semi-active damping from a forward camera. Fully active: Mercedes Active Body Control, hydraulic,
on the 1999 CL; Magic Body Control with stereo-camera preview on the 2013 S-Class; Audi's
electromechanical predictive active suspension, shown with the 2017 A8.

All the actuator runs in this section are fully active: ideal forces from a force actuator, not
clipped to what a semi-active damper could do.
-->

---
routeAlias: half-car-model
---

## The half car, with actuators

<div class="grid grid-cols-[1.5fr_1fr] gap-5 items-start">
<div>

<img src="/diagrams/08-half-car-active.svg" alt="The half car from section 07 with a force
actuator F_act beside each suspension spring and damper. Three strategies are drawn on it: a
skyhook damper from the body up to a fixed line in the sky; an anti-dive force pushing the front
up on a brake request; a preview camera at the windshield looking at a bump ahead.">

</div>
<div>

<img src="/screenshots/anti-dive-stop.png" alt="Dyad Studio diagram of HandsOn08.AntiDiveStop:
the AEB scene sends its suspension request to the front and rear anti-dive controllers front_ctl
and rear_ctl, which command the axle actuators front_act and rear_act. Their forces act on the half
car body, which also takes the scene's longitudinal acceleration. The body's front and rear
vertical velocities return to the controllers, and its rear acceleration is the output rear_accel.">

</div>
</div>

<div class="tight">

| | Force from |
|---|---|
| <span style="color:#7a4fb0">**skyhook**</span> | the body's vertical speed: as if a damper held it to the sky |
| <span style="color:#2e8b57">**anti-dive**</span> | the braking request: push the nose up before it dives |
| <span style="color:#7a4fb0">**preview**</span> | the road ahead: camera for the front axle, the front axle for the rear |

</div>

<!--
The same half car as in section 07, with one change: a force actuator, F_act, beside the spring
and damper at each axle. Right: the anti-dive bench as it opens in Dyad Studio: the AEB scene,
two anti-dive controllers, the two axle actuators and the half car.

Three strategies for the actuators, each drawn on the schematic. Skyhook, from Karnopp in 1974:
push against the body's vertical speed, as if a damper connected the body to a fixed point in the
sky. It calms the body without stiffening the wheels. Anti-dive: the car knows the braking request
before the body pitches, so it pushes the nose up in advance; front up, rear down, a pure pitch
couple. Preview: a camera sees the bump before the front wheel reaches it, and the front axle
tells the rear what is coming one wheelbase later, about 0.19 s at 50 km/h. Mercedes put a
camera-based preview into production in the 2013 S-Class, Magic Body Control.
-->

---
routeAlias: suspension-scoring
---

## How we score comfort

<div class="grid grid-cols-2 gap-8 items-start">
<div>

- road: an **ISO 8608** profile, rough to smooth in classes A to H
- comfort: the **ISO 2631** frequency-weighted RMS acceleration $a_w$ at the seat
- **lower $a_w$ is better**

</div>
<div>

| $a_w$, m/s² | ISO 2631 reading |
|---|---|
| < 0.315 | not uncomfortable |
| 0.315–0.63 | a little uncomfortable |
| 0.5–1.0 | fairly uncomfortable |
| 0.8–1.6 | uncomfortable |

<div class="caption">The bands overlap in the standard itself: people differ.</div>

</div>
</div>

<!--
To compare the strategies on a rough road, we need a road and a score.

The road is an ISO 8608 profile: a random road surface described by how much unevenness it has at
each wavelength, sorted into classes from A, a new motorway, to H, a rough track.

The score is ISO 2631: the vertical acceleration at the seat, weighted by how sensitive the human
body is at each frequency, most around 4 to 8 hertz, then its root mean square (RMS), a_w. Lower is
better. The table gives the standard's verbal scale; the bands overlap on purpose, because people
differ, so it is not a typo.
-->

---
routeAlias: comfort-figure
class: big-figure
---

## Comfort on a rough road: passive, ideal skyhook, preview

<div class="grid grid-cols-[1.75fr_1fr] gap-5 items-start">

<img src="/figures/08-comfort.svg" alt="Three panels, passive in blue, ideal skyhook in orange, preview in green, for the half car at 50 km/h on a class B road with one 20 mm bump. Top, body heave from 0.5 to 4 s: skyhook visibly shrinks the slow bounce. Middle, raw seat acceleration around the bump, with each strategy's ISO 2631 Wk RMS over 12 s in the legend: 0.479 passive, 0.462 skyhook, 0.239 preview m/s². Bottom, rear body acceleration around the bump. In every panel a dotted line marks the front wheel reaching the bump and a dashed pair the rear wheel crossing it, where preview cuts the rear peak from 4.88 to 3.30 m/s²." />

<div class="text-sm">

**The run:** 50 km/h, ISO 8608 class B road plus one bump, 20 mm high and 0.5 m long. The front
wheel hits it at 1.0 s, the rear 0.19 s later. In every panel the dotted line marks the front wheel
on the bump, the dashed pair the rear.

1. **Body heave** (0.5–4 s): skyhook damps the slow bounce, near 1.4 Hz.
2. **Seat**, around the bump. The legend gives the comfort score $a_w$ over 12 s:
   **0.479 → 0.462** with skyhook, **0.239** with preview.
3. **Rear body**, around the bump. Peak **4.88 → 3.30 m/s²** with preview.

<div class="question">Skyhook clearly calms the body in panel 1. Why does its comfort score barely
move?</div>

</div>
</div>

<!--
One scenario, three strategies. The half car drives at 50 kilometers per hour over an ISO 8608
class B road, a good ordinary road, with one bump on it: 20 millimeters high, half a meter long.
The front wheel reaches the bump at one second; the rear wheel follows the wheelbase later, 194
milliseconds after. Passive is blue, ideal skyhook orange, preview green. Both active strategies
drive the same actuator at each axle: a 6 millisecond lag and a 4 kilonewton cap.

Read the panels top to bottom; they answer three different questions.

Panel 1, body heave over three and a half seconds, is about the slow motion. The body bounces on
its springs at about 1.4 hertz. Skyhook pushes against the body's vertical velocity, as if a damper
were hung from the sky, and you can see the bounce shrink: orange stays well inside blue.

Panel 2 zooms in on the bump: raw seat acceleration, what the occupant feels, for about half a
second. The numbers in the legend are the comfort score from the previous slide, the ISO 2631 Wk
weighted RMS, over the whole 12 second run. Passive 0.479, skyhook 0.462: almost nothing. Preview
0.239: half. On the ISO 2631 table, passive and skyhook sit in "a little uncomfortable", preview
in "not uncomfortable".

Ask the question on the slide here, and let them think about panel 1 against panel 2. The answer:
the Wk weighting cares most about 4 to 8 hertz, where the human body is most sensitive. Skyhook
removes motion near 1.4 hertz, which Wk weights lightly, so the score hardly moves even though the
body is visibly calmer. Preview attacks the sharp, higher-frequency kick from the bump and the road
texture, exactly the band Wk counts.

Panel 3 shows why preview works. A camera, here one meter ahead, sees the bump before the wheel
reaches it, so the actuator can start lifting the wheel in time instead of reacting after the hit.
The dashed lines mark the rear wheel crossing the bump. For the rear wheel the preview is even
better: the front wheel has already measured the bump, one wheelbase earlier. The rear body peak
falls from 4.88 to 3.30 meters per second squared.

The price is force. Peak actuator forces across the runs, front and rear: skyhook 1.380 and 1.523
kilonewtons, preview 2.400 and 2.322 kilonewtons. The last slide of this section comes back to what
that costs.

For reference, on the rough road alone at 50 kilometers per hour, without the bump, passive Wk RMS
is 0.480 m/s² on class B and 0.959 on class C.

Live: run the notebook and change the road class or the speed.
-->

---
routeAlias: anti-dive-figure
class: big-figure
---

## Pitch during the AEB stop: passive against anti-dive

<img src="/figures/08-anti-dive.svg" alt="CCRs 50: anti-dive reduces peak pitch from 2.774° to 1.069° with opposing axle forces peaking at 2.385 kN, then releasing as the car stops and returns to level." />

<!--
The scenario is the autonomous emergency braking (AEB) stop again: Euro NCAP (the European New Car
Assessment Programme) CCRs, car-to-car rear stationary, at 50 km/h toward a parked car. What the
figure shows: body pitch for the passive car and for anti-dive, and the two actuator forces. The
"opposing axle forces" are one couple: the front actuator pushes the body up, the rear one pulls it
down, by the same amount, proportional to the braking request. Together they make a pure pitch
moment against the dive, with no net vertical force.

Peak absolute pitch falls from 2.774° to 1.069°. The actuator couple peaks at 2.385 kN per axle;
both forces fall below 0.001 N after 5 s, and final pitch rounds to 0.000°.
-->

---
routeAlias: anti-dive-and-brakes
---

## Does anti-dive change the braking?

<div class="grid grid-cols-2 gap-8 items-start">
<div>

- **steady state: no.** The actuator forces are internal, body against wheel; the load transfer
  stays $\Delta F_z = m\,a_x\,h_\text{cg}/\ell$. Anti-dive changes the body's pitch, not each
  axle's load.
- **transient: yes.** A passive body overshoots and rocks, so the axle loads swing; anti-dive damps
  that, and the loads settle sooner.
- **rough road: shorter stops.** With less tire-load fluctuation, ABS can use more of the grip.

</div>
<div>

<div class="question">Anti-dive keeps the nose up. Does it put more load on the rear brakes?</div>

> **ABS: coordinate, don't redesign.** Slip control adapts to the load by itself. But keep the
> actuator away from wheel hop, about 10–15 Hz, where ABS cycles too, and feed the actuator force
> to anything that estimates wheel loads.

</div>
</div>

<!--
A fair question: if the suspension pushes during braking, do the brakes need to know?

First, the steady state. The anti-dive forces act between the body and the wheels: they are
internal to the car. The moment balance of the whole car still gives the same load transfer from
rear to front, m a_x h_cg over the wheelbase. Anti-dive changes how far the body pitches, not how
much load each axle carries; the small shift of the CG when the body pitches is negligible. So
the brake force distribution and the friction limit at each axle stay as they were.

The question on the slide is the common misconception: ask it, wait. Answer: no; at steady state
the load transfer is set by m a_x h_cg over the wheelbase, whatever the suspension does.

Second, the transient. A passive body overshoots when the brakes come on and rocks back at the
stop, the rocking you saw on the half-car slide in section 07, and the axle loads swing with it.
Anti-dive damps that, so the wheel loads settle sooner and more smoothly. Until the body responds,
the actuator force also loads the wheels directly: front pushed down, rear lifted.

Third, the rough road. With skyhook or preview the tire load fluctuates less, and the anti-lock
braking system (ABS) can use more of the grip, because its slip controller is not chasing a wheel
that is momentarily unloaded.

Does the brake pressure control need new dynamics? The pressure loop controls wheel slip, which
adapts to the normal load by itself, so no redesign. But the two must be coordinated. The actuator
must not inject force near the wheel-hop frequency, roughly 10 to 15 hertz (Gillespie,
Fundamentals of Vehicle Dynamics, ch. 5; our model's wheel hop is near 12 Hz), where ABS pressure
cycling also acts, or the two excite each other. And anything in the brake system that uses an
estimated wheel load should get the actuator force as an input. In research and in newer cars this
coordination sits in an integrated chassis controller that supervises brakes, steering and
suspension together (Mazzilli et al., Annual Reviews in Control, 2021), not in two independent
electronic control units.
-->

---
routeAlias: crash-height
---

## Active suspension in the crash itself

<div class="tight">

| Scenario | Problem | Active response | Status |
|---|---|---|---|
| **side impact** | the door is the weakest part of the car | raise the body up to 8 cm, so the hit meets the sill and floor | production: Mercedes S-Class 2020, Audi A8 |
| **car or truck ahead** | brake dive lowers the front bumper, so the structures miss; underride | cancel the dive, or raise the front, to line the structures up | patents (Ford, NIO) |
| **pedestrian** | dive lowers the first contact on the leg | set the front height for the pedestrian's size | patent (LG) |

</div>

- measured: in maximum braking from about 65 km/h, front bumpers dive **4–6 cm** (sedans) to
  **8–9 cm** (minivans, CUVs)
- lifting the body needs a **fully active** suspension; the trigger is the AEB radar and camera

<div class="question">Our AEB stop pitches the car 2.77°. The bumper is about 2.1 m ahead of the
CG. How far does it drop?</div>

<!--
Does an active suspension help in the crash itself? Yes, because crash structures only work when
they line up.

Start with the production example, the headline: side impact. Mercedes' PRE-SAFE Impulse Side
on the 2020 S-Class uses its E-ACTIVE BODY CONTROL suspension: when the side radars see an
unavoidable side impact coming, the body rises by up to 80 millimeters within a few tenths of a
second, so the impact lands on the strong sill and floor instead of the door. The Audi A8 does the
same, by up to 80 mm within half a second.

Car to car, or car to truck. Bumpers and longitudinal rails absorb energy only if they meet the
other vehicle's structures. Brake dive lowers our front; a measured study (Young, Gish and
Siegmund, SAE paper 2024-01-2469) found front bumpers dropping 4.3 to 6.3 cm on sedans and 7.8 to
9.1 cm on minivans and crossovers in maximum braking from about 65 km/h. A height mismatch can make
the car slide under a higher bumper or a truck's rear, underride, so the crash structures miss and
the windshield pillars take the hit. Trucks carry a rear underrun bar at a fixed height under UN
Regulation No. 58; our dive lowers us relative to it. Cancelling the dive, or raising the front
just before impact, keeps the structures aligned. This exists as patents, for example Ford US
8,892,304, "Adaptive crash height adjustment using active suspensions", and NIO US 10,611,205; no
production car does it for a frontal crash yet.

Pedestrians. Dive lowers the point where the bumper first meets the leg, which changes how the
leg and the head move. An LG patent, US 10,071,741, sets the front height for the pedestrian's
size before impact. Patent level only. In production, pedestrians get the active bonnet, lifted by
a pyrotechnic actuator like the pretensioner's, and pedestrian airbags.

It all uses the same autonomous emergency braking (AEB) radar and camera as the reversible
pretensioner, and it needs a fully active suspension: a semi-active damper cannot lift the body.

The question: the model pitches about the center of gravity (CG). The CG is 1.2 m behind the
front axle; with an assumed front overhang of about 0.9 m the bumper sits about 2.1 m ahead of it.
2.1 m times tan 2.77° is about 10 cm from pitch alone, before any heave. The overhang is not a
model parameter; it is a typical compact-car value.
-->

---
routeAlias: active-suspension-cost
---

## What it costs

| | Passive | Semi-active | Fully active |
|---|---|---|---|
| power | none | a few watts | up to kilowatts on rough roads |
| weight, price | baseline | adjustable dampers, sensors, an ECU | actuators, pumps or motors, a 48 V supply |
| in cars | most | many mid-range and premium | a few premium models |

<!--
The price, now that the kinds are clear. A passive suspension needs no power. A semi-active one
needs a few watts for its valves, plus sensors and an electronic control unit (ECU); many
mid-range and premium cars have it. A fully active suspension has actuators that push, hydraulic
pumps or electric motors on a 48-volt supply, adds weight, and can draw kilowatts on a bad road.
It is in a few premium models. Anything that has to push, anti-dive, preview that lifts the wheel,
raising the body before a crash, needs that last column.
-->
