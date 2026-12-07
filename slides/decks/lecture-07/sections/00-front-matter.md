---
routeAlias: front-matter
layout: cover
---

# Sensors and tracking

<h1 class="!text-5xl !-mt-4 opacity-70">What the car knows about the world around it</h1>

Vehicle Systems &amp; Components — Lecture 7

No sensor sees the world. Each measures one slice of it with its own errors, and tracking is how
the car turns noisy slices into a belief it can act on.

<div class="text-xs opacity-60 mt-12">

<kbd>→</kbd> <kbd>Space</kbd> next &nbsp;·&nbsp; <kbd>←</kbd> previous &nbsp;·&nbsp;
<kbd>O</kbd> overview &nbsp;·&nbsp; <kbd>G</kbd> go to slide &nbsp;·&nbsp;
presenter mode from the nav bar, bottom left

</div>

<!--
Welcome to Lecture 7. Up to now the car knew everything about itself: its speed, its wheel speeds,
its yaw rate. Today it looks outward: at the car in front, the lane, the pedestrian, the parking
post.

The sentence on the slide is the whole lecture. No sensor sees the world. Each one measures one
slice of it, with its own errors. Tracking is how the car turns those noisy slices into one belief
it can act on, together with how sure it is.

We go sensor by sensor, and every sensor gets the same four slides, so you can compare them: how it
works, which kinds exist, what it is good and bad at, and where it is used in cars today.
-->

---

## The sections

| # | Section | What it covers | Build |
|---|---|---|---|
| <Link to="what-the-car-must-know">01</Link> | What the car must know | the spectrum the sensors work in; why weather blinds some of them; where they sit on the car | |
| <Link to="ultrasonic">02</Link> | Ultrasonic | sound echoes for parking; trilateration | |
| <Link to="radar">03</Link> | Radar | range and closing speed in any weather; the range–Doppler map, CFAR | |
| <Link to="infrared">04</Link> | Infrared | night vision; the rain and light sensor | |
| <Link to="lidar">05</Link> | Lidar | point clouds to objects; localization against an HD map | |
| <Link to="camera">06</Link> | Camera | object detection; lane detection: offset and heading | |
| <Link to="no-sensor-sees-everything">07</Link> | No sensor sees everything | the five compared; fusion and tracking as a belief | 01 radar against the truth · 02 a Kalman filter |
| <Link to="wrap-up">08</Link> | Wrap-up | what Lecture 8 does with the belief | |

<!--
Here is the plan. Section 01 sets the scene: where on the spectrum each sensor works, and where on
the car it sits.

Sections 02 to 06 are the five sensors, in the order of the spectrum: ultrasonic, which is sound,
then radar, infrared, lidar and the camera. Each section has the same parts: theory, then how the
raw data becomes objects, subtypes, advantages and disadvantages, and where it is used. The lidar
section adds localization against a map, and the camera section lane detection. Everything the car
perceives is taught here; Lecture 8 only uses it.

Section 07 puts them side by side, and shows that none of them sees everything. That is where
fusion and tracking come in, and where you build: first you look at a noisy radar against the
truth, then you wire it into a tracker whose belief beats it.

Section 08 closes with what Lecture 8 does with the result.
-->
