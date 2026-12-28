---
routeAlias: takeover
layout: section
---

###### Section 06

# Takeover

When the car cannot cope, it hands back to a human. Who is watching?

<!--
Section 06, ten minutes. Real cases first, then the rule in UN R157, then the briefing for your
practical.
-->

---
routeAlias: cw-tempe
layout: center
---

# Content warning

The next clip shows the moments before a crash in which a pedestrian, Elaine Herzberg, was killed.
It stops at the moment of impact.

<!--
**Say:** the next clip is the police video of a fatal crash, Tempe, Arizona, March 2018. It shows
the pedestrian in the headlights and stops at the impact. If you would rather not watch, look away;
I will say when it is over.

Wait a moment before moving on.
-->

---
routeAlias: tempe
---

## Uber, Tempe, 18 March 2018

<div class="grid grid-cols-[1fr_1fr] gap-8 items-start">
<div>

<Youtube id="ufNNuafuU7M" width="500" height="281" />

<div class="caption">"New video shows moments before fatal self-driving Uber crash", ABC News, 22 Mar 2018 ·
<a href="https://www.youtube.com/watch?v=ufNNuafuU7M">youtube.com/watch?v=ufNNuafuU7M</a></div>

</div>
<div>

- an Uber test car in self-driving mode, a safety driver at the wheel
- the system detected her about 6 s before impact, and decided it had to brake 1.3 s before
- the car's own emergency braking was switched off
- the safety driver was looking at her phone

</div>
</div>

<!--
Play the two police views, the forward camera, then the cabin camera with the safety driver looking
down; ABC frames them with an anchor, so find the start before class. Then say the clip is over.
The Associated Press upload (sFrZLVjueXo) has the unedited release but refuses to play embedded;
open it on YouTube if you prefer it. Another alternate: KPIX, eYUNEgn5KVQ.

**Say:** an Uber test Volvo in autonomous mode, at night, struck and killed Elaine Herzberg, who was
walking a bicycle across the road outside a crosswalk.

The system saw her about six seconds before impact, but kept changing its mind about what she was,
and only decided emergency braking was needed 1.3 seconds before. The Volvo's own emergency braking
had been disabled while the computer drove. The design relied on the human to brake. And the human
was watching her phone.

Detection times are from the NTSB preliminary report via news coverage (secondary).
-->

---
routeAlias: tempe-who-paid
---

## Who paid

- NTSB's probable cause: the operator's failure to monitor, "visually distracted throughout the trip
  by her personal cell phone"
- contributing: Uber's "inadequate safety risk assessment procedures" and its handling of
  "automation complacency"
- Uber: not charged; it settled with the family within days
- the safety driver: charged with negligent homicide, pleaded guilty to endangerment in 2023,
  3 years of supervised probation

<div v-click class="mt-6 text-xl">

A person asked to watch a machine that almost never fails will stop watching.

</div>

<!--
**Say:** the NTSB put the probable cause on the safety driver, and named Uber's safety culture as
contributing: it did not plan for automation complacency, the fact that people stop watching a
system that works most of the time.

Uber was not criminally charged. The safety driver was, and in 2023 pleaded guilty to endangerment
and got three years of supervised probation. The human in the loop paid.

That is the core problem of Level 2 and Level 3: they need a human who is ready, and humans are bad
at staying ready for something that almost never happens.

NTSB quotes are primary (HAR-19/03); the legal outcome is from NPR and others (secondary).
-->

---
routeAlias: r157
---

## UN R157: how a Level 3 car asks

<div class="tight">

| Time after the request | The car |
|---|---|
| 0 s | transition demand: asks the driver to take over, keeps driving |
| by 4 s | escalates the warning |
| from 10 s | no response: may start its own minimum risk maneuver |

</div>

- the car keeps driving during the takeover; it may slow down
- it must **escalate** the warning "latest after 4 s"
- no response: a minimum risk maneuver, "earliest 10 s after the start of the transition demand":
  stop in lane, hazard lights on
- a severe failure: the maneuver may start at once

<!--
**Say:** Mercedes' DRIVE PILOT had to follow this. When the car wants the driver back, it issues a
transition demand. It keeps driving. Within four seconds the warning must escalate. If the driver
still does not respond, the car may not give up earlier than ten seconds after the demand started:
then it starts a minimum risk maneuver, brakes to a stop, aiming at no more than 4 m/s², with the
hazard lights on. After that, the system can only be switched on again after a new engine start.

J3016 says only "at least several seconds"; R157 makes it ten.

All quotes from R157, 01 series, §5.4 and §5.5 (primary).
-->

---
routeAlias: r157-availability
---

## Is the driver still there?

R157 checks continuously:

- out of the seat for more than 1 s, or belt unbuckled: a transition demand
- the driver counts as **unavailable** unless at least **two** signals showed they were available
  in the **last 30 s**: a hand on the controls, blinking, eyes opening and closing, a deliberate
  head or body movement
- unavailable: a warning, then a transition demand after 15 s at the latest
- films and apps on the car's screens stop the moment the transition demand starts

<!--
**Say:** and because of Tempe, the regulation does not trust the human either. In Level 3 you may
look away, but the car keeps checking you are there and awake: in the seat, belted, and two signs
of life in the last 30 seconds. Eye blinking counts. Otherwise it warns you, and after 15 seconds
at most demands a takeover.

The film you were watching on the center screen stops the moment the car asks.

R157 01 series §6.1 (primary).
-->

---
routeAlias: cruise
---

## Level 4: when there is nobody to ask

**Cruise, San Francisco, 2 October 2023**

- a human driver hit a pedestrian and threw her in front of a driverless Cruise
- the Cruise braked, then started to pull over, and dragged her about 20 feet
- California suspended Cruise's driverless permits; it had "misrepresented" safety information
- a federal fine for an incomplete crash report, a deferred prosecution, and GM ended Cruise's
  robotaxis in December 2024

<!--
No clip by default: news uploads do not show the drag. If you show one, the warning applies: a
pedestrian seriously injured. ABC7 News Bay Area, "GM's Cruise recalling all 950 robotaxis after SF
pedestrian dragging incident", cGnj5lY42FY, 2:55, is best for the engineering point.

**Say:** at Level 4 there is no one to hand back to. The car must handle the fallback itself. Here
it did the textbook thing, a minimal risk maneuver, pull over to the side, after a collision it had
not understood: the pedestrian was under the car.

Who paid: the company. The DMV suspension, a 1.5 million dollar NHTSA penalty for an incomplete
crash report, a 500,000 dollar fine in a deferred prosecution for a false report, and in December
2024 GM stopped funding robotaxis after more than ten billion dollars.

DMV statement 24 Oct 2023 (primary); the rest from CBS, TechCrunch, NPR (secondary).
-->

---
routeAlias: practical-briefing
---

## Your practical: write the rule that decides when to ask

<div class="grid grid-cols-[1.2fr_1fr] gap-8 items-start">
<div>

1. run a cut-in and a camera dropout, camera-only and with radar
2. measure the minimum time to collision, false brakes, and the time to lock on
3. write a degradation rule: when the tracker's gap variance grows, lengthen the time gap; when it
   stays high, request a takeover
4. rerun camera-only with your rule

</div>
<div>

The car in EA26-002 did not notice it could not see.

Yours will.

</div>
</div>

<!--
**Say:** now you write the rule that decides when to ask. You get two scenarios, a car cutting in
and the camera dropping out, and you run each camera-only and with radar fused in. You measure three
numbers: the minimum time to collision, how many times the car braked for nothing, and how long it
took to lock onto the new car.

Then you write the rule NHTSA says Tesla's degradation detector lacked: when the tracker's
uncertainty about the gap grows, back off; when it stays high, ask the driver to take over. And
rerun camera-only with your rule.

The practical is planned in #374; the details here follow the plan and may change when it is
built.
-->
