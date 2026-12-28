---
routeAlias: front-matter
layout: cover
---

# Autonomy

<h1 class="!text-5xl !-mt-4 opacity-70">Who drives, and who pays when it fails</h1>

Vehicle Systems &amp; Components — Lecture 9

Lecture 7 gave the car eyes, Lecture 8 a foot on the pedals; today it drives alone.

<div class="text-xs opacity-60 mt-12">

<kbd>→</kbd> <kbd>Space</kbd> next &nbsp;·&nbsp; <kbd>←</kbd> previous &nbsp;·&nbsp;
<kbd>O</kbd> overview &nbsp;·&nbsp; <kbd>G</kbd> go to slide &nbsp;·&nbsp;
presenter mode from the nav bar, bottom left

</div>

<!--
**Say:** Lecture 7 gave the car eyes, Lecture 8 a foot on the pedals; today it drives alone. This
is the last lecture, and it is less about equations than about a bet: where does the car get the
information it is missing? And when the bet fails, who pays?

That is the whole recap. Go straight to the two clips.
-->

---
routeAlias: cold-open-waymo
---

## Nobody in the driver's seat

<div class="flex justify-center mt-2">
<Youtube id="ospoTAyEdDQ" width="740" height="416" />
</div>

<div class="caption">"Taking a rider-only trip with the Waymo Driver in San Francisco", Waymo, 8 Sep 2022 ·
<a href="https://www.youtube.com/watch?v=ospoTAyEdDQ">youtube.com/watch?v=ospoTAyEdDQ</a></div>

<!--
Play 20 to 40 seconds with the sound down; any stretch works, the video is a condensed cut of one
rider-only ride. Pick the stretch before class: the start time is not checked. Pause where the
empty driver's seat and the turning wheel are both in frame.

**Say:** a Waymo in San Francisco, 2022. Nobody in the driver's seat; Waymo's co-CEO is in the
back. Look at the wheel turn on its own.

This is the 5th-generation car, the Jaguar I-PACE, with 40 sensors. Say "dozens of sensors", not
a number, if asked: the 6th generation has 23, but Waymo has published no rider-only video of it.
Alternate: "How the Waymo Driver navigates San Francisco streets", 2CVInKMz9cA, 1:21.
-->

---
routeAlias: cold-open-tesla
---

## Somebody in the driver's seat

<div class="flex justify-center mt-2">
<Youtube id="TUDiG7PcLBs" width="740" height="416" />
</div>

<div class="caption">"Full Self-Driving (Supervised) | Tesla", Tesla, 10 Sep 2024 ·
<a href="https://www.youtube.com/watch?v=TUDiG7PcLBs">youtube.com/watch?v=TUDiG7PcLBs</a></div>

<!--
Play the whole clip, 1:21, or stop after the city stretch.

**Say:** the same job, city streets, turns, parking. A Tesla on Full Self-Driving (Supervised).
This time a driver sits behind the wheel, and Tesla's own description says it requires driver
attention.

Alternates: "Tesla Delivers Itself to New Owner", GU16hXSSGKs (nobody in the car, but the robotaxi
software, not customer FSD); "Introducing Tesla Self-Driving V15", eNBqkc7V1nU, 0:36, mostly the
new visualization.
-->

---
routeAlias: first-vote
layout: center
---

# Same job. Who's right?

<div class="grid grid-cols-2 gap-12 mt-8 text-left">
<div>

### Waymo

dozens of sensors: lidars, radars, cameras

and a map of every street it drives

</div>
<div>

### Tesla

cameras only

and no map

</div>
</div>

<div class="question mt-10">Hands up: who thinks the cameras-only car will get to driving alone first?</div>

<!--
The first vote, by show of hands. Count roughly and write it down, "about a third of you" is enough:
the second vote, at the end of section 04, compares against it.

**Say:** same job. One car has dozens of sensors and a map, the other has cameras. Who's right?
Hands up if you think cameras only will get there first. And who thinks the car with lidar and a
map?

Do not argue yet. Everything in the next hour is evidence for one side or the other.
-->

---
routeAlias: thesis
---

## The bet

Every self-driving car is missing information: what is behind that truck, how far away that
pedestrian is, whether that is a shadow or a wall.

Every stack bets on where the missing information comes from:

- **more sensors**: lidar, radar and cameras, plus an HD map
- **more learning**: cameras and one end-to-end network trained on millions of drives

The bet decides **what fails**, **how it fails**, and **who is liable**.

<!--
**Say:** this is the thesis of the lecture. A car never knows everything it needs. Every company
building one bets on where the missing piece comes from: from more sensors and a map, or from more
learning on cameras.

And the bet is not only technical. It decides what kind of failures you get, and who answers for
them: the driver, the manufacturer, the operator. Keep the three words in mind: what fails, how,
who pays.
-->

---
routeAlias: sections
---

## The sections

| # | Section | What it covers | Min |
|---|---|---|---|
| <Link to="levels">01</Link> | Levels as a ladder | who drives, who watches, who pays; a real car per rung | 10 |
| <Link to="two-stacks">02</Link> | Two stacks | modular against end-to-end: no box to open | 8 |
| <Link to="sensor-bet">03</Link> | The sensor bet | five cars, cheap lidar, the HD map, weather | 12 |
| <Link to="tesla">04</Link> | Tesla | the timeline, the argument, the costs; second vote | 12 |
| <Link to="planning">05</Link> | Planning | cut-ins, the state machine, brake or swerve | 12 |
| <Link to="takeover">06</Link> | Takeover | Uber in Tempe, UN R157, your degradation rule | 10 |
| <Link to="proving-safe">07</Link> | Proving it's safe | the miles problem, Waymo against humans, scenarios | 8 |
| <Link to="close">08</Link> | Close | the bet answered, the car in one picture, CARLA | 10 |

<!--
**Say:** the plan. Section 01 sorts out the levels, by who is liable. Section 02 shows the two ways
to build the software. Section 03 the sensors, 04 Tesla's bet in detail, with a second vote. 05 is
planning, which Lecture 8 promised. 06 the takeover, which is your practical. 07 how anyone can
prove such a car is safe. 08 closes, with the whole car you built this semester and CARLA.

An optional section on prediction and association sits after 05; skip it if time is short.
-->
