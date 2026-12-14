---
routeAlias: recap
layout: section
---

###### Section 01

# What perception hands to control

What Lecture 7's tracker and camera hand to the controllers.

<!--
Section 01, a three-minute recap. Lecture 7 ended with a tracker, a Kalman filter that fuses radar
and camera. Today we only need what comes out of it.
-->

---
routeAlias: perception-outputs
---

## Four numbers from Lecture 7, and how sure the tracker is

<div class="grid grid-cols-2 gap-8 items-start">
<div>

### For following and braking

| Signal | From | Meaning |
|---|---|---|
| gap $d$ | radar, camera, tracker | distance to the car in front, m |
| gap rate $\dot d$ | radar Doppler, tracker | $v_\text{lead} - v$; negative when closing, m/s |
| uncertainty $\sqrt{p_{11}}$ | tracker | how sure the gap is, m |

</div>
<div>

### For staying in lane

| Signal | From | Meaning |
|---|---|---|
| lateral offset $y$ | camera | car's distance from the lane center, m |
| heading error $\psi$ | camera | angle between the car and the lane, rad |

Both measured at a **look-ahead distance** $L$ in front of the car, where the camera sees the lane.

</div>
</div>

<!--
Four numbers drive the controllers today, plus one that says how much to trust them.

Lecture 7's tracker gives three things about the car in front: the gap, its rate of change, and
how sure it is of the gap, the square root of p11, the first diagonal entry of the tracker's
covariance matrix. The gap rate is the lead car's speed minus ours, so it is negative when we are
closing in. Keep that sign in mind: every law today uses it. With today's ideal sensors the
uncertainty is not used; it only matters once the practical swaps the real tracker back in.

The camera's lane detection gives two more: how far the car is from the lane center, and the angle
between the car and the lane. Both are measured some distance ahead, where the camera actually sees
the lines, not under the car. That look-ahead distance comes back in section 09 as the main tuning
knob of lane keeping.
-->

---
routeAlias: sense-decide-act
---

## Sense, decide, act

| Sense | Decide | Act |
|---|---|---|
| Lecture 7: radar, camera, tracker | **today**: ACC, AEB, lane keeping | Lectures 3–4: drive, brakes, ESC, steering |

<div class="caption">Electronic stability control (ESC): the brake control unit that can build brake
pressure on each wheel by itself; called ESP (Bosch's name) in Lectures 3–4.</div>

> Today the sensors are **ideal**: the true gap, the true lane offset. The practical's first extra
> step swaps the Lecture 7 tracker back in and shows which tests then fail.

<!--
Every driver-assistance function is the same chain. Sense: what Lecture 7 built. Act: the drive,
the brakes and the steering from Lectures 3 and 4. Today fills the middle: decide, with three
functions: adaptive cruise control (ACC), autonomous emergency braking (AEB) and lane keeping.

On the brakes, one name for one unit. Electronic stability control (ESC) is the hydraulic brake
modulator with its own pump, valves and electronic control unit (ECU); Lectures 3–4 called it ESP,
electronic stability program, which is Bosch's trade name. The anti-lock braking system (ABS) is
one function inside that unit. ACC and AEB ask the ESC to build brake pressure actively, without
the driver touching the pedal.

To keep the decision clean, we pretend the sensors are perfect: the controllers read the true gap
and the true lane offset. That is how a supplier designs and tests a controller first, too.

In the practical, once your controllers pass, one switch swaps the ideal sensor for the Lecture 7
radar, camera and tracker. With the real sensor, ACC still settles within 0.25 m of its gap target.
AEB is the sensitive one: right after the swap, the tracker's estimate of the lead car's
acceleration jumps, and without a check that jump looks like the lead braking hard. The reference
AEB therefore waits for the track to be confirmed before it trusts that estimate; the time to
collision (TTC) stages keep working meanwhile. Section 05 shows this with a figure, on the slide
called "Don't brake on the tracker's first guess".
-->
