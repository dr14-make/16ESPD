---
routeAlias: what-the-car-must-know
layout: section
---

###### Section 01

# What the car must know

The gap, the closing speed, the lane and what each object is; and the slice of the spectrum each
sensor uses to find out.

<!--
Section one. Before any sensor: what does the car need to know? To follow a car, it needs the
gap, and how fast that gap changes. To stay in lane, it needs to know where the lane is. To brake
in time, it needs to know what the object is: a car, a pedestrian or a plastic bag. And for each
of these, how sure it is.

No single sensor answers all of these questions. Each sensor works in its own slice of the
spectrum, and that slice decides what it can see.
-->

---
routeAlias: spectrum
class: big-figure
---

## Where each sensor works on the spectrum

<img src="/diagrams/01-spectrum.svg" alt="A logarithmic electromagnetic spectrum from 10 cm to 100 nm: microwaves, infrared, the narrow visible band and ultraviolet. Radar sits at 76–81 GHz, about 4 mm; thermal cameras at 8–14 µm in the far infrared; lidar at 1550 and 905 nm and the rain sensor's IR LED in the near infrared; the camera and the human eye in the visible band, 380–750 nm. Below, a separate strip for sound in air: human hearing from 20 Hz to 20 kHz, and the ultrasonic parking sensor at 43–60 kHz. A dashed marker on the wavelength axis puts that ultrasound at about 6–8 mm in air, next to radar, labeled acoustic, not EM."/>

<!--
The top axis is the electromagnetic spectrum. It runs from ten centimeters of wavelength on the
left to one hundred nanometers on the right. Both axes are logarithmic: every tick is a factor of
ten.

Start with the narrow rainbow band. That is all the human eye sees, three hundred eighty to seven
hundred fifty nanometers. The camera works there too, so the camera sees roughly what we see.

Left of it is the infrared. Near infrared lies just beyond red. Lidar works there, at nine hundred
five or fifteen hundred fifty nanometers, and so does the rain sensor's LED. Far infrared, eight to
fourteen micrometers, is heat. Every warm body glows there, and thermal night-vision cameras see
it.

Further left are the microwaves. Radar works at seventy-six to eighty-one gigahertz, a wavelength
of about four millimeters. That long wavelength is why radar passes through fog and rain that stop
light.

The bottom strip is different. It is sound, not light: a pressure wave in air. We hear up to twenty
kilohertz. Parking sensors use ultrasound, forty-three to sixty kilohertz, just above our hearing.

The dashed green box on the top axis shows where that ultrasound would sit by wavelength. Sound
travels at three hundred forty-three meters per second. At forty-three to sixty kilohertz, that
gives six to eight millimeters, right next to radar. Same size of wave, completely different
physics. Sound is not electromagnetic. It needs air to travel, and it is a million times slower
than light.

We take the sensors in this order, left to right on the slide: ultrasonic, radar, infrared, lidar,
camera.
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
Every sensor has a weather it hates. One rule explains most of it: compare the size of the
particle in the air with the wavelength of the sensor.

The rule is on the left, in three cases. First, the particle is much smaller than the wavelength.
Then the wave hardly notices it. That is Rayleigh scattering. It falls with the fourth power of
the wavelength: double the wavelength, and the scattering drops sixteen times. Second, the
particle is about as big as the wavelength. That is Mie scattering, and it is the strongest. The
particle rings with the wave and throws it in all directions. Third, the particle is much bigger.
Then it is simply an obstacle that casts a shadow. We call that geometric.

Now read the picture. The axis is size, from one hundred nanometers to one centimeter, every tick
a factor of ten. On top, where each sensor works. Below, how big the things in the air are. The
three bars at the bottom say, for each sensor, which case each particle size falls into.

Fog droplets are one to twenty micrometers. The camera and the lidar work at around one
micrometer. So for them fog is Mie and beyond: it scatters their light as hard as anything can.
That is why you cannot see through fog, and neither can a lidar. The radar's wave is four
millimeters long. A fog droplet is a few hundred times smaller than that. That is Rayleigh, and
radar sees through fog as if it were not there.

Rain and snow are a different story. A raindrop of a few millimeters is about the size of the
radar's wavelength. That is Mie. So heavy rain and snow do weaken the radar and add false echoes.
Worse is wet snow or ice packed on the radome, the cover in front of the antenna. Water absorbs at
seventy-seven gigahertz, and a layer of slush can blind the radar completely. Cars detect that,
switch adaptive cruise control off, and show a message.

Thermal cameras work at eight to fourteen micrometers, ten times longer than visible light. Haze
and smoke particles are below a micrometer, so for a thermal camera they are Rayleigh. That is why
a thermal camera sees through smoke and haze much better than a normal camera. Real fog still hurts
it, because its droplets are about as big as its wavelength.

The right column sums this up. And the caption below it is a trap to avoid. A camera that cannot
see into the low sun, or out of a dark tunnel into daylight, does not have a wavelength problem.
Nothing is scattering. The scene is simply brighter than the sensor's dynamic range, the span from
the darkest to the brightest it can capture at once. High-dynamic-range sensors fix that, not
another wavelength.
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
Now the same sensors on the car, seen from above, with the car facing right. The shaded areas are
rough fields of view, not to scale. The numbers on the picture match the table on the right.

Number one, the front radar, sits behind the badge in the grille. It looks far ahead in a narrow
beam. It drives adaptive cruise control and emergency braking.

Number two, four corner radars, look wide to the sides and the back. They watch the blind spot,
help with lane changes, and warn of cross traffic when you reverse out of a parking space.

Number three, a thermal camera in the grille. Some premium cars have one, for night vision.

Number four sits behind the windshield, next to the mirror. It is the front camera, for lanes,
signs and the automatic high beam. Right next to it is the rain and light sensor. It runs the
wipers and the headlamps.

Number five, lidar. A robotaxi carries it on the roof. A Level three car, like the Mercedes with
DRIVE PILOT, carries it in the grille.

Number six, the ultrasonic sensors: about twelve dots in the bumpers, for parking.

Number seven, the surround cameras: front, rear, and under both mirrors. Their images are stitched
into the top view on the screen when you park.

Number eight is inside: a camera that watches the driver's eyes.

A typical mid-range car today has the radar, the windshield camera, the rain sensor and the
ultrasonic sensors. The rest comes with more expensive cars or more automation.
-->
