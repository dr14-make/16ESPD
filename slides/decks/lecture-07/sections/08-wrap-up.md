---
routeAlias: wrap-up
layout: section
---

###### Section 08

# Wrap-up

What you take home, and what Lecture 8 does with the belief.

<!--
Section 08, the wrap-up.
-->

---
routeAlias: what-lecture-8-does
---

## What Lecture 8 does with the belief

<div class="grid grid-cols-2 gap-8 items-start">
<div>

### Today

- five sensors, five slices of the world: sound, radio, heat, laser, light
- radar measures range and **closing speed** directly, in any weather
- the camera reads **meaning** but infers distance, worse with d²
- each sensor's chain ends in an **object list**; the camera also gives the **lane**, the lidar the
  car's **position** on a map
- a tracker keeps a **belief** and its **uncertainty**; the gain is trust

</div>
<div>

### Lecture 8

The tracker's `gap`, `gap_rate` and `p11` become the inputs of driver assistance:

- **ACC** holds a time gap to the car in front
- **AEB** brakes when the time to collision gets short, and uses √p11 to judge whether the belief
  is good enough to act on
- **lane keeping** steers on the lane's offset and heading

Lecture 8 treats these as ideal sensors, with a one-slide recap of today.

</div>
</div>

<!--
To take home. Five sensors, each measuring one slice of the world: sound, radio, heat, laser light
and visible light. Radar measures range and closing speed directly, in any weather. The camera
reads meaning, lanes, signs, what an object is, but has to infer distance, with an error that grows
with the square of the distance. And a tracker keeps a belief and its uncertainty, and weighs every
sample by trust.

Lecture 8 uses that belief. The tracker's three outputs, the gap, its rate and the uncertainty
p11, are exactly what driver assistance needs. Adaptive cruise control holds a time gap to the car
in front. Emergency braking brakes when the time to collision gets short, and the uncertainty tells
it whether the belief is good enough to act on. Lane keeping steers on the camera's lane lines.
You will close those loops on the car you already built.
-->
