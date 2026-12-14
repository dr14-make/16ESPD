---
routeAlias: crash
layout: section
---

###### Section 10

# When it all fails

AEB lowers the impact speed, but it does not always prevent the crash. What protects the people
inside in the next tenth of a second, and what happens after it?

<!--
Section 10. Everything so far tried to avoid the crash. Sometimes it still happens: the lead
brakes too hard, the road is wet, AEB only lowered the speed. From first contact, the car has
about a tenth of a second to protect the people inside, and then it has to call for help.
-->

---
routeAlias: crash-pulse
class: big-figure
---

## The crash lasts less than a tenth of a second

<img src="/figures/10-crash-pulse.svg"
  alt="UN R16 sled corridor for a 50 km/h frontal pulse: a plateau between 20 and 32 g, back to zero
  between 60 and 80 ms. A pulse inside it brings the car to rest at 63 ms." />

<div class="caption">UN Regulation No 16, para. 7.7.1 and Annex 8: belt approval sled test at
50 km/h, stopping distance 40 ± 5 cm.</div>

<!--
This is how a regulation describes a frontal crash: the belt approval sled test of UN Regulation
16. The sled hits at 50 km/h and has to decelerate inside this blue corridor: about 20 to 30 g,
for 60 to 80 milliseconds. The red pulse is one that fits. The car is at rest after 63
milliseconds. The regulation wants the sled stopped within 40 centimeters, give or take 5: that is
all the room there is to lose 50 km/h.

Everything on the next slides has to happen inside that window. No driver reacts in 60
milliseconds; this part is automatic.
-->

---
routeAlias: ride-down
---

## Spread the stop over more distance

<div class="grid grid-cols-2 gap-8 items-start">
<div class="tight">

From 56 km/h, mean deceleration $a = v^2 / 2d$:

| Occupant stops over $d$ | Mean deceleration |
|---|---|
| 0.05 m: unbelted, hits the dashboard | ≈ 250 g |
| 0.3 m: belt and bag stroke only | ≈ 41 g |
| 0.6 m: tied to the car as it crushes | ≈ 21 g |
| 0.9 m: crush plus restraint stroke | ≈ 14 g |

</div>
<div class="tight">

The dummy must stay below (FMVSS 208, 50th-percentile male):

| Criterion | Limit |
|---|---|
| head injury criterion HIC15 | ≤ 700 |
| chest acceleration (3 ms) | ≤ 60 g |
| chest deflection | ≤ 63 mm (52 mm for a small female) |

UN R94 and R137 limit chest compression to 42 mm.

</div>
</div>

<!--
The physics is one line. The occupant has to lose the same speed as the car, 56 km/h here. The
only question is over what distance. Hit the dashboard unbelted and it is a few centimeters: about
250 g, which nobody survives. Couple the occupant to the car early, so they ride down the 60
centimeters of crush with it, and the mean drops to about 21 g. Add the controlled stroke of the
belt and the airbag, and it is about 14 g.

That is the whole idea of passive safety: tie the occupant to the car as early as possible, then
let them move forward in a controlled way. The crash test dummy is scored on the head, on chest
acceleration, and on how far the chest is compressed. The US limits are 700 for the head criterion,
60 g on the chest, and 63 millimeters of chest deflection; the UN limits on chest compression are
tighter.
-->

---
routeAlias: seat-belt
---

## The seat belt: lock, tighten, give way

<div class="grid grid-cols-3 gap-6 items-start">
<div>

### Lock

- a pendulum locks the retractor at **0.45 g** of car deceleration
- a second sensor locks at **3 g** of webbing acceleration, stays free below 0.8 g
- at most **50 mm** of webbing before it locks

</div>
<div>

### Tighten

- a **pyrotechnic pretensioner** at the buckle or the retractor, fired by the airbag controller
- removes the slack in the first milliseconds, so the ride-down starts early
- the reversible, electric one from section 07 acts **before** the crash

</div>
<div>

### Give way

- a **load limiter**: a torsion bar in the spool twists at a set force
- the chest is not loaded beyond it; the occupant moves on into the airbag
- two levels in some cars: **2–3 kN** for a small occupant, **5–6 kN** for a large one

</div>
</div>

<div class="caption">UN R16 para. 6.2.5.3 (retractor locking); load limiter levels from Autoliv
patent US 7,318,607.</div>

<!--
The belt does three things. First it locks. A small pendulum in the retractor locks it when the car
decelerates by 0.45 g, and a second sensor locks it when the webbing is pulled out fast, but lets it
move freely when you just lean forward. The regulation allows at most 5 centimeters of webbing
before it locks.

Second, it tightens. The airbag controller fires a small pyrotechnic charge that pulls the buckle
down or spins the spool back, and takes out the slack: the occupant starts to ride down with the
car right away. That is the in-crash pretensioner; the reversible one from section 07 does the same
gently, before the crash, from the AEB signal.

Third, it gives way. A belt that never gives would put the whole stop into your ribs. The load
limiter is a torsion bar inside the spool that twists at a set force, a few kilonewtons. Above
that force the belt pays out, and the occupant moves on into the airbag, which takes over. Some
cars choose between a low and a high level, depending on how big the occupant is.
-->

---
routeAlias: restraint-timeline
class: big-figure
---

## The restraint chain in milliseconds

<img src="/figures/10-restraint-timeline.svg"
  alt="Frontal: fire decision at about 10 ms, airbag full about 30 ms later, unbelted occupant
  127 mm forward at about 39 ms, car at rest at 60 to 80 ms. Side: decision under 5 ms, bags full
  in 10 to 20 ms. Pedestrian: active bonnet triggered 10 to 15 ms after impact." />

<div class="caption">Bosch (decision about 10 ms, bag about 30 ms later; side decision under 5 ms;
pedestrian 10–15 ms); IIHS (side bags 10–20 ms); US patent 5,684,701 (5 in − 30 ms rule).</div>

<!--
Here is the frontal crash in milliseconds. The airbag controller decides to fire after about 10
milliseconds, and fires the belt pretensioners at the same time. The bag needs about 30 milliseconds
to fill. So the decision is not free: an old industry rule says the bag must be fired 30
milliseconds before an unbelted occupant has moved 5 inches, 127 millimeters, toward it. With this
crash pulse that point comes at about 39 milliseconds, so the decision is due at about 9. That is
why the controller has about 10 milliseconds, and not more.

The side is much worse. Between you and the other car there are a few centimeters of door, not half
a meter of crumple zone. The decision has to come in under 5 milliseconds, and the side and curtain
bags are full within 10 to 20.

And outside, for a pedestrian, the bonnet is lifted or a windshield airbag is fired 10 to 15
milliseconds after the bumper hits the legs, before the head reaches the bonnet.
-->

---
routeAlias: airbag-controller
---

## The airbag controller: fire, or not

<div class="grid grid-cols-2 gap-8 items-start">
<div>

### Sensors

- central accelerometers in the controller, on the tunnel
- up-front acceleration sensors in the crumple zone: an early sign of how hard the crash is
- pressure sensors in the doors: a side impact in under 5 ms
- roll rate, for a rollover
- an independent second channel must agree before anything fires

</div>
<div>

### Decision

- integrate acceleration to the **speed change** Δv, and watch how fast it grows
- **no-fire**: hard braking, a curb, a pothole
- **two-stage inflator**: stage 1 for a mild crash, both stages for a severe one, a higher threshold
  for a belted occupant
- in real US crashes: stage 1 fires half the time at Δv ≈ **14 km/h**, both stages at ≈ **42 km/h**

</div>
</div>

<div class="caption">Bosch airbag control unit and door pressure sensor pages; Gabler and Hinch,
Annals of AAAM 52 (2008), 164 crashes with event data recorders.</div>

<!--
The airbag controller sits in the middle of the car. It has its own accelerometers, it gets early
signals from sensors in the crumple zone, and pressure sensors in the doors, which feel a side
impact faster than any accelerometer. A second, independent channel must agree before anything
fires: a single faulty sensor must not fire an airbag on the motorway.

The decision is a classification problem with a deadline. The controller integrates acceleration
into a speed change and watches how quickly it grows. A curb strike or a pothole gives a sharp
spike but a small speed change: no fire. Hard braking gives a big speed change but slowly: no fire.
A real crash gives a big speed change quickly.

Modern inflators have two stages: a softer one for a mild crash, both for a severe one, and the
threshold is higher if you wear the belt, because the belt already does much of the work. A study
of 164 real crashes with recorded data found the first stage firing half the time at about 14 km/h
of speed change, and both stages at about 42.

Notice that this is the same kind of question as AEB: act early enough, but never fire when there is
no need. Here a false fire is an explosion in front of your face.
-->

---
routeAlias: who-sits-there
---

## Who is sitting there?

- **buckle switch**: is the belt fastened? It moves the firing threshold and drives the belt reminder
- **seat track position**: a driver sitting close gets a softer deployment
- **passenger classification**: a weight sensor or mat in the seat tells an adult from a child
  seat or an empty seat
- a **rear-facing child seat** must never sit in front of an active airbag: the passenger airbag is
  switched off, by a key switch or automatically, and a lamp says so

<div class="caption">Out-of-position deaths: more than 290 from frontal airbags in low-speed
crashes, 1990–2008, nearly 90% in cars built before 1998 (IIHS, citing NHTSA). EU: Directive
2003/20/EC; US: FMVSS 208 advanced airbags.</div>

<!--
An airbag unfolds with explosive force in a few tens of milliseconds. That is fine for an adult sitting back in
the seat and wearing a belt. It is deadly for a child in a rear-facing seat, whose head is right
where the bag unfolds.

In the 1990s, frontal airbags killed more than 290 people in crashes they would have survived,
most of them children and unbelted occupants sitting too close. The answer was to tell the
controller who is sitting there. The buckle switch says whether the belt is on. A seat track
sensor says whether the driver sits close to the wheel. In the passenger seat, a weight sensor or
a pressure mat tells an adult from a child seat or an empty seat.

And in Europe the rule is simple: no rear-facing child seat in front of an active airbag. The
passenger airbag is switched off, with a key or automatically, and a lamp on the dashboard tells
you it is off.
-->

---
routeAlias: side-and-pedestrian
---

## Side, rollover, pedestrians

<div class="grid grid-cols-3 gap-6 items-start">
<div>

### Side

- a few cm of door, no crumple zone
- torso bag in the seat, curtain bag along the windows
- a **far-side** or center airbag keeps the two front occupants apart

</div>
<div>

### Rollover

- the roll-rate sensor fires the curtains as the car starts to roll
- the curtain must still hold the head inside after **6 s**, while the car rolls

</div>
<div>

### Pedestrian

- a pressure tube in the bumper feels the legs
- the bonnet lifts, or a windshield airbag fires, in 10–15 ms
- Euro NCAP: must fire up to at least **50 km/h**

</div>
</div>

<div class="caption">FMVSS 226 S5.5 (ejection mitigation, tested 1.5 s and 6 s after deployment);
Bosch pressure tube sensor; Euro NCAP VRU protocol v1.2, sect. 3.2.</div>

<!--
Side impacts are the hardest case: there is no crumple zone, just a door. A torso bag comes out of
the seat, a curtain bag drops down along the windows. Newer cars add a bag between the two front
seats, so that in a side impact the driver and passenger do not hit each other's heads.

In a rollover, the roll-rate sensor fires the curtains as the car starts to roll, and unlike a
frontal bag, the curtain has to stay inflated for seconds. The US test hits it with a headform
six seconds after it fired, and the head must stay inside the car.

And for people outside: a pressure tube in the bumper feels the legs, and the controller lifts the
rear of the bonnet or fires an airbag over the base of the windshield within 10 to 15
milliseconds. The lifted bonnet gives a soft gap above the hard engine parts, before the head
arrives.
-->

---
routeAlias: after-the-crash
---

## After the crash

<div class="grid grid-cols-2 gap-8 items-start">
<div>

### Call for help

- **eCall**: the car dials 112 by itself after a severe crash
- sends time, position, direction of travel, the vehicle and its fuel or battery type
- mandatory on new types in the EU since **31 March 2018**

### Make the car safe

- doors unlock, hazard lights on
- **multi-collision braking**: brakes after the first hit, so the car does not roll into a second one

</div>
<div>

### Electric cars

- the airbag controller opens the battery contactors and fires a **pyrotechnic fuse**: current
  cut about **1 ms** after its signal
- the high-voltage bus must be at **≤ 60 V DC** within 60 s of the impact
- a **rescue sheet** (ISO 17840) shows firefighters where to cut and where not to

</div>
</div>

<div class="caption">Regulation (EU) 2015/758 (eCall); UN R94 para. 5.2 and Annex 11 (doors, post-crash
electrical safety); Euro NCAP Post Crash protocol v1.2; Autoliv Pyro Safety Switch.</div>

<!--
When the car stops, the work is not over. The airbag controller has just decided that this was a
severe crash, and the same signal starts the rest.

eCall dials 112 by itself and sends a short message: time, position, which way the car was going,
which car it is and whether it runs on fuel or a battery. The rescue service knows where to go even
if nobody inside can speak. It has been mandatory on every new car type in the EU since 2018.

The doors unlock so rescuers can get in, the hazard lights come on, and multi-collision braking
holds the car on the brakes so it does not roll on into the next lane.

An electric car has one more job: four hundred or eight hundred volts in the floor, in a crushed
car, with rescuers about to cut it open. The airbag controller opens the battery contactors and
fires a pyrotechnic fuse that cuts the current within a millisecond, and the regulation wants the
high-voltage bus below 60 volts within a minute. The rescue sheet for each model shows the fire
brigade where the cables and the battery are.
-->

---
routeAlias: event-data-recorder
---

## The event data recorder: what your controller did

<div class="tight">

| | Recorded | Rate |
|---|---|---|
| 5 s before the crash | speed, accelerator, brake, steering, ABS and ESC, **AEB, ACC and lane-keeping status** | 2 per second |
| the crash, 0–250 ms | speed change Δv, longitudinal and lateral | 100 per second |
| the restraints | when each airbag and pretensioner fired, belt use, passenger airbag off, occupant size | per event |

</div>

- records when Δv exceeds **8 km/h within 150 ms**, or a restraint fires; keeps at least 3 events
- mandatory in every new EU car since **7 July 2024**; anonymized, no VIN, no location

<div class="caption">Regulation (EU) 2019/2144 Art. 6; UN Regulation No 160, Annex 4 and paras.
5.3.</div>

<!--
And one more device closes the loop with the rest of today. Since July 2024 every new car in the EU
has an event data recorder. When the crash comes, it keeps the last five seconds before it: speed,
pedals, steering, and the status of AEB, ACC and lane keeping. Then the crash itself, the speed
change every ten milliseconds, and when each airbag fired.

So after the crash, an investigator can read what the assistance systems were doing in the five
seconds before it: did AEB warn, did it brake, was ACC on. The functions you design in the
practical are exactly what this box records.
-->

---
routeAlias: crash-numbers
---

## What it buys

<div class="tight">

| In a frontal crash, death risk for front-seat occupants | Reduction |
|---|---|
| belt alone | 50% |
| airbag alone | 34% |
| belt and airbag | 61% |

</div>

- belts saved about **15,000** lives in the US in 2017; frontal airbags about **2,800**
- the airbag is a **supplement** to the belt: a supplemental restraint system, SRS
- the best crash is still the one AEB avoids: **avoid, then mitigate, then protect, then rescue**

<div class="caption">IIHS research pages on seat belts and airbags, citing NHTSA estimates; lives saved:
NHTSA, DOT HS 812 683.</div>

<!--
What does all this buy? In the US statistics, the belt alone cuts the death risk in a frontal
crash by about half. The airbag alone by about a third. Both together by about 60%. In one year,
2017, belts saved about fifteen thousand lives in the US, and airbags about two thousand eight
hundred.

That is why the airbag is called a supplemental restraint system, SRS: it is designed to work with
the belt, not instead of it.

And that closes the chain of today's lecture. First avoid the crash: ACC keeps the gap, lane
keeping keeps the lane, AEB brakes. If it still comes, lower the speed and prepare: AEB and the
reversible pretensioner. Then protect, in a tenth of a second: belt and airbags. Then rescue: eCall
and a safe car.
-->
