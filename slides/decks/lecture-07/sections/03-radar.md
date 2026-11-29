---
routeAlias: radar
layout: section
---

###### Section 03

# Radar

Time of flight, two-way Doppler, FMCW and the 76–81 GHz band; what a radar measures well, and what
it cannot say.

<!--
Section 03, radar. Radar is the sensor behind adaptive cruise control and most emergency braking.
It measures two things directly: how far away the target is, and how fast that distance changes.
We look at how it does both, at the band cars use today, and at the questions a radar cannot
answer.
-->

---
routeAlias: what-radar-measures
---

## What a radar measures

<div class="grid grid-cols-[1.1fr_1fr] gap-8 items-start">
<div>

A radar sends a radio wave and listens for the echo. From one echo it gets:

| Quantity | From | Unit |
|---|---|---|
| **range** *R* | the echo's delay | m |
| **range rate** *Ṙ* | the echo's frequency shift (Doppler) | m/s |
| **angle** | the phase across an antenna array | ° |

All three are measured, not inferred. A camera infers range; a radar measures it.

</div>
<div>

### Our radar block

| Port | Meaning |
|---|---|
| `range` | measured gap [m] |
| `range_rate` | measured rate of the gap [m/s], negative while closing |
| `sample_time` | when the sample was taken [s] |
| `valid` | 1 for a usable sample, 0 for a missing one |

One sample every 50 ms (20 Hz), each on the radar's own clock.

</div>
</div>

<!--
Radar stands for radio detection and ranging. The source slide wrote "detecting", but the term is
detection and ranging.

The idea is old and simple. The radar sends a radio wave, the wave bounces off the car in front, and
the radar listens for the echo. From that one echo it gets three things, in the table on the left.

Range, the distance, from the delay of the echo. Range rate, how fast the distance changes, from a
small shift in the echo's frequency, the Doppler shift. And the angle, from tiny differences in the
echo's phase between neighboring antennas.

The key line is under the table. These are measured. A camera has to infer the distance from where
the car sits in the picture. A radar measures it.

On the right is the radar block you use today. It has exactly four outputs, and they are a contract:
Lectures 8 and 9, and later the CARLA simulator, feed the same four ports. Range and range rate are
the measurements. Range rate is negative while the gap closes. Sample time says when the sample was
taken, and valid says whether it is usable.
-->

---
routeAlias: time-of-flight
---

## Range: time of flight

<div class="diagram-wide">

<img src="/diagrams/03-time-of-flight.svg" alt="The ego car on the left sends a wave to the lead car on the right at time zero; the echo returns at time tau. Above, the distance between them, R = c tau over 2. At 100 m the delay is 667 ns."/>

</div>

$$R = \frac{c\,\tau}{2} \qquad 100\ \text{m} \;\rightarrow\; \tau = 667\ \text{ns}$$

> The factor 2: the wave goes there **and back**. One centimeter of range is 67 ps of round trip,
> so a car radar does not time pulses directly. It turns the delay into a frequency (FMCW, two
> slides on).

<!--
Range first. The wave travels at the speed of light, c, to the lead car and back. If the echo comes
back after a time tau, the wave covered twice the distance, so the range is c times tau over two.

The numbers are tiny. At 100 meters the echo returns after 667 nanoseconds. To measure range to one
centimeter you would have to time the echo to 67 picoseconds. That is hard to do cheaply, which is
why car radars do not time short pulses. They use a trick, FMCW, that turns the delay into a
frequency, which is much easier to measure. We get there in two slides.
-->

---
routeAlias: doppler
---

## Range rate: Doppler, there and back

<div class="grid grid-cols-[1fr_1.1fr] gap-8 items-start">
<div>

A reflected wave is shifted **twice**: once on the way out, once on the way back.

$$f_d = \frac{2\,v_r\,f_0}{c} = \frac{2\,v_r}{\lambda}$$

*v*<sub>r</sub>: radial closing speed.

Ego car 30 m/s, lead car 20 m/s, so *v*<sub>r</sub> = 10 m/s. At 77 GHz:
*f*<sub>d</sub> = 2·10·77·10⁹ / 3·10⁸ ≈ **5.1 kHz**, on a 77 GHz carrier.

Only the **radial** part counts: a car crossing the beam reads about 0.

</div>
<div>

| *f*<sub>0</sub> | λ | *f*<sub>d</sub> per m/s | *f*<sub>d</sub> per km/h |
|---|---:|---:|---:|
| 10.525 GHz (old) | 28.5 mm | 70 Hz | 19.5 Hz |
| 24.125 GHz (old) | 12.4 mm | 161 Hz | 44.7 Hz |
| 76.5 GHz | 3.92 mm | 510 Hz | 141.8 Hz |
| 77 GHz | 3.89 mm | 514 Hz | 142.7 Hz |

<div class="caption text-left">Corrected from the source deck, which gave "19 Hz/km" and "44 Hz/km":
the shift is per km/h, and it includes the factor 2 of a reflection. Iovescu &amp; Rao, TI SPYY005.</div>

</div>
</div>

<!--
Now range rate. You know the Doppler effect from a passing ambulance: the siren sounds higher while
it comes towards you and lower when it drives away.

For a radar the shift happens twice. The lead car receives a wave that is already shifted, because
it moves relative to the radar. Then it reflects that wave, and as a moving source it shifts it
again. So the formula has a factor 2: f_d equals 2 times v_r times f_0 over c, or 2 v_r over the
wavelength. The source deck used the one-way formula from acoustics, without the 2.

An example. We drive at 30 meters per second, the car in front at 20. The closing speed is 10
meters per second. At 77 gigahertz the shift is about 5.1 kilohertz. That is a tiny change on a 77
gigahertz carrier, about seven parts in a hundred million. The radar can measure it because it mixes
the echo with its own transmitted signal and only looks at the difference.

The table on the right has the shift per meter per second and per kilometer per hour for four
carriers. The source deck said 19 and 44 "hertz per kilometer". The unit was wrong: it is per
kilometer per hour. At today's 76 to 77 gigahertz it is about 142 hertz per kilometer per hour.

The last line on the left matters later: the radar measures only the speed along the beam. A car
that crosses in front of us at 50 kilometers per hour has almost no radial speed and reads about
zero.
-->

---
routeAlias: fmcw
---

## FMCW: the delay becomes a tone

<div class="diagram-wide">

<img src="/diagrams/03-fmcw-chirp.svg" alt="Frequency against time: the transmitted chirp ramps linearly from f0 to f0 plus B over one chirp time; the echo is the same ramp delayed by tau. At any instant the two differ by the beat frequency, slope times tau. Mixing transmit with receive gives one tone per target at the beat frequency, and the range is c times the beat frequency over twice the slope."/>

</div>

<div class="grid grid-cols-2 gap-8 tight">
<div>

$$f_b = S\,\tau = \frac{2\,S\,R}{c} \qquad \Delta R = \frac{c}{2B}$$

</div>
<div>

| TI long-range example | |
|---|---|
| slope *S* | 10 MHz/µs |
| target at 100 m | *f*<sub>b</sub> = 6.67 MHz |
| *B* = 300 MHz → Δ*R* | 0.50 m |
| *B* = 4 GHz (77–81 GHz) → Δ*R* | 3.75 cm |

</div>
</div>

<!--
This is how a car radar really measures range. FMCW means frequency-modulated continuous wave.

The radar does not send a short pulse. It sends a chirp: a wave whose frequency rises in a straight
line, from f_0 to f_0 plus B, over one chirp time. The slope of that line is S, the bandwidth B over
the chirp time. In the picture that is the blue line.

The echo, dashed orange, is the same chirp, only delayed by tau. So at any moment the two lines are
a fixed frequency apart: the slope times the delay. That difference is the beat frequency f_b. The
radar mixes the transmitted signal with the received one, and gets a tone at exactly f_b. Each
target gives its own tone. A Fourier transform over one chirp, the range FFT, shows one peak per
target.

So the delay, which is too short to time, becomes a frequency of a few megahertz, which is easy to
measure. In TI's long-range example the slope is 10 megahertz per microsecond. A target at 100
meters gives a beat of 6.67 megahertz.

The second formula is the range resolution: two targets are told apart if their ranges differ by c
over 2B. With 300 megahertz of bandwidth that is half a meter. With the 4 gigahertz of the 77 to 81
gigahertz band it is less than 4 centimeters. That is why short-range radars moved to that band.

One warning: resolution is not accuracy. Resolution is about separating two targets. A single
target is located much better. The radar we model has a resolution of 1.8 meters but an accuracy of
plus or minus 0.4 meters.

The source deck called FMCW a "presence detector". That is the roadside use it came from. In a car,
FMCW measures range and speed.
-->

---
routeAlias: range-doppler
---

## Speed from a chirp sequence: the range–Doppler map

<div class="grid grid-cols-[1fr_1fr] gap-8 items-start">
<div>

A frame is *N* chirps, one every *T*<sub>c</sub>. Between chirps the target moves *v*<sub>r</sub>·*T*<sub>c</sub>;
the beat tone barely changes, but its **phase** turns:

$$\Delta\varphi = \frac{4\pi\,v_r\,T_c}{\lambda}$$

A second FFT across the chirps turns the phase steps into speed.

$$v_\text{max} = \frac{\lambda}{4\,T_c} \qquad \Delta v = \frac{\lambda}{2\,N\,T_c}$$

</div>
<div>

**Range–Doppler map**: a 2-D FFT over samples (fast time) and chirps (slow time) gives a picture
with range on one axis and radial speed on the other, a bright cell per target. Two cars at the
same range but different speeds land in different cells.

TI example, 77 GHz, *T*<sub>c</sub> = 38 µs, *N* = 256:
*v*<sub>max</sub> = 25.6 m/s = **92 km/h**, Δ*v* = 0.20 m/s. Faster targets alias; production
radars use several chirp settings to resolve them.

</div>
</div>

<!--
Speed comes from the same chirps. A frame is a sequence of N chirps, sent one after the other. From
one chirp to the next the target moves a tiny bit, v_r times the chirp time. That changes the beat
frequency almost not at all, but it turns the phase of the beat tone. The phase step is 4 pi v_r T_c
over lambda, again with the factor for there and back.

A second Fourier transform, this time across the chirps, turns that steady phase rotation into a
speed. Done over the whole frame, the two transforms give the range-Doppler map: a picture with
range on one axis and radial speed on the other. Each target is a bright cell. Two cars at the same
distance but at different speeds land in different cells, so the radar can separate them even
though it cannot separate them by range alone.

The formulas at the bottom left are the limits. The largest speed you can measure without
ambiguity is lambda over four T_c, and the speed resolution is lambda over twice the frame time. In
TI's example that is 92 kilometers per hour and 0.2 meters per second. 92 kilometers per hour is a
real limit: faster targets fold over, and real radars combine several chirp settings to undo it.
-->

---
routeAlias: radar-bands
---

## The band: 76–81 GHz

<div class="grid grid-cols-[1.1fr_1fr] gap-8 items-start">
<div>

| Band | Use |
|---|---|
| **76–77 GHz** | long range: ACC, emergency braking (Continental ARS 408/540, Bosch front radar) |
| **77–81 GHz** | short and corner range: blind spot, lane change, cross traffic; 4 GHz of bandwidth |
| 24 GHz | closed to new cars in the EU: 21.65–24.25 GHz from 30 June 2013, 24.25–26.65 GHz from 1 January 2018 (four more years for cars type-approved before) |

<div class="caption text-left">Decision 2005/50/EC as amended by 2011/485/EU. The source deck's 10
and 24 GHz radars are roadside and early-car history.</div>

</div>
<div>

### Why 77 GHz wins

- λ is **3× shorter** than at 24 GHz: the same beam width from an antenna 3× smaller
- **4 GHz** of bandwidth: 3.75 cm range resolution
- **3× more** Doppler shift per m/s
- barely affected by fog and rain, unlike light

</div>
</div>

<!--
Which frequency does a car radar use? Today, 76 to 81 gigahertz. 76 to 77 is the long-range band,
for adaptive cruise control and emergency braking. 77 to 81 is for the short-range radars in the
corners of the car: blind spot, lane change, cross traffic when you reverse out of a parking space.
It offers 4 gigahertz of bandwidth, and from the FMCW slide you know that this means a range
resolution of under 4 centimeters.

The source deck still showed 10 and 24 gigahertz radars. The 24 gigahertz wideband band is closed
to new cars in the European Union: the lower part since 2013, the upper part since 2018, with four
more years for cars that were type-approved before that.

The right column says why 77 gigahertz won. The wavelength is three times shorter, so an antenna
three times smaller makes the same narrow beam. There is much more bandwidth. The Doppler shift per
meter per second is three times larger. And like every radar it sees through fog and rain, which is
exactly where cameras and lidars struggle.
-->

---
routeAlias: what-radar-cannot-say
---

## What a radar cannot say

<div class="grid grid-cols-2 gap-8 items-start">
<div>

- **Where, laterally.** The cross-range cell is *R*·θ: at 100 m, 1° is 1.75 m, 4° is 7 m, two
  lanes. One target is located well; two at the same range and speed are hard to separate.
- **Stopped or overhead?** A stationary object closes at minus the ego speed, like every bridge,
  gantry and parked car. Classic ACC drops stationary returns it never saw moving, and
  ISO 15622:2018 §6.2.2 allows it. Elevation (4-D radar) is what lets a radar keep a stopped car
  and drop a bridge.

</div>
<div>

- **Ghosts.** Guardrails, tunnel walls and the road act as mirrors at millimeter wavelengths; an
  echo by an indirect path is a phantom target.
- **Small things far away.** Received power falls as σ/*R*⁴: doubling the range costs 12 dB, so
  a pedestrian's small radar cross-section shortens the range far more than a truck's.
- **What it is.** A detection is a point with range, speed, angle and a cross-section. "Car or
  sign?" comes from tracking, or from the camera.

</div>
</div>

<!--
This slide is as important as the others: what a radar cannot tell you.

Top left: where the target is sideways. The radar measures the angle, but the cell it can resolve
grows with distance. At 100 meters, one degree is 1.75 meters, and four degrees is 7 meters, two
lanes. A single car is located well. Two cars side by side at the same range and speed are hard to
separate.

Second: is it stopped, or is it a bridge? A stopped object comes towards us at our own speed, just
like every bridge, overhead sign and parked car. Classic radars had no elevation, so they could not
tell an overhead sign from a stopped car under it. That is why classic adaptive cruise control
ignores stationary objects it never saw moving, and the ISO standard for ACC allows exactly that.
Newer 4-D radars measure elevation, and that is what lets them keep the stopped car and drop the
bridge.

Right column. Ghosts: at these wavelengths guardrails and tunnel walls act as mirrors, and an echo
that takes a detour shows up as a phantom target. Range: the echo power falls with the fourth power
of distance, so doubling the range costs 12 decibels, and a small target like a pedestrian is lost
much sooner than a truck. And finally, a radar does not know what it sees. It gets a point with
range, speed and angle. Whether that point is a car comes from tracking it over time, or from the
camera, later in the lecture.
-->

---
routeAlias: our-radar
class: big-figure
---

## Our radar, against the true gap

<img src="/figures/03-radar-samples.svg" alt="Three panels from the hands-on reference. Top: the true gap over 30 s, from 64 m down to 10 m at 14 s and up to 100 m, with the radar's 20 Hz samples on it. Middle: four seconds zoomed in, the samples scattered about 0.4 m around the curve. Bottom: the radar's range rate against the true gap rate, a tight band around the curve from minus 9 to plus 9 m/s."/>

<div class="handson">Build 01 starts here: run the radar on the scene and plot it against the true
gap. <a href="../lecture/lecture-07/#step-1">page: step 1</a> · reference
<code>HandsOn07.RadarScene</code></div>

<!--
This is the radar block you use today, on our scene. The scene is a straight road. We drive at 15
meters per second. The car in front starts 64 meters ahead, brakes, then accelerates and pulls
away: the gap shrinks to 10 meters at 14 seconds and opens to 100 meters at 30 seconds.

The top panel is the whole run, the true gap in gray and the radar samples in orange, 20 per
second. At this scale the radar looks perfect.

The middle panel zooms into four seconds near the closest point. Now you see it: every sample
misses, by about 0.4 meters, in either direction, independently from one sample to the next. That
is the noise we gave the radar, sigma_r of 0.4 meters. The number comes from the Continental ARS 408
datasheet, which gives plus or minus 0.4 meters at far range.

The bottom panel is the range rate, from the Doppler shift. Its noise is 0.1 meters per second, so
it follows the true rate closely. Remember that: radar measures speed directly and very well.

Build 01 starts here. You run this model, plot the radar against the true gap, and change the
noise seed to see that a different seed gives different noise of the same size.
-->
