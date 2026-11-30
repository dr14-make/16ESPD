---
routeAlias: camera
layout: section
---

###### Section 06

# Camera

Visible light, as our eyes see it: the only sensor that reads meaning, and the one that has to
infer distance.

<!--
Section 06, the camera. It is the only sensor that sees what we see: lane paint, signs, brake
lights, what kind of object is in front. But it measures no distance. Distance has to be inferred,
and that is the camera's central weakness.
-->

---
routeAlias: camera-theory
---

## How it works

<div class="diagram-wide">

<img src="/diagrams/06-camera-flat-ground.svg" alt="Side view: a camera at height h above a flat road, the horizon as a dashed line at the camera's height. A ray to the bottom edge of a near car drops steeply below the horizon; a ray to a far car drops only a little. On flat ground, how far below the horizon a car's wheels sit tells its distance."/>

</div>

<div class="grid grid-cols-2 gap-8">
<div>

A lens projects the scene onto a chip of pixels: 8 megapixels over 120° in current front cameras.
Every pixel is a direction, not a distance. On a flat road the wheels of a car sit Δ*v* pixels below
the horizon:

$$d \approx \frac{f\,h}{\Delta v}$$

</div>
<div>

- a far car sits just below the horizon, so **one pixel is many meters**: the distance error grows
  with **d²** (7 cm at 10 m, 1.2 m at 40 m for a 1-pixel error)
- a pitching car moves the horizon, and the distance with it
- the scene can span a dark tunnel and the sun: chips cover 120–140 dB, a million to one

</div>
</div>

<!--
A camera's lens projects the scene onto a chip of pixels. A current front camera, like the one on
Mobileye's newest chips, has 8 megapixels over a 120-degree field of view, about 0.05 degrees per
pixel.

Each pixel tells a direction, not a distance. To get distance from one camera you need an
assumption. The simplest: the road is flat. The camera sits at height h. A car's wheels touch the
road, and on a flat road the farther the car, the closer its wheels sit to the horizon in the image.
That is the one formula: distance is about focal length in pixels times camera height, divided by
how many pixels below the horizon the wheels are. In build 02 you write this line, forward and
backward, into the camera block.

The formula explains the camera's big weakness, on the right. A far car sits just below the
horizon, so one pixel there spans many meters. Differentiate it and you get an error that grows
with the square of the distance: with a 1-pixel error, 7 centimeters at 10 meters, 1.2 meters at
40 meters, almost 5 meters at 80. When the car pitches under braking, the horizon moves and every
distance moves with it.

Last line: a camera must see into a dark tunnel and into low sun in the same frame. Automotive
chips cover 120 to 140 decibels of dynamic range, a million to one or more, by merging several
exposures. And they must catch LED traffic lights that flicker faster than the eye sees.
-->

---
routeAlias: camera-to-objects
---

## From raw data to objects

<div class="diagram-wide">

<img src="/diagrams/06-camera-chain.svg" alt="Block chain: image, 8 MP at 30 frames a second; lens correction, undistorted from the calibration; detector (YOLOX), a box, a class and a score per object; distance from the flat-ground row or the stereo shift; object list with class, distance and direction."/>

</div>

<div class="grid grid-cols-2 gap-8">
<div>

A **detector** is a neural network that draws a box around every car, cyclist and pedestrian in a
frame, with a **class** and a **score**: what the camera hands the tracker. YOLOX-nano runs about
16 ms a frame on a laptop CPU.

</div>
<div class="figure-slot">Figure slot <code>06-detector-boxes</code>: YOLOX boxes, classes and
scores on a dashcam still (detection notebook, #285).</div>
</div>

<!--
The camera's chain to objects. The raw data is the image, 8 megapixels, 30 times a second. Lens
correction removes the distortion of the lens, using the calibration of that camera. Then a
detector, a neural network, finds the objects: for each one a box in the image, a class such as
car, cyclist or pedestrian, and a score, how confident the network is. The box's bottom edge on the
road gives the distance through the flat-ground formula of the last slide, or a stereo camera gives
it from the shift between its two images. What leaves is an object list: class, distance and
direction.

We use YOLOX in the course, a small open detector that runs about 16 milliseconds a frame on a
laptop processor. Detection gets its own notebook; the figure slot will show it on a real dashcam
still. Scores flicker from frame to frame, and an object can be missed in one frame and found in the
next: one more job for the tracker.
-->

---
routeAlias: lane-detection
---

## Lane detection

<div class="diagram-wide">

<img src="/diagrams/06-lane-chain.svg" alt="Block chain: image of the road ahead in perspective; lens correction; bird's-eye view, the road warped to a top view; lane-line fit, a curve through the paint; lane at the look-ahead, lateral offset and heading."/>

</div>

The second job of the front camera: not objects but the **lane**. On flat ground the image can be
warped to a view from above, where lane lines are parallel again and a curve fits them.

<!--
The front camera's second chain finds the lane. Its raw data is the same image. After lens
correction the image is warped to a bird's-eye view: on a flat road every pixel below the horizon
belongs to one point on the road, so the image can be redrawn as seen from above. There the lane
lines, which converge in the camera image, are parallel again. A curve is fitted through the paint
of each line. At a chosen look-ahead distance ahead of the car, two numbers are read off: how far
the car is from the lane center, and at what angle it is heading against the lane.
-->

---
routeAlias: lane-offset-heading
---

## Two numbers for lane keeping

<div class="diagram-wide">

<img src="/diagrams/06-lane-bev.svg" alt="Three panels. The camera image of a lane in perspective, the lines converging; the same lane in bird's-eye view, the lines parallel; the fitted lane lines with the car between them, its lateral offset from the dashed lane center and its heading measured at a look-ahead line."/>

</div>

<div class="grid grid-cols-[1.4fr_1fr] gap-8 items-start">
<div>

- **lateral offset**: how far the car is from the lane center
- **heading**: the angle between the car and the lane, at the look-ahead

> Lecture 8's lane keeping steers on exactly these two numbers.

</div>
<div class="figure-slot">Figure slot <code>06-lane-fit</code>: a road image warped to a bird's-eye
view with the fitted lane lines (camera-geometry notebook, #283).</div>
</div>

<!--
The result of lane detection is just two numbers. The lateral offset: how far the car is from the
center of its lane. And the heading: the angle between the car's direction and the lane's, read at
the look-ahead distance.

Lecture 8's lane keeping takes exactly these two numbers and steers to bring both to zero. In that
lecture we treat them as an ideal sensor, with a one-slide recap of this chain.

The figure slot will hold a real road image warped to a bird's-eye view, from the camera notebook.
-->

---
routeAlias: camera-subtypes
---

## Subtypes

<div class="grid grid-cols-2 gap-8 items-start">
<div>

### Mono front camera

One camera behind the windshield; distance from flat ground, object size or learned depth. Most
cars (Mobileye).

### Stereo camera

Two cameras a baseline apart; distance from the shift between them. Mercedes, Subaru EyeSight.

</div>
<div>

### Surround fisheye

Four to six wide-angle cameras, undistorted and stitched into a top view for parking.

### In-cabin

The driver's face, lit by near-IR LEDs: eyes on the road, drowsiness.

</div>
</div>

<!--
Four kinds of camera on a car.

The mono front camera: one camera behind the windshield. Distance comes from assumptions, the flat
road from the last slide, or the known size of a car, or nowadays from a neural network that has
learned depth. Most cars use this, much of it from Mobileye.

The stereo camera: two cameras side by side, like two eyes. The same point appears shifted between
the two images, and the shift gives the distance by triangulation. Mercedes uses a 22 centimeter
baseline, measuring 2 to 50 meters. Subaru's EyeSight measures distance with stereo cameras only.
Its error also grows with the square of distance.

Surround cameras: four to six fisheye cameras, at the front, the rear and under the mirrors. Their
images are undistorted and stitched into the bird's-eye view you see on the screen when parking.

In-cabin: a camera that watches the driver, lit by near-infrared LEDs, from the infrared section.
-->

---
routeAlias: camera-pros-cons
---

## Advantages and disadvantages

<div class="grid grid-cols-2 gap-8 items-start">
<div>

### Good at

- **meaning**: lanes, signs, traffic lights, brake lights, what an object is
- the finest angular resolution on the car: 0.05° per pixel
- color, which nothing else sees
- cheap, small, mature

</div>
<div>

### Bad at

- **distance**: inferred, not measured; the error grows with d²
- **speed**: only from how the inferred distance changes
- **light**: night, low sun, glare, tunnel exits
- **weather**: rain, fog, snow, a dirty windshield
- a missed or flickering detection from one frame to the next

</div>
</div>

<!--
Good at: meaning. The camera is the only sensor that reads lane paint, signs, traffic lights and
brake lights, and that can say what an object is. It has the finest angular resolution on the car.
It sees color. And it is cheap.

Bad at: distance, inferred and worse with the square of the distance. Speed, which has to be
derived from changing distances. Light: at night, into low sun, out of a tunnel. Weather and a
dirty windshield. And detections flicker: a detector can find a car in one frame and miss it in the
next, which is one more reason for tracking.
-->

---
routeAlias: camera-use
---

## Where it is used

| System | What the camera does |
|---|---|
| Lane departure warning, lane keeping | lane detection: offset and heading in the lane |
| Traffic sign recognition, speed assist | reads speed limits |
| Emergency braking | the detector's object list confirms what the radar sees |
| Adaptive high beam | finds the lamps of oncoming and preceding cars at night; the matrix headlamp dims only the segments aimed at them |
| Surround view, parking | stitches four fisheye views into one top view |
| Tesla Autopilot / FSD | cameras only: no radar since 2021, no ultrasonic since 2022 |

<!--
Where cameras are used. Lane departure warning and lane keeping: lane detection, the offset and
heading from two slides ago.
Traffic sign recognition reads speed limits for the speed assistant.

Emergency braking: the detector's object list, from the chain earlier, confirms that what the radar
sees is a car or a pedestrian, so the car does not brake for a manhole cover.

Adaptive high beam: at night the camera finds the headlamps of oncoming cars and the tail lamps of
cars ahead, and a matrix LED headlamp switches off only the segments aimed at them, keeping high
beam everywhere else. Europe allowed it from 2006; the US only from 2022. The source deck showed
Mercedes' 2009 version that only shortened the beam's range.

Surround view stitches the fisheye cameras into one top view.

And Tesla: cameras only. Radar was removed in 2021, ultrasonic sensors in 2022. Lecture 9 measures
what that trade costs.
-->
