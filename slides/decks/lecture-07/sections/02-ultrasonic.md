---
routeAlias: ultrasonic
layout: section
---

###### Section 02

# Ultrasonic

Sound echoes from the bumper: the cheapest range sensor on the car, for the last few meters.

<!--
Section 02, ultrasonic sensors. They are the little round dots in the bumpers, and the reason your
car beeps faster and faster as you reverse towards a wall.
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
- Sound is slow: a 5 m round trip takes 29 ms, so one sensor gives at most about 30 readings a
  second.

</div>
</div>

<!--
The sensor is a small piezo membrane, a speaker and a microphone in one. It rings for a moment at
43 to 60 kilohertz, too high for us to hear, then it listens. The sound reflects off the post and
comes back.

The one formula: the range is the speed of sound times the time, divided by two, because the
sound goes there and back. At 2 meters the round trip takes 12 milliseconds.

The formula explains two behaviors on the right. First, the speed of sound depends on the
temperature: 343 meters per second at 20 degrees, 319 at minus 20. A sensor that assumed summer
would read 7 percent long in winter, 7 centimeters at one meter. So the parking ECU reads the
outside temperature from the CAN bus, Lecture 6, and corrects for it.

Second, sound is slow. A 5 meter round trip takes 29 milliseconds. One sensor can measure at most
about thirty times a second. Fine at parking speed, useless at road speed.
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
From here on every sensor gets a slide on its processing chain: how the raw signal becomes an
object the car can use. Orange is raw data, blue is processing, green is what leaves the chain.

For ultrasonic the chain is short. The raw signal is the microphone voltage after each burst. A
threshold above the noise finds the first echo and its time, and the time gives a distance. Each
sensor hears its own echo, and its neighbors hear the same burst reflected, the cross-echo. From
several distances the ECU works out where the obstacle is, and passes the nearest one to the beeper
and the display.
-->

---
routeAlias: ultrasonic-trilateration
---

## Where is the obstacle? Two circles

<div class="diagram-wide">

<img src="/diagrams/02-cross-echo.svg" alt="Two sensors A and B in a front bumper. A's distance is a circle around A, B's distance a circle around B; the circles cross at the post. B also hears A's burst, the cross-echo, as a third check."/>

</div>

<!--
One sensor gives one distance, which is a circle around it: the post could be anywhere on that
circle. A second sensor gives a second circle, and the two cross at the post. That is
trilateration. The cross-echo, B hearing the burst A sent, gives a third measurement that checks
the first two. This is why parking sensors come in rows of four to six: one sensor alone can only
say how far, not where.

The cross-echo is used on purpose. A's own echo gives the path from A to the post and back; the
cross-echo gives the path from A to the post to B. Together they fix where the post is sideways,
not just how far, and the ECU fires the sensors in a pattern that collects both.

But the same effect is also the main source of ghosts. Every sensor in the row sends at the same
43 to 60 kilohertz, so a sensor cannot tell from the sound alone whether an echo is from its own
ping or a neighbor's. If it takes a neighbor's ping for its own, it times the wrong path and
reports an obstacle that is not there: a ghost. Cars handle that in four ways, usually combined.
Time multiplexing: only one sensor sends at a time, the others listen. Coded pulses: each sensor
sends its own pattern, or a short chirp, and the receiver correlates against its own code, so a
foreign ping does not match; driver chips like TI's PGA460 or the Elmos parts do this. Frequency
separation: neighbors use slightly different frequencies, with a band-pass filter on each
receiver. And plausibility over time: an obstacle that appears in one cycle and is gone in the
next, or jumps around, is dropped.

The same countermeasures protect against sound that is not ours at all: the parking sensors of
the car next to us, and the hiss of a truck's or bus's air brakes, which is loud right in the
ultrasonic band.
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

Left: parking sensors, four to six in each bumper. Each one measures the echo of its own burst. Its
neighbors also listen to that burst, and from the two distances the ECU triangulates where the
obstacle is, not just how far. Bosch's sixth generation runs at 43 to 60 kilohertz and measures
from 15 centimeters up to 2.5 to 5.5 meters, depending on the variant.

Right: side sensors at the corners of the bumpers. While you drive slowly past parked cars they
measure the length of each gap, so the car can tell you whether the space fits, and an automatic
parking assistant can steer into it. While maneuvering, they also warn about a post or a wall
beside the car.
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
- speed: slow sound, about 30 readings a second
- angle: a broad cone, so one sensor cannot say where
- thin or soft objects (a chain, a sloped surface) can send no echo back
- mud, ice or snow on the bumper; temperature must be compensated

</div>
</div>

<!--
Good at: exactly the near field around the car, the last meter in front of the bumper, where the
cameras often cannot see. It does not care about light or glare. It is very cheap. And it measures
distance directly.

Bad at: it only reaches a few meters, it is slow, and its sound cone is broad, so one sensor alone
cannot say where the obstacle is, only how far. A thin chain or a surface that slopes away may
reflect no sound back. Mud, ice or snow on the bumper blinds it. And it must know the temperature.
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
Where you meet it. Park distance control, the beeping. Measuring a parking space as you drive past.
Automated parking, where the car steers into the space, and on newer cars also controls speed and
brakes. And low-speed emergency braking that stops the car before it touches a post while
reversing.

The box is a teaser for Lecture 9. Tesla removed ultrasonic sensors from the Model 3 and Model Y
in 2022 and estimates the near field from its cameras instead. Whether a camera can replace a
direct distance measurement in the last meter is exactly the kind of question we will ask then.
-->
