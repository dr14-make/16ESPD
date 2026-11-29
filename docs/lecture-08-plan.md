# Lecture 8 — ADAS functions: design (decisions only)

The settled decisions for Lecture 8, recorded while Lecture 7 was planned. The full design (model
ladder, checkpoints, reality anchors, deck) is written when Lecture 7's blocks exist. Read
`lecture-07-plan.md` first.

## Source and scope

Deck 5 slides 19–27 (cruise control, ACC, lane departure warning and lane keeping, intelligent
speed adaptation) and deck 4 slide 7 (pretensioner). Errors and gaps are in
`research_notes/Active safety/pptx-audit.md`.

## Settled decisions

**S1 — Three functions on the planar car, on a curved road.** The lead car runs ACC and path
following; the ego car runs ACC, AEB and lane keeping. The road is a new curved road authored in
OpenCRG like the existing ones (`assets/roads/generate.jl`; `src/road.jl` already reads a curved
reference line). An OpenDRIVE source shared with CARLA is not needed: in CARLA mode the lane comes
from perception (`lecture-09-plan.md` § CARLA).

**S2 — Ideal sensors in the hands-on; the L7 tracker is a switch.** The functions read true gap,
closing speed and lane offset. One switch swaps in L7's radar, camera and Kalman filter, to show
how gap control degrades. Lane detection (offset and heading at the look-ahead) is taught in L7;
L8 opens with a one-slide recap of L7's perception outputs and then treats them as ideal sensors.

**S3 — ACC holds a constant time gap.** Desired gap = standstill distance + time gap × speed
(for example 2 m + 1.8 s × v), and the command is the lower of the set-speed and gap commands.
ISO 15622:2018 §6.2.3.1 requires the shortest selectable gap to be at least 0.8 s and at least
one setting between 1.5 and 2.2 s; the source deck's "2, 3 or 4 seconds" is wrong. Constant distance appears only as the counterexample on the
string-stability slide.

**S4 — AEB stages on time to collision.** TTC = gap / closing speed. Warn below about 2.6 s,
partial braking (about 4 m/s²) below about 1.6 s, full braking below about 0.9 s, Euro NCAP style.
The block is given; students trigger and read it. Required deceleration (v²/2d) goes in the
speaker notes as why TTC alone misjudges a braking lead car. One slide on the handover to passive
safety: pre-crash pretensioning. AEB is mandatory on new EU cars under GSR 2019/2144.

**S5 — Lane keeping uses a look-ahead (preview) controller.** Steer from the lateral offset and
heading error at a point L meters ahead, which is where the camera measures the lane. The
look-ahead is the tuning knob: too short weaves, too long cuts corners. Stanley gets one slide in
L9 as history.

## Live build (students, about 90 minutes, starters in `dyad/HandsOn08/`)

| Step | Students do | Checkpoint |
|---|---|---|
| 1 | write the time-gap law and the lower of set-speed and gap commands | steady gap = 2 m + 1.8 s × v |
| 2 | write the look-ahead steering law; sweep L on the curved road | peak lateral error against L |
| 3 | the lead car brakes hard; read the given AEB block's stages; shorten the time gap until the car crashes without AEB | TTC stages, minimum gap |
| 4 (extension) | swap the ideal sensor for the L7 tracker | gap error with real sensing |

Lecturer demo at the end: string stability with five cars, constant time gap against constant
distance.
