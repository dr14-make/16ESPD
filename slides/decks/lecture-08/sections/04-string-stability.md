---
routeAlias: string-stability
layout: section
---

###### Section 04

# String stability

Why the gap grows with speed: five cars in a row, and one brake tap at the front.

<!--
Section 04, eight minutes, and the buffer of the lecture: if time runs short, show the two figures
and move on.

One car following another is easy. A column of cars, each following the one in front, is where the
spacing policy shows what it is worth.
-->

---
routeAlias: phantom-jam
---

## One brake tap, five cars

<div class="grid grid-cols-2 gap-8 items-start">
<div>

- the leader brakes briefly, then drives on
- each follower sees only the car directly in front
- each reacts a little late, and a little harder
- far down the column, cars stop for no visible reason: a **phantom jam**

</div>
<div>

### String stable

A disturbance **shrinks** as it travels down the column:

$$
\big\lVert e_{i} \big\rVert \le \big\lVert e_{i-1} \big\rVert
$$

$e_i$: car $i$'s gap error.

</div>
</div>

<!--
Picture five cars on a highway, each with ACC, each following the one in front. The leader taps
the brake briefly and drives on.

The second car sees the gap shrink and brakes. Its drive has a lag, so it reacts a little late, and
to recover the lost gap it brakes a little harder than the leader did. The third car sees the
second car brake harder, and brakes harder still. Far down the line, the brake tap has grown into
a full stop. That is a phantom jam: a queue with no accident and no bottleneck, only amplification.

A column of controllers is string stable when a disturbance shrinks as it travels down the column:
every car's gap error is no larger than the one in front of it. That is a property of the column,
not of one car: each car can follow perfectly well on its own, and the column still be unstable.
-->

---
routeAlias: why-time-gap
---

## Why constant distance cannot be string stable

<div class="grid grid-cols-2 gap-8 items-start">
<div>

### Constant distance $d_\text{des} = d_0$

- a car only reacts once the gap has **already** changed
- with any lag in the drive, it must over-react to catch up
- using only the car in front, no gains fix this

</div>
<div>

### Constant time gap $d_\text{des} = d_0 + h\,v$

- braking itself **shrinks the desired gap**: the car needs less gap as it slows
- that slack absorbs the over-reaction
- string stable when $h$ is large enough against the drive's lag

</div>
</div>

<div class="caption">Swaroop and Hedrick, IEEE TAC 41(3), 1996; Ploeg, van de Wouw and Nijmeijer,
IEEE TCST 22(2), 2014.</div>

<!--
Why does the spacing policy decide this?

With a constant distance, a car only reacts once the gap has already changed, and its drive takes
time to respond. To get the gap back it has to brake harder than the car in front did. It has been
shown that a controller with a constant distance that only sees the car in front cannot be string
stable at all, whatever the gains.

With a constant time gap, slowing down shrinks the desired gap by itself: at a lower speed the car
needs less gap. So when the car in front brakes, part of the gap loss is accepted, not corrected.
That slack is what absorbs the over-reaction. With a time gap large enough compared with the drive's
lag, the column is string stable.

That is the second reason, besides safety at speed, for the 1.8 seconds in the practical.
-->

---
routeAlias: string-constant-distance
class: big-figure
---

## Constant distance: the error grows

<div class="todo">TODO(#318): figure — five point-mass cars, each with a first-order drive lag and
its own ACC on a constant distance; the leader brakes; each follower's gap error against time,
growing down the column.</div>

<!--
[Fill in from #318. Five cars, constant distance. Point at the gap error of car 2, then 3, 4 and 5:
each peak larger than the one before. Name the factor if the figure shows it.]
-->

---
routeAlias: string-time-gap
class: big-figure
---

## Constant time gap: the error shrinks

<div class="todo">TODO(#318): figure — the same five cars and the same brake, now with a constant
time gap and the gap-law gains from section 03; each follower's gap error, shrinking down the
column. Live in the notebook: the time-gap slider.</div>

<!--
[Fill in from #318. Same cars, same brake, constant time gap. The peaks now shrink down the column.

Live: open the notebook and pull the time-gap slider down. Below some value the column turns
unstable again. Ask the room first: what will happen at 0.5 seconds?]
-->

---
routeAlias: cacc
---

## Shorter gaps need talking cars

- the time gap that keeps a column stable is set by what each car **sees**: only the car in front
- if the cars send their acceleration to each other over a radio link (V2V), each can react before
  the gap changes
- **cooperative ACC** (CACC) and truck platooning use this for gaps well below one second
- in production cars: not yet; in research and truck trials

<!--
One line on where this goes. The time gap that keeps a column stable is set by what each car knows.
If it only sees the car in front, it only learns about a brake once the gap shrinks. If the cars
tell each other their acceleration over a radio link, each car can react before the gap even
changes. That is cooperative adaptive cruise control, and truck platooning, which drives with gaps
well below a second to save fuel. It has been shown on test tracks and in truck trials; it is not
in production cars.
-->
