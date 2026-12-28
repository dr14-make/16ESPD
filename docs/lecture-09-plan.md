# Lecture 9 — Autonomy: design

The design document for Lecture 9, the last lecture of the course. Lecture 7
(`lecture-07-plan.md`) gives the car its senses, Lecture 8 (`lecture-08-plan.md`) lets it follow,
brake and steer behind one lead car; this lecture asks what it takes to drive alone, and who
answers when it fails.

This document settles the theory deck. The practical (S4) and the CARLA work (C1–C5) are planned
here and built later.

| Document | Holds |
|---|---|
| `lecture-09-plan.md` (this file) | scope, thesis, settled decisions, deck, demos, the planned practical and CARLA |
| `lecture-09-real-systems-research.md` | levels and law, liability cases, Tesla, Waymo, the miles problem, sensors in weather, the planner, the clips; a confidence tag on every number |
| `research_notes/Autonomy/sensor-maps.md` | the five cars' sensor suites and the lidar price trend |

Epic #365. Children: #366 this document, #367 research note, #368 sensor maps, #369 weather
demo, #370 planner demo, #371 the car in one picture, #372 deck, #373 optional section, #374
practical, #375 next year. The CARLA showcase is #288.

## Source and scope

No source slides. The audit of the old decks (`research_notes/Active safety/pptx-audit.md`)
assigns none of them to this lecture, so the deck is written from the research notes.

Lecture 8 hands three topics forward: cut-ins, data association, and planning a path around an
obstacle (its brake-or-steer section ends on "steering needs to know the next lane is free").
Cut-ins and planning are in this deck; data association is the optional section (D9).

## Thesis

**Every self-driving stack bets on where the missing information comes from: more sensors (lidar,
radar and cameras plus HD maps) or more learning (cameras and one end-to-end network). The bet
decides what fails, how it fails, and who is liable.**

## Settled decisions

**S1 — SAE levels are framed by liability.** Mercedes DRIVE PILOT under UNECE R157 at Level 3
(approved in Germany up to 95 km/h in December 2024) against Tesla FSD at Level 2, the driver
liable. The facelifted S-Class press kit of January 2026 lists no lidar and no DRIVE PILOT: the
Level 3 system was withdrawn, which is itself a data point for the thesis. By the end of 2026 no
new car in Europe can be ordered with Level 3: Mercedes paused DRIVE PILOT on the S-Class and EQS
facelifts, BMW dropped Personal Pilot L3 from the 7 Series facelift, and Stellantis shelved its
program. China approved its first Level 3 pilots in December 2025 (research note, Part 1). The Mercedes map shows
the 2021–2025 S-Class and EQS.

**S2 — Tesla's path is the case study.** Radar dropped in 2021, ultrasonics in 2022, then
end-to-end networks. For: cost, "humans drive with eyes", no sensor disagreement. Against: depth
from a camera, phantom braking, glare and weather. Stanley (DARPA 2005) appears once as history.

**S3 — Sensor maps of five cars, same scale, top-down.** Škoda Octavia / VW Travel Assist (one
radar, one camera), Tesla Model 3/Y HW4 (cameras only), Mercedes DRIVE PILOT (lidar, radars,
cameras, wet-road sensor, HD map), Waymo (lidars, radars, many cameras), and the Li Auto L9
(one roof lidar, 11 cameras) to show lidar became cheap: RoboSense's filings put its average
automotive lidar price at about RMB 4,300 in 2022 and 1,500 in Q4 2025. Facts with sources in
`research_notes/Autonomy/sensor-maps.md`. Most per-sensor ranges and fields of view are
unpublished, so the maps are to scale in position and count, and draw range only where a source
gives it.

**S4 — Hands-on: measure the bet, then write a degradation rule.** Planned, built after the deck
(§ Practical).

## Deck decisions

**D1 — Mixed, weighted toward the story.** About half the deck is the stack at lecture depth, half
is levels, sensors, Tesla, takeover and safety. The room is not very technical: no derivation, no
equation a slide cannot carry in one line. Each technical piece is told as where its missing
information comes from; each story piece as who pays when it is missing.

**D2 — Real cases carry the argument; a few demos carry the numbers.** Most sections open on a real
event, shown as an embedded YouTube player (Slidev's `<Youtube id>`, as in Lectures 2, 3 and 5),
then ask why the bet failed or held. Each embed has a caption with its source and a plain link,
so a video that is taken down is easy to find and replace. Clips that show a fatal or injury
crash carry a content warning on the slide before them. Two interactive demos (D5, D7) where a
number matters. The embeds need internet in the room.

**D3 — Cold open on two clips, and the first vote.** A Waymo with nobody in the driver's seat and a
Tesla on FSD (Supervised) do the same city drive. "Same job. One car has dozens of sensors and a
map, the other has eight cameras. Who's right?" The Waymo clip available is the 5th-generation
I-PACE (40 sensors); Waymo has published no rider-only video of the 6th generation (23 sensors). The room votes by show of hands before any evidence. The
recap of Lectures 7 and 8 is one line: "Lecture 7 gave the car eyes, Lecture 8 a foot on the
pedals; today it drives alone."

**D4 — Levels as a ladder, one real car per rung, and a quiz.** Levels 0–5 with three columns: who
drives, who watches, who pays. Octavia (2), Tesla FSD "Supervised" (2), DRIVE PILOT (3), Waymo
(4), nobody (5). Before the answers, a quiz on marketing names ("Tesla calls it Full
Self-Driving: which level?"): the name says nothing, the liability column says everything. J3016
terms (operational design domain, takeover request, minimal risk condition) are introduced where
they are used: the ODD at Mercedes and the geofence, the takeover in section 06.

**D5 — The sensor bet: static maps, the HD map as a sensor, and a weather demo.** The five maps
(S3) stay sourced figures. The HD map and localization fold in here in two slides, with no
method: Mercedes drives only where its map exists, Waymo only inside its geofence, Tesla
everywhere with no map. One picture of scan matching, reused from the Lecture 7 notebook
`notebooks/lecture07/03-scan-matching.pluto.jl`. Then one interactive slide: a generic camera,
radar and lidar, labeled "typical, not any brand", whose reach shrinks as the student drags
clear → rain → fog → night. The typical ranges and the losses come from the research note, so the
maps' sourced numbers and the demo's typical ones never mix.

**D6 — Tesla as a fair debate, opened by the timeline.** The section opens on the timeline
(Mobileye to HW4, radar out in 2021, ultrasonics out in 2022, end-to-end with v12, the Austin
robotaxi). Then Tesla's argument at full strength, in its own words: humans drive with eyes,
cameras are cheap, no disagreement between sensors, fleet data at a scale nobody else has. Then
the costs, each tied to a real case: depth from one camera, phantom braking, glare and fog. The
Li L9 and the withdrawn DRIVE PILOT show the other side has costs too. The section ends on the
second show of hands: would you bet like Tesla?

**D7 — The stack side by side, and planning as one demo plus one slide.** Section 02 puts the
modular stack students built all course (sensor, tracker, ACC, each box testable) beside one
end-to-end box (camera in, steering and pedals out, learned from millions of human drives):
"learning to drive by watching, not by reading the rules". When it fails there is no box to open
and no number to check, which is what the S4 rule relies on. Section 05 keeps Lecture 8's promise
with an interactive planner: a top-down road, a stopped car ahead, traffic in the next lane that
the student drags; the planner draws its candidate paths, colors those that collide and picks the
cheapest, and the choice flips between braking and swerving. One slide in words: the behavior
state machine (follow, change lane, stop, request takeover) and the cost terms (safety, comfort,
progress). "Request takeover" as one more state is the bridge to section 06.

**D8 — Cut-ins are a short story inside planning.** Footage of a real cut-in, then two points: the
car must guess what the other driver will do, and its tracker must notice the car in front is a
different car. A camera-only car locks on later, which is the S4 metric "time to lock on". No
association method.

**D9 — Prediction and association is an optional section.** Prediction from lateral speed, gating
and association, about 7 minutes. It is written last, only if the timed run leaves room, and
placed after section 05.

**D10 — Takeover on real cases, no game.** Uber ATG in Tempe, March 2018: the safety driver
watching her phone. Then UN R157: the transition demand escalates within 4 s, the car starts its
own minimal-risk maneuver no earlier than 10 s after it, and the driver's availability is checked
continuously (in the seat, belted, at least two signals within the last 30 s). Then the S4 briefing: "now you
write the rule that decides when to ask."

**D11 — Proving it is safe, 8 minutes, as stories and numbers.** The miles problem (RAND) as one
calculation students can do in their heads; Waymo's published crash rates against human drivers;
so the industry tests scenarios in simulation instead. Scenario-based testing and SOTIF
(ISO 21448) in plain words: a car can fail with nothing broken, by meeting a situation it was not
built for. UL 4600 and the ISO 34502 family by name, in the speaker notes. The section hands over
to the CARLA demo.

**D12 — The close: the bet answered, the car in one picture, CARLA.** First the thesis answered:
what fails under each bet, and who pays. The outlook gets one line, because it dates. Then one
diagram of the car students built over the semester, every lecture's piece in its place (cruise
control, engine, ABS and ESP, electric drive, hybrid, CAN, sensors and tracker, ACC and AEB, the
takeover rule): it is the modular stack from section 02. Then the CARLA demo (#288) as the
send-off, and the exam.

**D13 — Votes by show of hands.** The lecturer counts roughly; "about a third of you" is enough to
compare before and after. No polling tool.

## Theory deck

A Slidev deck in `slides/decks/lecture-09/`, one file per section, about 55–60 slides for 90
minutes (the clips take time a slide would). Built skeleton first, as Lecture 8 was: every figure,
demo or clip another child produces is a dashed `TODO(#n)` box naming that child, and each child
replaces its own boxes.

| # | Section | Min | Filled by |
|---|---|---|---|
| 00 | Cold open: two clips, "who's right?", first vote, one-line recap | 4 | #367 clips |
| 01 | Levels as a ladder: who drives, watches, pays; a real car per rung; the marketing-name quiz | 10 | #367 |
| 02 | Two stacks: modular against end-to-end, "no box to open" | 8 | #371 |
| 03 | The sensor bet: five maps, lidar price, the HD map and geofence, scan matching, weather demo | 12 | #368, #369 |
| 04 | Tesla: timeline, the argument, the costs as cases, second vote | 12 | #367 |
| 05 | Planning: cut-in story, state machine, the planner demo | 12 | #370, #367 clips |
| — | Optional: prediction and association | 0–7 | #373 |
| 06 | Takeover: Uber Tempe, R157, the S4 briefing | 10 | #367 |
| 07 | Proving it's safe: miles, Waymo against humans, scenarios, SOTIF, simulation | 8 | #367 |
| 08 | Close: the bet answered, the car in one picture, CARLA demo, exam | 10 | #371, #288 |

86 minutes without the optional section, 4 to spare.

## Demos

Both are Vue components in `slides/decks/lecture-09/components/`, in the style of Lecture 8's
`GapSpring`, `RingRoad` and `StringColumn`, with their logic in plain TypeScript under `lib/` and
unit-tested there.

1. **Weather** (#369) — three generic sensors on a top-down car, coverage drawn as fans; a condition
   slider scales each sensor's reach by the factors in the research note. Labeled "typical, not
   any brand". CARLA's weather changes only the camera image, not lidar or radar, so this
   comparison lives on the slide, not in CARLA.
2. **Planner** (#370) — a straight two-lane road, a stopped car ahead, one draggable car in the next lane.
   A fan of candidate paths (keep lane and brake, swerve left at several lateral offsets), each
   checked for collision and scored on safety, comfort and progress; the cheapest is drawn bold.
   It must reproduce Lecture 8's brake-or-steer crossover when the next lane is empty.
   Trap: if the cost only penalizes peak acceleration, braking (v²/2D) and swerving (2wv²/D²)
   cost the same at D = 4w ≈ 14 m whatever the speed, so the choice flips through feasibility
   (the friction circle, the next lane free), not through cost. Parameters and the cost in words
   are in the research note, Part 3.

## Figures and diagrams

1. **Sensor maps** (#368) — the five cars top-down at one scale, from `sensor-maps.md`, range drawn only
   where a source gives it; and the lidar price curve from the RoboSense filings.
2. **The car in one picture** (#371) — the semester's car as a block diagram, each block tagged with its
   lecture; used in sections 02 and 08.
3. **Scan matching** — reused from `notebooks/lecture07/03-scan-matching.pluto.jl`.

## Practical (planned, not built yet, #374)

S4 as settled. Cut-in and camera-dropout scenarios are given, each run camera-only and with
fusion. Students tabulate the minimum TTC, false brakes and the time to lock onto the cut-in car,
then write a rule: when the tracker's gap variance exceeds a threshold, lengthen the time gap,
and if it stays high, request a takeover. Rerun camera-only with the rule.

Open for its build: the Lecture 7 tracker follows one target, longitudinally only, with no
association (`lecture-07-plan.md` § Known limits). The cut-in scenario needs either a target that
moves sideways with a tracker that drops and restarts its track, or a minimal association gate.

## CARLA (planned)

**C1 — Built on dyad-carla.** `~/Projects/carla` already has CarlaLink (PythonCall in-process,
Julia holding the clock in synchronous mode), CameraGeometry, LaneDetection, lidar egress and the
Cockpit, on the UE5 `ue5-dev` nightly. Its ADRs and traps hold. The CARLA Python client reaches a
remote server over the network, so no extra transport is needed.

**C2 — First: a sensor showcase.** CARLA's autopilot drives; the Cockpit shows camera, lidar
projected on the camera, radar, YOLOX boxes, lane fit and bird's-eye view, and the L7 tracker
scored against CARLA's ground truth. Shown in the Cockpit's own browser tab, linked from the deck
(#288).

**C3 — End goal: the Dyad planar car runs in real time; CARLA only renders and senses.** Each tick
`RealtimeDrive` sends the car's pose to CARLA, which places its car there with its physics off,
and returns sensor frames. CARLA's vehicle physics is not used, in line with dyad-carla ADR-0003.

**C4 — The interface into Dyad is the hands-on car's ports.** Perception: radar range and range
rate, camera pixel row or box, lidar range, lane offset and heading at the look-ahead, each with a
valid flag and a timestamp. Road: height and grip at each wheel, delivered as a short strip of
points along each wheel's predicted path (rays cast by CARLA over the next two to three frames of
travel), which Dyad interpolates at the wheel's actual position. The CARLA-mode car swaps the
sensor blocks and the CRG lookup for external-input blocks with identical ports; the filter, ACC,
AEB, lane keeping and the degradation rule run unchanged.

**C5 — Processing is plain Julia outside the model.** Detection, inverse perspective mapping,
lane fitting and lidar clustering run in the CarlaLink loop. dyad-carla ADR-0007 (frame-token
stages on the canvas) stays its research line and can replace the Julia chain later without
changing the ports.

**Weather in CARLA reaches only the cameras.** Fog, rain, wetness and night change the rendered
image; ray-cast lidar, radar and GNSS ignore them (CARLA source, `0.9.16` and `ue5-dev`), and
weather does not change tire grip. A lidar with a higher `atmosphere_attenuation_rate` set at
spawn can stand in for fog, but it is not tied to the weather.

## Next year (#375)

- A small end-to-end training demo: a toy network learns to steer from examples and fails on a road
  it never saw.
- A takeover exercise on the university's driving simulator.
- A "foggy lidar" in CARLA, or a fog model applied to its point clouds.

## Out of scope

- How localization works beyond one picture; GNSS correction methods.
- Planning equations, trajectory optimization, MPC.
- Training a network.
- A polling tool.

## Known limits

- The weather demo's ranges are typical values, not any car's; the sensor maps carry the sourced
  numbers.
- Facts about levels, approvals, verdicts and fleets move fast; the research note dates each one,
  and the deck is checked against it before each run.
- The embedded clips need internet in the room and can be taken down.
