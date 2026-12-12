---
routeAlias: recap
layout: section
---

###### Section 01

# What perception hands to control

Four numbers from Lecture 7, and from today on we take them as exact.

<!--
Section 01, a three-minute recap. Lecture 7 ended with a tracker. Today we only need what comes out
of it.
-->

---
routeAlias: perception-outputs
---

## Four numbers from Lecture 7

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
Lecture 7's tracker gives three things about the car in front: the gap, its rate of change, and
how sure it is of the gap, the square root of p11. The gap rate is the lead car's speed minus ours,
so it is negative when we are closing in. Keep that sign in mind: every law today uses it.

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
| Lecture 7: radar, camera, tracker | **today**: ACC, AEB, lane keeping | Lectures 3–4: drive, brakes, ABS, ESP, steering |
| gap, gap rate, offset, heading | an acceleration request, a steering angle | torque at the wheels, brake pressure |

> Today the sensors are **ideal**: the true gap, the true lane offset. The practical's first extra
> step swaps the Lecture 7 tracker back in and shows which tests then fail.

<!--
Every driver-assistance function is the same chain. Sense: what Lecture 7 built. Act: the drive,
the brakes, ABS and ESP from Lectures 3 and 4, on the planar car you already know. Today fills the
middle: decide.

To keep the decision clean, we pretend the sensors are perfect: the controllers read the true gap
and the true lane offset. That is how a supplier designs and tests a controller first, too. In the
practical, once your controllers pass, one switch swaps the ideal sensor for the Lecture 7 radar,
camera and tracker. ACC stays within 0.25 m of its settled gap target, and the default
(`confirm_track=true`) keeps TTC staging active while lead acceleration settles.
The AEB does not know which sensor is attached. It requires sustained evidence of lead braking
for 0.1 s; TTC needs no such wait. Without confirmation the initial Doppler transient lasts
long enough to trigger full braking after 0.100 s.
-->
