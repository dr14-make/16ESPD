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
Welcome to Lecture seven. Up to now the car knew everything about itself: its speed, its wheel
speeds, its yaw rate. Today it looks outward. It looks at the car in front, the lane, the
pedestrian and the parking post.

The sentence on the slide is the whole lecture. No sensor sees the world. Each sensor measures one
slice of it, with its own errors. Tracking is how the car turns those noisy slices into one
belief. A belief is the car's best guess about the world, together with how sure it is.

We go sensor by sensor. Every sensor section has the same core slides, so you can compare them:
how it works, how its raw data becomes objects, which kinds exist, what it is good and bad at, and
where cars use it today. Some sensors get a few extra slides in between.

The line at the bottom is for you at home: the keys to move through the deck.
-->

---

## The sections

| # | Section | What it covers | Build |
|---|---|---|---|
| <Link to="what-the-car-must-know">01</Link> | What the car must know | the spectrum the sensors work in; why weather blinds some of them; where they sit on the car | |
| <Link to="ultrasonic">02</Link> | Ultrasonic | sound echoes for parking; trilateration | |
| <Link to="radar">03</Link> | Radar | chirp, Doppler and angle; pulse compression; the range–Doppler map, CFAR; 4D imaging; reach and R⁴ | |
| <Link to="infrared">04</Link> | Infrared | night vision; the rain and light sensor | |
| <Link to="lidar">05</Link> | Lidar | point clouds to objects; localization against an HD map | |
| <Link to="camera">06</Link> | Camera | projection, pose and stereo; object detection; lane detection: offset and heading | |
| <Link to="no-sensor-sees-everything">07</Link> | No sensor sees everything | the five compared; why a tracker; fusion and tracking as a belief | 01 radar vs truth · 02 camera range · 03 fuse the camera · 04 Doppler · 05 camera dropout; extensions 6a lidar, 6b write the filter |
| <Link to="wrap-up">08</Link> | Wrap-up | what Lecture 8 does with the belief | |

<!--
Here is the plan, one row per section.

Section one sets the scene. Where on the spectrum does each sensor work? Why does weather blind
some of them and not others? And where on the car does each one sit?

Sections two to six are the five sensors, in the order of the spectrum. First ultrasonic, which is
sound. Then radar, infrared, lidar and the camera. Each section has the same parts: the theory,
how the raw data becomes objects, the kinds that exist, the good and the bad, and where it is
used. Radar adds the range-Doppler map, pulse compression and the imaging radar. Lidar adds
finding the car's own position on a map. The camera adds projection, stereo and lane detection.
Everything the car perceives is taught here. Lecture eight only uses it.

Section seven puts the five side by side and shows that none of them sees everything. Then it
shows why raw samples are not enough, and how a tracker turns them into a belief. That is where
you build, in five steps. First you plot a noisy radar against the truth. Then you add a camera and
work out its range. Then you fuse the camera into the tracker. Then you add the radar's Doppler.
Then you see what happens when the camera drops out. Two extensions are for those who finish
early: a lidar, and writing the filter yourself.

Section eight closes with what Lecture eight does with the result.
-->
