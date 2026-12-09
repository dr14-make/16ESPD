---
routeAlias: brake-or-steer
layout: section
---

###### Section 06

# Brake or steer

At low speed braking stops the car sooner; at high speed swerving clears the obstacle sooner.
Where is the crossover?

<!--
Section 06, seven minutes, one calculation. AEB brakes. But a driver might steer around the
obstacle instead. Which needs less distance?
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

grows with $v$

</div>
</div>

Both decelerations are limited by the same tire grip: $a_x,\ a_y \le \mu\,g$ (Lecture 3's friction
circle).

<!--
Two ways to avoid a standing obstacle.

Braking: the distance to stop is v squared over twice the deceleration. Quadratic in speed.

Swerving: the car must move sideways by about a lane width. With a constant lateral acceleration,
that takes the square root of two w over a_y seconds, independent of speed. In that time the car
travels v times that. Linear in speed.

Both accelerations come from the same tires, and the friction circle from Lecture 3 caps both at
mu times g. A wet road shrinks both.

This is a simplification: it ignores the time to build up brake pressure or steering angle, and it
assumes the lateral acceleration is reached at once. But it shows the shape.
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

<div class="todo">TODO(#319): figure — braking distance and swerve distance against speed, on dry
and on wet road, with the crossover speed marked and the values of μ and w stated on the
figure.</div>

<!--
[Fill in from #319: read the two crossover speeds off the figure, dry and wet, and the gap between
the curves at highway speed.]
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
