---
routeAlias: infrared
layout: section
---

###### Section 04

# Infrared

Light just beyond red: thermal night vision, and the small optical sensor on every windshield.

<!--
Section four, infrared. Two very different sensors live here. One is a night-vision camera that
sees the heat of a pedestrian three hundred meters ahead. The other is a tiny sensor behind the
windshield. It decides when to wipe and when to switch the headlamps on. We start with the physics
they share.
-->

---
routeAlias: infrared-theory
---

## How it works

<div class="diagram-wide">

<img src="/diagrams/04-ir-active-passive.svg" alt="Left, active near infrared: an IR lamp on the car lights a pedestrian with invisible light and a camera films the reflection, an ordinary-looking image, 150 to 200 m. Right, passive far infrared: nothing is sent; a thermal camera sees the heat the 37 °C body gives off, and people glow against a cool road, up to about 300 m."/>

</div>

Infrared is light our eyes do not see. **Near infrared**, just beyond red (≈ 0.8–1.6 µm, which includes the 905 and 1550 nm lidars), behaves like
light: it reflects, and needs a source. **Far infrared** (≈ 8–14 µm) is heat: every body emits it
by itself, the warmer, the more.

<!--
Infrared is light with a longer wavelength than red, so our eyes do not see it. It comes in two
very different flavors. The text under the picture names them.

Near infrared lies just beyond red, from about zero point eight to one point six micrometers. That
range includes the nine-hundred-five and fifteen-hundred-fifty nanometer lidars. Near infrared
behaves like ordinary light. It reflects off things, and you need a source to light the scene. A
silicon camera chip sees it, at least the shorter part of it.

Far infrared, about eight to fourteen micrometers, is heat radiation. You need no lamp. Every body
gives it off by itself, and the warmer the body, the more it gives off. A person at thirty-seven
degrees glows against a road at five degrees. Seeing it takes a special detector, a
microbolometer, not an ordinary camera chip.

The picture shows that difference as the two kinds of night vision. Left, active near infrared.
An infrared lamp on the car lights the pedestrian with light we cannot see. A camera films the
reflection, and the image looks ordinary. It reaches one hundred fifty to two hundred meters.

Right, passive far infrared. Nothing is sent. A thermal camera sees the heat that the body at
thirty-seven degrees gives off. People glow against the cool road, up to about three hundred
meters.
-->

---
routeAlias: infrared-to-objects
---

## From raw data to objects

<div class="diagram-wide">

<img src="/diagrams/04-thermal-chain.svg" alt="Block chain for thermal night vision: thermal image, a heat value per pixel; hot spots, regions warmer than the road; classifier, is it a pedestrian or animal shape; distance and path, from the flat-ground row and whether it is crossing the lane; warning, a highlight on the display and a chime."/>

</div>

Night vision does not just show a picture: it marks the pedestrian on the display and warns when
one is in or heading for the car's path.

<!--
The chain of a thermal night-vision system. The raw data is the thermal image: one heat value per
pixel.

Regions clearly warmer than the road are hot spots. They are people and animals, but also engines,
exhausts and street lamps. A classifier keeps those with the shape of a pedestrian or an animal.
Their distance comes from where they stand in the image. That is the same flat-ground geometry as
the camera's, which we meet in section six. Following them over a few frames shows whether they
are crossing into the car's path.

What leaves the chain is a warning. As the line under the chain says, night vision does not just
show a picture. It highlights the pedestrian on the display, and it sounds a chime when the car is
heading for them.
-->

---
routeAlias: infrared-subtypes
---

## Subtypes

<div class="grid grid-cols-2 gap-8 items-start">
<div>

### Active near IR

IR lamps near the headlights light the road; an ordinary camera chip films the reflection.

- sharp image that looks like a black-and-white photo
- about 150–200 m
- cheap: an ordinary camera chip plus IR lamps
- Mercedes S-Class, Lexus

</div>
<div>

### Passive far IR (thermal)

A thermal camera sees the heat people and animals give off. Nothing is sent.

- warm bodies stand out, even far beyond the headlights
- about 300 m (BMW); pedestrians beyond 400 m in some systems
- several times dearer: a microbolometer chip and germanium optics, cost falling with volume;
  a $2,000 option on the 2025 Cadillac Escalade
- BMW Night Vision, Cadillac Night Vision

</div>
</div>

<div class="caption text-left">Near IR ≈ 0.85 µm ≈ 3.5·10¹⁴ Hz; far IR (thermal) 8–14 µm. Escalade option price: GM
Authority, 2025. Aftermarket night-vision cameras: about $300 to over $1,000 (Kelley Blue Book, 2025).</div>

<!--
Night vision comes in the two flavors from the last slide.

Left, active near infrared. Lamps near the headlights light the road with infrared that other
drivers cannot see, and a camera films it. The image is sharp and looks like a black-and-white
photo. It reaches about one hundred fifty to two hundred meters. It is cheap: the camera chip is an
ordinary one, and the lamps are simple LEDs or filtered halogen lamps. Mercedes and Lexus used it.

Right, passive far infrared, the thermal camera. Nothing is sent. The camera sees heat, so a
pedestrian or a deer glows white against the cold background. It sees far beyond the reach of the
low beam: about three hundred meters in BMW's system, and pedestrians beyond four hundred meters in
some systems. It costs several times more than near infrared. The sensor is a microbolometer, a
grid of tiny heat-sensitive resistors. And glass blocks these wavelengths, so the lens is made of
germanium. Prices keep falling with volume, but it is still a premium option. On the twenty
twenty-five Cadillac Escalade, thermal night vision is a two-thousand-dollar option.

The caption puts numbers on the two bands. Near infrared at zero point eight five micrometers is
three point five times ten to the fourteen hertz. Far infrared, the thermal band, is eight to
fourteen micrometers. Aftermarket night-vision cameras cost from about three hundred dollars to
more than one thousand.

The same near-infrared trick is used inside the car. Driver-monitoring cameras light the driver's
face with near-infrared LEDs. So they work at night without dazzling the driver.
-->

---
routeAlias: rain-sensor
---

## Worked example: the rain and light sensor

<div class="diagram-wide">

<img src="/diagrams/04-rain-sensor.svg" alt="Left, dry glass: an IR LED shines up into the windshield at about 45°; at the glass-to-air surface the beam is totally reflected and returns to a photodiode. Right, wet glass: under a raindrop the glass-to-water surface needs 62.5° for total reflection, so at 45° part of the light escapes into the drop and the photodiode sees less."/>

</div>

The same photodiode, with the LED off, measures the daylight: that is the **light sensor** that
switches the headlamps on in a tunnel. The LED is pulsed, and the sensor listens only at its
pulse rate, so sunlight does not fool it.

<!--
The infrared sensor that almost every car has is the rain and light sensor. It is the small dark
patch behind the windshield, near the mirror. It works in the near infrared, and it is a nice
example of physics doing the measurement.

An infrared LED shines up into the windshield at about forty-five degrees.

Left, dry glass. The beam meets the outer surface, where glass meets air. A beam that hits such a
surface at more than a certain angle, the critical angle, cannot leave the glass. It is totally
reflected. For glass, with a refractive index of one point five, that angle is forty-one point
eight degrees. Forty-five is more than that, so all of the beam is reflected, and it returns to a
photodiode.

Right, a raindrop on the outside. Now the outer surface is glass to water. Water's refractive
index, one point three three, is close to glass. So the critical angle rises to sixty-two point
five degrees. At forty-five degrees, the beam is no longer totally reflected. Part of it escapes
into the drop, and the photodiode sees less. Less light means more rain, and the wiper speed
follows.

The text under the picture. With the LED off, the same photodiode measures the daylight. That makes
it the light sensor for the automatic headlamps, for example in a tunnel. And the LED is pulsed, at
around ten kilohertz in one patent. The electronics listen only at that rate, so bright sunlight
cannot fool the rain measurement.
-->

---
routeAlias: infrared-pros-cons
---

## Advantages and disadvantages

<div class="grid grid-cols-2 gap-8 items-start">
<div>

### Good at

- **thermal**: darkness does not matter; people and animals stand out by their heat, far beyond
  the low beam
- **active NIR**: a sharp image with an ordinary camera chip
- **rain sensor**: a few cents of optics measuring a physical effect directly

</div>
<div>

### Bad at

- **thermal**: low resolution, high cost; no color, so no signs or lane paint; glass blocks far
  IR, so the camera sits outside, in the grille
- **active NIR**: other cars' IR lamps and the sun can dazzle it
- neither measures distance or speed by itself

</div>
</div>

<!--
Left, good at. Thermal cameras do not care about darkness at all. They pick out people and animals
by their heat, far beyond the low beam. Active near infrared gives a sharp image from an ordinary
camera chip. And the rain sensor is a few cents of optics that measures a physical effect directly.

Right, bad at. Thermal cameras have low resolution and cost a lot. They see heat, not color, so
they cannot read signs or lane paint. And windshield glass blocks far infrared. So the thermal
camera cannot sit behind the windshield; it sits in the grille. Active near infrared can be
dazzled by other cars' infrared lamps and by the sun. And neither one measures distance or speed by
itself: they are cameras.
-->

---
routeAlias: infrared-use
---

## Where it is used

| System | Sensor |
|---|---|
| Night vision with pedestrian and animal warning | thermal camera (BMW) or active NIR (Mercedes, Lexus) |
| Automatic wipers | rain sensor, near-IR LED and photodiode |
| Automatic headlamps, tunnel detection | light sensor, the same photodiode |
| Driver monitoring: eyes on the road, drowsiness | in-cabin camera lit by near-IR LEDs |

<!--
Where you meet infrared in a car, row by row. Night vision, with a warning when a pedestrian or an
animal is in the dark ahead. BMW uses a thermal camera for it; Mercedes and Lexus use active near
infrared. Automatic wipers, from the rain sensor. Automatic headlamps and tunnel detection, from
the light sensor in the same housing. And driver monitoring: a camera that watches the driver's
eyes for attention and drowsiness. It is lit by near-infrared LEDs, so it works at night.
-->
