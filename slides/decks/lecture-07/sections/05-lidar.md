---
routeAlias: lidar
layout: section
---

###### Section 05

# Lidar

Laser pulses in the near infrared: a 3-D point cloud with centimeter range, at a price.

<!--
Section 05, lidar: light detection and ranging. Radar with light instead of radio. Its narrow beam
gives what radar lacks, exact geometry, and that is why every robotaxi carries one.
-->

---
routeAlias: lidar-theory
---

## How it works

<div class="diagram-wide">

<img src="/diagrams/05-lidar-scan.svg" alt="A lidar unit steers a laser beam across the scene in small angle steps. Each pulse that hits the rear of the lead car returns one point; together the points outline its shape. Range comes from the pulse's round trip, direction from where the beam pointed."/>

</div>

<div class="grid grid-cols-2 gap-8">
<div>

A laser diode fires a short pulse; a detector times its echo, as in radar but with light, there and
back. The beam is steered across the scene, one direction after another: each echo is one **point**
with range and direction. A frame of points is the **point cloud**.

</div>
<div>

- timing: 1 cm of range is 67 ps of round trip
- a narrow beam: 0.1° at 100 m is 17 cm, against 1.75 m for a 1° radar
- one scan gives no speed: speed comes from comparing scans (except FMCW lidar)
- range quoted for a **10 %** reflective target, a dark car: 200–250 m

</div>
</div>

<!--
A lidar fires a short laser pulse and times the echo, like radar, but with light, and again there
and back. The pulse is steered across the scene in small steps. Each echo gives one point: a range,
and the direction the beam pointed. A whole sweep of points is the point cloud, a 3-D picture of
the scene made of dots. In the picture, the dots on the rear of the lead car outline its shape.

On the right, the numbers that explain its behavior. Light is fast, so one centimeter of range is
67 picoseconds of round trip: lidar timing is far finer than radar's. The beam is narrow: 0.1
degrees at 100 meters is 17 centimeters, against 1.75 meters for a one-degree radar cell. That is
lidar's strength, geometry.

But one scan gives no speed. A pulsed lidar must compare two scans to see motion. Only the newer
FMCW lidars measure speed directly, like a radar.

Lidar range is always quoted for a target that reflects 10 percent of the light, like a dark car,
a tire or asphalt: about 200 to 250 meters for today's units. A range without that 10 percent is a
marketing number. Received power falls with the square of distance for a target that fills the
beam, so the range grows with the square root of reflectivity.

The source deck described lidar as LED-based. It uses pulsed laser diodes, not LEDs, and every
production unit is eye-safe, Class 1.
-->

---
routeAlias: lidar-subtypes
---

## Subtypes

<div class="tight">

| Type | How the beam is steered | Notes | Example |
|---|---|---|---|
| mechanical spinning | the whole laser stack rotates | 360°, proven; bulky | Velodyne, robotaxi roofs |
| rotating mirror | fixed lasers, a spinning mirror | automotive grade, compact | Hesai AT128P, Valeo SCALA |
| MEMS mirror | a chip-size mirror tilts | small, few moving parts | Luminar (1550 nm) |
| flash | one pulse lights the whole view, a sensor array images it | no moving parts; < 100 m | Continental HFL |
| FMCW (coherent) | chirped laser, as in FMCW radar | range **and** speed in one shot | in development |

</div>

**905 nm or 1550 nm?** 905 nm uses cheap silicon detectors and is the mainstream. 1550 nm allows
more eye-safe power, so more range, but needs expensive detectors and suffers more in rain.

<!--
Lidars differ mainly in how they steer the beam.

The classic is mechanical spinning: the whole stack of lasers rotates, giving 360 degrees. That is
the spinning bucket on robotaxi roofs.

Rotating-mirror lidars keep the lasers fixed and spin a mirror. They are compact and automotive
grade: the Hesai AT128P on many Chinese cars, and Valeo's SCALA in the Mercedes with DRIVE PILOT.

MEMS lidars steer with a tiny tilting mirror on a chip. Flash lidars send one wide pulse and image
the whole scene at once with a sensor array, with no moving parts at all, but because the eye-safe
energy is spread over the whole view they reach under 100 meters. FMCW lidars chirp the laser like
an FMCW radar, and measure range and speed together.

At the bottom, the wavelength choice. 905 nanometers uses cheap silicon detectors and is the
mainstream. 1550 nanometers is absorbed in the eye before the retina, so a lidar may send more
power and reach further, but its detectors are expensive and water absorbs it more.
-->

---
routeAlias: lidar-pros-cons
---

## Advantages and disadvantages

<div class="grid grid-cols-2 gap-8 items-start">
<div>

### Good at

- **geometry**: exact range (±5 cm) and fine angle in 3-D
- shape: the outline of a car, a pedestrian, the curb
- its own light: works in darkness, no glare problem
- separates objects radar blurs together

</div>
<div>

### Bad at

- **fog, heavy rain, snow**: light scatters; in a fog chamber, below 40 m visibility the view fell
  to under 25 m
- **no speed** from one scan (pulsed lidar)
- a dirty window blinds it; it needs cleaning
- **cost**, falling fast: RoboSense's average unit price went from about RMB 4,300 (2022) to
  RMB 1,500 (2025)
- no color: no signs, no traffic lights

</div>
</div>

<!--
Good at: geometry. Range to a few centimeters, and fine angles in three dimensions, so it sees the
outline of a car, a pedestrian, the curb. It brings its own light, so darkness is no problem. It
separates objects that a radar blurs together.

Bad at: weather. Light scatters in fog, rain and snow. Daimler tested four lidars in a fog
chamber: below 40 meters of visibility they saw less than 25 meters. Radar at 77 gigahertz barely
notices fog: that is the core case for fusion. A pulsed lidar gives no speed from one scan. Its
window must be kept clean. It has no color, so it cannot read a sign or a traffic light. And it
costs, though the price is falling fast: RoboSense's average lidar price fell from about 4,300
yuan in 2022 to about 1,500 in late 2025.
-->

---
routeAlias: lidar-use
---

## Where it is used

| Car or system | Lidar |
|---|---|
| Waymo robotaxi (Level 4) | one long-range 360° lidar on the roof, "> 300 m", and four perimeter lidars |
| Mercedes S-Class and EQS with DRIVE PILOT (Level 3) | one Valeo SCALA 2 in the grille, next to radar and a stereo camera |
| Many Chinese cars from about 2022 | a roof or windshield-top lidar for highway and city assistance |
| Tesla | none: cameras only |

<!--
Where lidar is used. Waymo's robotaxis, which drive with nobody at the wheel, carry a long-range
360-degree lidar on the roof, with a range Waymo gives as over 300 meters, and four short-range
perimeter lidars around the sides.

Mercedes' DRIVE PILOT, the first Level 3 system approved in Germany, adds one Valeo SCALA lidar in
the grille to the car's radars and its stereo camera.

Many Chinese brands now put a lidar on the roof or at the top of the windshield, as prices fell.

And Tesla uses none. Whether cameras alone are enough is Lecture 9's question.
-->
