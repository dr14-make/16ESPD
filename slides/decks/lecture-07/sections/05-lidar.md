---
routeAlias: lidar
layout: section
---

###### Section 05

# Lidar

Laser pulses in the near infrared: a 3-D point cloud with centimeter range, at a price.

<!--
Section five, lidar. The name stands for light detection and ranging. It is radar with light
instead of radio, laser pulses in the near infrared. Its narrow beam gives what radar lacks: exact
geometry, a three-D point cloud with centimeter range. That is why every robotaxi carries one,
despite the price.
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
The picture first. A lidar fires a short laser pulse and times the echo. It works like radar, but
with light, and again the light goes there and back. The beam is steered across the scene in small
steps. Each echo gives one point: a range, and the direction the beam pointed. A whole sweep of
points is the point cloud, a three-D picture of the scene made of dots. In the picture, the dots
on the rear of the lead car outline its shape.

The left column says the same in words. The right column has the numbers that explain how a lidar
behaves.

First, timing. Light is fast, so one centimeter of range is sixty-seven picoseconds of round trip.
Lidar timing is far finer than radar's.

Second, the beam is narrow. Zero point one degrees at one hundred meters is seventeen centimeters.
A one-degree radar cell is one point seven five meters there. That is lidar's strength: geometry.

Third, one scan gives no speed. A pulsed lidar must compare two scans to see motion. Only the newer
FMCW lidars, which chirp like a radar, measure speed directly.

Fourth, lidar range is always quoted for a target that reflects ten percent of the light. That is
like a dark car, a tire or asphalt. For today's units it is about two hundred to two hundred fifty
meters. A range without that ten percent is a marketing number. For a target that fills the beam,
the received power falls with the square of distance. So the range grows with the square root of
how well the target reflects.

Lidar uses pulsed laser diodes, not LEDs. Every production unit is eye-safe, Class one.
-->

---
routeAlias: lidar-to-objects
---

## From raw data to objects

<div class="diagram-wide">

<img src="/diagrams/05-lidar-chain.svg" alt="Block chain: point cloud, hundreds of thousands of points per scan; ground removal drops the points on the road surface; clustering groups points that lie close together; box fit puts a box around each cluster; object list with position, size and heading per object."/>

</div>

A lidar sends points, not objects: the chain runs on the car's computer, scan by scan, 10–20 times
a second.

<!--
The lidar's chain. The raw data is the point cloud: hundreds of thousands of points per scan. Each
point is a range and a direction, often with the strength of the echo.

Most of those points lie on the road. Ground removal fits the road surface and drops them. What
remains sits on objects. Clustering groups points that lie close together: one cluster, one
object. A box is fitted around each cluster. It gives the object's position, size and heading.

The result is an object list, like the radar's. But it has shape and size, and no speed. Speed
comes from following the boxes from scan to scan, which is tracking again.

The line under the chain: unlike the radar, most lidars hand over raw points. This chain runs on
the car's central computer, ten to twenty times a second.
-->

---
routeAlias: lidar-clustering
---

## Ground removal, clustering, boxes

<img src="/figures/05-lidar-clustering.png" alt="Three top-view panels of a simulated 64-channel scan, x forward 0 to 30 m, y to the right. Left: the raw scan, rings of dark road points around the car with shadows behind brighter objects. Middle: the road removed, four groups of points left: an L along a car alongside on the left, a short line across the tail of the car ahead, a small corner of a pedestrian on the right, and an L along a car parked at an angle. Right: a colored box fitted around each group, beside the true objects dashed in gray; the car alongside and the parked car are boxed at their full size and heading, the car ahead only as a thin box across its tail."/>

<!--
The same chain on a simulated scan, seen from above. It comes from the lecture's lidar notebook.

Left, the raw scan. You see rings of road points around our car, and the shadows that objects cast
behind them.

Middle, the ground removed. The road is the plane that most points lie on, and every point near it
goes. What is left falls into four groups, one per object.

Right, each group gets a box, with the true objects dashed in gray. The car alongside and the
parked car show two of their sides, an L shape, so they get their full box and heading. The car
ahead shows only its tail, so its box is a thin slab across it.

The hard cases are where this simple picture breaks. Two pedestrians walking side by side become
one cluster. A truck's long side, seen at a grazing angle, splits into two. Tracking over time,
and the camera's class, repair much of that.
-->

---
routeAlias: lidar-localization
---

## Localization: where exactly am I?

<div class="diagram-wide">

<img src="/figures/05-scan-matching.svg" alt="Two top views of a street, its recorded point map in gray: building fronts with recesses and side streets, and poles on both curbs. Left: the car's scan in blue, placed where a guess 1 m and 5 degrees off puts it, lies skewed across the map. Right: after ICP the blue scan lies on the gray map and the car's estimated pose is off by 2 mm."/>

</div>

1. a **mapping drive** records a point-cloud map: walls, poles, curbs
2. each new scan is **shifted and turned** until it fits the map: scan matching (ICP, NDT)
3. the shift and turn is the car's **pose**, to centimeters

GPS alone is good to meters, worse between buildings.

<!--
Lidar does a second job besides finding objects. It tells the car exactly where it is.

The list on the slide has three steps. First, someone drives the road with a lidar car and records
a map made of points. It holds building walls, poles, curbs: everything that does not move. That
is the HD map, the high-definition map.

Second, when a car drives the road later, it compares each new scan with the map. The scan is
shifted and turned, a little at a time, until its points lie on the map's points. This is called
scan matching. The standard methods are ICP, iterative closest point, and NDT, the normal
distributions transform.

Third, the shift and turn that make them fit is the car's pose: its position and heading, to a few
centimeters.

GPS alone gives meters, and worse in a street between tall buildings. A robotaxi that must keep to
its lane needs centimeters. Mercedes' DRIVE PILOT, for comparison, combines corrected GPS with
landmarks matched against its HD map.

The picture comes from the Lecture seven scan-matching notebook. Left, the scan placed where a
guess one meter and five degrees off puts it: it lies skewed across the map. Right, the same scan
after ICP, lying on the map. The pose it ends at is two millimeters from the truth. In the
notebook, a slider steps through the iterations. A street of plain walls shows how it fails:
nothing pins the car along the road, and the match slides.
-->

---
routeAlias: lidar-farnsworth
---

## In the car's own frame, the map moves

<div class="text-3xl leading-relaxed my-10 px-8 italic">

"The engines don't move the ship at all. The ship stays where it is, and the engines move the
universe around it."

</div>

<div class="text-right pr-8 opacity-70">— Professor Farnsworth, <i>Futurama</i></div>

Seen from the car, the car never moves: the lidar always sits at the origin of its own scan.
Localization asks the opposite question to the one we ask on the road: **how far do I have to move
the map** so that it lines up with what I see? That shift is the car's position.

<!--
A joke that is also exactly right. In Futurama, Professor Farnsworth explains his spaceship's
engines. They do not move the ship at all. The ship stays where it is, and the engines move the
universe around it.

That is how a lidar sees the world. Every scan is taken from the car. So the car always sits at
the origin of its own data, and it never moves. What moves is the world. Scan matching asks how
far, and in which direction, the map must be shifted and turned to line up with the scan. That
shift, read backwards, is where the car is.

The same change of viewpoint comes back in tracking: the car's own frame against the world's. Our
gap is measured in the car's frame, not on the map.
-->

---
routeAlias: lidar-map-cost
---

## The price of a map

<div class="grid grid-cols-2 gap-8 items-start">
<div>

### What the map buys

- centimeter position, where GPS gives meters
- the road ahead known before the sensors see it: lanes, curbs, stop lines
- the geofence: where a Level 3 or 4 system may switch on at all

</div>
<div>

### What it costs

- every road must be **driven and recorded** first
- the map must be **kept current**: roadworks, new lanes, a moved sign
- outside the mapped area, the system stops

> The lidar-and-map camp (Waymo, Mercedes DRIVE PILOT) pays this to be sure. Tesla bets the car
> can do without: cameras and no HD map. Lecture 9 weighs the two.

</div>
</div>

<!--
Left, what the map buys. Centimeter position, where GPS gives meters. The road ahead, known before
any sensor sees it: lanes, curbs, stop lines. And the geofence: the area where a Level three or
Level four system is allowed to switch on at all. Waymo's robotaxis serve mapped cities. DRIVE
PILOT works only on mapped motorways.

Right, what it costs. Every road has to be driven and recorded first. The map must be kept
current, because roadworks, a new lane or a moved sign make it wrong. Outside the map, the system
stops.

That is the bet in the box. Waymo and Mercedes pay for maps and lidar to be sure. Tesla bets that
cameras and a neural network can drive without an HD map. Lecture nine weighs the two.
-->

---
routeAlias: lidar-subtypes
---

## Subtypes: how the beam is steered

<div class="tight">

| Type | How the beam is steered | Notes | Example |
|---|---|---|---|
| mechanical spinning | the whole laser stack rotates | 360°, proven; bulky | Velodyne, robotaxi roofs |
| rotating mirror | fixed lasers, a spinning mirror | automotive grade, compact | Hesai AT128P, Valeo SCALA |
| MEMS mirror | a chip-size mirror tilts | small, few moving parts | Luminar (1550 nm) |
| flash | one pulse lights the whole view, a sensor array images it | no moving parts; < 100 m | Continental HFL |
| FMCW (coherent) | chirped laser, as in FMCW radar | range **and** speed in one shot | in development |

</div>

**905 or 1550 nm?** 905 nm: cheap silicon, mainstream. 1550 nm: more eye-safe power and range,
dearer detectors, worse in rain.

<!--
Lidars differ mainly in how they steer the beam. The table has one row per type.

The classic is mechanical spinning. The whole stack of lasers rotates, which gives three hundred
sixty degrees. It is proven, but bulky. That is the spinning bucket on robotaxi roofs, Velodyne for
example.

Rotating-mirror lidars keep the lasers fixed and spin a mirror. They are compact and built to
automotive standards. Examples are the Hesai AT128P on many Chinese cars, and Valeo's SCALA in the
Mercedes with DRIVE PILOT.

MEMS lidars steer with a tiny tilting mirror on a chip, so they have few moving parts. Luminar
builds them at fifteen hundred fifty nanometers.

Flash lidars send one wide pulse and image the whole scene at once with a sensor array. They have
no moving parts at all. But the eye-safe energy is spread over the whole view, so they reach less
than one hundred meters. Continental's HFL is one.

FMCW lidars chirp the laser like an FMCW radar. They measure range and speed together. They are
still in development.

At the bottom, the choice of wavelength. Nine hundred five nanometers uses cheap silicon detectors
and is the mainstream. At fifteen hundred fifty nanometers, the eye absorbs the light before it
reaches the retina. So the lidar may send more power and reach further. But its detectors are
expensive, and water absorbs it more, so it does worse in rain.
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
Left, good at. Geometry: range to a few centimeters, about plus or minus five, and fine angles in
three dimensions. So it sees the outline of a car, a pedestrian, the curb. It brings its own
light, so darkness and glare are no problem. And it separates objects that a radar blurs together.

Right, bad at. First, weather. Light scatters in fog, rain and snow. Daimler tested four lidars in
a fog chamber. Below forty meters of visibility, they saw less than twenty-five meters. Radar at
seventy-seven gigahertz barely notices fog: that is the core case for fusion. A pulsed lidar gives
no speed from one scan. Its window must be kept clean, or it is blind. It costs, though the price
is falling fast: RoboSense's average lidar price fell from about four thousand three hundred yuan
in twenty twenty-two to about fifteen hundred in late twenty twenty-five. And it has no color, so
it cannot read a sign or a traffic light.
-->

---
routeAlias: lidar-use
---

## Where it is used

| Car or system | Lidar |
|---|---|
| Waymo robotaxi (Level 4), 5th-generation Driver | one long-range 360° lidar on the roof, "> 300 m", and four perimeter lidars |
| Mercedes S-Class and EQS with DRIVE PILOT (Level 3) | one Valeo SCALA 2 in the grille, next to radar and a stereo camera |
| Many Chinese cars from about 2022 | a roof or windshield-top lidar for highway and city assistance |
| Tesla | none: cameras only |

<!--
Where lidar is used, row by row. Waymo's robotaxis drive with nobody at the wheel. Its
fifth-generation Driver carries a long-range three-hundred-sixty-degree lidar on the roof. Waymo
gives its range as over three hundred meters. Four short-range perimeter lidars sit around the
sides.

Mercedes' DRIVE PILOT was the first Level three system approved in Germany. It adds one Valeo SCALA
lidar in the grille to the car's radars and its stereo camera.

Many Chinese brands, from about twenty twenty-two, put a lidar on the roof or at the top of the
windshield, as prices fell. They use it for highway and city assistance.

And Tesla uses none: cameras only. Whether cameras alone are enough is Lecture nine's question.
-->
