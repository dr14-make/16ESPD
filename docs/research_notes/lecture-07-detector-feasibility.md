# Lecture 7 (sensors and tracking): object-detector feasibility

Toolchain checked: Julia `+dyad-3.5.0` (1.13.2, the version pinned in `Manifest.toml` and used by
every `mise.toml` task), Linux x86-64, RTX 4060 Laptop 8 GB (driver 580). The probe ran in a
throwaway environment, not the repo environment.

**Bottom line: run an Apache-2.0 YOLOX model exported to ONNX through ONNXRunTime.jl.** It loaded and
detected objects on a CC0 dashcam frame on the first try under the repo's own Julia, on CPU, in
about 15 ms (nano) to 60 ms (small) per frame for the full pipeline. All detector code is roughly 80 lines of plain Julia
(letterbox, decode, NMS). The same `detect(img)::Vector{Detection}` function then serves the static
notebook and the CARLA stream; only the frame source changes.

## 1. Options for running a pretrained detector from Julia

| | ONNXRunTime.jl + ONNX model | ObjectDetector.jl | PythonCall.jl + ultralytics |
|---|---|---|---|
| Latest version | 2.1.0 (General); repo pushed 2026-10 | 1.3.0 (General); repo pushed 2026-11 | PythonCall 0.9.37; ultralytics active daily |
| Julia 1.13 (`+dyad-3.5.0`) | **works on CPU (probed)**; CUDA.jl fails to precompile (§3) | **fails**: Flux 0.16.15 does not precompile (§3) | not probed; pulls a Conda Python + torch (~2-3 GB) |
| Models | anything exported to ONNX: YOLOX, RT-DETR, D-FINE, YOLOv8/11 | Darknet YOLO v2/v3/v4/v7 COCO weights, as Flux models | YOLOv8/11, RT-DETR |
| CPU | ORT CPU EP, multithreaded, fast | Flux on CPU, slow for full-size models | torch CPU |
| GPU | `execution_provider=:cuda`, needs CUDA.jl + cuDNN.jl, CUDA runtime 12.8+ (blocked on this Julia today) | `using CUDA, cuDNN` | torch CUDA wheel |
| Pre/post-processing | write it yourself: letterbox, decode, NMS (~80 lines) | built in (`prepareImage`, NMS, `drawBoxes`) | built in (`model(img)` returns boxes) |
| License | ORT.jl MIT, ONNX Runtime MIT; model license is the model's own (YOLOX, RT-DETR, D-FINE are Apache-2.0) | MIT; weights from Darknet/AlexeyAB/YOLOv7 authors (YOLOv7 repo is GPL-3.0) | **AGPL-3.0**, covers code and weights, including ONNX exports |
| Verdict | **Recommended** | Not usable on the repo Julia today; older models even when it loads | Heaviest install, AGPL strings attached |

Sources:
- ONNXRunTime.jl: <https://github.com/jw3126/ONNXRunTime.jl>. The README states CUDA needs
  `CUDA.set_runtime_version!(v"12.8")` or later 12.x and `load_inference(path; execution_provider=:cuda)`.
  Its artifacts download the official Microsoft ONNX Runtime 1.30.0 binaries.
- ObjectDetector.jl: <https://github.com/r3tex/ObjectDetector.jl>
- PythonCall.jl: <https://github.com/JuliaPy/PythonCall.jl>
- Ultralytics ONNX export (`yolo export model=yolo11n.pt format=onnx`, output `(1, 84, 8400)`,
  optional `nms=True` gives `(1, 300, 6)`): <https://docs.ultralytics.com/integrations/onnx/>
- Ultralytics license: <https://www.ultralytics.com/license>. It lists "academic research and
  university coursework" under the free AGPL-3.0 tier, but the condition is that the whole
  derivative project is published under AGPL-3.0, and trained or exported models are covered too.
  This repo would have to be AGPL-compatible, or every student project reusing the notebook would
  inherit the obligation. Avoid ultralytics weights; the Apache-2.0 models below do the same job.
- Apache-2.0 models with ready ONNX files or official exporters:
  YOLOX <https://github.com/Megvii-BaseDetection/YOLOX> (ONNX files in release 0.1.1rc0),
  RT-DETR <https://github.com/lyuwenyu/RT-DETR>, D-FINE <https://github.com/Peterande/D-FINE>.

### Pre/post-processing for YOLOX (what was written in the probe)

- **Letterbox.** Resize keeping aspect ratio so the long side is 640 (416 for nano/tiny). Pad
  bottom/right with gray 114. Use BGR channel order and 0-255 floats (no mean/std). Layout is NCHW
  `(1, 3, S, S)`. ONNXRunTime.jl takes a Julia array with the ONNX shape as is.
- **Decode.** The output is `(1, N, 85)`: `N = Σ (S/s)^2` over strides 8, 16, 32. Box center is
  `(out + grid) * stride`, size is `exp(out) * stride`, and score is `objectness * class_prob`.
  Divide by the letterbox scale to return to image pixels.
- **NMS.** Greedy per-class NMS with IoU 0.45, about 10 lines.

## 2. Effort estimate

| Option | (a) Static dashcam notebook | (b) Live stream consumer |
|---|---|---|
| ONNXRunTime.jl + YOLOX | 0.5-1 day: move the probe's ~80 lines into `src/` (or a notebook cell), add a box overlay (`ImageDraw` or Makie `poly!`), a frame slider, and a per-frame detection table | +1-2 days: Python publisher on the CARLA host (~60 lines), a ZMQ.jl subscriber and JPEG decode (~40 lines), detection to range mapping, feeding the Dyad KF |
| ObjectDetector.jl | 0.5 day once Flux loads on 1.13 (it does not today): built-in pre/post and `drawBoxes`, but heavy dependencies (Flux, Zygote, NNlib) and older models (v3-tiny/v4/v7) | same transport work as above; GPU via CUDA.jl |
| PythonCall + ultralytics | 0.5 day of code, but a CondaPkg environment with torch for every student (~2-3 GB), and the AGPL decision | can run the CARLA client in the same process (see §4); still the AGPL issue |

The detector interface is the same in all three cases:
`detect(img::AbstractMatrix{<:Colorant}) -> Vector{(cls, score, x1, y1, x2, y2)}`. The notebook and
the stream consumer only differ in where `img` comes from.

## 3. Proof (scratchpad probe)

Environment `detector-probe/env` (session scratchpad, not kept in the repo): ONNXRunTime 2.1.0, FileIO, JpegTurbo, ImageCore,
ImageTransformations. Run with `julia +dyad-3.5.0`. Models: YOLOX-s and YOLOX-nano ONNX from the
official YOLOX release (Apache-2.0). Image: CC0 Wikimedia Commons dashcam frame, 1280×720
(<https://commons.wikimedia.org/wiki/File:Florida_I10wb_Rest_Area_20122_cars_trucks_dashcam.jpg>).

CPU timings, warm, median of 10 runs, ONNX Runtime 1.30.0 CPU artifact on a 22-thread laptop CPU:

| Model | Input | Inference only | Full pipeline (letterbox + inference + decode + NMS) | Load |
|---|---|---|---|---|
| YOLOX-nano (3.7 MB) | 416×416 | 8.9 ms | 15.6 ms | 0.6 s |
| YOLOX-s (36 MB) | 640×640 | 49.4 ms | 60.0 ms | 0.7 s (first run 1.35 s, which includes the artifact download) |

Detections at a score threshold of 0.1, in image pixels:
- **YOLOX-s.** A `car` at 0.49 on the far-left parked cars. A `truck` at 0.28 on the trailer rear,
  with the same box duplicated as a `bus` at 0.14. A distant `car` at 0.18. One false `kite` at 0.24
  on a sky artifact.
- **YOLOX-nano.** A `truck` at 0.24 and two distant `car`s at 0.21 and 0.14. It misses the
  parked cars.

The box positions match the image, so the letterbox and decode are correct. The low and unstable
scores on an out-of-distribution trailer rear are exactly the flicker the lecture wants to show.

**What did not work (stopped at modest effort):**

- **GPU.** CUDA.jl 6.5.1 fails to precompile under `+dyad-3.5.0`. The error is
  `UndefVarError: IR not defined in LLVM` (LLVM.jl 9.13.2). Pointing the same environment at
  juliaup `release` (1.13.3) then hit depot and package-resolution errors, and I did not pursue it.
  So `execution_provider=:cuda` is untested. On this Julia build, GPU means waiting for CUDA.jl /
  LLVM.jl to support it, or using a separate stock-Julia environment. The CPU numbers above already
  reach real time for nano, so GPU is optional.
- **ObjectDetector.jl 1.3.0.** Its dependency Flux 0.16.15 fails to precompile on the same Julia
  (`UndefVarError: _exp not defined in NNlib`, NNlib 0.9.45). It was not run. This is a
  Flux/NNlib version skew on Julia 1.13, not an ObjectDetector bug, but it makes the option fragile
  today.
- The ONNX Runtime artifact is declared for `libc = glibc`. It downloaded and ran under the
  musl-built Dyad Julia, whose host platform reports glibc.

Probe files: `scripts/probe.jl` (complete detector, ~80 lines) and `scripts/probe_od.jl`. The
environments are `env` (working CPU), `env-gpu`, and `env-od`. Downloads are in `downloads/`.

## 4. CARLA to Julia

> Superseded for transport: the course reaches CARLA through dyad-carla's CarlaLink
> (PythonCall in-process), not a ZMQ link. See `lecture-09-plan.md` § CARLA. The ground-truth
> notes below still hold.

**How CARLA exposes frames.** Docs: <https://carla.readthedocs.io/en/latest/ref_sensors/>,
<https://carla.readthedocs.io/en/latest/core_sensors/>.

- You spawn a `sensor.camera.rgb` blueprint, configured by `image_size_x`, `image_size_y`, `fov`
  (horizontal, degrees, default 90) and `sensor_tick`. Attach it to the ego vehicle and call
  `camera.listen(callback)`.
- Each callback receives a `carla.Image` with `frame`, `timestamp`, `transform`, `width`, `height`,
  `fov`, and `raw_data`, an "array of BGRA 32-bit pixels". Getting a NumPy view is
  `np.frombuffer(image.raw_data, np.uint8).reshape(h, w, 4)`. The BGR order is exactly what YOLOX
  wants.
- The simulator is client-server (<https://carla.readthedocs.io/en/latest/foundations/>). The
  client connects with `carla.Client(host, 2000)`. Sensor data streams from the server to the
  client over a second TCP port, 2001 by default (RPC port + 1; see the 0.9.0 and 0.9.4 release
  notes, <https://carla.org/2018/07/30/release-0.9.0/>,
  <https://www.carla.org/2019/03/01/release-0.9.4/>).
- Use synchronous mode (`settings.synchronous_mode = True`, `fixed_delta_seconds = 0.05`,
  `world.tick()`). The docs warn that camera data "is usually generated with a delay of a couple
  of frames". Synchronous mode keeps image, ground truth, and the vehicle state on the same tick.
- Python package: `pip install carla==0.9.16` (2025-09-14). Wheels exist for CPython 3.10-3.12 on
  Linux glibc 2.31+ and Windows only (<https://pypi.org/project/carla/>). The client version must
  match the server version.

**Bandwidth.** An 800×600 BGRA frame is 1.9 MB. At 20 Hz that is about 300 Mbit/s raw. That is
fine on a LAN for CARLA's own client stream, but JPEG-encode (quality ~85, ~60-100 kB) before
re-publishing to a laptop over Wi-Fi or VPN.

**Path A (recommended): a Python client next to the server re-publishes, Julia subscribes.**

- A ~60-line Python script on (or near) the CARLA host connects with `carla.Client`, spawns the
  camera, runs synchronous mode, and on each tick sends one multipart ZMQ message. The message
  holds a JSON header and the JPEG bytes. The header carries frame, timestamp, ego speed, camera
  `K`, and the ground-truth boxes with their true distances. Use `zmq.PUB` with `CONFLATE` (latest
  frame wins) or `PUSH` for lossless.
- On the Julia side, ZMQ.jl 1.5.1 (<https://github.com/JuliaInterop/ZMQ.jl>) does
  `Socket(SUB)`, `connect`, and `recv` multipart. Then `JpegTurbo.jpeg_decode(bytes)` and the
  shared `detect`.
- Why this path: no Python in the students' Julia environment, no carla wheel version or glibc
  constraints on the laptop, the network hop is explicit, and the publisher can be recorded to
  disk to make the static dataset (see §5).
- Alternative transport: HTTP.jl WebSockets (<https://github.com/JuliaWeb/HTTP.jl>,
  `HTTP.WebSockets.open`). Use it if only HTTP ports are open between the machines. Framing is
  similar; ZMQ is simpler for pub/sub and drops slow-consumer frames for you.

**Path B: call the carla package from Julia through PythonCall.**

- It works in principle. CondaPkg must pin Python ≤ 3.12 and pip `carla==<server version>`.
- Do not pass a Julia closure as `camera.listen` callback. CARLA calls it from its own
  streaming thread, and re-entering Julia from a foreign thread is unsafe in PythonCall.
- Instead do `camera.listen(queue.put)` with a Python `queue.Queue`, then from the Julia main loop
  call `world.tick()` and `queue.get()`. Convert with
  `PyArray(np.frombuffer(img.raw_data, np.uint8))` and reshape.
- Downsides: every student machine needs the matching carla wheel and Python; raw 1.9 MB frames
  cross the network uncompressed; Pluto's process model and the Python GIL make long-running
  loops fragile.
- Good for a single lecturer machine on the same LAN as the server.

**Ground truth for scoring and true distance.** Tutorial:
<https://carla.readthedocs.io/en/latest/tuto_G_bounding_boxes/>.

- Intrinsics come from FOV and resolution: `f = w / (2 tan(fov·π/360))`, `K = [f 0 w/2; 0 f h/2; 0 0 1]`.
- 3D actor boxes come from `actor.bounding_box.get_world_vertices(actor.get_transform())`, and
  static objects from `world.get_level_bbs(carla.CityObjectLabel.…)`. Project the corners with
  `camera.get_transform().get_inverse_matrix()`, then remap UE4 axes (x forward, y right, z up) to
  the camera frame `(y, -z, x)`, then apply `K`. The min and max of the corners give the 2D GT box.
- True distance is the ego-to-actor transform difference. The camera mounting height and pitch
  are known exactly, so the flat-ground estimate `Z ≈ f·h_cam / (v_bottom − c_y)` (zero pitch) can
  be checked against truth every frame.
- `sensor.camera.instance_segmentation` encodes the instance ID in G/B. This gives occlusion-aware
  GT masks if the projected boxes are too generous behind other cars.

## 5. Dashcam frames for the static demo

| Source | Terms | Lecture use |
|---|---|---|
| KITTI | CC BY-NC-SA 3.0, "academic use only" (<https://www.cvlibs.net/datasets/kitti/>) | OK in a lecture with attribution. Publishing frames in a public repo makes the derived notebook NC-SA. |
| Cityscapes | Non-commercial (teaching is named), **no redistribution**, published frames must be anonymized (<https://www.cityscapes-dataset.com/license/>) | Do not commit frames to the repo. Students download them themselves. |
| BDD100K | BSD-3-Clause label on code/annotations; images under a Berkeley license for non-commercial research and education (<https://bdd-data.berkeley.edu/>, <https://github.com/bdd100k/bdd100k>) | Same caution as Cityscapes; the official license page did not resolve when checked. |
| Wikimedia Commons CC0 / CC BY dashcam stills | Per file, often CC0 | Committable. Single stills only, no sequence for tracking. |
| **CARLA-recorded frames** | CARLA code MIT, assets CC-BY (<https://github.com/carla-simulator/carla#licenses>) | **Best.** Committable short sequence, with exact GT boxes, distances, and `K` for scoring the detector and the Kalman filter. |

Recommendation: record a 10-20 s sequence (20 Hz, 640×360 or 800×450 JPEG, ~5-10 MB) from CARLA
once. Use the same Python publisher, writing JPEG plus a JSON sidecar to disk. Commit it under
the lecture's data folder. A real-world CC0 still from Commons serves as the "it also works on
real images" slide.

## Recommended path

1. **Now.** Add a small module (`Detector`), with ONNXRunTime as a dependency or behind a package
   extension so the main environment stays light. It holds `load_detector(path)`, `detect(model,
   img)`, letterbox, decode, NMS, and `draw_boxes`. The model is YOLOX-nano (3.7 MB, CPU real-time)
   or YOLOX-s (36 MB, better recall). Fetch it as a lazy artifact from the official YOLOX GitHub
   release with a pinned sha256, rather than committing it.
2. **Static notebook.** Slide through the recorded CARLA sequence plus one real CC0 frame. Draw the
   boxes and a score-vs-frame plot per object to show flicker and missed frames. Show pinhole and
   flat-ground range vs CARLA truth to motivate the Kalman filter from
   `lecture-07-dyad-feasibility.md`.
3. **End of course.** A Python ZMQ publisher on the CARLA server and a Julia ZMQ subscriber that
   calls the same `detect`, maps boxes to range, and feeds the Dyad KF in a fixed-step loop.
   Enable GPU (`execution_provider=:cuda`) only if YOLOX-s on CPU cannot keep up at the chosen
   rate, and after CUDA.jl loads on the Dyad Julia build. CPU nano already handles 20 Hz.
