---
routeAlias: two-stacks
layout: section
---

###### Section 02

# Two stacks

The boxes you built all semester, against one box that learned to drive.

<!--
Section 02, eight minutes. Before the sensors, the software: two ways to turn what the car sees
into steering and pedals.
-->

---
routeAlias: modular-stack
---

## The modular stack: the one you built

<CarPicture />

- each box has an interface you can name: a gap, a closing speed, a desired acceleration
- each box can be tested on its own, against a requirement
- the layers: route, behavior, motion planning, feedback control

<!--
**Say:** this is the stack you built. Lecture 7: radar and camera into a tracker that outputs a
gap and a closing speed with an uncertainty. Lecture 8: ACC and AEB read those numbers and ask for
an acceleration. Lectures 1 to 3: the engine and the brakes deliver it.

Lecture 1's cruise control is the speed loop under ACC; the engine, electric drive and hybrid
(Lectures 2, 4, 5) turn its torque into motion. Today's piece is the top box: the planner, and the
rule that hands back when the tracker's variance grows. The bus underneath is Lecture 6's CAN.

Every arrow is a signal with a name and a unit. Every box has a requirement and a test; in Lecture
8's practical you were scored on exactly that.

The textbook layering, from the Paden survey (2016): route planning, behavioral decision making,
local motion planning, feedback control. Section 05 fills the two middle layers.
-->

---
routeAlias: end-to-end
---

## The end-to-end stack: one box

<CarPicture end-to-end />

<div class="grid grid-cols-[1fr_1fr] gap-8 items-start mt-2">
<div>

- cameras in, steering and pedals out
- Tesla's FSD v12 (2024): one network, reported to replace over 300,000 lines of hand-written C++

</div>
<div v-click class="text-xl">

Learning to drive by watching, not by reading the rules.

</div>
</div>

<!--
**Say:** the other way. Same columns, same scale: where the modular stack has a box per lecture,
this one has a single box. One network takes the camera images and outputs steering and pedals. Nobody
writes a rule for a stop sign: the network has seen hundreds of thousands of human drivers stop at
one, and it does the same.

Tesla switched to this with FSD version 12, rolled out from January to March 2024. It was reported
to replace over 300,000 lines of explicit C++ code. Say "reported": the number comes from
Electrek and Teslarati, not from a Tesla document.

The strength: it handles the long tail of odd situations that nobody wrote a rule for, as long as
something like them is in the training data.
-->

---
routeAlias: no-box-to-open
---

## When it fails

| | Modular | End-to-end |
|---|---|---|
| what goes in between | named signals: gap, speed, lane offset | numbers inside a network, no names |
| a wrong brake | open the boxes: was the gap wrong, or the law? | no box to open |
| a fix | change one box, rerun its test | more data, retrain, test everything again |
| what it handles well | what its designers foresaw | what its training data covered |

<div v-click class="mt-6">

The degradation rule you write in the practical reads the tracker's uncertainty. An end-to-end
car has no tracker to read.

</div>

<!--
**Say:** both fail. The difference is what you can do afterwards.

In the modular stack, a false brake is a question with an answer: was the tracker's gap wrong, or
did the ACC react wrongly to a correct gap? You look at the signals, you fix one box, you rerun its
test.

In the end-to-end stack there is no gap signal to look at. The fix is more examples of the
situation, retraining, and testing everything again, because a change anywhere can change
behavior everywhere.

Click: this is what your practical relies on. You will write a rule that watches the tracker's
variance and asks for a takeover when it grows. That only works if there is a tracker with a
variance.
-->

---
routeAlias: not-only-tesla
---

## End-to-end is not only Tesla

- **UniAD** (CVPR 2023): one network for perception, prediction and planning
- **Waymo EMMA** (2024): a research model built on Gemini, camera images straight to trajectories;
  not Waymo's production driver
- **Wayve with Nissan**: an end-to-end driver in Nissan's ProPILOT from 2027 in Japan, Level 2,
  **and it keeps a lidar**

<div v-click class="mt-6 text-xl">

Learning end to end and dropping lidar are two separate choices. Tesla is the one that made both.

</div>

<!--
**Say:** do not mix up two questions. One: does the software learn end to end? Two: which sensors
does the car carry? Waymo researches end-to-end models and keeps every lidar. Wayve's learned driver
goes into Nissans from fiscal 2027, on a prototype with 11 cameras, 5 radars and a lidar. Tesla is
the one company that learns end to end and also removed every sensor but cameras. That is the bet
we test in section 04.

If time allows, a clip of Wayve's mapless driver in London: "Riding the Wayve with Sir Richard
Branson", PYYsNB8fW_s, 0:42 to 1:50, unprotected turns (chapters).

Sources (secondary, via abstracts and press releases): UniAD CVPR 2023, EMMA arXiv 2410.23262,
Nissan releases 10 Apr and 10 Dec 2025.
-->
