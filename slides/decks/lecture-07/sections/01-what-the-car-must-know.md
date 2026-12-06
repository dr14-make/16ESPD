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

<img src="/diagrams/01-spectrum.svg" alt="A logarithmic electromagnetic spectrum from 10 cm to 100 nm: microwaves, infrared, the narrow visible band and ultraviolet. Radar sits at 76–81 GHz, about 4 mm; thermal cameras at 8–14 µm in the far infrared; lidar at 1550 and 905 nm and the rain sensor's IR LED in the near infrared; the camera and the human eye in the visible band, 380–750 nm. Below, a separate strip for sound in air: human hearing from 20 Hz to 20 kHz, and the ultrasonic parking sensor at 43–60 kHz. A dashed marker on the wavelength axis puts that ultrasound at about 6–8 mm in air, next to radar, labeled acoustic, not EM."/>

<!--
The top axis is the electromagnetic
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
just above our hearing. The dashed green box on the top axis is where that ultrasound would sit by
wavelength: at 343 meters per second, 43 to 60 kilohertz is 6 to 8 millimeters, right next to
radar. Same size of wave, completely different physics: it is a pressure wave in air, not
electromagnetic, so it needs air to travel and is a million times slower.

We take the sensors in this order, from left to right on the slide: ultrasonic, radar, infrared,
lidar, camera.
-->

---
routeAlias: scattering
---

## Why weather blinds some sensors and not others

<div class="diagram-wide">

<img src="/diagrams/01-scattering.svg" alt="One logarithmic size axis from 100 nm to 1 cm. Above it the sensors' wavelengths: camera 0.4–0.7 µm, lidar 905 and 1550 nm, thermal 8–14 µm, radar at 77 GHz, 3.9 mm. Below it the particles: haze and smoke under 1 µm, fog 1–20 µm, rain 0.5–5 mm, snow 1–10 mm and more. Three bars show, for each sensor, which particle sizes scatter its wave how: for camera and lidar, haze and fog are Mie, the strongest scattering, and rain and snow block geometrically; for thermal, haze passes (Rayleigh), fog is Mie; for radar, everything up to about 0.4 mm passes (Rayleigh) and rain and snow are Mie."/>

</div>

<div class="grid grid-cols-2 gap-8">
<div>

Compare the particle size *d* with the wavelength λ:

- *d* ≪ λ, **Rayleigh**: weak, falls as λ⁻⁴; the wave passes
- *d* ≈ λ, **Mie**: the strongest scattering
- *d* ≫ λ, **geometric**: the particle simply blocks

</div>
<div>

- **fog** stops camera and lidar; radar does not notice it
- **heavy rain and snow** degrade radar, and wet snow on the radome blinds it
- **thermal** sees through haze and smoke better than a camera

<div class="caption text-left">A camera blinded by low sun is a dynamic-range problem, not a wavelength one.</div>

</div>
</div>

<!--
Every sensor has a weather it hates, and one rule explains most of it: compare the size of the
particle in the air with the wavelength of the sensor.

If the particle is much smaller than the wavelength, the wave hardly notices it. That is Rayleigh
scattering, and it falls with the fourth power of the wavelength: double the wavelength and the
scattering drops sixteen times. If the particle is about as big as the wavelength, that is Mie
scattering, and it is the strongest: the particle rings with the wave and throws it in all
directions. If the particle is much bigger, it is just an obstacle in the way, a shadow:
geometric.

Now read the picture. The axis is size, from 100 nanometers to a centimeter, every tick a factor
of ten. On top, where each sensor works. Below, how big the things in the air are. And the three
bars at the bottom say, for each sensor, which regime each size of particle falls into.

Fog droplets are 1 to 20 micrometers. For the camera and the lidar, at around one micrometer,
that is Mie and beyond: fog scatters their light as hard as anything can. That is why you cannot
see through fog, and neither can a lidar. For the radar, with its 4 millimeter wave, a fog
droplet is a few hundred times smaller than the wavelength: Rayleigh, and radar sees through fog
as if it were not there.

Rain and snow are a different story. A raindrop of a few millimeters is now about the size of the
radar's wavelength: Mie. Heavy rain and snow do attenuate radar and add clutter. Worse is wet
snow or ice packed on the radome, the cover in front of the antenna: water absorbs at 77
gigahertz, and a layer of slush can blind the radar completely. Cars detect that and switch ACC
off with a message.

Thermal cameras, at 8 to 14 micrometers, are ten times longer than visible light. Haze and smoke
particles, below a micrometer, are Rayleigh for them, so a thermal camera sees through smoke and
haze much better than a normal camera. Real fog, with droplets about as big as its wavelength,
still hurts it.

One trap: a camera that cannot see into the low sun, or out of a dark tunnel into daylight, is
not a wavelength problem. Nothing is scattering. The scene is simply brighter than the sensor's
dynamic range, the span from the darkest to the brightest it can capture at once. That is fixed
with high-dynamic-range sensors, not with another wavelength.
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
