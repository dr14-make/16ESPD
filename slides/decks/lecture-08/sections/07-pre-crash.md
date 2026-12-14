---
routeAlias: pre-crash
layout: section
---

###### Section 07

# Pre-crash

When AEB brakes fully, the belt gets ready before the crash: the reversible pretensioner.

<!--
Section 07, three minutes. Active safety hands over to passive safety: what happens to the people
inside while autonomous emergency braking (AEB) brakes.
-->

---
routeAlias: pretensioners
---

## Two pretensioners

<div class="grid grid-cols-2 gap-8 items-start">
<div>

### Pyrotechnic

- fires **in** the crash, triggered by the airbag control unit (ACU)
- a small charge pulls the belt tight in milliseconds: gas pushes a chain of steel balls that spins
  the belt spool (next slide)
- one shot: replaced after the crash

</div>
<div>

### Reversible, electric motor

- fires **before** the crash, triggered by AEB full braking or by skidding (ESC)
- a motor takes the slack out of the belt, holds the occupant upright and back in the seat
- releases if the crash does not happen; ready again at once
- first in the Mercedes S-Class PRE-SAFE, 2002

</div>
</div>

<div class="diagram-short">

<img src="/diagrams/07-reversible-pretensioner.svg" alt="The reversible pretensioner as a chain:
AEB full braking or an ESC skid starts an electric motor, which turns the belt spool through a
gear; the slack comes out and the occupant is held. If no crash follows, the motor releases the
belt and is ready again.">

</div>

<!--
A car has two kinds. The pyrotechnic one fires in the crash itself: the airbag control unit (ACU)
detects the impact and a small explosive charge pulls the belt tight within milliseconds. It works
once and is replaced afterwards. The next slide shows how.

The reversible one acts before the crash, and it belongs to today's story. When AEB goes to full
braking, or the electronic stability control (ESC) detects a skid, an electric motor reels in the
belt's slack through a gear on the spool, the chain at the bottom of the slide. The occupant is held
back in the seat, upright, in the position the airbag and the belt were designed for, instead of
sliding forward during the braking. If the crash does not happen, the motor releases, and it is
ready for the next time. Mercedes introduced it as PRE-SAFE in the 2002 S-Class, together with
closing the windows and moving the seat into position.
-->

---
src: ../../../shared/pyro-pretensioner.md
---

---
routeAlias: half-car-intro
---

## The half car

<div class="grid grid-cols-[1.7fr_1fr] gap-6 items-start">
<div>

<img src="/diagrams/07-half-car.svg" alt="Side view of the half-car model. A rigid body of mass m
and pitch inertia I_y with its center of gravity at height h_cg, a from the front axle and b from
the rear axle. Heave z up at the center of gravity and pitch theta, nose down negative. At each
axle a suspension spring and damper k_s, c_s down to a wheel mass m_w, then a tire spring k_t to
the road. A seat spring with the seat and driver, where a_w is measured. Braking forces F_x at
the contact patches pitch the nose down by the moment m a_x h_cg. The road reaches the rear axle
one wheelbase later.">

</div>
<div>

- side view: the body **heaves** and **pitches**
- two wheel masses on tire springs; a seat with the driver
- braking enters as a pitch moment $m\,a_x\,h_\text{cg}$, from the planar car
- the road hits the rear axle one **wheelbase later**: delay $\ell / v$

</div>
</div>

<!--
To see what happens to the driver during the stop, we need a car that can pitch. The planar car
from Lectures 3–4 moves in the road plane only; the half car is the same car seen from the side.

The body is one rigid mass that moves up and down, heave, and rotates nose up or down, pitch.
Its center of gravity (CG) sits between the axles, 1.2 m behind the front axle and 1.5 m ahead of
the rear one in our model. At each axle a spring and a damper carry it on a wheel mass, and the
tire is one more, stiff spring to the road. The seat is a spring and damper with the driver on
it, slightly ahead of the CG; that is where comfort is measured in section 08.

Two inputs. Braking: the braking force acts at the road while the mass sits at the CG, 0.55 m
higher, so braking pitches the nose down by the moment m a_x h_cg; a_x comes from the planar car.
And the road, which reaches the front wheel first and the rear one a wheelbase later: at 80 km/h
and a 2.7 m wheelbase, about an eighth of a second. Section 08 adds actuators to the same model.
-->

---
routeAlias: pretensioner-half-car
class: big-figure
---

## The driver during an AEB stop, with the reversible pretensioner

<img src="/figures/07-half-car-aeb.svg"
  alt="CCRs, a parked target, at 50 km/h, with the reversible electric pretensioner triggered by AEB
  full braking: pitch reaches 2.77 degrees nose down at peak braking of 9.94 m/s². The vertical
  seat acceleration oscillates and settles. Peak forward travel is 72.7 mm with the slack belt
  and 9.5 mm with the pretensioner." />

<!--
The scenario is the autonomous emergency braking (AEB) stop from section 05: Euro NCAP (the European
New Car Assessment Programme) CCRs, car-to-car rear stationary, at 50 km/h toward a parked car, now
with the half car underneath. The pretensioner here is the reversible electric one, triggered when
AEB goes to full braking, not the pyrotechnic one.

What the figure shows, top to bottom, on one time axis: the car's longitudinal acceleration, which
is the braking itself; the body pitch, negative is nose down; the vertical acceleration at the
driver's seat, from heave plus pitch of the body; and how far the driver's torso travels forward
against the belt, with and without the pretensioner. Dotted lines mark the AEB stages: warning,
partial braking, full braking, and the moment the car stops.

The pitch has two dips: the first, small one is AEB's partial braking at about 4 m/s², the
second, deeper one, 2.77 degrees nose down, is full braking at a peak of 9.94 m/s². When the car
stops, the braking moment disappears and the body rocks back, briefly nose up, before it settles.

The dashed trace is the driver with the slack belt: at full braking the torso slides forward
until the 60 mm of slack is gone and the belt stretches, 72.7 mm at the peak; when the car stops,
the braking load disappears and the torso springs back. With the pretensioner the slack is taken
out the moment full braking starts, and the torso moves only 9.5 mm.

One assumption to say out loud: the model takes up 95% of the slack in 15 ms, which is the speed
of a pyrotechnic pretensioner. A real electric motor is slower; no supplier figure was found, so
treat the 9.5 mm as a best case. These are model excursions, not injury predictions.
-->
