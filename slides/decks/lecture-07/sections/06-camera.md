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
routeAlias: camera-stereo
---

## Distance from two cameras: stereo

<div class="grid grid-cols-[1fr_1.1fr] gap-6 items-start">
<div>

<img src="/diagrams/06-stereo.svg" alt="Top view of two cameras side by side, a baseline B apart, each with its image plane a focal length f in front. A point a depth Z ahead projects to u_L on the left image and u_R on the right; the disparity is d = u_L minus u_R."/>

</div>
<div>

$$Z = \frac{f\,B}{d} \qquad \delta Z \approx \frac{Z^2}{f\,B}\,\delta d$$

*f* = 1100 px, *B* = 0.3 m, at 40 m: *d* = 8.25 px. One pixel of disparity error is **4.8 m**;
sub-pixel matching, 0.1–0.25 px, brings it to **0.5–1.2 m**.

Not better far away, but it needs **no flat road**, is **not fooled by pitch**, and ranges **any
object**, not only its wheels.

</div>
</div>

<div class="grid grid-cols-2 gap-6 text-sm">
<div>

**Hard parts:** finding the same point in both images (blank surfaces, repeated patterns,
glare), and a calibration that stays right to a fraction of a pixel.

</div>
<div>

**Depth cameras:** passive stereo; active stereo and structured light (RealSense, Kinect v1);
time of flight, in the cabin; monocular depth networks, an estimate, not a measurement.

</div>
</div>

<div class="caption text-left">In cars: Subaru EyeSight; Mercedes' stereo camera with 6D-Vision (S- and E-Class, 2013);
Autoliv, later Veoneer, stereo cameras. Szeliski, <em>Computer Vision: Algorithms and Applications</em>, stereo chapter.</div>

<!--
One camera sees directions, not distances. Two cameras side by side give distance back, the way
our two eyes do.

The picture, from above. Two cameras a baseline B apart, both looking forward. A point ahead lands
at u_L in the left image and u_R in the right one, measured from each image's center. The
difference is the disparity, d. A near point shifts a lot between the two images, a far point
hardly at all. Similar triangles give the one formula: depth is focal length times baseline,
divided by the disparity.

Now the error, the same way as for one camera: differentiate, and a disparity error delta d
becomes a depth error of Z squared over f B times delta d. Again it grows with the square of the
distance. Numbers: our camera's 1100-pixel focal length and a baseline of 30 centimeters. A car at
40 meters has a disparity of about eight and a quarter pixels. One pixel of matching error is then
almost five meters. Matching to a tenth or a quarter of a pixel, which good stereo matchers do,
brings it to half a meter to a meter and twenty.

Compare that with the flat-ground formula: one pixel of row error at 40 meters was 1.2 meters,
because there the camera's height, 1.22 meters, plays the part of the baseline, and it is four
times longer than 30 centimeters. So stereo is not automatically better far away. What it buys is
different: it needs no flat road, a pitching car does not move its distances, and it ranges any
object, a pole, a wall, a lost load, not just something whose wheels touch the road.

The hard parts, bottom left. Stereo has to find the same point in both images. On a blank wall, a
uniform truck side, a fence with repeated bars or in glare, that matching fails or finds the wrong
partner. And the two cameras must stay calibrated against each other to a fraction of a pixel
while the windshield heats up and the car shakes.

Bottom right, the family of depth cameras. Passive stereo is what we just did. Active stereo and
structured light project a pattern so that even a blank surface has texture to match: Intel's
RealSense, the first Kinect. Time-of-flight cameras time light pulses per pixel; in cars they sit
in the cabin, short range. And neural networks that guess depth from one image: useful, but an
estimate learned from data, not a measurement.

In production cars: Subaru's EyeSight has used two cameras beside the mirror for years. Mercedes
introduced a stereo camera with its 6D-Vision, tracking points in three dimensions and their
motion, in the 2013 S- and E-Class, and Autoliv, later Veoneer, built stereo cameras for Mercedes
too. The reference for the math is the stereo chapter of Szeliski's book, free online.
-->

---
routeAlias: camera-pinhole
---

## From a point to a pixel

<div class="diagram-wide">

<img src="/diagrams/06-projection-chain.svg" alt="A pipeline of five boxes: a world point X_w; the camera-frame point X_c by the pose, X_c = R X_w + t; normalized coordinates x = X_c over Z_c, y = Y_c over Z_c by the pinhole, where depth is lost, with a sketch of two points on one ray landing on one pixel; distorted coordinates by the lens, x_d = x times 1 plus k1 r squared plus k2 r to the fourth plus k3 r to the sixth, plus tangential terms, with a straight grid beside a barrel-distorted one; and the pixel by the intrinsics, u = f_x x_d plus c_x, v = f_y y_d plus c_y."/>

</div>

<div class="grid grid-cols-[1.25fr_1fr] gap-6 items-start">
<div>

$$s\begin{bmatrix}u\\v\\1\end{bmatrix} = K\,[R\,|\,t]\begin{bmatrix}X\\Y\\Z\\1\end{bmatrix},\quad K = \begin{bmatrix}f_x & s_k & c_x\\0 & f_y & c_y\\0&0&1\end{bmatrix},\quad s = Z_c$$

(without the lens step). On a flat road (*Z* = 0) *K*[*R*|*t*] collapses to a 3×3 homography
*H* = *K*[*r*₁ *r*₂ *t*]; inverting it gives the <Link to="camera-bird-eye">bird's-eye view</Link>.

</div>
<div class="diagram-short">

<img src="/figures/06-camera-view.svg" alt="A synthetic road seen by a level camera 1.22 m above it with a 1100-pixel focal length on a 1280 by 720 image: sky above a dashed horizon line through the middle row, two lane lines meeting at the horizon, a checkerboard on the road ahead. A point on the right lane line 20 m ahead lands 67 pixels below the horizon."/>

</div>
</div>

<div class="caption text-left">Where K, the lens coefficients and [R|t] come from: <Link to="camera-pose">mounting pose and calibration</Link>.</div>

<!--
How a camera turns a point into a pixel, in four steps, one formula per arrow.

First, the pose, the extrinsics. The point is given in the world, here the car's frame: x forward,
y left, z up. X_c equals R X_w plus t says where that point is as seen from the camera, given how
the camera is mounted: its rotation R and its position. In the camera's own frame x points right in
the image, y down, z forward along the optical axis.

Second, the pinhole. Every ray passes through one point, so the image is the scene divided by the
depth: x is X over Z, y is Y over Z. This is where depth is lost. Every point on one ray, near or
far, divides down to the same x and y: the sketch shows two points on one ray landing on one pixel.
That is the earlier slide's "every pixel is a direction", and the reason the stereo slide needs a
second camera.

Third, the lens. A real lens bends straight lines, most at the edges: x_d is x times one plus k1 r
squared plus k2 r to the fourth plus k3 r to the sixth, where r is the distance from the image
center, plus two tangential terms, p1 and p2, for a lens that sits slightly tilted. It is a
function, not a matrix. Very wide fisheye lenses, like the surround-view cameras, use their own
model. The sketch: a straight grid, and the same grid through a barrel-distorting lens.

Fourth, the intrinsics, the camera matrix K. Multiply by the focal length in pixels, f_x and f_y,
and add the principal point, c_x and c_y, the pixel where the optical axis hits the chip. The skew
term s_k in K is effectively zero for every modern chip, so the arrow leaves it out. Our Dyad camera has square pixels, f_x equals f_y equals 1100,
and no distortion.

At the bottom left, the whole chain in one line, leaving out the lens: the pixel, scaled by the
depth, is K times R t times the world point. And one consequence for later: for points on a flat
road, Z is zero, so the third column of R drops out, and K R t becomes a plain 3-by-3 matrix, a
homography. Inverting it maps the image back onto the road: that is the bird's-eye view in the
lane-detection part.

The figure on the right is that chain applied to the notebook's synthetic road, seen by exactly
our camera, 1.22 meters up and level. The red point is on the right lane line 20 meters ahead. It
sits 67 pixels below the horizon: 1100 times 1.22 divided by 20, the flat-ground formula of the
first slide, now as a consequence of the projection.

Where K, the lens coefficients and the pose come from is the next slide.
-->

---
routeAlias: camera-pose
---

## Mounting pose and calibration

<div class="grid grid-cols-2 gap-8 items-start">
<div>

<img src="/diagrams/06-camera-pitch.svg" alt="Side view, heights exaggerated: a camera at height h on a car, the horizon as a dashed line at camera height, the optical axis pitched down with dashed lines one degree above and below it, and a ray to the wheels of a car 40 m ahead. One degree of pitch moves the horizon 19 pixels, so the 40 m car reads 25 m or 94 m."/>

### Mounting pose (extrinsics)

- **height**, **pitch**, **yaw**: measured for every car at the end of the line, then tracked
  while driving
- **1° of pitch = 19 px** at *f* = 1100 px: a car at 40 m reads **25 m or 94 m**

</div>
<div>

<img src="/figures/06-calibration.svg" alt="Left: a 1280 by 720 image holding the corners of one checkerboard photographed in four poses, each pose in its own color; every detected corner, a dot, has a black cross on it, the corner reprojected by the fitted calibration. Right: one corner zoomed to plus or minus one pixel: the dot and the cross sit a third of a pixel apart."/>

### Intrinsics from a checkerboard

- photograph a board of known squares in 10–20 poses; find every corner to a fraction of a pixel
- solve for *f*, the principal point, the lens distortion and each board pose so the corners
  reproject onto what was seen: here 0.33 px RMS

</div>
</div>

<!--
The two halves of calibration, now with pictures.

On the left, the mounting pose, the extrinsics: where the camera sits and where it looks, relative
to the car. For a front camera three numbers matter: height, pitch and yaw. At the end of the
assembly line every car is parked in front of targets at known positions and the camera measures
its own pose against them. While driving, it keeps tracking the pose, for instance from where the
lane lines meet.

The sketch shows why pitch matters most. The camera sits at height h, its axis pitched down a
little; the horizon is the dashed line at the camera's height. The dashed lines around the axis
are one degree of pitch either way, drawn much larger than one degree. The horizon row is c_y
minus f times the tangent of the pitch, so with our 1100-pixel focal length one degree of pitch is
19 pixels. Feed that through the flat-ground formula: a car at 40 meters sits about 34 pixels below
the horizon. Take 19 away and it reads 94 meters; add 19 and it reads 25. Which way depends on
whether the nose comes up or dips under braking. That is why the camera's pitch is estimated
continuously.

On the right, the intrinsics. They belong to the camera and lens, not to the car, so they are
calibrated once, with a checkerboard. Its corners are easy to find exactly, and their positions on
the board are known, so one photo gives many point pairs. The figure is a calibration run in the
notebook code on synthetic photos: one board seen in four poses by a camera with a barrel-distorting
lens, the corners found with a quarter of a pixel of noise. The dots are the corners found; the
black crosses are where the fitted camera model puts them. Zoomed in on the right, one corner: the
dot and the cross a third of a pixel apart. That is the least-squares problem behind Zhang's method
and OpenCV's calibrateCamera: the focal length, the principal point, the distortion coefficients
and every board pose, chosen together so that the known corners reproject onto what was seen.

One honest detail from this run: with only four photos the residual is small, a third of a pixel,
but the focal length comes out at 1089 instead of 1100, one percent off. The fit can trade focal
length against board distance when the boards are not tilted enough. That is why the recipe says
ten to twenty photos, tilted and turned. Lens distortion is then removed from every image before
anything else runs, the lens correction box in the chains that follow.

What one pixel of row error costs in meters is the next slide.
-->

---
routeAlias: camera-depth-error
---

## One pixel, many meters

<div class="grid grid-cols-[1.6fr_1fr] gap-8 items-center">
<div>

<img src="/figures/06-depth-error.svg" alt="The range error caused by one pixel of row error against distance, for f = 1100 px and h = 1.22 m: a parabola from zero, 7 cm at 10 m, 1.2 m at 40 m, 4.8 m at 80 m."/>

</div>
<div>

$$\sigma_d = \frac{d^2}{f\,h}\,\sigma_v$$

Twice the distance, four times the error: the camera's range is good near and poor far.

</div>
</div>

<!--
The error of the flat-ground range, drawn for the Dyad camera: 1100 pixels, 1.22 meters.

The derivation: the range is d = f h over delta v. Differentiate with respect to delta v: the
derivative is minus f h over delta v squared, and replacing delta v by f h over d gives minus d
squared over f h. So a row error of sigma_v pixels becomes a range error of d squared over f h
times sigma_v. Seven centimeters at 10 meters, 1.2 meters at 40, almost 5 meters at 80.

Two ways out: more pixels, a longer focal length, or a camera mounted higher; or a second sensor
for range, which is the fusion in the tracking section. The Dyad camera block adds exactly this
error, one pixel of noise on the row, and step 2 of the build plots it against the radar's.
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
<div>

<img src="/figures/06-detector-boxes.jpg" alt="The right part of a dashcam still on a Florida interstate: a rest-area sign, trees, the road curving right. YOLOX-nano draws three boxes: a flatbed trailer in the right lane labeled truck 0.24, and two distant cars ahead of it at 0.21 and 0.14."/>

</div>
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
laptop processor. On the right is its output on a real dashcam still, from the detection
notebook: the trailer in the right lane is a truck, but only at 0.24, and the parked cars on the
far left are not found at all. The next two slides say where such a detector comes from and what
exactly it hands on.
-->

---
routeAlias: detection-features
---

## From hand-made features to learned ones

<div class="grid grid-cols-2 gap-8 items-start">
<div>

### Hand-crafted (2000s)

- slide a window over the image, at every position and scale
- describe each window by a feature a person designed: **Haar** edges (Viola–Jones, 2001),
  **HOG** gradient histograms (Dalal–Triggs, 2005, pedestrians)
- a linear classifier says object or not
- breaks on poses, light and objects the designer did not foresee

</div>
<div>

### CNN detectors (2012 on)

- a convolutional network **learns** its features from labeled images
- one-stage detectors (YOLO 2016, YOLOX 2021) look **once**: every cell of a grid predicts a
  box, how likely it holds an object, and the class
- YOLOX-nano: 3549 cells, 85 numbers each, one pass

</div>
</div>

Both end the same way: many overlapping candidates per object, and **non-maximum suppression**
keeps the best of each.

<!--
How do you find a car in an image? Until about 2012, by hand-made features. Slide a window over the
image, at every position and at every scale, and ask for each window: is this a car? To answer, a
person designed a feature. Viola and Jones in 2001 found faces with simple light-dark edge
patterns. Dalal and Triggs in 2005 found pedestrians with histograms of gradient directions, HOG.
A linear classifier, trained on examples, then decides. This was the era of the first driver
assistance cameras. It works, but only for what the designer foresaw: an unusual pose, low sun or
a trailer seen from behind, and the feature no longer fits.

Since 2012 the features are learned. A convolutional network is trained on hundreds of thousands
of labeled images and finds its own features, layer by layer. One-stage detectors like YOLO, "you
only look once", from 2016, and YOLOX from 2021, which we use, do not slide a window at all. They
lay grids over the image, 52 by 52, 26 by 26 and 13 by 13 cells for YOLOX-nano, 3549 cells in all.
Every cell predicts 85 numbers: four for a box, one for how likely it holds an object, and 80 class
probabilities. The score is objectness times class probability. One pass of the network gives all
of them at once.

Both approaches produce many overlapping candidates around every object. Non-maximum suppression
keeps the highest-scoring box and drops every box of the same class that overlaps it by more than
about half. Ten lines of code, in the notebook's detector.
-->

---
routeAlias: detector-to-tracker
---

## What the detector hands the tracker

<div class="grid grid-cols-[1fr_1.2fr] gap-8 items-start">
<div>

Per frame, at 30 Hz, a list:

| class | score | box (px) |
|---|---|---|
| truck | 0.24 | 987–1170 × 499–616 |
| car | 0.21 | 928–983 × 513–542 |
| car | 0.14 | 908–945 × 518–543 |

YOLOX-nano on the still on the last slides, at a threshold of 0.1.

</div>
<div>

- **no distance**: the box's bottom edge and the flat-ground formula give it
- **no identity**: this frame's truck and the next frame's are two unrelated rows
- **scores jump**: a threshold of 0.25 deletes the truck
- **misses**: the parked cars on the left are not in the list

> Turning these rows into objects that persist is the tracker's job: section 07.

</div>
</div>

<!--
This is everything a detector delivers, every frame: a list of rows, each a class, a score and a
box in pixels. Here are the three rows YOLOX-nano gives for our still.

Look at what is missing. There is no distance; the camera chain adds it from the box's bottom
edge, with the flat-ground formula from the start of this section. There is no identity: the
detector forgets everything between frames, so the truck in this frame and the truck in the next
are two rows that nobody has linked. The scores are low and they jump: a truck at 0.24 disappears
if you set the threshold at 0.25, and in a video the same truck goes above and below such a line
from frame to frame. And objects are simply missed: the parked cars on the left.

So the detector's list is a measurement, not a picture of the world. Linking the rows over time,
smoothing their positions and riding through the missed frames is the tracker's job, in the
tracking section. The detection notebook has a frame slider and a per-frame score plot, ready for a
recorded sequence.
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
routeAlias: camera-bird-eye
---

## The road from above

<div class="diagram-wide">

<img src="/figures/06-bird-eye.svg" alt="Left: the synthetic road through the level front camera, lane lines meeting at the horizon, a checkerboard in perspective. Right: the same image mapped onto a metric grid of the road from 4 to 34 m ahead and 6 m to each side: the lane lines are straight, parallel and 3.5 m apart, and the checkerboard's squares are square."/>

</div>

Each cell of a grid on the road goes through the <Link to="camera-pinhole">projection chain</Link>,
which on a flat road is one homography, and takes the pixel it lands on: lanes come out parallel
and **metric**. Only what lies flat: cars and poles are smeared away from the camera. And only with
the right pose: half a degree of pitch and the lane narrows from 3.3 m at 10 m to 2.9 m at 30 m.

<div class="caption text-left">Learned multi-camera bird's-eye views (Lift-Splat-Shoot, BEVFormer) lift every camera's features into
one top-view grid, a common frame for fusing cameras with radar and lidar.</div>

<!--
How the bird's-eye view is made: inverse perspective mapping. Lay a grid on the road, here 4 to 34
meters ahead, 6 meters to each side, 20 cells per meter. For each cell, take its center, a point on
the road, and project it into the image with the camera chain of the earlier slides. Read the pixel
there. Because the road is assumed flat, that is one fixed 3-by-3 matrix, a homography, computed
once per camera pose.

On the right the lane lines are parallel and 3.5 meters apart, and the checkerboard's squares are
square: distances can be measured in meters, which is what lets the lane fit report an offset in
meters.

Two limits. Only what lies flat on the road maps correctly: a car or a pedestrian is smeared away
from the camera. And the map is only as good as the pose: if the pitch it assumes is off by half a
degree, the lane narrows from 3.3 meters at 10 meters to 2.9 at 30. The notebook has a slider for
exactly that error.

Surround view, in the subtypes, is four of these maps, one per camera, blended into one picture.

The caption is where research has gone. Instead of warping pixels with a flat-road homography,
networks such as Lift-Splat-Shoot and BEVFormer learn to lift each camera's features into one
top-view grid around the car, with height and depth estimated rather than assumed. That grid is
then the common frame where camera, radar and lidar are fused.
-->

---
routeAlias: lane-offset-heading
---

## Two numbers for lane keeping

<div class="diagram-band">

<img src="/diagrams/06-lane-bev.svg" alt="Three panels. The camera image of a lane in perspective, the lines converging; the same lane in bird's-eye view, the lines parallel; the fitted lane lines with the car between them, its lateral offset from the dashed lane center and its heading measured at a look-ahead line."/>

</div>

<div class="grid grid-cols-[1fr_1.3fr] gap-8 items-start">
<div>

- **lateral offset**: how far the car is from the lane center, + to the left
- **heading**: the angle between the car and the lane, + turned left

> Lecture 8's lane keeping steers on exactly these two numbers.

</div>
<img src="/figures/06-lane-fit.svg" alt="The synthetic road warped to a bird's-eye view, the car on the left heading right, 0.4 m left of the lane center and turned 2 degrees left. Two fitted lane lines and the dashed lane center run down to the right, away from the car's dotted axis. At the 15 m look-ahead line the car's axis is 0.92 m left of the lane center; the heading reads 2.0 degrees."/>
</div>

<!--
The result of lane detection is just two numbers. The lateral offset: how far the car is from the
center of its lane. And the heading: the angle between the car's direction and the lane's, read at
the look-ahead distance.

Lecture 8's lane keeping takes exactly these two numbers and steers to bring both to zero. In that
lecture we treat them as an ideal sensor, with a one-slide recap of this chain.

The figure is the lane-detection notebook. The car sits 0.4 meters left of the lane center and is
turned 2 degrees to the left. The road image is warped to the bird's-eye view, the paint is picked
out as cells brighter than the road on both sides, and a curve is fitted through each line; the
dashed line is the lane center, midway between them. At 15 meters ahead the car's axis, dotted,
is 0.92 meters left of the lane center: the car's own 0.4 meters plus what 2 degrees of heading
add over 15 meters. The heading reads 2.0 degrees. Both are positive because the car is to the
left and points to the left, the ISO sign convention, so lane keeping steers right to bring both
back to zero. On this road the fit is within about a centimeter and a tenth of a degree.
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
routeAlias: camera-surround-view
---

## Surround view: four maps, one picture

<div class="diagram-wide">

<img src="/figures/06-surround-view.svg" alt="Left: the four camera images of a synthetic road around a car, front, rear, left and right, a checkerboard mat at each of the car's corners. Middle: the four images mapped onto one grid of the road and blended, the car in blue in the middle, lane lines straight past it, the four mats square, seam error 0.039. Right: the same stitch with the left mirror camera pitched 2° off its calibration: both left mats are torn and doubled where the left view meets the front and rear views, seam error 0.211."/>

</div>

Each camera's image is mapped onto **one** grid around the car and blended where views overlap.
The stitch trusts the calibrated poses: 2° of pitch on one camera and the seam tears.
Real surround cameras are fisheyes: their distortion is corrected first.

<!--
The top view on the parking screen is not taken from above. Four wide-angle cameras take it: in
the grille, on the tailgate, under each mirror. Each image goes through the bird's-eye map from
earlier, but all four onto one grid of the road around the car. Where two cameras see the same
patch of road, at the corners of the car, their maps are blended, each weighted by how far that
patch is from the edge of its image.

On the left the four images of a synthetic road, with a calibration mat at each corner, exactly
where the views overlap. In the middle the stitch: the mats are square, the lane lines run
straight past the car, and the seam error, how much two cameras disagree over the road they both
see, is 0.04 on a brightness scale of 0 to 1, only blur.

On the right the left mirror camera is pitched 2 degrees down, a knocked mirror. The stitch still
assumes the calibrated pose, so the left camera's road lands in the wrong place: both left mats are
torn, and the seam error is five times larger. That is why the factory calibrates the rig on mats
like these, and why a replaced mirror needs recalibration.

Real surround cameras are fisheyes of about 190 degrees. Their images are first undistorted to this
pinhole model, and then everything here applies unchanged. The notebook has a pitch slider per
camera.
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
beam everywhere else. The US allowed it only from 2022. Mercedes' first version, in 2009, only
shortened the beam's range.

Surround view stitches the fisheye cameras into one top view.

And Tesla: cameras only. Radar was removed in 2021, ultrasonic sensors in 2022. Lecture 9 measures
what that trade costs.
-->
