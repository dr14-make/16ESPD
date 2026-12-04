---
routeAlias: radar
layout: section
---

###### Section 03

# Radar

Radio echoes at 76–81 GHz: range and closing speed, measured directly, in any weather.

<!--
Section 03, radar. Radar is the sensor behind adaptive cruise control and most emergency braking.
It measures two things directly: how far away the target is, and how fast that distance changes.
And unlike light, its waves pass through fog and rain.
-->

---
routeAlias: radar-theory
---

## How it works

<div class="grid grid-cols-[1.25fr_1fr] gap-6 items-start">
<div>

<img src="/diagrams/03-fmcw-chirp.svg" alt="Frequency against time: the transmitted chirp ramps up in a straight line; the echo is the same ramp delayed by tau. The two are always a fixed beat frequency apart. Mixing the echo with the signal being sent gives one beat tone per target, higher the farther away."/>

</div>
<div>

**Range.** The radar sends a *chirp*, a wave whose frequency ramps up. The echo is the same ramp,
delayed. Mixing the two gives a tone: the farther the target, the higher the tone.

**Closing speed.** A moving target shifts the echo's frequency, the Doppler effect, twice: on the
way out and on the way back.

$$f_d = \frac{2\,v_r}{\lambda}$$

At 77 GHz that is **142.7 Hz per km/h**, about 5.1 kHz at 10 m/s closing.

**Angle.** Several receive antennas side by side hear the echo with small phase differences.

</div>
</div>

<!--
How a car radar works, in three parts.

Range. A radar measures range by the echo's delay, but at 100 meters that delay is only 667
nanoseconds, too short to time cheaply. So a car radar does not send pulses. It sends a chirp: a
wave whose frequency rises in a straight line. The echo, dashed in the picture, is the same ramp,
delayed. At any moment the two differ by a fixed frequency. The radar mixes the echo with what it
is sending and gets a tone at that difference, the beat. The farther the target, the longer the
delay, the higher the beat. A Fourier transform over one chirp gives one peak per target.

For those who want the formula: the beat is the slope of the chirp times the delay, f_b = S tau =
2 S R / c, so R = c f_b / (2 S). In TI's long-range example the slope is 10 megahertz per
microsecond, and a target at 100 meters gives a 6.67 megahertz tone. Two targets are separated if
they differ by c over 2B in range: half a meter for 300 megahertz of bandwidth, under 4
centimeters for the 4 gigahertz of the 77 to 81 gigahertz band. Resolution is not accuracy: a
single target is located far better than that.

Closing speed. A moving target shifts the frequency of the echo, the Doppler effect you know from
an ambulance siren. For a reflection the shift happens twice, on the way out and on the way back,
hence the factor 2 in the one formula on this slide. At 77 gigahertz that is 142.7 hertz per
kilometer per hour, 141.8 at 76.5 gigahertz. The source deck gave "19 and 44 hertz per kilometer"
for its old 10 and 24 gigahertz radars: the unit is per kilometer per hour, and it used the
one-way formula without the factor 2.

Only the radial part of the speed counts: a car crossing in front of us reads about zero.

In practice speed comes from the phase of the beat tone over a sequence of chirps: a second Fourier
transform across the chirps gives the range-Doppler map, a picture with range on one axis and
radial speed on the other. Two cars at the same distance but at different speeds land in different
cells. In TI's example, 256 chirps of 38 microseconds, the largest unambiguous speed is 92
kilometers per hour and the speed resolution 0.2 meters per second.

Angle. Several receive antennas side by side hear the same echo with small phase differences, and
those give the direction.
-->

---
routeAlias: radar-to-objects
---

## From raw data to objects

<div class="diagram-wide">

<img src="/diagrams/03-radar-chain.svg" alt="Block chain in two rows. ADC samples of the beat signal per chirp and antenna; range FFT, one tone per target gives range; Doppler FFT across the chirps gives radial speed; the range–Doppler map, a cell per range and speed. Then CFAR detection, cells clearly above their neighbors; angle from the phase across the antenna array; clustering, detections of one object grouped; object list with range, speed, angle and radar cross-section per object."/>

</div>

The radar's own chip runs this chain every cycle (50–70 ms) and sends the car an **object list**
over CAN or Ethernet, not raw echoes.

<!--
The radar's processing chain. The raw data are the samples of the beat signal from the mixer, for
every chirp and every receive antenna.

A first Fourier transform over the samples of one chirp, the range FFT, turns each target's beat
tone into a peak at its range. A second transform across the chirps, the Doppler FFT, turns the
phase rotation from chirp to chirp into radial speed. Together they give the range-Doppler map.

On that map, CFAR detection picks the cells that stand clearly above their surroundings. For each
detection the phase differences across the antennas give the angle. A car returns many detections,
from its bumper, wheels and mirrors, so clustering groups them into one object. What leaves the
radar, every 50 to 70 milliseconds, is an object list: per object a range, a speed, an angle and a
radar cross-section. That is what the car's ECUs receive, and what our radar block models: one
object's range and range rate.
-->

---
routeAlias: range-doppler-cfar
---

## The range–Doppler map and CFAR

<div class="diagram-wide">

<img src="/figures/03-range-doppler-cfar.svg" alt="Left: a range–Doppler map computed from simulated chirps, range 0 to 100 m across and radial speed from −25.6 to +25.6 m/s up, power as color over a speckled noise floor. The lead car closing at 3 m/s and an overtaking car pulling away at 6 m/s sit at the same 40 m, in different speed cells; a stopped car at 75 m closes at −20 m/s; each is a cluster of white CFAR detections inside an orange ring. The pedestrian at 60 m, −1.5 m/s, has no detection: missed. Right: the range cut at −1.4 m/s, the power a noisy line between 22 and 48 dB; the dashed CFAR threshold runs near 51 dB, and the pedestrian's 48 dB peak at 60 m stays under it."/>

</div>

- two cars at the same range separate by **speed**
- **CFAR** (constant false-alarm rate): each cell is compared with its neighbors, so the threshold
  rises where clutter is high; a weak target under it is **missed**
- the map is also where a stopped car and a bridge look alike: both close at our own speed

<!--
The range-Doppler map, computed in the lecture's radar notebook from simulated chirps of a 77
gigahertz radar. Range runs across, radial speed up. Each target is a bright spot, and the white
dots are the cells the detector accepted. The lead car and a car overtaking it are both at 40
meters, but at different speeds, so they land in different cells: the radar separates them by
speed even when it cannot by range. The stopped car at 75 meters closes at our own 20 meters per
second, exactly like a bridge would.

On the right, how detections are picked: one row of the map, at the pedestrian's speed. A fixed
threshold would either miss weak targets or flood the radar with false ones where there is
clutter, a guardrail or rain. CFAR, constant false-alarm rate, compares each cell with the
average of its neighbors and only accepts it when it stands clearly above them. The threshold,
dashed, follows the noise. The pedestrian at 60 meters is a small reflector, and at this noise
level its peak stays under the threshold: the radar misses it. In the notebook you can lower the
noise and watch it come back.

Notes on the numbers behind the map, for questions: speed comes from the phase step 4 pi v_r T_c
over lambda between chirps; the largest unambiguous speed is lambda over 4 T_c, about 92 km/h in
TI's example with 38 microsecond chirps, and the speed resolution lambda over twice the frame time,
about 0.2 m/s with 256 chirps.
-->

---
routeAlias: radar-subtypes
---

## Subtypes

<div class="grid grid-cols-[1.2fr_1fr] gap-8 items-start">
<div class="tight">

| Type | Range | Field of view | Job |
|---|---|---|---|
| long range, front | up to 300 m | narrow, ±9°…±60° | ACC, emergency braking |
| mid / short range, corners | about 100 m | wide, up to ±90° | blind spot, lane change, cross traffic |
| 4-D imaging | 300 m | ±60°, plus elevation | keeps a stopped car, drops a bridge |
| in-cabin, 60 GHz | the cabin | seats, footwells | child-presence detection: breathing and heartbeat micro-motion |

<div class="caption text-left">Continental ARS 408 / ARS 540, SRR52x; Bosch front and corner radar. Child
presence: Euro NCAP Safe Driving Occupant Monitoring Protocol v1.2 (direct sensing required); TI, Infineon 60 GHz parts.</div>

</div>
<div>

### Mode of operation

Each type runs its own chirp setting: long, shallow chirps for long range, steep wide-band chirps
(up to 4 GHz) for fine short range; several settings alternate to undo speed aliasing.

### The band: 76–81 GHz

76–77 GHz long range, 77–81 GHz short range. **24 GHz wideband (UWB)** is closed to new cars in the EU (from
2013 and 2018); narrowband 24 GHz stays, for example in blind-spot radars.

</div>
</div>

<!--
Radars on a car come in a few types.

The long-range front radar looks up to 300 meters ahead, in a beam that is narrow for the far
range. It drives adaptive cruise control and emergency braking.

The corner radars look about 100 meters, but wide, up to plus or minus 90 degrees, for the blind
spot, lane change and cross traffic.

4-D imaging radars, like Continental's ARS 540, add elevation to range, speed and azimuth. That is
what lets a radar keep a stopped car under a bridge and ignore the bridge. Older radars could not
tell them apart.

Inside the cabin, a 60 gigahertz radar in the roof liner sees the tiny chest motion of breathing
and heartbeat, even of a sleeping child in a rear seat or a footwell. Euro NCAP's occupant
monitoring protocol scores child-presence detection only with such direct sensing of signs of life,
and expects a warning within seconds of locking a car with a child left inside.

On the right, the mode of operation: each type runs its own chirp setting. Long, shallow chirps
reach far; steep chirps over a wide band separate close targets finely. Radars alternate several
settings so that a speed that folds over in one is resolved by another.

Then the band. Today's car radars use 76 to 81 gigahertz: 76 to 77 for long range, 77 to
81 for short range, where 4 gigahertz of bandwidth separates targets 4 centimeters apart. The
source deck still showed 10 and 24 gigahertz. The 24 gigahertz wideband band is closed to new cars
in the European Union, the lower part since 2013 and the upper part since 2018, with four more
years for cars type-approved before. 77 gigahertz also needs an antenna three times smaller than 24
for the same beam, and gives three times more Doppler shift per meter per second.
-->

---
routeAlias: radar-pros-cons
---

## Advantages and disadvantages

<div class="grid grid-cols-2 gap-8 items-start">
<div>

### Good at

- **closing speed, measured directly** (Doppler), to about 0.1 m/s
- range to 300 m, about ±0.4 m
- rain, fog, snow, dust, darkness, low sun: barely affected
- hidden behind the bumper or badge
- moderate cost; on most new cars

</div>
<div>

### Bad at

- **where, sideways**: 1° is 1.75 m at 100 m; two cars side by side at the same speed blur
- **stopped objects**: a stopped car closes at our own speed, like every bridge and sign; classic
  ACC ignores stationary targets it never saw moving (ISO 15622 allows it)
- **ghosts**: guardrails and tunnel walls act as mirrors
- **what it is**: a radar sees a point, not a pedestrian

</div>
</div>

<!--
Good at: the closing speed, measured directly by the Doppler effect, to about a tenth of a meter
per second. Range to 300 meters, to about 40 centimeters. Weather and light hardly matter: that is
radar's biggest advantage over every optical sensor. It can hide behind the bumper or the badge.
And it is affordable; most new cars have one.

Bad at: first, where the target is sideways. The angle cell grows with distance: at 100 meters one
degree is 1.75 meters, four degrees is two lanes. Second, stopped objects. A stopped car comes
towards us at our own speed, exactly like a bridge, an overhead sign or a manhole cover. Classic
radars had no elevation to tell them apart, so classic ACC ignores stationary targets it never saw
moving, and the ACC standard, ISO 15622, section 6.2.2, allows it. Third, ghosts: at millimeter
wavelengths guardrails and tunnel walls are mirrors, and an echo by a detour shows up as a phantom.
Fourth, a radar does not know what it sees. A detection is a point with range, speed and angle.

One more physical limit for the notes: the echo power falls with the fourth power of distance, so
doubling the range costs 12 decibels, and a pedestrian's small radar cross-section is lost much
sooner than a truck's.
-->

---
routeAlias: radar-use
---

## Where it is used

| System | What the radar does |
|---|---|
| Adaptive cruise control (ACC) | holds the gap to the car in front: range and closing speed, Lecture 8 |
| Emergency braking (AEB) | time to collision = gap / closing speed, with the camera confirming what it is |
| Blind-spot and lane-change warning | corner radars watch the lanes beside and behind |
| Rear cross-traffic alert | corner radars see a car crossing behind you while you reverse |
| Robotaxis | Waymo's 5th-generation Driver: imaging radars all around, next to lidar and cameras |

<div class="handson">Section 07 uses this radar: build 01 plots its samples against the true gap.</div>

<!--
Where radar is used. Adaptive cruise control holds the gap to the car in front, from range and
closing speed; we build that in Lecture 8. Emergency braking computes the time to collision from
the same two numbers, usually with the camera confirming that the target is really a car.
Blind-spot and lane-change warnings use the corner radars, and so does the rear cross-traffic
alert when you reverse out of a parking space. And robotaxis like Waymo's put imaging radars all
around the car, next to the lidars and cameras.

Our radar block in the build is a front radar: range and range rate of the car in front, 20 times
a second.
-->
