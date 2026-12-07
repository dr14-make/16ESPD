---
routeAlias: radar
layout: section
---

###### Section 03

# Radar

Radio echoes at 76–81 GHz: range and closing speed, measured directly, in any weather.

<!--
Section three, radar. Radar is the sensor behind adaptive cruise control and most emergency
braking. It measures two things directly: how far away the target is, and how fast that distance
changes. It works with radio echoes at seventy-six to eighty-one gigahertz. And unlike light, its
waves pass through fog and rain.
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

A radar measures range by the delay of the echo. But at one hundred meters, that delay is only six
hundred sixty-seven nanoseconds. That is far too short to time cheaply with the precision we need.
So a car radar does not send pulses. It sends chirps.

The right column, top. A chirp is a burst of ten to sixty microseconds whose frequency rises in a
straight line, for example from seventy-seven to eighty-one gigahertz. The radar sends not one but
a train of them: two hundred fifty-six in one frame, in an example from the chip maker Texas
Instruments, TI for short. The little wave under the text shows one chirp, slowed down hugely so
you can see the frequency rise.

Now top left: frequency against time. The solid ramp is the chirp the radar sends. The dashed ramp
is the echo: the same ramp, delayed by tau, the round trip. At any moment the two differ by a fixed
frequency. That difference is the beat frequency, f b. The radar mixes the echo with what it is
sending right now, and gets a tone at exactly that difference. The delay in the drawing is far too
large. In reality it is a fraction of a microsecond against a chirp of tens of microseconds.

Back to the right: why not pulses, and the formulas. The slope S is the bandwidth B over the chirp
time T c. The beat is the slope times the delay. The delay is two R over c. So the range is c times
f b, over two S. In TI's long-range example the slope is ten megahertz per microsecond. A target
at one hundred meters then gives a tone of six point six seven megahertz. A few megahertz is easy
for a cheap analog-to-digital converter, an ADC, to sample. That is the whole point of the chirp:
it turns a delay of nanoseconds into a tone of megahertz.

The second formula is the range resolution. Two targets are told apart if their ranges differ by
at least c over two B. That is half a meter for three hundred megahertz of bandwidth. It is under
four centimeters for the four gigahertz of the seventy-seven to eighty-one gigahertz band.
Resolution is not accuracy: a single target is located far better than that.

The last line on the right: an FFT, a fast Fourier transform, splits the beat samples into their
frequencies. Each target gives one peak, and the peak's frequency is its range.

Bottom left, that FFT on the lecture's simulated scene, for one chirp. Each tick is labeled twice,
in meters and in megahertz, because they are the same thing. The guardrail is close and strong.
The car stands at thirty-five meters. And the pedestrian at sixty meters is not there: in a single
chirp it is under the noise. Hold that thought. The second FFT, across many chirps, brings it out.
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
This slide answers the question "why not pulses?" from the last slide, with a live demo.

The demo is on the left, in three traces. The top trace is what the radar received. The middle one
is the template, a copy of what it sent. The radar slides the template along what it received.
At every position it adds up how well the two match. That is the matched filter, the bottom
trace. Where the template sits on an echo, the match peaks.

Start with the plain pulse and two targets four meters apart. Press sweep. The template slides
along, and the bottom trace builds up. A plain pulse gives a triangle per target, as wide as the
pulse. Two targets closer than c tau over two, here six meters, merge into one hump.

Raise the noise to about three. The received trace is a mess, but the filter still finds the hump,
because it adds up the whole pulse's energy. Now shorten the pulse to ten nanoseconds. The two
targets separate. But look at the noise in the bottom trace. At the same transmitter power, a short
pulse carries a quarter of the energy, and the peaks drown. That is the trade a plain pulse forces:
you get resolution or range, not both.

Switch to the chirp, back at forty nanoseconds and three hundred megahertz. It has the same
length, the same power and the same energy as the long plain pulse, so it survives the noise. But
the output is a narrow spike. The resolution is now c over two B, half a meter. The two targets
four meters apart are clearly two. The chirp compressed itself B times tau times, here twelve
times. Real car radars go much further. A forty-microsecond chirp over one gigahertz is compressed
forty thousand times.

Last, speed. Set thirty meters per second. At seventy-seven gigahertz the Doppler shift is fifteen
kilohertz, far too small to see here. So turn the exaggeration up to ten to the power three point
five. The chirp's peak stays sharp, but it moves: an approaching target reads closer than it is.
That is the range-Doppler coupling of the next slide: within one chirp, a shift in frequency looks
like a shift in time. With the plain pulse, the peak stays put but shrinks instead.

Now the right column. The first two points sum up what we just saw. The third point matters most.
Car radars do not run a matched filter like this. They mix the echo with the chirp being sent and
take an FFT of the beat tone, as on the last slide. Mathematically, that gives the same compressed
peak, at the same c over two B. It is one mechanism, computed in a way a cheap chip can afford.

The numbers in the demo are scaled so the screen can draw them. The pulses last nanoseconds
instead of microseconds, and the carrier is drawn at a few hundred megahertz. The readouts under
the plot are the true values.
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
Closing speed. A moving target shifts the frequency of the echo. That is the Doppler effect, the
one you know from an ambulance siren.

The picture first. Left, the plain tone. We send one line at f zero. An approaching target sends
it back a little higher, a receding one a little lower.

Right, the same in the chirp view. Now the echo ramp is shifted twice: to the right by the delay,
and up by the Doppler shift. Within one chirp, both shifts just change the beat a little. So one
chirp cannot tell a bit more range from a bit of speed. That is the same coupling the pulse
compression demo showed: turn the speed up there, and the chirp's peak walks in range.

Bottom left, the formula. The Doppler shift f d is two times the radial speed, over the
wavelength. The shift happens twice, on the way out and on the way back, hence the factor two. At
seventy-seven gigahertz that is one hundred forty-two point seven hertz per kilometer per hour. At
seventy-six point five gigahertz it is one hundred forty-one point eight. At ten meters per second
of closing speed, the shift is about five point one kilohertz. One range cell is about forty
kilohertz of beat, so within one chirp the speed hardly shows. And only the radial part of the
speed counts, the part along the line of sight. A car crossing in front of us reads about zero.

So the speed comes from somewhere else. It comes from the phase of the beat tone. As the target
moves a fraction of a wavelength, that phase turns a little from one chirp to the next. A second
FFT, across the chirps, turns that phase rotation into speed.

Bottom right, the speed resolution. Delta v is lambda over two N T c. So more chirps, a longer
frame, give finer speed. In TI's example, two hundred fifty-six chirps of thirty-eight
microseconds, the largest speed it can tell apart is ninety-two kilometers per hour either way.
The speed resolution is zero point two meters per second. Our simulated scene uses sixty-four
chirps, so zero point eight meters per second.

The result of both FFTs is the range-Doppler map. The link on the slide jumps to it, a few slides
on.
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
Angle. The picture on the left shows four receive antennas side by side. They sit half a
wavelength apart: about two millimeters at seventy-seven gigahertz.

An echo from straight ahead reaches them all at once. An echo from the side, at angle theta,
reaches each antenna a little later than its neighbor. The extra path is d times sine theta. That
extra path is a phase difference. The formula on the right: delta phi equals two pi d sine theta,
over lambda.

So measure the phase step from antenna to antenna, and you have the angle. With the antennas half
a wavelength apart, the phase step stays within plus or minus pi for every angle in front. So
there is no ambiguity. In practice this is a third FFT, across the antennas.

How finely it resolves depends on how wide the row of antennas is. It is about two over N radians
for N antennas half a wavelength apart. Four antennas give about thirty degrees. That is why a
classic radar is so bad at saying where a target is sideways. One degree needs a row of about one
hundred, a virtual row. That is what the imaging radar builds, a few slides on.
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
The radar's processing chain, in two rows. The raw data are the samples of the beat signal from
the mixer, for every chirp and every receive antenna.

A first FFT over the samples of one chirp is the range FFT. It turns each target's beat tone into
a peak at its range. A second FFT, across the chirps, is the Doppler FFT. It turns the phase
rotation from chirp to chirp into radial speed. Together they give the range-Doppler map: one cell
for each range and speed.

Second row. On that map, CFAR detection picks the cells that stand clearly above their
neighbors. We see how on the slide after next. For each detection, the phase differences across
the antennas give the angle. A car returns many detections, from its bumper, wheels and mirrors.
So clustering groups them into one object.

The line under the chain: the radar's own chip runs all of this, every fifty to seventy
milliseconds. What leaves the radar is an object list. For each object it holds a range, a speed,
an angle and a radar cross-section, how strongly the object reflects. That list goes over CAN or
Ethernet to the car's ECUs, not the raw echoes. And it is what our radar block models: one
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
The radar's two FFTs, on the lecture's simulated scene. The radar stands still. A car thirty-five
meters away approaches at ten meters per second. A pedestrian at sixty meters walks slowly towards
us. And a guardrail runs along the road. The radar sends sixty-four chirps.

Panel A, the raw data. Each row is one chirp's beat samples. You see stripes, nothing you could
point at and call a car.

Panel B, after an FFT along each row. Every chirp now has peaks at the ranges of the reflectors.
Nothing moves far during one frame, so the peaks sit in the same place in every chirp: vertical
stripes. The guardrail is the bright band close in, fading with range. The car is the thin line at
thirty-five meters. The pedestrian is not visible yet.

Panel C, after an FFT across the chirps, column by column. The car's stripe was not the same in
every chirp. Its phase turned a little from chirp to chirp, because the car came a little closer
each time. The second FFT turns that rate into speed. Now the car is a spot at minus ten meters per
second. The guardrail stands still, so it collapses onto the zero-speed line. And the pedestrian
appears at sixty meters. The second FFT adds up sixty-four chirps, which gains eighteen decibels
over the noise. That is what lifts the pedestrian out of it.

The two lines under the figure say the same thing in short: A to B gives range, B to C gives
speed.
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
The range-Doppler map, live, from the same simulated scene. It is on the left. Range runs across,
radial speed runs up, and the color is the power. White dots mark the cells that CFAR accepts.

Find the car at thirty-five meters, approaching at ten meters per second. Then the pedestrian at
sixty meters, slow and small. And a horizontal line at zero speed: the guardrail. The radar stands
still, so everything that stands still has zero radial speed and lands on that one line. A stopped
car would land there too, and so would a bridge. That is the problem the imaging radar on the next
slide solves.

Now the right column. How are detections picked? A fixed threshold would fail one of two ways. It
would miss weak targets, or flood the radar with false ones where there is clutter. Clutter means
unwanted echoes, from a guardrail or from rain. CFAR stands for constant false-alarm rate. It
compares each cell with the average of its neighbors. It accepts the cell only when it stands
clearly above them. So where the clutter is high, the threshold rises with it. The threshold
slider sets how far above: eleven and a half decibels keeps the false-alarm rate near one in a
million here.

Now play. Raise the noise. The car survives, and the pedestrian goes first: it is a small
reflector, and farther away than the car. Then lower the threshold. The pedestrian comes back, but
so do false alarms, counted under the map. That trade, missed targets against false alarms, is the
one every radar designer tunes.

The caption gives the cell size of our scene: sixty-four chirps of thirty-eight microseconds, so
cells of zero point five nine meters by zero point eight meters per second. TI's example frame of
two hundred fifty-six chirps reaches ninety-two kilometers per hour either way, with a speed
resolution of zero point two meters per second.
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
The last kind of radar before the subtypes table: the imaging radar, often called 4D radar. A
classic radar measures three things: range, radial speed, and the angle sideways, the azimuth. An
imaging radar adds the fourth, elevation, the angle up and down. It also measures azimuth much
more finely. The result is no longer a handful of points per object. It is a point cloud, closer to
what a lidar delivers.

How? Fine angles need a wide antenna, made of many antennas. The trick is called MIMO: multiple
input, multiple output.

Top left, a toy version: three transmitters and four receivers, seven real antennas. The
transmitters take turns, and every receiver listens to each of them. Each pair of one transmitter
and one receiver acts like one antenna, sitting at the sum of their two positions. So TX one with
the four receivers gives four virtual antennas. TX two sits four spacings further along, so it
gives the next four. That makes a row of eight from seven real antennas. TX three is raised by
half a wavelength. So its four virtual antennas form a second row above, and that offset is what
measures elevation. Three times four is twelve channels. Continental's ARS 540 has twelve
transmitters and sixteen receivers: one hundred ninety-two virtual channels. They are spread in
two directions, for about one degree in azimuth and a usable angle in elevation.

On the right, why elevation matters. A stopped car stands under a bridge. Both stand still, so
both close at our own speed, twenty meters per second. They land in the same speed cell of the
range-Doppler map, so Doppler cannot separate them. A classic radar without elevation sees one
stationary target at that range. Most stationary targets are bridges, signs and manhole covers. So
classic adaptive cruise control ignores stationary targets it never saw moving. The standard for
it, ISO 15622, allows that. The imaging radar measures the height of every point. The bridge's
points sit at about five meters. The car's sit between half a meter and one and a half meters.
Colored by height, they are plainly two objects, and the car can brake for the one at bumper
height.

One more benefit. With many points per object, the radar can start to say what it sees. A
pedestrian's swinging arms and legs spread the echo over several speeds. That is called the
micro-Doppler signature. And the shape of a cluster of points tells a pedestrian from a pole or a
car.

The caption at the bottom lists real products. Continental's ARS 540: one hundred ninety-two
channels. Arbe's Phoenix: forty-eight by forty-eight, two thousand three hundred four channels.
Mobileye's imaging radar: over fifteen hundred. And the chip makers sell building blocks. TI
cascades four of its chips, each with three transmitters and four receivers, into twelve by
sixteen. NXP does the same with its chips. Imaging radar is radar's answer to lidar, at a fraction
of the cost.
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
Radars on a car come in a few types. The table on the left has one row each.

The long-range front radar looks up to three hundred meters ahead. Its beam is narrow for the far
range. It drives adaptive cruise control and emergency braking.

The corner radars look about one hundred meters, but wide, up to ninety degrees either side. They
watch the blind spot, lane changes and cross traffic.

Four-D imaging radars, like Continental's ARS 540, add elevation to range, speed and azimuth. That
lets a radar keep a stopped car under a bridge and ignore the bridge. Older radars could not tell
the two apart.

Inside the cabin, a sixty-gigahertz radar in the roof lining sees the tiny chest motion of
breathing and heartbeat. It sees it even for a sleeping child in a rear seat or a footwell. Euro
NCAP rates the safety of new cars. Its occupant-monitoring protocol only gives points for
child-presence detection when the car senses such signs of life directly. And it expects a warning
within seconds of locking a car with a child left inside.

On the right, first the mode of operation. Each type runs its own chirp setting. Long, shallow
chirps reach far. Steep chirps over a wide band, up to four gigahertz, separate close targets
finely. Radars switch between several settings, so that a speed that is ambiguous in one is
resolved by another. The link opens the next slide, with three such settings plotted.

Then the band. Today's car radars use seventy-six to eighty-one gigahertz. Seventy-six to
seventy-seven is for long range. Seventy-seven to eighty-one is for short range, where four
gigahertz of bandwidth separates targets four centimeters apart. The twenty-four gigahertz
wideband, called UWB, is closed to new cars in the European Union. The lower part closed in twenty
thirteen, the upper part in twenty eighteen. Cars type-approved before that got four more years.
Narrowband twenty-four gigahertz stays, for example in blind-spot radars. Seventy-seven gigahertz
also needs an antenna three times smaller than twenty-four gigahertz for the same beam. And it
gives three times more Doppler shift per meter per second.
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
This slide turns one sentence of the subtypes slide into pictures. All three panels are simulated
with the same radar chain as the rest of the section.

Left panel: three chirp settings, or profiles, one after the other, as a radar runs them. Long
range sweeps three hundred megahertz in about fifty-one microseconds. It is a shallow ramp in the
seventy-six to seventy-seven gigahertz band. Mid range sweeps one gigahertz in twenty-six
microseconds. Short range sweeps four gigahertz in fifty-one microseconds, the full seventy-seven
to eighty-one gigahertz band. It is a steep ramp.

Now the rule, in the text bottom left. The beat is two S R over c: the slope times the round trip.
The ADC samples the beat, here at twenty megahertz, so it caps the beat, and with it the range.
The steeper the slope, the sooner the beat runs out of the ADC's band. But the range cell is c over
two times the bandwidth swept. So the steeper the slope, the more bandwidth, and the finer the
cells. One slope, two results that pull against each other.

Middle panel, and the middle text: what each profile sees of the same scene. There are two
reflectors forty centimeters apart at twelve meters. Think of a car with a pedestrian beside it.
And there is a truck at one hundred fifty meters. The long profile has half-meter cells. The pair
is one blob. But its ADC would reach five hundred twelve meters, and the truck is there. A real
long-range radar reaches about three hundred meters for a car. That limit is set by the echo
power, which falls with the fourth power of range. That is two slides on. The mid profile, with
fifteen-centimeter cells, just splits the pair and reaches seventy-seven meters. The short profile,
with cells under four centimeters, splits the pair cleanly. But its beat leaves the ADC's band at
thirty-eight meters, and the truck is cut.

Right panel, and the right text: speed folding. The phase step between chirps can only be measured
within plus or minus pi. So the speed is unambiguous only up to lambda over four T c. A target
closing at thirty meters per second, one hundred eight kilometers per hour relative to us, is
beyond that for both settings here. With thirty-eight-microsecond chirps it shows up at plus
twenty-one. With forty-five-microsecond chirps it shows up at plus thirteen. Two wrong answers. But
each spectrum really repeats every twice its largest speed. The only place where both repeating
patterns have a peak is minus thirty, the true speed. That is why radars switch settings from
frame to frame.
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
Left, good at. First, the closing speed, measured directly by the Doppler effect, to about a tenth
of a meter per second. Range to three hundred meters, to about forty centimeters. Weather and
light hardly matter: that is radar's biggest advantage over every optical sensor. It can hide
behind the bumper or the badge. And it is affordable: most new cars have one.

Right, bad at. First, where the target is sideways. The angle cell grows with distance. At one
hundred meters, one degree is one point seven five meters, and four degrees is two lanes. Two cars
side by side at the same speed blur into one.

Second, stopped objects. A stopped car comes towards us at our own speed, exactly like a bridge, an
overhead sign or a manhole cover. Classic radars had no elevation to tell them apart. So classic
adaptive cruise control ignores stationary targets it never saw moving. The standard for it, ISO
15622, section six point two point two, allows that.

Third, ghosts. At millimeter wavelengths, guardrails and tunnel walls act as mirrors. An echo that
takes a detour shows up as a phantom target.

Fourth, a radar does not know what it sees. A detection is just three numbers: range, radial speed
and azimuth, the horizontal angle. It is a point, not a pedestrian.

The sketch at the bottom shows which angle. The radar looks along its boresight, the line straight
ahead of it. The target sits at range R, and at azimuth theta off that line. Azimuth comes from
the phase difference of the echo across the receive antennas side by side, as on the angle slide.
Classic radars have antennas in one row only, so they measure no elevation. That is exactly why
they cannot separate a bridge from a stopped car. The imaging radar adds the second row. The speed
the radar measures is only the part along the line of sight, v r. And across the line of sight,
one degree is one point seven five meters at one hundred meters. That is the "where, sideways"
problem at the top of the right column.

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

Start with the formula on the right. The radar's wave spreads out on the way to the target. So the
power reaching the target falls with the square of the range. The target scatters it back, and it
spreads out again on the way home: another square. So the received power falls with the fourth
power of range. Twice the range is sixteen times less power, minus twelve decibels. Ten times the
range is ten thousand times less, minus forty decibels.

How much a target sends back is its radar cross-section, sigma. It is measured in square meters,
or in decibels relative to one square meter, called dBsm. The table gives rough values. A truck is
about one hundred square meters, twenty dBsm. A car is about ten, ten dBsm. A pedestrian is half
a square meter to one, minus three to zero dBsm. These are only orders of magnitude, as the caption
says. The same car can change by ten decibels and more as it turns.

Now the plot on the left. It shows received power against range, on a log axis. So each target is
a straight line, falling forty decibels for every factor of ten in range. The dashed line is the
detection threshold. It is set here so that a car is lost at two hundred meters. Where a line
crosses the threshold is that target's reach.

Power goes with sigma over R to the fourth. So the reach goes with the fourth root of sigma. A
pedestrian against a car: the fourth root of one twentieth is about zero point four seven. So the
pedestrian is lost at ninety-five meters, where the car reaches two hundred. A truck reaches three
hundred fifty-six. And a pedestrian against a truck: the fourth root of one two-hundredth is about
zero point two seven. A radar that sees a truck at three hundred meters sees a pedestrian at about
eighty.

That is why the long-range profile's real reach, about three hundred meters, is set by power, not
by its ADC.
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
Where radar is used, row by row. Adaptive cruise control holds the gap to the car in front, from
range and closing speed. We build that in Lecture eight. Emergency braking computes the time to
collision from the same two numbers: the gap divided by the closing speed. Usually the camera
confirms that the target really is a car. Blind-spot and lane-change warnings use the corner
radars. So does the rear cross-traffic alert when you reverse out of a parking space. And
robotaxis like Waymo's put imaging radars all around the car, next to the lidars and cameras.

The box at the bottom points ahead. Our radar block in the build is a front radar. It gives the
range and range rate of the car in front, twenty times a second. In section seven, build one plots
its samples against the true gap.
-->
