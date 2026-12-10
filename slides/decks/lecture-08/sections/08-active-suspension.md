---
routeAlias: active-suspension
layout: section
---

###### Section 08

# Active suspension

The same half car, now with force actuators: skyhook, anti-dive and preview against the passive
suspension.

<!--
Section 08, eight minutes, a demo. The half car from the last section, with an actuator at each
axle. What can a suspension do if it can push, not only resist?
-->

---
routeAlias: suspension-tradeoff
---

## What a passive suspension trades

<div class="grid grid-cols-2 gap-8 items-start">
<div>

### Two goals, one spring and damper

- **comfort**: keep the body still, whatever the road does
- **road holding**: keep the tire pressed on the road
- **attitude**: no nose dive in braking, no roll in a corner
- a soft setting helps the first, a stiff one the other two

</div>
<div>

### How we score it

- road: an **ISO 8608** profile, rough to smooth in classes A to H
- comfort: the **ISO 2631** frequency-weighted RMS acceleration at the seat

<div class="tight">

| $a_w$, m/s² | ISO 2631 reading |
|---|---|
| < 0.315 | not uncomfortable |
| 0.315–0.63 | a little uncomfortable |
| 0.5–1.0 | fairly uncomfortable |
| 0.8–1.6 | uncomfortable |

</div>
</div>
</div>

<!--
A suspension has three jobs that pull against each other. Comfort: keep the body still while the
wheels follow the road. Road holding: keep each tire pressed onto the road, so it can brake and
steer. Attitude: keep the body level when the car brakes or corners.

A soft spring and damper are good for comfort and bad for the other two; a stiff one the other way
round. A passive suspension picks one compromise for every road and every speed.

To compare, we need a road and a score. The road is an ISO 8608 profile: a random road surface
described by how much unevenness it has at each wavelength, sorted into classes from A, a new
motorway, to H, a rough track. The score is ISO 2631: the vertical acceleration at the seat,
weighted by how sensitive the human body is at each frequency, most around 4 to 8 hertz, then its
root mean square. The table gives the standard's verbal scale; the bands overlap on purpose,
because people differ.
-->

---
routeAlias: half-car-model
---

## The half car

<div class="grid grid-cols-2 gap-8 items-start">
<div>

- side view: body **heave** and **pitch**
- front and rear wheel masses on tire springs
- a seat and the driver at the driver's position
- the road hits the rear axle one **wheelbase later**: delay $\ell / v$
- braking enters as a pitch moment $m\,a_x\,h_\text{cg}$, from the planar car

</div>
<div>

### Three active strategies

| | Force from |
|---|---|
| **skyhook** | the body's vertical speed: as if a damper held it to the sky |
| **anti-dive** | the braking request: push the nose up before it dives |
| **preview** | the road ahead: camera for the front axle, the front axle for the rear |

</div>
</div>

<!--
The model is the half car from the pre-crash section: the car seen from the side, the body moving
up and down and pitching, two wheel masses on tire springs, and the seat with the driver.

Two inputs. The road, under the front axle and, one wheelbase later, under the rear: at 80 km/h
and a 2.7 meter wheelbase, about an eighth of a second. And braking: when the planar car brakes,
the braking force acts at the road while the mass sits at the center of gravity, which pitches the
nose down.

Three strategies for the actuators. Skyhook, from Karnopp in 1974: push against the body's
vertical speed, as if a damper connected the body to a fixed point in the sky. It calms the body
without stiffening the wheels. Anti-dive: the car knows the braking request before the body
pitches, so it pushes the nose up in advance. Preview: a camera sees the bump before the front
wheel reaches it, and the front axle tells the rear what is coming one wheelbase later. Mercedes
put a camera-based preview into production in the 2013 S-Class, Magic Body Control.
-->

---
routeAlias: anti-dive-figure
class: big-figure
---

## Pitch during the AEB stop: passive against anti-dive

<img src="/figures/08-anti-dive.svg" alt="CCRs 50: anti-dive reduces peak pitch from 2.774° to 1.069° with opposing axle forces peaking at 2.385 kN, then releasing as the car stops and returns to level." />

<!--
Peak absolute pitch falls from 2.774° to 1.069°. The actuator couple peaks at 2.385 kN per axle; both forces fall below 0.001 N after 5 s, and final pitch rounds to 0.000°.
-->

---
routeAlias: comfort-figure
class: big-figure
---

## Comfort on a rough road: passive, skyhook, preview

<img src="/figures/08-comfort.svg" alt="Body heave over 3.5 seconds shows how skyhook damps bounce. On class B plus bump, seat Wk RMS is 0.479 m/s² passive, 0.462 skyhook and 0.239 preview. Rear body acceleration peaks at 4.88 versus 3.30 m/s² with preview during the encounter." />

<!--
Seat Wk RMS over 12 s falls from 0.479 m/s² to 0.462 with skyhook and 0.239 with preview.
Skyhook damps the slow body bounce near 1.4 Hz, but Wk emphasizes 4–8 Hz, so seat Wk RMS changes little.
The dashed lines mark the rear encounter, 194 ms after the front. Preview cuts the rear body peak
from 4.88 to 3.30 m/s² there. Peak forces across both runs (front/rear) are 1.380/1.523 kN for
skyhook and 2.400/2.322 kN for preview.

On rough road alone at 50 km/h, passive Wk RMS is 0.480 m/s² (class B) or 0.959 m/s² (class C).

Live: run the notebook and change the road class or the speed.
-->

---
routeAlias: active-suspension-cost
---

## What it costs

| | Passive | Semi-active | Fully active |
|---|---|---|---|
| actuator | spring and damper | damper with adjustable valves | hydraulic or electric force actuator |
| can push | no | no, only resists, harder or softer | yes |
| power | none | a few watts | up to kilowatts on rough roads |
| in cars | most | many mid-range and premium | a few premium models |

> Skyhook works surprisingly well with a semi-active damper; anti-dive and preview need an actuator
> that can push.

<!--
The price. A passive suspension needs no power. A semi-active one has dampers whose valves change
their stiffness many times a second; it cannot push, only resist harder or softer, and it needs
only a few watts. Many cars have it. A fully active suspension has actuators that push, hydraulic
or electric, and it can draw kilowatts on a bad road. It is in a few premium models.

A useful fact: skyhook can be approximated very well by a semi-active damper, switching between hard
and soft at the right moments. Anti-dive and preview need to push, so they need the full actuator.
-->
