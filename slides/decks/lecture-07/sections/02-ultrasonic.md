---
routeAlias: ultrasonic
layout: section
---

###### Section 02

# Ultrasonic

Sound echoes from the bumper: the cheapest range sensor on the car, for the last few meters.

<!--
Section two, ultrasonic sensors. They are the little round dots in the bumpers. They are the reason
your car beeps faster and faster as you reverse towards a wall. They are the cheapest range sensor
on the car, and they cover the last few meters.
-->

---
routeAlias: ultrasonic-theory
---

## How it works

<div class="diagram-wide">

<img src="/diagrams/02-ultrasonic-echo.svg" alt="A sensor in the rear bumper sends a burst of 43 to 60 kHz sound towards a post; the echo comes back. At 2 m the round trip takes 12 ms at 343 m/s."/>

</div>

<div class="grid grid-cols-2 gap-8">
<div>

A piezo membrane rings briefly, then listens. The time until the echo returns gives the distance:

$$R = \frac{a\,t}{2}$$

*a*: the speed of sound, 343 m/s at 20 °C. The factor 2: there and back.

</div>
<div>

- The speed of sound changes with temperature: 319 m/s at −20 °C. A sensor calibrated at 20 °C
  reads 7 % long in winter, so it reads the car's outside temperature.
- Sound is slow: a 5 m round trip takes 29 ms, so one sensor gives at most about 30 samples a
  second.

</div>
</div>

<!--
The picture first. The sensor is a small piezo membrane: a speaker and a microphone in one. It
rings for a moment at forty-three to sixty kilohertz, too high for us to hear. Then it listens. The
sound bounces off the post and comes back.

On the left, the one formula. The range is the speed of sound, a, times the time, divided by two.
We divide by two because the sound goes there and back. At two meters the round trip takes twelve
milliseconds.

The formula explains the two points on the right. First, the speed of sound depends on the
temperature. It is three hundred forty-three meters per second at twenty degrees, and three
hundred nineteen at minus twenty. A sensor that assumed summer would read seven percent long in
winter: seven centimeters at one meter. So the parking ECU, the small computer that runs the
parking system, reads the outside temperature from the CAN bus and corrects for it. You met the
CAN bus in Lecture six.

Second, sound is slow. A five-meter round trip takes twenty-nine milliseconds. So one sensor gives
at most about thirty samples a second. A sample is one reading from a sensor. Thirty a second is
fine at parking speed, and useless at road speed.
-->

---
routeAlias: ultrasonic-to-objects
---

## From raw data to objects

<div class="diagram-wide">

<img src="/diagrams/02-ultrasonic-chain.svg" alt="Block chain: echo signal, the microphone voltage after each burst; threshold, the time of the first echo above the noise; distances, from the sensor's own echo and its neighbors' cross-echoes; trilateration, where the circles of two sensors cross; nearest obstacle, position and distance, to the beeper and the display."/>

</div>

The sensor itself delivers only a time; the parking ECU turns the times of several sensors into an
obstacle and a distance to show.

<!--
From here on, every sensor gets a slide on its processing chain: how the raw signal becomes an
object the car can use. The colors are the same on every chain. Orange is raw data, blue is
processing, and green is what leaves the chain.

For ultrasonic, the chain is short. The raw signal is the microphone voltage after each burst. A
threshold above the noise finds the first echo and its time. The time gives a distance. Each
sensor hears its own echo. Its neighbors hear the same burst too, reflected: that is the
cross-echo. From several distances, the ECU works out where the obstacle is. It passes the nearest
one to the beeper and the display.

The line under the chain says it in one sentence: the sensor itself only delivers a time. The
parking ECU does the rest.
-->

---
routeAlias: ultrasonic-trilateration
---

## Where is the obstacle? Two circles

<div class="diagram-wide">

<img src="/diagrams/02-cross-echo.svg" alt="Two sensors A and B in a front bumper. A's distance is a circle around A, B's distance a circle around B; the circles cross at the post. B also hears A's burst, the cross-echo, as a third check."/>

</div>

<!--
One sensor gives one distance. That distance is a circle around the sensor: the post could be
anywhere on it. A second sensor gives a second circle, and the two circles cross at the post. That
is trilateration. The cross-echo, B hearing the burst that A sent, gives a third distance. It
checks the first two. That is why parking sensors come in rows of four to six. One sensor alone
can only say how far, not where.

The cross-echo is used on purpose. A's own echo gives the path from A to the post and back. The
cross-echo gives the path from A to the post to B. Together they fix where the post is sideways,
not just how far. The ECU fires the sensors in a pattern that collects both.

But the same effect is also the main source of ghosts. A ghost is an obstacle the sensor reports
that is not there. Every sensor in the row sends at the same forty-three to sixty kilohertz. So
from the sound alone, a sensor cannot tell its own ping from a neighbor's. If it takes a
neighbor's ping for its own, it times the wrong path and reports a ghost.

Cars handle that in four ways, usually together. One, time multiplexing: only one sensor sends at
a time, and the others listen. Two, coded pulses: each sensor sends its own pattern, or a short
chirp, and the receiver compares every echo with its own code, so a foreign ping does not match.
Driver chips like TI's PGA460 or the Elmos parts do this. Three, frequency separation: neighbors
use slightly different frequencies, and each receiver filters out the others. Four, plausibility
over time: an obstacle that appears in one cycle and is gone in the next, or jumps around, is
dropped.

The same tricks protect against sound that is not ours at all. That includes the parking sensors
of the car next to us. It also includes the hiss of a truck's or a bus's air brakes, which is loud
right in the ultrasonic band.
-->

---
routeAlias: ultrasonic-subtypes
---

## Subtypes

<div class="grid grid-cols-2 gap-8 items-start">
<div>

### Parking sensors

4 to 6 per bumper, front and rear; neighbors listen to each other's bursts. Bosch generation 6:
43–60 kHz, 15 cm up to 2.5–5.5 m.

</div>
<div>

### Side sensors: park assist

At the bumper corners: measure the gap between parked cars while driving past, so the car can tell
whether a space fits and steer into it.

</div>
</div>

<!--
Two kinds of use, with the same sensor.

Left, parking sensors: four to six in each bumper, front and rear. Each one measures the echo of
its own burst. Its neighbors listen to that burst too. From the two distances, the ECU works out
where the obstacle is, not just how far. Bosch's sixth generation runs at forty-three to sixty
kilohertz. It measures from fifteen centimeters up to between two and a half and five and a half
meters, depending on the variant.

Right, side sensors at the corners of the bumpers. While you drive slowly past parked cars, they
measure the length of each gap. So the car can tell you whether the space fits. An automatic
parking assistant can then steer into it. While you maneuver, they also warn about a post or a
wall beside the car.
-->

---
routeAlias: ultrasonic-pros-cons
---

## Advantages and disadvantages

<div class="grid grid-cols-2 gap-8 items-start">
<div>

### Good at

- the last meters around the car, where cameras have blind spots
- dark, glare, any color or material that reflects sound
- cost: the cheapest range sensor on the car
- measures distance directly, no inference

</div>
<div>

### Bad at

- range: a few meters at most
- speed: slow sound, about 30 samples a second
- angle: a broad cone, so one sensor cannot say where
- thin or soft objects (a chain, a sloped surface) can send no echo back
- mud, ice or snow on the bumper; temperature must be compensated

</div>
</div>

<!--
Left, good at. It covers exactly the near field around the car, the last meter in front of the
bumper, where the cameras often cannot see. It does not care about darkness or glare. It is very
cheap. And it measures distance directly.

Right, bad at. It only reaches a few meters. It is slow: about thirty samples a second. Its sound
cone is broad, so one sensor alone cannot say where the obstacle is, only how far. A thin chain, or
a surface that slopes away, may send no sound back. Mud, ice or snow on the bumper blinds it. And
it must know the temperature.
-->

---
routeAlias: ultrasonic-use
---

## Where it is used

| System | What the sensor does |
|---|---|
| Park distance control | beeps faster as the bumper nears an obstacle; a distance bar on the screen |
| Parking space measurement | side sensors measure the gap while driving past |
| Automated parking | the car steers, and on newer cars also brakes, into the space |
| Low-speed emergency braking | the car stops before it touches a post while reversing |

> Tesla removed the ultrasonic sensors from the Model 3 and Model Y in 2022 and estimates the near
> field from its cameras instead ("Tesla Vision"). Lecture 9 asks what that costs.

<!--
Where you meet it, row by row. Park distance control: the beeping, and the distance bar on the
screen. Measuring a parking space as you drive past. Automated parking, where the car steers into
the space, and on newer cars also controls the speed and brakes. And low-speed emergency
braking, which stops the car before it touches a post while reversing.

The box at the bottom is a teaser for Lecture nine. Tesla removed the ultrasonic sensors from the
Model three and the Model Y in twenty twenty-two. It now estimates the near field from its cameras
instead. Can a camera replace a direct distance measurement in the last meter? That is exactly the
kind of question we ask in Lecture nine.
-->
