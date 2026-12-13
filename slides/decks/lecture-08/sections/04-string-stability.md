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
- each reacts a little late, and slows a little longer and deeper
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

The second car sees the gap shrink and brakes. Its drive has a lag, so it reacts a little late and
loses some gap. To win it back it keeps braking after the leader has already let go, and its speed
drops further than the leader's did. The third car sees that longer, deeper slowdown, and slows
longer and deeper still. Far down the line, the brake tap has grown into a full stop. That is a
phantom jam: a queue with no accident and no bottleneck, only amplification.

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
- with any lag in the drive, it must slow down further than the car in front to win the gap back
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
time to respond. To get the gap back it has to slow down further than the car in front did. It
has been shown that a controller with a constant distance that only sees the car in front cannot
be string stable at all, whatever the gains.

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

<StringColumn policy="distance">
<img src="/figures/04-string-constant-distance.svg" alt="Five cars at 90 km/h, each with a constant distance of 47 m; the leader brakes at 3 m/s² for two seconds, from 90 to 68 km/h, and drives on. Top: the speeds. Each follower dips lower than the one in front, car 2 to 60, car 3 to 51, car 4 to 40, car 5 to 26 km/h, then overshoots; car 5 swings back up to 99 km/h. Bottom: each follower's gap error against time, a wave that grows and comes later down the column, peaks of 8.1, 9.8, 12.0 and 15.7 m for cars 2 to 5."/>
</StringColumn>

<!--
This slide is live: the same simulation as the notebook's figure, computed in the browser. The
strip at the top shows the cars on the road, seen from the leader; play moves a time cursor
through the plots, and dragging on the plots scrubs it. In the PDF the static figure stands here.

Here is the column with a constant distance: every car wants 47 meters, which is what the time gap
gives at 90 kilometers per hour, at every speed. All cars have the same drive, with half a second
of lag, and the same gains. The leader, the gray dashed line, brakes from 90 to 68 and drives on.

Look at the bottom plot. Car 2 loses 8 meters of gap before it has slowed enough. Car 3 loses
almost 10, car 4 12, and car 5 swings by almost 16 meters. Each wave is bigger than the one in front
of it: the last car's error is twice the first follower's.

Now the top plot. The leader only lost 22 kilometers per hour. Car 5 drops to 26 kilometers per
hour, then overshoots back to almost 100. A sixth car in the column would drop to 10, and a seventh
would have to stop. That is the phantom jam from the start of the section, from one short brake.

To try live: raise the number of cars to seven and watch the last one stop. Then press time gap:
the same cars, the same brake, and the wave shrinks instead. That is the next slide.
-->

---
routeAlias: string-time-gap
class: big-figure
---

## Constant time gap: the error shrinks

<StringColumn policy="timeGap">
<img src="/figures/04-string-time-gap.svg" alt="The same five cars, gains and brake, now with a desired gap of 2 m plus 1.8 s times the speed. Top: the speeds. Each follower slows a little later and more gently than the one in front, and all settle at the leader's 68 km/h without dipping below it. Bottom: each follower's gap error against time, a dip that gets smaller and later down the column, peaks of 1.8, 1.2, 0.9 and 0.8 m for cars 2 to 5."/>
</StringColumn>

<!--
Same cars, same gains, same brake; only the desired gap now depends on speed: 2 meters plus 1.8
seconds times the speed.

The errors are an order of magnitude smaller, and they now shrink down the column: car 2 is 1.8
meters short at worst, car 3 1.2, car 4 0.9, car 5 0.8. The last car's error is less than half the
first follower's. In the top plot no car slows below the leader's 68 kilometers per hour; each just
slows a little later and a little more gently than the one in front. The brake tap dies out.

Live, on the slide: pull the time-gap slider h down. With these gains the limit is about 1.5
seconds. Just below it the gain is barely above one and five cars are too few to see it, but ask
the room first: what will happen at 0.5 seconds? There the error grows down the column again, from
5.7 meters at car 2 to 7.6 at car 5. Back at 1.8 seconds, raise the drive lag tau from 0.5 to 1.25
seconds: the error grows again from car 3 on, and h has to reach about 2.6 seconds before it
shrinks. That is the "h large enough against the drive's lag" from the slide before. The readout
max |Γ| is the largest gain from one car's gap error to the next one's; at most 1 is string stable.

This column and the ring road at the start of the section are the same model, the same gap law
and the same gains; the column has an open end, the ring closes it into a loop.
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
