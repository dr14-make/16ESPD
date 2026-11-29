---
routeAlias: front-matter
layout: cover
---

# Sensors and tracking

<h1 class="!text-5xl !-mt-4 opacity-70">What the car knows about the car in front</h1>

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
its yaw rate. Today it looks out of the windshield, at the car in front.

The sentence on the slide is the whole lecture. No sensor sees the world. A radar measures how far
away the car in front is and how fast the gap changes, and it gets both a little wrong every time.
A camera sees what the object is, but not how far away. Tracking is the step that turns these noisy
measurements into one estimate the car can act on, together with how sure it is.

Today you build that step yourself, for the radar: a Kalman filter written in plain Dyad
equations.
-->

---

## The sections

| # | Section | What it covers | Build |
|---|---|---|---|
| <Link to="radar">03</Link> | Radar | time of flight, two-way Doppler, FMCW, 76–81 GHz; what radar cannot say | 01 radar against the true gap |
| <Link to="tracking">08</Link> | Tracking | the alpha-beta filter, then the Kalman filter: predict and update | 02 write the predict and the radar update |

<!--
This version of the deck has two sections: radar and tracking. Their numbers are the places they
take in the full lecture, which adds the camera, lidar, detection and fusion around them.

In section 03 you learn what a radar measures and how. At its end, build 01: you run the radar on
our scene and see its samples scatter around the true gap.

In section 08 you learn how to turn those samples into an estimate. At its end, build 02: you write
the two steps of a Kalman filter yourself and see the estimate beat the raw radar.
-->
