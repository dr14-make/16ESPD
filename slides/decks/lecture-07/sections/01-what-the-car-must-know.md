---
routeAlias: what-the-car-must-know
layout: section
---

###### Section 01

# What the car must know

The gap, the closing speed, the lane and what each object is; and the slice of the spectrum each
sensor uses to find out.

<!--
Section 01. Before any sensor: what does the car need to know? For following a car: how far away
it is, and how fast that gap changes. For staying in lane: where the lane is. For braking in time:
what the object is, a car, a pedestrian, a plastic bag. And how sure it is of each.

No single sensor answers all of these. Each one works in its own slice of the spectrum, and that
slice decides what it can see.
-->

---
routeAlias: spectrum
class: big-figure
---

## Where each sensor works on the spectrum

<img src="/diagrams/01-spectrum.svg" alt="A logarithmic electromagnetic spectrum from 10 cm to 100 nm: microwaves, infrared, the narrow visible band and ultraviolet. Radar sits at 76–81 GHz, about 4 mm; thermal cameras at 8–14 µm in the far infrared; lidar at 1550 and 905 nm and the rain sensor's IR LED in the near infrared; the camera and the human eye in the visible band, 380–750 nm. Below, a separate strip for sound in air: human hearing from 20 Hz to 20 kHz, and the ultrasonic parking sensor at 43–60 kHz."/>

<!--
This is the source deck's spectrum slide, redrawn for the car. The top axis is the electromagnetic
spectrum, from 10 centimeters wavelength on the left to 100 nanometers on the right. Both axes are
logarithmic: every tick is a factor of ten.

The human eye sees only the narrow rainbow band, 380 to 750 nanometers. That is where the camera
works too, so the camera sees roughly what we see.

Left of it, the infrared. Near infrared, just beyond red, is where lidar works, at 905 or 1550
nanometers, and where the rain sensor's LED shines. Far infrared, 8 to 14 micrometers, is heat:
every warm body glows there, and thermal night-vision cameras see it.

Further left, the microwaves. Radar works at 76 to 81 gigahertz, a wavelength of about 4
millimeters. That long wavelength is why radar passes through fog and rain that stop light.

The bottom strip is different: sound, not light. It is a pressure wave in air, a million times
slower than light. We hear up to 20 kilohertz. Parking sensors use ultrasound, 43 to 60 kilohertz,
just above our hearing.

We take the sensors in this order, from left to right on the slide: ultrasonic, radar, infrared,
lidar, camera.
-->

---
routeAlias: sensors-on-the-car
---

## Where they sit on the car

<div class="grid grid-cols-[1.25fr_1fr] gap-6 items-start">
<div>

<img src="/diagrams/01-car-sensors.svg" alt="Top view of a car facing right with rough fields of view: a narrow long-range radar beam forward from the grille, four wide corner radar fans, a narrow thermal camera beam, a wide windshield camera fan, ultrasonic dots in both bumpers with short near fields, camera pods under the mirrors, a dashed 360° ring for a roof lidar, and an in-cabin camera. Numbered badges 1 to 8 match the table."/>

</div>
<div class="tight">

| # | Sensor | For |
|---|---|---|
| 1 | front radar, grille | ACC, emergency braking |
| 2 | corner radars ×4 | blind spot, cross traffic |
| 3 | thermal camera, grille | night vision |
| 4 | windshield camera, rain/light sensor | lanes, signs, high beam; wipers, headlamps |
| 5 | lidar, roof or grille | robotaxis, Level 3 |
| 6 | ultrasonic ×12, bumpers | parking |
| 7 | surround cameras ×4 | 360° view |
| 8 | in-cabin camera | driver monitoring |

</div>
</div>

<!--
Now the same sensors on the car, seen from above, the car facing right. The shaded areas are rough
fields of view, not to scale.

Number 1, the front radar, sits behind the badge in the grille. It looks far ahead in a narrow beam
and drives adaptive cruise control and emergency braking.

Number 2, four corner radars, look wide to the sides and the back: blind spot, lane change, cross
traffic when you reverse out of a parking space.

Number 3, a thermal camera in the grille, in some premium cars for night vision.

Number 4, behind the windshield next to the mirror: the front camera, for lanes, signs and the
automatic high beam, and right next to it the rain and light sensor that runs the wipers and the
headlamps.

Number 5, lidar: on the roof of a robotaxi, or in the grille of a Level 3 car like the Mercedes
with DRIVE PILOT.

Number 6, the ultrasonic sensors, about twelve dots in the bumpers, for parking.

Number 7, surround cameras: front, rear and under both mirrors, stitched into the top view on the
screen when you park.

Number 8, inside: a camera that watches the driver's eyes.

A typical mid-range car today has the radar, the windshield camera, the rain sensor and the
ultrasonic sensors. The rest comes with more expensive cars or higher automation.
-->
