---
routeAlias: tesla
layout: section
---

###### Section 04

# Tesla: the cameras-only bet

The timeline, the argument at full strength, and what it cost.

<!--
Section 04, twelve minutes. A fair debate: first Tesla's case in Tesla's words, then the costs, each
tied to a real case. It ends on the second vote.
-->

---
routeAlias: tesla-timeline
---

## From Mobileye to robotaxi

<div class="tight">

| When | What |
|---|---|
| 2014 | Autopilot hardware 1: one Mobileye camera, a front radar, 12 ultrasonic sensors |
| Oct 2016 | hardware 2: 8 cameras; Tesla says every new car has the hardware for full self-driving |
| 2019 | hardware 3, Tesla's own computer, shown at Autonomy Day |
| mid-2021 | **radar removed** from Model 3 and Y: "Tesla Vision" |
| Oct 2022 | **ultrasonic sensors removed** |
| 2024 | FSD v12: one **end-to-end** network; "FSD Beta" becomes "FSD (Supervised)" |
| Jun 2025 | robotaxi in Austin, with a Tesla safety monitor in the passenger seat |
| Jan 2026 | first public rides with nobody from Tesla inside, in Austin |
| Apr 2026 | the Netherlands approves FSD (Supervised), Level 2 |

</div>

<!--
**Say:** twelve years in one table. Tesla started with a Mobileye camera and a radar, like every
other car. In 2016 it claimed every car it built had the hardware for full self-driving. Then it
went the other way from everyone else: radar out in 2021, ultrasonics out in 2022, and in 2024 one
end-to-end network instead of hand-written code.

The robotaxi: Austin, June 2025, with a safety monitor in the passenger seat. From January 2026 a
few cars with nobody inside; Electrek counted 4 to 12 unsupervised cars out of about 80 in Austin in
spring 2026. By November 2026 Tesla ran unsupervised service in 8 US markets in Texas and Florida;
fleet sizes not disclosed.

Europe: the Dutch RDW approved FSD (Supervised) in April 2026, as Level 2, valid in the
Netherlands. On 15 December 2026 an EU committee voted to extend it EU-wide, renamed "Tesla
Assisted Driving", HW4 cars only; not live until the Commission publishes it, expected early 2027.

Dates are secondary (TechCrunch, Electrek, notateslaapp) except the mid-2021 radar removal, which
NHTSA states (primary). Check the robotaxi status before each run.
-->

---
routeAlias: tesla-argument
---

## The argument at full strength

<div class="grid grid-cols-2 gap-8 mt-2">
<div>

### Humans drive with eyes

The roads are built for eyes. If a network can see as well as a person, it needs nothing else.

### Cameras are cheap

A camera suite can ship on every car sold, and every car collects data.

</div>
<div>

### No disagreement between sensors

When radar and camera disagree, which one do you believe?

### Data nobody else has

About 15 billion miles driven on FSD (Supervised) by late 2026, against Waymo's 339 million
rider-only miles.

</div>
</div>

<!--
**Say:** Tesla's case, as strong as I can make it. One: people drive with two eyes and a brain, and
every road is designed for that. Two: cameras are cheap, so the system can ship on every car, and
every car collects data. Three: two sensors that disagree are a problem in themselves; you just met
the tracker that has to fuse them. Four: scale. Tesla's FSD counter passed about 15 billion
supervised miles by late September 2026. Waymo's rider-only total is 339 million. Roughly 40 times
that, every year, though with a human responsible.

The mile counts are Tesla's counter as reported by Electrek and others (secondary) and Waymo's
safety hub (primary). The "humans drive with eyes" wording varies; it is Musk's argument in many
forms, no single dated quote.
-->

---
routeAlias: tesla-quotes
---

## In their own words

> "Lidar is a fool's errand. Anyone relying on lidar is doomed."
>
> <span class="text-sm opacity-70">Elon Musk, Tesla Autonomy Day, 22 April 2019</span>

> "Lidar is really a shortcut … It gives a false sense of progress, and is ultimately a crutch."
>
> <span class="text-sm opacity-70">Andrej Karpathy, Tesla Autonomy Day, 22 April 2019</span>

> "When radar and vision disagree, which one do you believe? Vision has much more precision, so
> better to double down on vision than do sensor fusion."
>
> <span class="text-sm opacity-70">Elon Musk on X, 10 April 2021, six weeks before radar was removed</span>

<!--
**Say:** three quotes. 2019: lidar is a fool's errand, and Karpathy, then Tesla's head of AI, calls
it a crutch. April 2021: when radar and vision disagree, which one do you believe? Six weeks later
Tesla shipped cars without radar. At CVPR in June 2021 Karpathy said: "We've deleted the radar and
we are driving on vision alone in these cars."

Careful with "crutch": on Autonomy Day it was Karpathy's word. Musk said lidar was "a crutch" on the
earnings call of 7 February 2018.

All quotes via TechCrunch, Gizmodo, CleanTechnica (secondary).

The question for the next slides: what did the radar do that vision could not?
-->

---
routeAlias: phantom-braking
---

## Cost 1: phantom braking

<div class="grid grid-cols-[1fr_1fr] gap-8 items-start">
<div>

<Youtube id="0zJt4IWo19g" width="500" height="281" />

<div class="caption">"Hundreds of Tesla owners complain of unexpected 'phantom braking'", KGW News,
11 Oct 2023 · <a href="https://www.youtube.com/watch?v=0zJt4IWo19g">youtube.com/watch?v=0zJt4IWo19g</a></div>

</div>
<div>

NHTSA PE22-002, opened February 2022:

- the car brakes "unexpectedly … at highway speeds … without warning, at random"
- a typical event: 10–20 mph lost in 1–3 s, often "in sunny conditions with shadows on the roadway"
- closed June 2026, no recall: the data "aligned with the transition from a radar-vision fusion
  system to vision-only in mid-2021"

</div>
</div>

<!--
Play the one-minute clip: owner dashcams, a Tesla braking hard on an empty road.

**Say:** the first cost. A shadow on the road, a bridge, a truck in the next lane, and the car
brakes hard at highway speed for nothing. NHTSA opened an investigation in February 2022 after 354
complaints in nine months. It closed it in June 2026 without a recall, because software updates cut
the events: 45 in 2024, 19 in 2025, 3 in 2026.

But read the closing line: the behavior "aligned with the transition from a radar-vision fusion
system to vision-only in mid-2021". A radar measures range directly; a shadow has no radar echo.

All quotes are from NHTSA's opening and closing resumes (primary).
-->

---
routeAlias: cw-glare
layout: center
---

# Content warning

The next clip shows a crash in which a pedestrian was killed.

<!--
**Say:** the next clip is from a fatal crash. It shows the moments before. If you would rather not
watch, look away for a minute; I will say when it is over.

Give them a moment before you go on.
-->

---
routeAlias: glare-and-fog
---

## Cost 2: sun glare and fog

<div class="grid grid-cols-[1fr_1fr] gap-8 items-start">
<div>

<Youtube id="OcX7qNncBho" width="500" height="281" />

<div class="caption">"Tesla's Full Self-Driving Factored in Fatal Crash", Bloomberg Tech, 4 Jun 2025 ·
<a href="https://www.youtube.com/watch?v=OcX7qNncBho">youtube.com/watch?v=OcX7qNncBho</a></div>

</div>
<div>

NHTSA PE24-031 (October 2024), then EA26-002 (March 2026), 3.2 million cars:

- 9 crashes in sun glare, fog or dust, one fatal
- FSD "relies exclusively on vision-based cameras"
- the problem: failing "to detect a degraded state and to warn the driver appropriately"
- "FSD also lost track of or never detected a lead vehicle in its path"

</div>
</div>

<!--
Play from the start to about 1:15, the crash footage; the timing is not checked, look it up before
class. This is Tesla's own video of the November 2023 crash at Rimrock, Arizona: a Model Y on FSD
drives into the low sun and kills a pedestrian.

**Say:** this crash started an investigation of FSD in reduced visibility: sun glare, fog, airborne
dust. In March 2026 NHTSA upgraded it to an engineering analysis covering 3.2 million cars and nine
crashes. Read NHTSA's problem statement: the car did not notice that it could not see. It did not
warn the driver until immediately before the crash.

That is the exact problem your practical solves: notice that the perception has degraded, and do
something about it.

One more line: in July 2026 NHTSA asked Tesla for an internal document titled "Radar Saves Us"
(reported by Electrek, I have not seen the letter: say "reported").

NHTSA quotes are primary (PE24-031 open and close, EA26-002). Alternate clip, no crash footage:
Washington Examiner, gFdG2fo-i6Q. For depth from one camera and stationary emergency vehicles, the
WSJ investigation mPUGh0qAqWA, 3:32 to 7:36, has crash footage too and needs the same warning.
-->

---
routeAlias: other-side-costs
---

## The other side pays too

- **Mercedes** withdrew DRIVE PILOT: the lidar, the price and a motorway-only ODD did not sell
- **Waymo** drives only inside its geofences, 15 US cities at the end of 2026, and cut its sensors
  from 40 to 23 to bring the cost down
- **Li Auto** puts a cheap roof lidar on a family SUV, and still stays at Level 2: the driver is
  liable

<div v-click class="mt-6">

Lidar is no longer the expensive part. The map, the geofence and the liability are.

</div>

<!--
**Say:** to be fair, the sensor-rich side has costs too. Mercedes sold a Level 3 car in Europe and
withdrew it. Waymo works, but only in the areas it has mapped, and grows
city by city: from 5 to 15 US cities in 2026, over 7,000 vehicles. And Li Auto shows that a lidar
alone does not make a car autonomous: cheap lidar, still Level 2.

So the bet is not lidar against no lidar. It is: who takes the liability, and in how much of the
world.

Sources: research note Part 1 §3 and Part 2 §4 (Waymo year in review, 22 Dec 2026, primary).
-->

---
routeAlias: second-vote
layout: center
---

# Would you bet like Tesla?

<div class="question mt-10">Hands up: who would ship a cameras-only car, if you were the one liable?</div>

<!--
The second vote. Count roughly and compare with the first, from the cold open.

**Say:** same question as at the start, with one change: you are the one liable. Who would ship
cameras only? And who would add a radar, or a lidar?

Then say the number out loud against the first vote: "at the start about half of you; now about a
quarter". If it did not move, ask one person who kept their hand up why.
-->
