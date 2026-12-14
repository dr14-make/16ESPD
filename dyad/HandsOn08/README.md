# Hands-on 08: adaptive cruise control and emergency braking

The build guide is
[`slides/site/lecture/lecture-08/index.md`](../../slides/site/lecture/lecture-08/index.md),
published on the course website as the Lecture 8 build guide. It holds every step's edit,
requirement, REPL snippet and checkpoint number, so only that page needs updating.

Students work in their own `MyCar` with this library added at a release tag: they duplicate a
starter block (`StarterACC`, `StarterAEB`, `StarterLaneKeeper`) and the scene that runs it
(`StarterFollow`, `StarterAEBRun`, `StarterLaneScene`), point the scene copy at their block, and
give it an analysis of type `ACCSceneTransient`, `AEBSceneTransient` or `LaneSceneTransient`. The
helpers in `scripts/handson08.jl`, `scripts/handson08_lane.jl` and `scripts/handson08_score.jl`
take those copies, such as `acc_run(:follow; controller = MyCar.StarterACC)`; without them they
run the library's starters (`student = true`) or the references in `References.dyad`.
