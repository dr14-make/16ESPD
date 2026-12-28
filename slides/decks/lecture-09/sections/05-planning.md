---
routeAlias: planning
layout: section
---

###### Section 05

# Planning

Lecture 8 ended on "steering needs to know the next lane is free". Now the car decides.

<!--
Section 05, twelve minutes. Lecture 8 promised this: planning a path around an obstacle. First a
cut-in, then the state machine, then the planner demo.
-->

---
routeAlias: cut-in-clip
---

## A car cuts in

<div class="flex justify-center mt-2">
<Youtube id="957EE5Fsd1c" width="740" height="416" />
</div>

<div class="caption">"Waymo vehicle narrowly avoids crash in downtown L.A.", KTLA 5, 27 Feb 2025 ·
<a href="https://www.youtube.com/watch?v=957EE5Fsd1c">youtube.com/watch?v=957EE5Fsd1c</a></div>

<!--
Play all 20 seconds, twice if needed: the second time, point at the car that veers across.

**Say:** a Waymo in Los Angeles. Two cars driving recklessly, one veers across its path, and the
Waymo swerves away. Nobody was hurt.

Alternates: Waymo's own montage "Waymo is reducing serious crashes and making streets safer for
those most at risk", nAuna_qzf6k, 0:47 (which clip in it is a cut-in is not checked); ABC7, "Waymo
driverless car avoids crash on 10 Freeway in L.A.", b3Mr6tMy5E4, 0:29.
-->

---
routeAlias: cut-in-lessons
---

## What a cut-in asks of the car

<div class="grid grid-cols-2 gap-8 mt-4">
<div>

### Guess what the other driver will do

The car in the next lane is drifting toward the line. Is it changing lanes, or just badly centered?
The planner must decide before the other driver has.

</div>
<div>

### Notice that the car in front changed

The tracker followed one car. Now a different car is in front, closer. Its gap jumps; it must drop
the old track and lock onto the new one.

</div>
</div>

<div v-click class="handson mt-6">Practical: you measure the <b>time to lock on</b> to a cut-in car, camera-only
and with radar.</div>

<!--
**Say:** two problems hide in that clip. The first is prediction: guessing what another driver will
do from how they move. The car has to act on a guess.

The second is for your Lecture 7 tracker. It followed one car. When another car cuts in, the gap
jumps, say from 40 m to 15 m, in a second. Is that a measurement error to filter out, or a new car? The
tracker has to notice it is a different car and start a new track. A camera-only car notices later:
its range is an estimate from the image, so a jump looks like noise for longer.

That delay is one of the numbers you measure in the practical: time to lock on.
-->

---
routeAlias: state-machine
---

## The behavior layer: a state machine

```mermaid {scale: 1.2}
stateDiagram-v2
  direction LR
  Follow --> ChangeLane: lane free, faster
  ChangeLane --> Follow: done
  Follow --> Stop: obstacle, red light
  Stop --> Follow: clear
  Follow --> RequestTakeover: cannot cope
  ChangeLane --> RequestTakeover: cannot cope
```

<div class="mt-6">

The motion planner then scores paths on **safety** (how close to anything), **comfort** (how hard
it brakes, steers and jerks) and **progress** (how much speed it gives up). The cheapest path that
hits nothing wins.

</div>

<!--
**Say:** planning in two layers. The behavior layer is a state machine: follow the lane, change
lane, stop, and one more state that matters most today, request a takeover. Each arrow has a
condition.

Below it, the motion planner draws many candidate paths and scores each on three things: safety,
how close it comes to anything; comfort, how hard it brakes and steers; progress, how much speed it
gives up. Paths that collide or need more grip than the tires have are thrown out. The cheapest of
the rest wins.

This is not new. In the 2007 DARPA Urban Challenge, Stanford's Junior ran a state machine with 13
states, and CMU's Boss, the winner, rolled out paths at different lateral offsets and executed the
best one. The demo on the next slide does exactly that.

"Request takeover" is the bridge to section 06.

Sources: Junior and Boss papers, J. Field Robotics 2008 (primary).
-->

---
routeAlias: brake-or-swerve-again
---

## Brake or swerve, seen from the obstacle

A car stopped 40 m ahead, dry road ($\mu = 0.9$), one lane of 3.5 m:

| | Works up to | Needs |
|---|---|---|
| brake in lane | 96 km/h | only the own lane |
| swerve one lane | 162 km/h | **the next lane free** for the whole maneuver |

<div v-click class="mt-6">

Between 96 and 162 km/h only the swerve avoids the crash. Put a car in the next lane, and the planner
can only brake as hard as it can, and hit slower.

</div>

<!--
**Say:** Lecture 8's crossover, now from the obstacle's side. A stopped car 40 m ahead. Braking at
full grip stops the car in time up to 96 km/h. Swerving one lane clears it up to 162 km/h. Between
the two, only the swerve avoids the crash, but only if the next lane is free for the whole time.

Click: if it is not, no path avoids the crash. The planner then picks the path that hits slowest.
That is what AEB does, from Lecture 8: mitigation.

A trap if you think in costs alone: if the cost only penalized peak acceleration, braking and
swerving would cost the same at 14 m, four lane widths, at any speed. The choice flips because a
path becomes impossible, not because it becomes expensive.

Numbers: research note Part 3 §B4 (derived from Lecture 8's formulas, a = 8.8 m/s²).
-->

---
routeAlias: planner-demo
class: big-figure
---

## The planner: drag the car in the next lane

<PlannerDemo />

<!--
The demo is interactive. The orange car starts parked behind the ego, so the next lane ahead is
empty. Start at 100 km/h: the planner swerves. Drag the
other car into the swerve window: it falls back to the strongest braking, labeled "mitigation".
Lower the speed until braking stops the car in time: it brakes even with the lane free. Hover a path to show its
cost terms.

**Say:** this is the motion planner from two slides ago. Every thin line is a candidate. Red ones
hit something or need more grip than the tires have. The bold one is the cheapest of the rest. Now
watch what happens when I drag this car into the next lane.

Ask: what does the planner need to know about that car to make this choice? Its position, its speed,
and a guess of where it will be in two seconds. That is the prediction from the cut-in slide.

How it scores: safety grows as the gap to a car falls below 3 m, comfort is the share of the grip
used, squared, progress is the speed lost in 4 s, and a lane change costs 3, as much as the worst
stop. So it brakes whenever braking avoids the crash and swerves only when it cannot: the flip
comes from feasibility. Numbers: `node decks/lecture-09/lib/check-planner.ts` from `slides/`.
-->
