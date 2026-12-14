---
routeAlias: acc
layout: section
---

###### Section 03

# From cruise control to ACC

A speed controller that learned to see the car in front: two control levels, a gap that grows with
speed, and the limits ISO 15622 sets.

<!--
Section 03, the longest today: twenty minutes. We start from the plain cruise control, add a radar
to get adaptive cruise control (ACC), and end with exactly the controller you write in the
practical's first step. ISO 15622 is the international standard for ACC.
-->

---
routeAlias: cruise-control
---

## Cruise control

<div class="grid grid-cols-2 gap-8 items-start">
<div>

### What it does

- holds a **set speed** chosen by the driver, with no foot on the pedal
- buttons: on/off, set, resume, faster, slower; any brake press cancels it
- relieves the driver on long, empty roads; holds speed more evenly than a foot

### Where it came from

- Ralph Teetor, a blind engineer, patent filed 1948, granted 1950 (US 2,519,859)
- first in production: Chrysler "Auto-Pilot", 1958

</div>
<div>

### What it cannot do

- it does not see the car in front: the driver must brake, then resume
- it cannot brake: it slows only by closing the throttle (engine drag) or, in hybrids and EVs,
  by regeneration; downhill it may overshoot the set speed
- on a slippery road it keeps driving the wheels, where a driver would back off
- it tempts the driver to pay less attention

</div>
</div>

<!--
Ralph Teetor filed the patent in 1948, and it was granted in 1950. Teetor was blind; the story
goes that he got the idea riding with his lawyer, who slowed down while talking and sped up while
listening.

What cruise control does is simple: it holds the speed the driver set. You press set at the speed
you want, take your foot off, and the car holds it uphill and downhill. Touch the brake and it
lets go; resume takes you back to the set speed.

What it cannot do is the reason this lecture exists. It does not see the car in front. Every time
you catch up with a slower car you brake, it switches off, and you resume when the road is clear.

Classic cruise control also cannot brake. It can only take torque away: close the throttle, or ask
for zero or negative torque. So it slows the car only by engine braking, the engine's drag torque,
perhaps with a downshift in an automatic gearbox. A hybrid or an electric vehicle (EV) asks its
motor for negative torque instead: regenerative braking, which gives far more deceleration than
engine drag, so an EV holds its speed downhill much better. Regeneration is limited, though: with
a full or a cold battery it is reduced or unavailable. On a long descent the car may run faster
than the set speed, and the driver has to brake, which cancels the cruise control. Some newer cars
add braking through the brake control unit even without a radar; the classic system never did.

On a slippery road it keeps pushing torque where a driver would back off. And it invites the
driver to drift off. Adaptive cruise control fixes the first; the others stay.
-->

---
routeAlias: speed-loop
---

## The speed loop, then and now

<div class="grid grid-cols-2 gap-8 items-start">
<div>

### Then: a loop on the throttle

- speedometer cable → control box → **vacuum servo** pulling a second cable on the throttle
- with $e = v_\text{set} - v$:

$$
\text{throttle} = k_p\,e + k_i \textstyle\int e\,dt
$$

- a proportional term alone leaves an error on a hill; the integral term removes it
- any brake press cuts the servo

</div>
<div>

### Now: a request over CAN

- software in the powertrain ECU, or in a separate ADAS ECU
- sends a **torque or acceleration request over CAN** (Lecture 6); the ECU takes the larger of
  pedal and cruise, so the driver can always override
- for ACC, the request also reaches the friction brakes, through the ESC

$$
a_\text{req} = k_v\,(v_\text{set} - v)
$$

- the integral now sits in the lower level (coming up), so this loop can stay proportional

</div>
</div>

<!--
Then. A classic cruise control was a small box of its own: a speed sensor, a timer sampling every
100 milliseconds, five buttons and an actuator on the throttle. Teetor's first production system
took the speed from the rotating speedometer cable. The classic setup that followed has two cables
on the throttle: one from the pedal, one from the cruise servo. The servo is a vacuum chamber with a
spring-loaded diaphragm; valves let in engine intake vacuum or outside air, the diaphragm moves and
pulls the cable. From the 1980s an electronic module did the control and still drove that servo
through solenoid valves. A switch on the brake pedal cut it, often with a vacuum dump valve as a
mechanical backup.

The control idea is one loop on the throttle: compare the speed with the set speed, and open the
throttle more the slower you are. A proportional term alone leaves a steady error on a hill,
because it needs an error to produce the extra torque. An integral term removes it; you met the
same story with the motor's speed control in Lecture 4.

Now. On a car today, nothing pulls on the throttle. The pedal is only a sensor, and the engine's
electronic control unit (ECU) moves the throttle plate with an electric motor; an electric car has
no throttle at all, only an inverter that sets the motor torque. Cruise control is a piece of
software, in the powertrain ECU or in an advanced driver-assistance systems (ADAS) ECU, and it sends
a request over CAN, the controller area network bus from Lecture 6: "I want this much torque", or
"I want this acceleration". The ECU takes the larger of the pedal's request and the cruise
control's, which is why pressing the pedal always overrides it.

Here is the real difference between cruise control and adaptive cruise control (ACC): ACC's
request also goes to the friction brakes, through the electronic stability control (ESC), the
brake control unit. Classic cruise control could only take torque away.

And the formula moved. Today's loop requests an acceleration, and the integral term sits one level
lower, in the controller that turns that request into torque. We will see it in two slides.
-->

---
routeAlias: acc-history
---

## Adaptive cruise control: add a sensor

<div class="grid grid-cols-2 gap-8 items-start">
<div>

- a forward sensor measures the **gap** and the **gap rate** to the car in front
- with nobody ahead, it is a cruise control; with a slower car ahead, it **follows** it
- it brakes too, gently, through the brake controller (ESC), not through ABS

</div>
<div>

| Year | System | Sensor |
|---|---|---|
| 1995 | Mitsubishi Preview Distance Control | lidar |
| 1997 | Toyota laser ACC | lidar |
| 1999 | Mercedes Distronic | radar |
| 2006 | Lexus LS 460, all-speed ACC | radar, down to a stop |
| today | most cars | 77 GHz radar fused with the windshield camera |

</div>
</div>

<!--
The idea: add a forward sensor. With an empty road ahead, ACC is a cruise control. When it finds a
slower car, it slows down and follows it at a safe gap, and when that car leaves, it speeds back up
to the set speed.

It brakes, too, but gently. It is often said to work with the anti-lock braking system (ABS); it
doesn't. It asks the brake control unit, the electronic stability control (ESC), to build pressure
actively. ABS is the part that releases pressure
when a wheel locks, which ACC never gets close to.

The first systems in the mid-nineties used lidar: Mitsubishi in 1995, Toyota in 1997. Lidar
struggled in rain and fog, which you know why from Lecture 7. Mercedes brought radar ACC with
Distronic in 1999. In 2006 the Lexus LS 460 brought Toyota's all-speed ACC, which follows the car in
front down to a stop: the full speed range we meet later in this section. Today it is the 77 GHz
radar from Lecture 7, fused with the windshield camera.
-->

---
routeAlias: two-levels
---

## Two control levels

| | Upper level | Lower level |
|---|---|---|
| **decides** | what acceleration the car should have | how to get it: drive torque or brake pressure |
| **reads** | gap, gap rate, own speed, set speed | requested and measured acceleration, speed |
| **outputs** | acceleration request $a_\text{req}$, m/s² | torque request to the drive, pressure request to the brakes |
| **knows about** | the traffic | the car: mass, road load, the motor's lag |
| **in the practical** | **you write it** | given |

> Splitting the levels means the traffic logic never needs to know the car.

<!--
Every ACC is built in two levels, and this split is the most useful idea of the section.

The upper level looks at traffic: the gap, how fast it changes, our speed and the set speed. It
decides one number: the acceleration the car should have right now. It knows nothing about motors
or brakes.

The lower level knows the car. It gets the requested acceleration and turns it into a motor torque
or a brake pressure, using the car's mass and its road load, and it corrects for whatever the car
does differently.

The split means the same traffic logic works on a petrol car, an electric car or a truck: only the
lower level changes. In the practical you write the upper level. The lower level is given.
-->

---
routeAlias: lower-level
---

## The lower level you are given

$$
F = m\,a_\text{req} + F_\text{road}(v) \;+\; \text{PI}\big(a_\text{req} - a_\text{meas}\big)
$$

- **feed-forward**: the force that would give $a_\text{req}$ on a flat road, plus rolling resistance
  and drag (Lecture 1)
- **PI on measured acceleration**: corrects for slope, mass and model error
- **rate limit** on $a_\text{req}$: no step in torque reaches the drive
- positive force → motor torque; negative → regeneration first, then the friction brakes

<!--
The lower level you get in the practical works like this. First a feed-forward: the force that
would produce the requested acceleration on a flat road, which is mass times acceleration, plus
the road load: rolling resistance and aerodynamic drag, from Lecture 1. Most of the work is done
here, with no error needed.

Then a small proportional-integral (PI) controller on the measured acceleration, to correct what the
feed-forward got wrong: a hill, extra luggage, a wrong drag coefficient.

And a rate limit. The request may jump, but the torque must not: a real drive cannot step its
torque, the passengers feel it as a jolt, and our electric-drive model cannot either: a torque step
at high speed stops the solver.

A positive force goes to the motor; a negative one is regeneration first, then the friction brakes,
like the blending you saw in Lecture 4.
-->

---
routeAlias: spacing-policy
---

## How big a gap?

<div class="grid grid-cols-2 gap-8 items-start">
<div>

### Constant distance

$$
d_\text{des} = d_0
$$

the same gap at every speed

### Constant time gap

$$
d_\text{des} = d_0 + h\,v
$$

$h$ in seconds: how long until we reach the point where the lead is now

</div>
<div>

With $d_0 = 2$ m and $h = 1.8$ s:

| Speed | Desired gap |
|---|---|
| 50 km/h | 27 m |
| 80 km/h | 42 m |
| 130 km/h | 67 m |

</div>
</div>

<!--
The upper level first needs a target: how big should the gap be?

The obvious answer is a constant distance: thirty meters, always. It is wrong, for two reasons.
Thirty meters at 130 is less than a second; thirty meters at walking pace is absurd. And it makes a
column of cars unstable, which is section 04.

The answer every ACC uses is a constant time gap: a standstill distance d0, plus the time gap h
times our speed. h is a time: how long it takes us to reach the point where the car in front is
right now. That is exactly the "two-second rule" driving instructors teach, as a formula.

With the practical's numbers, 2 meters plus 1.8 seconds times speed: 27 meters at 50 km/h, 42 at
80, 67 at 130. Those three numbers are what your ACC must hold.
-->

---
routeAlias: iso-15622
---

## What ISO 15622 allows

<div class="grid grid-cols-2 gap-8 items-start">
<div>

### Time gap, above 8 m/s

- the shortest selectable gap $\tau_\text{min} \ge$ **0.8 s**
- at least one setting between **1.5 and 2.2 s**
- production cars: about 0.9 to 2.5 s, in three to five steps

</div>
<div>

### Also in the standard

- **comfort**: acceleration and deceleration are limited: about +2 and −3.5 m/s² at speed,
  +4 and −5 m/s² in stop-and-go; ACC is not an emergency brake
- when ACC cannot brake hard enough, cars warn the driver to brake
- ACC may ignore **stationary** objects, if the owner's manual says so

</div>
</div>

<div class="caption">ISO 15622: 0.8 s from the 2010 edition, 1.5–2.2 s from the 1999 draft, the
2018 values from published summaries; the acceleration limits as cited by de Winkel et al., 2023.
</div>

<!--
ISO 15622 is the standard for ACC. You will sometimes read that ACC keeps two, three or four
seconds; that is not what the standard says. It says the shortest gap the driver can select must be
at least 0.8 seconds, and at least one setting must lie between 1.5 and 2.2 seconds. Cars on the
market offer about one to two and a half seconds, in three to five steps on a button; one Toyota
offers about 0.9, 1.1, 1.6 and 2.2 seconds.

The standard also limits how hard ACC may accelerate and brake, so it stays comfortable: at speed,
about 2 m/s² up and 3.5 down, with a jerk limit of about 2.5 m/s³; in slow stop-and-go traffic the
limits widen to about 4 up and 5 down. The exact text is in the paid part of the standard; the
practical uses the at-speed round numbers. The consequence matters: ACC cannot avoid every crash.
When the car in front brakes harder than ACC may, cars warn the driver to brake, Toyota calls it
an approach warning, and autonomous emergency braking (AEB), section 05, takes over.

And one surprise for drivers: ACC is allowed to ignore stationary objects, if the manual says so.
That is why a classic ACC drives at full speed toward the end of a standing queue. A standing car
on a highway looks to a radar like a bridge or a sign.
-->

---
routeAlias: stop-and-go
---

## Speed ranges: stop-and-go

| Type | Works | At a standstill |
|---|---|---|
| limited speed range ACC (LSRA) | above a minimum speed, about 30 km/h | switches off, hands back to the driver |
| full speed range ACC (FSRA) | down to a stop behind a tracked car | holds the car within 3 s of stopping; resumes when the driver confirms, or, if the maker allows it, by itself |

<div class="caption">ISO 15622:2018 covers both; it absorbed ISO 22179 (FSRA).</div>

<!--
Early ACC worked only above a minimum speed, about 30 km/h, and handed back to the driver in slow
traffic. That is limited speed range ACC (LSRA).

Why the minimum? Three reasons. The sensor: early long-range radar and lidar were tuned for the
motorway, with a long range, a narrow beam, and moving targets only. Standing returns were filtered
out, because at speed they are mostly roadside clutter: signs, bridges, parked cars; that is the
Doppler filtering from Lecture 7. In slow traffic the car in front stops and becomes exactly such
a standing target, and a narrow beam sees little at short range and misses cars cutting in. The
actuators: the first systems could not brake at all, or only gently, with throttle and downshift;
stopping, and holding the car at a standstill, needs active braking through the electronic
stability control (ESC) plus a standstill hold or the electric parking brake. And the intended use:
ACC was a motorway comfort function, so below about 30 km/h it handed the hard cases, queue ends,
standing cars, pedestrians, back to the driver. Stop-and-go needed better short-range sensing,
which came with radar fused with a camera.

Today most cars have full speed range ACC (FSRA): it follows the car in front down to a stop, and
must hold the car within three seconds of stopping. Moving off again needs the driver to tap a
button or the pedal. Since the 2018 edition the standard no longer forbids starting by itself, so
some cars do after a short stop; Euro NCAP, the European New Car Assessment Programme, gives full
credit only when the car also checks the road ahead and that the driver is looking.

That is why the formula has the standstill distance d0: at zero speed the time-gap term vanishes,
and d0 is how close you stop behind the car in front.
-->

---
routeAlias: two-modes
---

## Two modes, one request

<div class="grid grid-cols-2 gap-8 items-start">
<div>

### Speed mode: nobody ahead, or far away

$$
a_\text{speed} = k_v\,(v_\text{set} - v)
$$

<div class="question">Speed mode is only proportional. On the speed-loop slide a P term left a speed
error on a hill. Why doesn't it here?</div>

### Gap mode: following

$$
a_\text{gap} = k_1\,\big(d - d_\text{des}\big) + k_2\,\dot d, \qquad d_\text{des} = d_0 + h\,v
$$

<div class="question">Does this law remind you of anything?</div>

</div>
<div>

### The request

$$
a_\text{req} = \min\left(a_\text{speed},\ a_\text{gap}\right)
$$

then limited to the comfort band.

The smaller request is always the safer one: the car never goes faster than the set speed, and
never closer than the gap allows.

</div>
</div>

<!--
An ACC has two jobs, and they are easy to combine.

Speed mode: the old cruise control, a request proportional to the speed error. Gap mode: a request
that holds the desired gap: k_1 on the gap error, k_2 on the gap rate, with the desired gap d_0 plus
the time gap h times our speed. The next slide takes it apart term by term.

Both are computed all the time, and the car gets the smaller one. If nobody is ahead, or the car in
front is far away, the speed request is smaller and the car cruises. As we close in on a
slower car, the gap request drops below and takes over. When the car in front speeds up beyond our
set speed, the speed request becomes the smaller again, and we never exceed the set speed. Picking
the minimum is always on the safe side.

Then the request is limited to the comfort band from the standard.

The question on the slide: ask it, wait, then answer. Speed mode is only proportional, P, yet
it settles exactly at the set speed. The lower level's proportional-integral (PI) controller on
acceleration makes the requested acceleration happen, hill or not. In steady state the measured
acceleration is zero, so the request is zero, so v equals the set speed. The speed loop then
behaves like dv/dt = k_v (v_set − v): first order, no steady-state error. An integrator up here
would also wind up while gap mode is in charge, because the min() leaves speed mode inactive for
long stretches; it would then need anti-windup and overshoot when control switches back.

Follow-up if there is time: when would a small error remain? When the drive saturates on a steep
hill, or when the lower level is too slow to deliver the request.

The second question, on the gap law: let them guess, do not answer yet. It is a mass on a spring
(k_1) and a damper (k_2), with the spring's rest length d_des; the slide after next shows it moving.
-->

---
routeAlias: gap-law
---

## A gap law to start from

$$
a_\text{gap} = k_1\,\big(d - d_\text{des}\big) + k_2\,\dot d, \qquad d_\text{des} = d_0 + h\,v
$$

| Term | When it acts | Pushes |
|---|---|---|
| $k_1\,(d - d_\text{des})$ | gap too short or too long | toward the desired gap |
| $k_2\,\dot d$ | gap closing ($\dot d < 0$) or opening | matches the lead's speed: damping |

The time gap $h$ becomes a distance at every step, from the current speed: $d_\text{des} = d_0 + h\,v$.

At rest in the follow: $d = d_\text{des}$ and $\dot d = 0$, so $a_\text{gap} = 0$.

<div class="question">Why not control the time gap itself, with the error <i>d</i>/<i>v</i> − <i>h</i>?</div>

> This is a starting point, not the answer. You choose the law and tune it against the tests.

<!--
Here is a gap law to start from. Two terms. The first pushes the gap toward the desired gap: too
close, it brakes; too far, it accelerates. The second uses the gap rate, the lead's speed minus
ours. When we are closing in, the gap rate is negative and the term brakes, before the gap error
has even built up. It matches our speed to the lead's, and it damps the first term, which on its
own would make the car oscillate around the desired gap like a spring: the next slide shows that
spring.

The driver chooses a time; the controller works in meters. At every step it multiplies the time
gap by our current speed and adds the standstill distance d0. That is the target the first term
pushes toward, so the target moves with speed: 27 meters at 50 km/h, 67 at 130, as on the
spacing-policy slide. The driver's button sets h, never meters.

The question on the slide, for the room: why not control the time gap directly, with the error d
over v minus h? Answer: it divides by our speed, so it blows up at a standstill and is badly
scaled at walking pace. Working in meters with d0 keeps the law defined all the way down to a stop,
which is what stop-and-go needs.

A detail for the curious: the desired gap changes when we accelerate, but the damping term uses
only the gap rate, not the gap rate minus h times our acceleration. That is fine for a starting
law; a student who wants to can add it.

In a steady follow both terms are zero: the gap is right and the speeds match.

How big should k1 and k2 be? That depends on the car, the lag of its drive and the tests. Too
small, and the car falls behind when the lead speeds up and closes in too far when it slows. Too
large, and it jerks and breaks the comfort limits. That trade-off is your first practical step. You
are free to use a different law; only the tests count.
-->

---
routeAlias: gap-law-spring
---

## Why the gap law settles

<div class="grid grid-cols-[1.75fr_1fr] gap-5 items-start">
<div>

<GapSpring />

</div>
<div>

Lead at constant speed: $\ddot d = -a$, so

$$
\ddot d = -k_1\,(d - d_\text{des}) - k_2\,\dot d
$$

- $k_1$: a **spring** of rest length $d_\text{des}$
- $k_2$: a **damper**, the shock absorber
- natural frequency $\omega_n = \sqrt{k_1}$
- damping ratio $\zeta = k_2 / (2\sqrt{k_1})$

<div class="question">Press time gap and set k₂ = 0. Nothing damps the spring any more. Why does
the car still settle?</div>

</div>
</div>

<!--
The gap law is not only like a spring: with the lead at a constant speed it is exactly a mass on a
spring and a damper. The gap's acceleration is the lead's acceleration minus ours, so with a
steady lead it is minus ours, and ours is the gap law. Our car hangs behind the lead on a spring
of stiffness k1, whose rest length is the desired gap, and a damper k2 in parallel: the shock
absorber the students know from suspensions. The natural frequency is the square root
of k1, the damping ratio zeta is k2 over two root k1.

The demo on the left: the lead drives the same profile as the figure "ACC following a lead that
slows and speeds up" two slides on: 20 meters per second, down to 16 and back. There is no drive
lag here, only the law, with the comfort limits of plus 2 and minus 3.5 meters per second squared.
Press play on each preset. "No damper", with a constant 38-meter gap: the follower swings around
the rest length and never settles; the gap swings by up to 10 meters. "Under-damped": a weak
damper, the swing dies out slowly. "Well damped" is the deck's time-gap law with k1 0.2 and k2 0.5:
no visible overshoot, the gap error stays below 0.3 meters.

The question on the slide: with the time gap on and k2 at zero there is no damper, yet the car
settles. Answer: the time gap is a damper too. The rest length d0 plus h v moves with our own
speed, and our speed is the lead's speed minus the gap rate. Write the gap error e as d minus d0
minus h times the lead's speed; then e double-dot equals minus k1 e minus (k2 plus h k1) e dot.
The time gap adds h k1 to the damping, so zeta becomes (k2 plus h k1) over two root k1. The
readout under the demo uses that formula: 0.40 with k2 at zero and h at 1.8 seconds. A longer time
gap damps the follow better, which is the bridge to section 04, string stability.
-->

---
routeAlias: gap-law-family
---

## Other gap laws, and what real cars use

<div class="tight">

| Law | Idea | Where it is used |
|---|---|---|
| constant time gap, linear (ours) | spring and damper on the gap error and gap rate | textbook baseline (Rajamani, ch. 6) |
| + lead acceleration | adds $k_3\,a_\text{lead}$, from the tracker or by radio | reacts before the gap error builds; cooperative ACC (CACC) |
| gain-scheduled, mode-based | gains and limits from tables over speed and gap; modes cruise, approach, follow, cut-in, stop | typical of production software, which is proprietary |
| Intelligent Driver Model (IDM) | one smooth formula for free road and following; the ACC variant adds a calmer reaction to cut-ins | traffic simulation; proposed as the basis of a real ACC (Kesting et al., 2010) |
| model predictive control (MPC) | predicts a few seconds ahead, optimizes comfort and gap under hard limits | widely researched |
| sliding mode | forces the state onto a line, e.g. the time-gap line, and holds it there | research |
| fuzzy, LQR, learning-based | rules, optimal linear gains, data-driven | mostly research |

</div>

<div class="question">Our law reacts only to the gap and the gap rate. What could it react to
earlier?</div>

<!--
The previous slides said you are free to use a different law. Here is what exists.

Our law is the honest baseline: a constant time gap, linear feedback on the gap error and the gap
rate. That is the version in the textbooks, for example Rajamani's Vehicle Dynamics and Control,
chapter 6. Adding the lead's acceleration as a feed-forward term lets the car react before the gap
error has even built up; when that acceleration comes over a radio link, it is cooperative
adaptive cruise control, CACC, which comes back at the end of section 04. Production software
wraps almost the same idea in many layers: gain tables over speed and gap, separate logic for
approaching, following, cut-ins and stopping, comfort and jerk limits. That code is proprietary,
so we cannot show a real one.

The Intelligent Driver Model, IDM, is the standard car-following model of traffic simulation: one
smooth formula with intuitive parameters, a desired speed, a time gap, a comfortable acceleration
and deceleration. Kesting, Treiber and Helbing, 2010, added a constant-acceleration heuristic so it
reacts calmly when someone cuts in, and proposed it as the basis of an ACC in real cars. Model
predictive control, MPC, predicts the next few seconds and optimizes comfort and gap error under
hard limits on acceleration, jerk and minimum gap; it is widely researched. Sliding-mode control
forces the state onto a chosen line, such as the time-gap line, and is robust to model errors.
Fuzzy logic, the linear-quadratic regulator LQR, and learning-based controllers are mostly
research.

One finding ties to section 04: Gunter and colleagues measured seven commercial ACC systems, 2018
models, and found all of them string unstable (IEEE Transactions on Intelligent Transportation
Systems, 2021, "Are commercially implemented adaptive cruise control systems string stable?").

The question on the slide, answer: the lead's acceleration, by feed-forward from the tracker or by
radio as in CACC; or the car two ahead, if the car can learn about it.
The practical still says it plainly: only the tests count.
-->

---
routeAlias: acc-modes
class: big-figure
---

## The reference ACC in both modes

<div class="grid grid-cols-2 gap-4 items-start">

<img src="/figures/03-acc-follow.svg" alt="Gap mode. The reference ACC on the planar car behind a scripted lead that slows from 20 to 16 m/s and returns to 20, over 62 s. Top: gap and desired gap, the desired gap shrinking from 38 to 30.8 m and growing back. Middle: lead, ego and set speeds. Bottom: requested and measured acceleration, braking at most 0.63 m/s², well inside the dashed comfort limits of +2 and −3.5 m/s².">

<img src="/figures/03-acc-mode-switch.svg" alt="Gap mode to speed mode. A lead at 20 m/s accelerates to 26 m/s, above the 24 m/s set speed. Top: the gap leaves the desired gap and opens. Middle: the ego speed rises to the 24 m/s set speed and stays there while the lead goes on to 26. Bottom: speed request, gap request and their limited minimum; the gap request is the smaller until 19.4 s, marked by a dashed line on all three panels, then the speed request takes over and the gap request runs off the top of the panel.">

</div>

<div class="question">On the right, the gap opens by ten meters in the last five seconds. Is
that a following error?</div>

<!--
Two runs of the reference controller from the practical, on the planar car. Same rows on both
sides: gap on top, speeds in the middle, acceleration at the bottom. Read the left one first.

Left, gap mode. Both cars start at 20 meters per second, 42 meters apart. The desired gap at 20 is
2 plus 1.8 times 20, 38 meters, so the car first closes four meters: that is the small bump at the
start, a request of 0.89 meters per second squared and a top speed of 20.6. At 16 seconds the lead
slows to 16. The desired gap shrinks with our own speed, to 30.8 meters, so the car does not have to
brake hard: the most it asks for is 0.63 meters per second squared, and the measured deceleration
follows it. Point at the dashed lines in the bottom panel: plus 2 and minus 3.5 are the comfort
limits from ISO 15622, and we use a fraction of them. When the lead returns to 20, the target grows
back to 38 meters. The scoring window is the last five seconds of each plateau; the worst settled
error is 22 centimeters, at the end of the slow plateau, and the final five seconds stay within two
centimeters.

Right, the hand-over. Same start, but now the lead accelerates from 20 to 26 meters per second,
and our set speed is 24. Look at the bottom panel. The controller computes two requests, one from
the speed loop and one from the gap law, and uses the smaller, limited to the comfort band. While
the lead is close, the gap request is smaller: gap mode. As the lead pulls away, the gap error turns
positive and the gap request grows; at 19.4 seconds, the dashed line, it passes the speed request,
and from there the speed loop drives. The gap request keeps growing without bound, which is why it
runs off the top of the panel; that is expected, and the minimum ignores it. The middle panel shows
the result: the ego speed settles on 24 and never exceeds it, while the lead goes on to 26.

The question on the slide, answer: no. Above the set speed the driver's choice wins; the car must
not follow a lead that drives faster than the driver asked for. That is why the practical scores
the gap only on the following plateaus and the five seconds before the lead pulls away, and scores
the set speed over the whole run.

If someone asks why the left side never reaches the comfort limits: a 1.8 second time gap is
generous, and the lead changes speed gently, over six seconds. The emergency case, a lead that
brakes hard, is the AEB section, and there ACC is deliberately not enough.

If someone asks what a real car does at the hand-over: the same minimum, usually with a
hysteresis or a blend so the request does not chatter when the two are close. Ours does not
chatter because the two requests cross cleanly.
-->

---
routeAlias: acc-requirements
---

## Practical, step 1: your ACC

<div class="grid grid-cols-2 gap-8 items-start">
<div>

### The block

- **in**: gap $d$, gap rate $\dot d$, own speed $v$, set speed $v_\text{set}$
- **out**: acceleration request $a_\text{req}$, m/s²
- behind it: the given lower level and the planar car

<img src="/screenshots/starter-follow.png" alt="Dyad Studio diagram of HandsOn08.StarterFollow:
the scripted lead feeds the ideal gap sensor, whose gap and gap rate go to the StarterACC block acc.
acc has inputs gap, gap_rate, v and v_set and output a_req, which drives the pedals block; the
pedals' throttle and brake drive the planar car ego, whose speed returns to acc, the pedals and the
lead, and whose position returns to the lead.">

</div>
<div>

### Pass criteria

- following plateaus only (including pre-switch): settle to $2\text{ m} + 1.8\text{ s} \times v$ within 2 m
- whole run: never exceed the set speed
- whole run: request and measured acceleration stay inside the ISO 15622 comfort band

</div>
</div>

<div class="handson">Step 1 of the practical. Measured on the reference ACC:
worst settled gap error 0.23 m; measured acceleration −0.63 to +0.88 m/s².</div>

<!--
This is the first step of the practical. You get an empty block with fixed ports: gap, gap rate,
own speed and set speed in, the acceleration request out. Behind it sits the lower level you just
saw, and the planar car. The screenshot is the starter scene as it opens in Dyad Studio: lead,
sensor, your block, the pedals and the car, with the car's speed and position fed back along the
bottom.

Score true gap over the final five seconds of the constant, slow and recovered plateaus, and
the five seconds before the switch lead accelerates. After that lead pulls away, the gap should
open. Score speed and both comfort signals at every saved sample in all three runs.

Across the three drives the largest settled gap error was 23 centimeters. The largest request was
0.89 meters per second squared; the largest measured acceleration was 0.88. Peak measured braking
was 0.63, well inside the 3.5 limit.
-->
