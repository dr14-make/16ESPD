# Lecture 9 — Autonomy: design (decisions only)

The settled decisions for Lecture 9 and for the CARLA work that spans Lectures 7–9, recorded while
Lecture 7 was planned. The full design is written when Lecture 8 is built. Read
`lecture-07-plan.md` and `lecture-08-plan.md` first.

## Thesis

**Every self-driving stack bets on where the missing information comes from: more sensors (lidar,
radar and cameras plus HD maps) or more learning (cameras and one end-to-end network). The bet
decides what fails, how it fails, and who is liable.**

## Settled decisions

**S1 — SAE levels are framed by liability.** Mercedes DRIVE PILOT under UNECE R157 at Level 3
(approved in Germany up to 95 km/h in December 2024) against Tesla FSD at Level 2, the driver
liable. The facelifted S-Class press kit of January 2026 lists no lidar and no DRIVE PILOT: the
Level 3 system was withdrawn, which is itself a data point for the thesis. The Mercedes map shows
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

**S4 — Hands-on: measure the bet, then write a degradation rule.** Cut-in and camera-dropout
scenarios are given, each run camera-only and with fusion. Students tabulate the minimum TTC,
false brakes and the time to lock onto the cut-in car, then write a rule: when the tracker's gap
variance exceeds a threshold, lengthen the time gap, and if it stays high, request a takeover.
Rerun camera-only with the rule. This is the Level 2/Level 3 line in a few lines of Dyad.

## CARLA

**C1 — Built on dyad-carla.** `~/Projects/carla` already has CarlaLink (PythonCall in-process,
Julia holding the clock in synchronous mode), CameraGeometry, LaneDetection, lidar egress and the
Cockpit, on the UE5 `ue5-dev` nightly. Its ADRs and traps hold. The CARLA Python client reaches a
remote server over the network, so no extra transport is needed.

**C2 — First: a sensor showcase.** CARLA's autopilot drives; the Cockpit shows camera, lidar
projected on the camera, radar, YOLOX boxes, lane fit and bird's-eye view, and the L7 tracker
scored against CARLA's ground truth. Shown in the Cockpit's own browser tab, linked from the deck.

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
