---
routeAlias: brake-or-steer
layout: section
---

###### Section 06

# Brake or steer

At low speed braking stops the car sooner; at high speed swerving clears the obstacle sooner.
Where is the crossover?

<!--
Section 06, seven minutes, one calculation. Autonomous emergency braking (AEB) brakes. But a
driver might steer around the obstacle instead. Which needs less distance?
-->

---
routeAlias: two-distances
---

## Two distances

<div class="grid grid-cols-2 gap-8 items-start">
<div>

### Stop before it

$$
s_\text{brake} = \frac{v^2}{2\,a_x}
$$

grows with $v^2$

</div>
<div>

### Swerve past it, by one lane width $w$

$$
t = \sqrt{\frac{2\,w}{a_y}}, \qquad s_\text{steer} = v\,\sqrt{\frac{2\,w}{a_y}}
$$

grows with $v$; $w$: how far the car must move sideways to clear the obstacle, here one lane
width, 3.5 m

</div>
</div>

<div class="diagram-band">

<img src="/diagrams/06-two-distances.svg" alt="Top view of a two-lane road. The car in its own lane
faces an obstacle ahead. Braking runs straight and stops just before the obstacle, distance
s_brake. Swerving curves into the free next lane, a sideways offset w, and passes the obstacle
after s_steer.">

</div>

Both accelerations are limited by the same tire grip: $a_x,\ a_y \le \mu\,g$ (Lecture 3's friction
circle).

<!--
Two ways to avoid a standing obstacle.

Braking: the distance to stop is v squared over twice the deceleration. Quadratic in speed.

Swerving: the car must move sideways by w. With a constant lateral acceleration from rest
sideways, w = a_y t²/2, so it takes the square root of two w over a_y seconds, independent of
speed. In that time the car travels v times that. Linear in speed.

The sketch shows both: braking stops in the own lane, swerving needs the next lane. We take w as a
full lane width, 3.5 m, a full lane change. That is the conservative choice: to miss a car straight
ahead you strictly need only the overlap plus a margin, often about 2 m, and less if it only
half-overlaps. A smaller w makes steering win even earlier. The numbers today keep 3.5 m.

Both accelerations come from the same tires, and the friction circle from Lecture 3 caps both at
mu times g. A wet road shrinks both.

This is a simplification on both sides: braking assumes full deceleration from the first instant,
with no brake-pressure build-up, and swerving assumes full lateral acceleration at once, with no
time to build up a steering angle. But it shows the shape.
-->

---
routeAlias: crossover
---

## Where the lines cross

Set $s_\text{brake} = s_\text{steer}$:

$$
v^\ast = 2\,a_x\,\sqrt{\frac{2\,w}{a_y}} \qquad \xrightarrow{a_x = a_y = \mu g} \qquad v^\ast = 2\sqrt{2\,w\,\mu\,g}
$$

- below $v^\ast$: braking needs less distance
- above $v^\ast$: swerving needs less distance, **if the next lane is free**
- less grip lowers $v^\ast$: on a wet road, steering wins earlier

<!--
Set the two distances equal and solve for the speed. With the same grip in both directions, the
crossover speed is two times the square root of two w mu g.

Below it, braking stops the car in less distance than it takes to swerve. Above it, swerving clears
the obstacle first. The crossover moves down with less grip: on a wet road steering wins at a lower
speed. Note that it does not mean steering is easier on a wet road: both distances grow, braking
grows faster.

The catch is in the condition: if the next lane is free. Braking needs only the lane you are in.
Swerving needs the next lane, or the shoulder, to be empty, and the car must know it is.
-->

---
routeAlias: brake-or-steer-figure
class: big-figure
---

## Brake or steer, dry and wet

<img src="/figures/06-brake-or-steer.svg" alt="Distance to the obstacle against speed from 0 to 150 km/h, for mu 0.9 on a dry road in blue and 0.5 on a wet road in orange, lane width w 3.5 m, a_x equal to a_y equal to mu g. Each road has a solid braking curve rising as a parabola and a dashed swerve line rising straight. The wet curves cross at 42 km/h, the dry ones at 57 km/h, both at 14 m. At 150 km/h the wet road needs 177 m to brake and 50 m to swerve, the dry road 98 m and 37 m."/>

<!--
Here are the numbers, with mu 0.9 on a dry road, 0.5 on a wet one, and one lane of 3.5 meters.

On the dry road the lines cross at 57 kilometers per hour, on the wet road at 42. Both crossings sit
at the same distance, 14 meters: that is four lane widths, whatever the grip.

At 130 on the motorway, dry: braking takes 74 meters, swerving 32. A gap of 42 meters. Wet: braking
takes 133 meters, swerving 43. A gap of 90 meters. So at motorway speed a swerve clears the obstacle
in less than half the braking distance, on a wet road in a third, if the next lane is free.
-->

---
routeAlias: why-cars-brake
---

## Why AEB brakes, and steering only assists

- braking needs only the own lane; steering needs to **know the next lane is free**
- a wrong brake costs comfort; a wrong swerve can hit a car, a cyclist or a tree
- so: AEB **brakes** on its own; **evasive steering support** only helps once the driver starts to
  steer, adding torque through the electric power steering
- planning a path around an obstacle is Lecture 9

<!--
Why then does every car brake on its own and none steer on its own?

Because braking is safe almost everywhere: it needs only the lane the car is already in. Steering
needs the car to know the next lane is free: no car beside or behind, no cyclist, no oncoming
traffic, no tree. A false brake costs comfort. A false swerve can kill.

So cars brake by themselves, and steering is left to the driver, with help: evasive steering
support adds torque through the electric power steering once the driver starts to swerve, so the
swerve is quick and clean. Planning a path around an obstacle by itself is Lecture 9.
-->
