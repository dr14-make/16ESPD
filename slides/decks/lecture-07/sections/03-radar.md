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

## How it works: the chirp and range

<div class="grid grid-cols-[1.1fr_1fr] gap-6 items-start">
<div class="stack">

<img src="/diagrams/03-fmcw-chirp.svg" alt="Frequency against time: two transmitted chirps ramp from f₀ to f₀ + B, each lasting T_c; the echo is the same ramp delayed by τ, drawn exaggerated, and the vertical gap between them is the beat frequency f_b."/>

<img src="/figures/03-beat-spectrum.svg" alt="The FFT of one chirp's beat samples from the lecture's simulated scene, power in dB against range from 0 to 100 m, each range tick also labeled with its beat frequency, 1.33 MHz per 20 m. A guardrail peak near 4 m falls off with range; the car's peak stands at 35 m; the pedestrian at 60 m is still under the noise in a single chirp."/>

</div>
<div>

A **chirp**: a 10–60 µs burst whose frequency rises in a straight line, e.g. 77 → 81 GHz, sent as a
train, e.g. 256 chirps per frame.

<div class="diagram-short">

<img src="/diagrams/03-chirp-wave.svg" alt="Three chirps in a row as a time-domain wave: within each one the oscillation gets faster and faster, then a short pause before the next; a frame is a train of such chirps, e.g. 256."/>

</div>

**Why not pulses?** At 100 m the echo returns after 667 ns: too short to time cheaply. The beat
tone is a few MHz: easy to sample.

$$S = \frac{B}{T_c} \qquad f_b = S\,\tau = \frac{2SR}{c} \;\Rightarrow\; R = \frac{c\,f_b}{2S}$$

$$\Delta R = \frac{c}{2B}$$

An FFT of one chirp's beat samples gives one peak per target: its frequency *is* its range.

</div>
</div>

<!--
How a car radar measures range.

A radar measures range by the echo's delay. But at 100 meters that delay is only 667 nanoseconds,
far too short to time cheaply with the precision we need. So a car radar does not send pulses. It
sends chirps: bursts of 10 to 60 microseconds whose frequency rises in a straight line, for example
from 77 to 81 gigahertz. Not one, but a train of them, 256 in a frame in TI's example. The little
waveform shows what one chirp looks like, with the frequencies hugely slowed down so you can see
the rise.

Top left, frequency against time. The transmitted chirp is the solid ramp. The echo, dashed, is
the same ramp, delayed by tau, the round trip. At any moment the two differ by a fixed frequency,
the beat f_b. The radar mixes the echo with what it is sending right now and gets a tone at
exactly that difference. The delay is drawn far too large: in reality it is a fraction of a
microsecond against a chirp of tens of microseconds.

The formulas, right. The slope S is the bandwidth B over the chirp time T_c. The beat is slope
times delay, and the delay is 2R over c, so the range is c f_b over 2S. In TI's long-range example
the slope is 10 megahertz per microsecond, and a target at 100 meters gives a 6.67 megahertz tone:
a few megahertz, which a cheap ADC samples easily. That is the whole point of the chirp: a
nanosecond delay turned into a megahertz tone.

Two targets are separated if they differ by c over 2B in range: half a meter for 300 megahertz of
bandwidth, under 4 centimeters for the 4 gigahertz of the 77 to 81 gigahertz band. Resolution is
not accuracy: a single target is located far better than that.

Bottom left, from the lecture's simulated scene: the FFT of one chirp's beat samples. Each tick is
labeled twice, in meters and in megahertz, because they are the same thing. The guardrail, close
and strong, the car at 35 meters. And the pedestrian at 60 meters is not there: in a single chirp
it is under the noise. Hold that thought; the second FFT, across chirps, brings it out.
-->

---
routeAlias: radar-pulse-compression
---

## Why a chirp: pulse compression

<div class="grid grid-cols-[2.1fr_1fr] gap-5 items-start">
<div>

<PulseCompression />

</div>
<div>

- A **plain pulse** resolves c·τ/2: a short pulse separates targets but carries little energy, so
  noise wins
- A **chirp** is long, for energy, and wide, for resolution: c/(2B), compressed B·τ times
- A car radar gets the same result by mixing the echo down to a **beat tone** and taking an FFT,
  not by matched filtering: one mechanism, two ways to compute it

</div>
</div>

<!--
This slide answers "why not pulses?" from the last slide, live.

The radar slides a copy of what it sent, the template, along what it received, and at every
position adds up how well the two match. That is the matched filter, the bottom trace. Where the
template sits on an echo, the match peaks.

Start with the plain pulse, two targets 4 meters apart. Press sweep: the template slides along
and the bottom trace builds up. A plain pulse gives a triangle per target, as wide as the pulse,
and two targets closer than c tau over 2, here 6 meters, merge into one hump.

Raise the noise to about 3: the received trace is a mess, but the filter still finds the hump. It
adds up the whole pulse's energy. Now shorten the pulse to 10 nanoseconds. The two targets
separate, but look at the noise in the bottom trace: a short pulse at the same transmitter power
carries a quarter of the energy, and the peaks drown. That is the trade a plain pulse forces:
resolution or range, not both.

Switch to the chirp, back at 40 nanoseconds and 300 megahertz. Same length, same power, same
energy as the long plain pulse, so it survives the noise. But the output is a narrow spike: the
resolution is now c over 2B, half a meter, and the two targets 4 meters apart are clearly two. The
chirp compressed itself B tau times, here 12. Real car radars go much further: a 40 microsecond
chirp over 1 gigahertz is compressed forty thousand times.

Last, speed. Set 30 meters per second. At 77 gigahertz the Doppler shift is 15 kilohertz, far too
small to see here, so turn the exaggeration up to 10 to the 3.5. The chirp's peak stays sharp, but
it moves: an approaching target reads closer than it is. That is the range-Doppler coupling from
the next slide: within one chirp, a shift in frequency looks like a shift in time. With the plain
pulse the peak stays put but shrinks instead.

The sentence at the bottom matters. Car radars do not run a matched filter like this. They mix
the echo with the chirp being sent and take an FFT of the beat tone, the stretch processing from
the last slide. Mathematically it gives the same compressed peak at the same c over 2B: it is one
mechanism, computed in a way a cheap chip can afford.

The numbers are scaled so the screen can draw them: pulses of nanoseconds instead of
microseconds, the carrier drawn at a few hundred megahertz. The readouts under the plot are the
true values.
-->

---
routeAlias: radar-doppler
---

## How it works: Doppler

<div class="diagram-wide">

<img src="/diagrams/03-doppler-shift.svg" alt="Left: a steady transmitted tone at f₀ and its echo, shifted up by f_d for an approaching target and down for a receding one. Right: on a chirp the echo ramp is shifted both later by τ and higher by f_d, so the beat f_b = S·τ − f_d mixes range and speed."/>

</div>

<div class="grid grid-cols-2 gap-8">
<div>

$$f_d = \frac{2\,v_r}{\lambda}$$

At 77 GHz: **142.7 Hz per km/h**, about 5.1 kHz at 10 m/s closing. Only the **radial** speed
counts: a car crossing in front reads about zero.

</div>
<div>

$$\Delta v = \frac{\lambda}{2\,N\,T_c}$$

TI's example, 256 chirps × 38 µs: up to ±92 km/h, Δv ≈ 0.2 m/s.

→ <Link to="range-doppler-cfar">the range–Doppler map</Link>

</div>
</div>

<!--
Closing speed. A moving target shifts the frequency of the echo, the Doppler effect you know from
an ambulance siren. For a reflection the shift happens twice, on the way out and on the way back,
hence the factor 2. At 77 gigahertz that is 142.7 hertz per kilometer per hour, 141.8 at 76.5
gigahertz. Only the radial part of the speed counts: a car crossing in front of us reads about
zero.

Left picture, the frequency domain: we send one line at f_0, an approaching target sends it back
a little higher, a receding one a little lower.

Right picture, the same in the chirp view. Now the echo ramp is shifted twice: to the right by the
delay, and up by the Doppler shift. Within one chirp both just change the beat a little, and one
chirp cannot tell a bit more range from a bit of speed. At 10 meters per second the Doppler shift
is 5 kilohertz, while one range cell is about 40 kilohertz of beat. That is the same coupling the pulse
compression demo showed: turn the speed up there and the chirp's peak walks in range.

So the speed comes from somewhere else: from the phase of the beat tone, which turns a little from
one chirp to the next as the target moves a fraction of a wavelength. A second FFT, across the
chirps, turns that phase rotation into speed. More chirps, a longer frame, finer speed: delta v is
lambda over 2 N T_c. In TI's example, 256 chirps of 38 microseconds, the largest unambiguous speed
is 92 kilometers per hour and the speed resolution 0.2 meters per second. Our simulated scene uses
64 chirps, so 0.8 meters per second.

The result is the range-Doppler map, two slides on.
-->

---
routeAlias: radar-angle
---

## How it works: angle

<div class="grid grid-cols-[1.3fr_1fr] gap-6 items-start">
<div>

<img src="/diagrams/03-angle-phase.svg" alt="An echo arrives at angle θ onto four receive antennas spaced d = λ/2; each antenna's path is d·sinθ longer than its neighbor's, so the echo's phase steps by Δφ = 2π·d·sinθ/λ from antenna to antenna."/>

</div>
<div>

The echo arrives at angle θ; each receive antenna is a little farther along its path than its
neighbor:

$$\Delta\varphi = \frac{2\pi\, d \sin\theta}{\lambda}$$

With *d* = λ/2 every angle up to ±90° is unambiguous. More antennas, finer angle: about 2/N
radians for N antennas in a row: 4 give about 30°, a virtual row of about 100 gives about 1°.

</div>
</div>

<!--
Angle. Several receive antennas sit side by side, half a wavelength apart, about 2 millimeters at
77 gigahertz. An echo from straight ahead reaches them all at once. An echo from the side, at
angle theta, reaches each antenna a little later than its neighbor: the extra path is d sine theta,
and that path is a phase difference, delta phi equals 2 pi d sine theta over lambda.

Measure the phase step from antenna to antenna and you have the angle. With the spacing at half a
wavelength, the phase step stays within plus or minus pi for every angle in front, so there is no
ambiguity. In practice this is a third FFT, across the antennas.

How finely it resolves depends on the width of the array: about 2 over N radians for N antennas at
half-wavelength spacing. Four antennas give about 30 degrees, which is why a classic radar is so
bad at saying where sideways; one degree needs a row of about a hundred. That is the motivation for the imaging radar a few slides on.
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
routeAlias: range-doppler-pipeline
---

## From chirps to the map: two FFTs

<div class="diagram-wide">

<img src="/figures/03-rd-pipeline.svg" style="max-height: 24rem" alt="Three panels from the lecture's simulated scene, 64 chirps. A: the raw beat samples, sample within the chirp across, chirp number up, as stripes of positive and negative voltage. B: after an FFT down each chirp, range across and chirp up: every reflector is a vertical stripe at its range, the guardrail a bright band near the radar and the car a thin line at 35 m. C: after a second FFT across the chirps, range across and radial speed up: the guardrail is a line at zero speed, the car a spot at 35 m and −10 m/s, the pedestrian a faint spot at 60 m."/>

</div>

- **A → B**: an FFT of each chirp turns each beat tone into a peak at its range, the same in every
  chirp
- **B → C**: across the chirps, a moving target's phase turns a little each time; a second FFT
  turns that turn rate into radial speed

<!--
The radar's two FFTs, on the lecture's simulated scene: the radar stands still, a car 35 meters
away approaches at 10 meters per second, a pedestrian walks slowly towards us at 60 meters, and a
guardrail runs along the road. 64 chirps.

A: the raw data. Each row is one chirp's beat samples. You see stripes, nothing you could point at
and call a car.

B: an FFT down each row. Every chirp now has peaks at the ranges of the reflectors, and since
nothing moves far during a frame, the peaks sit in the same place in every chirp: vertical
stripes. The guardrail is the bright band close in, fading with range; the car is the thin line at
35 meters. The pedestrian is not visible yet.

C: an FFT across the chirps, column by column. The car's stripe was not the same in every chirp:
its phase turned a little from chirp to chirp, because the car came a little closer each time.
The second FFT turns that rate into speed. Now the car is a spot at minus 10 meters per second,
and the guardrail, standing still, collapses onto the zero-speed line. And the pedestrian appears
at 60 meters: the second FFT adds up 64 chirps, so it gains 18 decibels over the noise, which is
what lifts the pedestrian out of it.
-->

---
routeAlias: range-doppler-cfar
---

## The range–Doppler map and CFAR

<div class="grid grid-cols-[1.6fr_1fr] gap-6 items-start">
<div>

<RangeDopplerMap />

</div>
<div>

- the radar stands still: everything that does not move lands on the **zero-speed line**, the
  guardrail here
- **CFAR** (constant false-alarm rate): each cell is compared with the mean of its neighbors, so
  the threshold rises where clutter is high
- raise the noise: the weak pedestrian is **missed** first; lower the threshold: it comes back,
  with false alarms

<div class="caption text-left">The lecture's simulated scene, 64 chirps × 38 µs, 0.59 m × 0.8 m/s cells.
TI's example frame, 256 chirps: ±92 km/h, Δv ≈ 0.2 m/s.</div>

</div>
</div>

<!--
The range-Doppler map, live, from the same simulated scene. Range across, radial speed up, power
as color, and white dots where CFAR accepts a cell.

The car at 35 meters, approaching at 10 meters per second. The pedestrian at 60 meters, slow and
small. And a horizontal line at zero speed: the guardrail. The radar stands still, so everything
that stands still has zero radial speed and lands on that one line. A stopped car would land there
too, and so would a bridge; that is the problem the imaging radar solves, two slides on.

How are detections picked? A fixed threshold would either miss weak targets or flood the radar with
false ones where there is clutter, a guardrail or rain. CFAR, constant false-alarm rate, compares
each cell with the average of its neighbors and only accepts it when it stands clearly above them.
The threshold slider sets how far above: 11.5 decibels holds the false-alarm rate near one in a
million here.

Now play. Raise the noise. The car survives, the pedestrian goes first: it is a small reflector, and
farther away than the car. Then lower the threshold: the pedestrian comes back,
but so do false alarms, counted under the map. That trade, missed targets against false alarms,
is the one every radar designer tunes.
-->

---
routeAlias: radar-imaging
---

## 4D imaging radar

<div class="grid grid-cols-2 gap-6 items-start">
<div>

<img src="/diagrams/03-imaging-mimo.svg" alt="Left: the real antennas, three transmitters TX1 and TX2 4d apart in a row and TX3 between them raised by d, and four receivers RX1 to RX4 spaced d = λ/2. Right: the virtual array they form, one element at the sum of each TX and RX position: a row of eight, four from TX1 and four from TX2, for azimuth, and a second row of four from TX3, offset by d, for elevation. Each TX sends in turn and every RX listens; ARS 540: 12 × 16 = 192 channels."/>

**What:** range, speed, azimuth *and elevation*, a dense point cloud instead of a few points.

**How:** MIMO. N<sub>TX</sub> × N<sub>RX</sub> channels act like a virtual array, spread in 2D: about 1° in
azimuth plus elevation.

</div>
<div>

<img src="/diagrams/03-imaging-bridge.svg" alt="Side view, not to scale. The radar in the bumper of our car at 0.5 m sends a beam fan forward. Ahead, a stopped car stands under a bridge whose underside is at 5 m. Both close at −20 m/s, our own speed. The radar's points are colored by height on a scale from 0 to 6 m: the car's points sit at 0.4 to 1.5 m, the bridge's at about 5 m."/>

**Stopped car or bridge?** Same range, same speed, so Doppler cannot tell; classic ACC drops
stationary targets (ISO 15622). Elevation can: the bridge at about 5 m, the car at 0.5–1.5 m.

</div>
</div>

<div class="caption text-left">Continental ARS 540: 12 × 16 = 192 channels. Arbe Phoenix: 48 × 48 = 2304. Mobileye imaging
radar: over 1500. Cascaded chips from TI (4 × AWR2243 = 12 × 16) and NXP.</div>

<!--
The last kind of radar before the subtypes table: the imaging radar, often called 4D radar. Classic
radars measure three things: range, radial speed and the angle sideways. An imaging radar adds the
fourth, elevation, and it measures azimuth much more finely. The result is no longer a handful of
points per object but a point cloud, closer to what a lidar delivers.

How? Fine angles need a wide antenna, and many antennas. The trick is MIMO, multiple input,
multiple output. On the left, a toy version: three transmitters and four receivers, seven real
antennas. The transmitters take turns, and every receiver listens to each of them. Each pair of a
transmitter and a receiver behaves like one antenna sitting at the sum of their two positions. So
TX1 with the four receivers gives four virtual elements, TX2, placed four spacings further, gives
the next four, and we get a row of eight from seven real antennas. TX3 is raised by half a
wavelength, so its four virtual elements form a second row above: that offset is what measures
elevation. Three times four is twelve channels. Continental's ARS 540 has twelve transmitters and
sixteen receivers, 192 virtual channels, spread in two dimensions for about one degree in azimuth
and a usable angle in elevation.

On the right, why elevation matters. A stopped car under a bridge. Both are stationary, so both
close at our own speed, 20 meters per second: the same speed cell on the range-Doppler map. Doppler
cannot separate them. A classic radar without elevation sees one stationary target at that range,
and since most stationary targets are bridges, signs and manhole covers, classic ACC ignores
stationary targets it never saw moving; ISO 15622 allows it. The imaging radar measures the height
of every point: the bridge's at about 5 meters, the car's between half a meter and one and a half.
Colored by height, they are plainly two objects, and the car can brake for the one at bumper
height.

One more benefit: with many points per object, the radar can start to say what it sees. A
pedestrian's swinging arms and legs spread its return over several speeds, the micro-Doppler
signature, and the shape of a point cluster separates a pedestrian from a pole or a car.

The caption lists real products. Continental's ARS 540, 192 channels. Arbe's Phoenix, 48 by 48,
2304 channels. Mobileye's imaging radar, over 1500. And the chip makers sell building blocks:
TI cascades four of its 3-transmit, 4-receive chips into 12 by 16, NXP does the same with its
transceivers. Imaging radar is radar's answer to lidar, at a fraction of the cost.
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
<Link to="radar-chirp-settings">Three profiles, plotted →</Link>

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
24 gigahertz wideband band is closed to new cars
in the European Union, the lower part since 2013 and the upper part since 2018, with four more
years for cars type-approved before. 77 gigahertz also needs an antenna three times smaller than 24
for the same beam, and gives three times more Doppler shift per meter per second.
-->

---
routeAlias: radar-chirp-settings
---

## Chirp profiles: the slope trades reach for resolution

<div class="diagram-wide">

<img src="/figures/03-chirp-settings.svg" style="max-height: 26rem" alt="Three simulated panels. Left: frequency against time, two chirps of each of three profiles in turn: long range rising 300 MHz from 76 GHz over 51 µs, mid range rising 1 GHz from 77 GHz over 26 µs, short range rising 4 GHz from 77 GHz over 51 µs. Middle: the same scene, two reflectors 0.4 m apart at 12 m and a truck at 150 m, seen by each: long range, 0.50 m cells reaching 512 m, merges the pair but sees the truck; mid range, 0.15 m cells reaching 77 m, splits the pair just, and the truck is cut; short range, 3.7 cm cells reaching 38 m, splits the pair cleanly, and the truck is cut. Right: the Doppler spectrum of a target closing at 30 m/s with chirp periods of 38 and 45 µs, each repeating every twice its largest speed; the only speed where both have a peak is the true −30 m/s."/>

</div>

<div class="grid grid-cols-3 gap-6 text-sm">
<div>

$f_b = \dfrac{2SR}{c}$, and the ADC caps $f_b$ (here 20 MHz): **steep slope** → short reach, fine
cells; **shallow slope** → long reach, coarse cells.

</div>
<div>

**Long** 300 MHz: ΔR 0.5 m. **Mid** 1 GHz: 15 cm, 77 m. **Short** 4 GHz: 3.7 cm, 38 m. The long
profile's real reach, about 300 m, is set by echo power, not the ADC.

</div>
<div>

**Profiles alternate** frame by frame; two chirp periods fold a fast target to two different wrong
speeds, and only the true speed fits both.

</div>
</div>

<!--
The sentence on the subtypes slide, as pictures. All three panels are simulated with the same
radar chain as the rest of the section.

The rule first, bottom left. The beat is 2 S R over c: slope times round trip. The ADC samples the
beat, here at 20 megahertz, so it caps the beat, and with it the range: the steeper the slope, the
sooner the beat runs out of the ADC's band. And the range cell is c over twice the bandwidth swept,
so the steeper the slope, the more bandwidth and the finer the cells. One slope, two consequences
pulling against each other.

Left: three profiles, one frame of each after the other, which is what a radar does. Long range:
300 megahertz over about 51 microseconds, a shallow ramp in the 76 to 77 gigahertz band. Mid range:
1 gigahertz in 26 microseconds. Short range: 4 gigahertz over 51 microseconds, the full 77 to 81
gigahertz band, a steep ramp.

Middle: what each sees of the same scene, two reflectors 40 centimeters apart at 12 meters, think a
car and a pedestrian beside it, and a truck at 150 meters. The long profile has half-meter cells:
the pair is one blob, but its ADC would reach 512 meters, and the truck is there. In a real
long-range radar the reach ends near 300 meters for a car, and that limit is set by the echo power,
which falls with the fourth power of range, two slides on. The mid profile, 15 centimeter cells,
just splits the pair and reaches 77 meters. The short profile, under 4 centimeter cells, splits the
pair cleanly, but its beat leaves the ADC's band at 38 meters, and the truck is cut.

Right: speed folding. The phase step between chirps can only be measured within plus or minus pi,
so the speed is unambiguous only up to lambda over 4 T_c. A target closing at 30 meters per second,
108 kilometers per hour relative, is beyond that for both settings here. With 38 microsecond chirps
it shows up at plus 21, with 45 microsecond chirps at plus 13: two wrong answers. But each spectrum
really repeats every twice its maximum speed, and the only place where both repeat patterns have a
peak is minus 30, the true speed. That is why radars alternate settings from frame to frame.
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
- **what it is**: a detection is range, radial speed and azimuth (horizontal angle): a point,
  not a pedestrian

</div>
</div>

<div class="diagram-band">

<img src="/diagrams/03-radar-azimuth.svg" alt="Top view: the radar at the origin with its boresight to the right; a target at range R along a line of sight at azimuth θ from the boresight. The target moves with velocity v; only its part along the line of sight, v_r, shifts the echo. Across the line of sight at the target, one degree of azimuth spans about 1.75 m at 100 m."/>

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
Fourth, a radar does not know what it sees. A detection is three numbers: range, radial speed and
azimuth, the horizontal angle.

The sketch below says which angle. The radar looks along its boresight; the target sits at range R
and azimuth theta off that line. Azimuth comes from the phase difference of the echo across the
receive antennas, side by side, as on the angle slide. Classic radars have antennas in one row
only, so they measure no elevation, and that is exactly why they cannot separate a bridge from a
stopped car; the imaging radar adds the second row. Speed is only the part along the line of sight,
v_r. And across the line of sight one degree is 1.75 meters at 100 meters: that is the "where,
sideways" problem from the right column.

One more physical limit: the echo power falls with the fourth power of distance, so small targets
are lost first. That is the next slide.
-->

---
routeAlias: radar-range-rcs
---

## Why small targets vanish first: R⁴

<div class="grid grid-cols-[1.25fr_1fr] gap-8 items-start">
<div>

<img src="/figures/03-range-rcs.svg" alt="Received power in dB above a detection threshold against range on a log axis from 10 to 1000 m, for a truck of 100 m², a car of 10 m² and a pedestrian of 0.5 m². Each is a straight line falling 40 dB per decade, the truck highest. With the threshold set so the car is lost at 200 m, the pedestrian crosses it at 95 m and the truck at 356 m."/>

</div>
<div>

$$P_{rx} \propto \frac{\sigma}{R^4} \qquad R_{max} \propto \sigma^{1/4}$$

1/R² on the way out, 1/R² back: twice the range is **−12 dB**, ten times **−40 dB**.

<div class="tight">

| Target | RCS σ, roughly | dBsm | reach, car at 200 m |
|---|---|---|---|
| truck | 100 m² | 20 | 356 m |
| car | 10 m² | 10 | 200 m |
| pedestrian | 0.5–1 m² | −3…0 | 95–112 m |

</div>

<div class="caption text-left">RCS: order-of-magnitude values; a real target swings by ten decibels and more with the
angle it is seen from.</div>

</div>
</div>

<!--
Why a radar loses a pedestrian long before a truck.

The radar's wave spreads out on the way to the target, so the power reaching it falls with the
square of the range. The target scatters it back, and it spreads again on the way home: another
square. So the received power falls with the fourth power of range. Twice the range, sixteen times
less power, minus 12 decibels. Ten times the range, ten thousand times less, minus 40 decibels.

What a target sends back is its radar cross-section, sigma, in square meters, or in decibels
relative to one square meter, dBsm. Rough values: a truck about 100 square meters, 20 dBsm; a car
about 10, 10 dBsm; a pedestrian half a square meter to one, minus 3 to 0 dBsm. These are orders of
magnitude: the same car can change by ten decibels and more as it turns.

The plot: received power against range, on a log axis, so each target is a straight line falling 40
decibels per decade. The dashed line is the detection threshold, set here so a car is lost at 200
meters. Where a line crosses it is that target's reach. Since power goes with sigma over R to the
fourth, the reach goes with the fourth root of sigma. A pedestrian against a car: the fourth root of
one twentieth, about 0.47, so 95 meters where the car reaches 200. A truck reaches 356. And a
pedestrian against a truck, the fourth root of one two-hundredth, about 0.27: a radar that sees a
truck at 300 meters sees a pedestrian at about 80.

That is why the long-range profile's real reach, about 300 meters, is set by power, not by its ADC.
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
