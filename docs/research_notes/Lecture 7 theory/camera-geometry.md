# Lecture 7 theory: the camera and its geometry

Theory notes for deck section 6 (camera) and section 2 (sensors the car already has) of
`docs/lecture-07-plan.md`, decisions S4, S5 and S7. They also set the parameters of the Dyad
camera block (`docs/research_notes/lecture-07-dyad-feasibility.md` §5) and the conventions of
notebook 1. The old decks' errors are in `docs/research_notes/Active safety/pptx-audit.md` and are
not repeated here.

Source tags such as [Z00] point to §11. Every number below either cites a source or is computed
here from a formula, and the computed ones say "computed". Items that could not be checked
against a fetched primary text are marked **(unverified)**.

---

## 1. The automotive camera

### 1.1 Sensor

- **CMOS, backside illuminated, automotive grade.** Reference part: onsemi AR0820AT, 1/2-inch,
  3848 × 2168 active pixels (8.3 MP), 2.1 µm BSI pixel, rolling-shutter readout, on-sensor HDR
  of 140 dB, 3840 × 2160 at up to 40 fps with 3-exposure HDR and 30 fps with 4-exposure HDR,
  fault detection for ASIL B, listed for front-view ADAS and surround cameras. [ON-AR0820]
- **Front-camera resolution and field of view.** Mobileye: earlier systems used 1.7 MP cameras
  with a 52° field of view; newer systems use 8 MP sensors with 120°, "a full third of the
  vehicle's horizontal surroundings with a single camera" [MBE-22]. EyeQ6 Lite (2024): 8 MP and
  120° lateral field, 20° wider than the camera offered with EyeQ4M [MBE-24].
- **Why the pixel count went up with the field of view (computed).** A pinhole with image width W
  and horizontal FOV φ has f = (W/2)/tan(φ/2). 3840 px over 120° gives f = 1109 px, so one pixel is
  0.052° near the center. Widening the lens costs angular resolution; the extra pixels buy it back.

### 1.2 Rolling vs global shutter

- **Rolling shutter:** rows are exposed and read one after another, so the top and bottom of a
  frame are captured at different times. A moving object or a vibrating camera skews and wobbles.
  Readout of a full frame takes up to one frame period (≤ 25 ms at 40 fps, computed).
- **Global shutter:** all rows are exposed in the same interval. No skew, but larger pixels or more
  noise for the same silicon.
- **Why production front cameras are often rolling shutter:** Daimler's stereo team states it
  directly: "Rolling shutter cameras are used to obtain a more sensitive sensor, leading to very
  high accuracy demands for camera synchronization" [FG13]. The AR0820AT reference part is rolling
  shutter [ON-AR0820].

### 1.3 HDR: why and how much

- **Why:** the camera must see into a dark tunnel exit and out of it, against low sun, and against
  oncoming headlamps at night, within one frame. The IEEE P2020 white paper names the tunnel
  entrance/exit as the typical high-dynamic-range scene and documents veiling glare from a dirty
  windshield blinding a forward camera while entering a tunnel [P2020].
- **Definition (formula):** DR = 20·log10(S_max / S_min) in dB. 120 dB is a 10⁶:1 signal ratio,
  140 dB is 10⁷:1 (computed).
- **Figures:** AR0820AT 140 dB on-sensor HDR [ON-AR0820]; Sony IMX490 "over 120 dB" with a
  measured 123.6 dB (EMVA 1288) [LUCID-490]. P2020 shows a multi-exposure sensor whose dynamic range
  drops from 144 dB to 120 dB when it is configured to avoid SNR dips between exposures [P2020].
- **How:** multiple exposures (long for shadows, short for highlights) merged on the sensor, or
  split pixels with a small and a large photodiode exposed at the same time [LUCID-490].
- **Cost of HDR:** SNR dips at the transitions between exposures; motion artifacts when exposures
  are sequential; local tone mapping that is not invertible downstream [P2020].

### 1.4 LED flicker mitigation

- **Problem:** LED traffic lights, signs and lamps are pulse-width modulated; above about 90 Hz they
  look steady to people. A camera in bright light needs an exposure shorter than the PWM on-time and
  can miss the pulse: a red light that is on appears off in the next frame. With a rolling shutter,
  a PWM-lit scene shows dark bands; with a global shutter, frame brightness varies [P2020].
- **Mitigation:** keep the exposure long enough to span a PWM period while the HDR mechanism handles
  the highlights. The IMX490's split pixel lets the low-sensitivity sub-pixel use the same long
  exposure as the other, so flicker averages out [LUCID-490]. Sony quotes about 110 dB when HDR and
  flicker mitigation run together **(unverified: search snippet of a Sony datasheet summary, the
  datasheet was not read)**.

### 1.5 Mono vs stereo

- **Mono (Mobileye, most OEMs):** depth comes from assumptions (flat road §3, known object size) or
  from learned monocular depth. Cheap, one window area.
- **Stereo:** two cameras, depth from disparity by triangulation.
  - Mercedes-Benz S- and E-Class, 2013: baseline 22 cm, horizontal angle of view about 50°,
    typical measurement range 2–50 m, frame rates above 15 Hz required, online calibration
    "necessary ... for the whole lifetime of the car" [FG13].
  - Subaru EyeSight: "uses only stereo cameras to measure distances and recognize objects"; the
    2014 generation added color (brake lights, red signals) and about 40% more viewing angle and
    visibility distance [SUB-13].
- **Stereo depth error (formula):** Z = f·B/δ, with B the baseline and δ the disparity in pixels,
  gives σ_Z = Z²·σ_δ/(f·B). It has the same form as the flat-ground error in §3.3, with B in place of
  the camera height h. Both errors grow with the square of distance.

---

## 2. The pinhole chain

### 2.1 Frames and the conventions the notebook should use

Use the conventions of `~/Projects/carla/src/CameraGeometry.jl`, so the notebook, CARLA and the
deck agree:

| Frame | Axes | Notes |
|---|---|---|
| Vehicle (parent) | x forward, y **right**, z up | CARLA/Unreal; left-handed |
| Camera body | x forward, y right, z up | same axes, rotated by the placement |
| Optical | x right, y down, z forward | OpenCV, Hartley & Zisserman; what K expects |

- **Placement:** position t = (x, y, z) in meters and angles (pitch, yaw, roll) in **degrees**.
  Pitch is positive nose-up (the forward vector is (cos p cos y, cos p sin y, sin p)), so a camera
  looking down at the road has a **negative** pitch: CarlaLink's windshield camera is
  `Placement(z = 1.8·z_roof, pitch = −12)`.
- **Rotation R:** columns are the camera's forward, right and up vectors in the vehicle frame, so
  p_vehicle = R·p_camera + t and the inverse is Rᵀ.
- **The optical swap C:** maps (forward, right, up) to (right, down, forward):

      C = [0 1 0; 0 0 −1; 1 0 0],   det C = −1

  It must not be skipped. A rotation from a right-handed vision convention composed with CARLA's
  without C mirrors the scene, and a mirrored road looks plausible [CG-jl].
- **Principal point:** (W/2, H/2) exactly, pixels square, `fov` is **horizontal** [CG-jl].
- A textbook vehicle frame has y to the left (right-handed). Say so on the slide once; the deck and
  notebook use the CARLA frame above.

### 2.2 Homogeneous coordinates

A pixel (u, v) is the class of 3-vectors s·(u, v, 1), s ≠ 0. A 3D point is (X, Y, Z, 1). Projection
becomes one matrix product followed by one division, and points at infinity (the horizon,
vanishing points) are ordinary vectors with last coordinate 0 [HZ04, ch. 2–3, 6].

### 2.3 World to camera: extrinsics

    p_c = C·Rᵀ·(p_v − t)        (optical-frame coordinates of a vehicle-frame point p_v)

In the textbook form p_c = R_cv·p_v + t_cv this is R_cv = C·Rᵀ and t_cv = −C·Rᵀ·t. Six numbers:
height, pitch, yaw (and roll, x, y). The point is in front of the camera only if z_c > 0;
`pixel_from_point` returns `nothing` otherwise [CG-jl].

### 2.4 Camera to image: intrinsics

    K = [fx  s  cx;
         0   fy cy;
         0   0  1 ]

- fx, fy: focal length in **pixels** (f in mm divided by pixel pitch). Square pixels: fx = fy = f.
- cx, cy: principal point, where the optical axis pierces the image.
- s: skew, zero for every modern sensor; Zhang's method can fix it to zero [Z00].
- From a horizontal FOV φ and width W: f = (W/2)/tan(φ/2) [CG-jl]. CARLA default 800 × 600 at
  90° gives f = 400 px; the 8 MP/120° front camera gives f = 1109 px (computed).

### 2.5 The whole projection

    s·(u, v, 1)ᵀ = K·[R_cv | t_cv]·(X, Y, Z, 1)ᵀ = P·(X, Y, Z, 1)ᵀ,   P = K[R|t]   (3 × 4)

P has 11 degrees of freedom: 5 intrinsic, 6 extrinsic [HZ04, ch. 6]. In code: `M = K·C·Rᵀ`,
pixel = dehomogenize(M·(p − t)) [CG-jl].

**Worked check from the CARLA notes (computed there, reproduce on the slide):** 800 × 600, 90°,
h = 1.6 m, zero pitch. A road point 10 m ahead projects to (u, v) = (400, 364); the horizon is at
(400, 300) = the principal point. A result of v = 236 means the y-down flip is backwards
(`~/Projects/carla/research/02-sensors-camera-egress-and-ipc.md` §8.6).

---

## 3. Flat ground: pixel row to distance

### 3.1 The geometry

Camera at height h above a flat road, pitched down by θ (Placement pitch = −θ), no roll. A road
point at distance d ahead is seen at depression angle α below the horizontal:

    tan α = h / d

The image row of a ray at depression α is v = cy + f·tan(α − θ). The horizon (α = 0) is at
v_h = cy − f·tan θ. Inverting:

    d = h / tan(θ + atan((v − cy)/f))                    (exact, any pitch)

For a level camera, or for small angles, measured from the horizon row:

    Δv = v − v_h ≈ f·h/d       ⇔       d ≈ f·h/Δv

This is the line in the Dyad block (S2) and Mobileye's monocular range equation,
Z = f·H_c/y with y measured below the horizon [MBE-EP]. The exact level-horizon form is
Δv = f·h / (cos θ·(d·cos θ + h·sin θ)), which reduces to f·h/d at θ = 0 (computed).

### 3.2 Error propagation (derive on the slide)

Let the bottom-edge row carry noise e with standard deviation σ_v. First order:

    d(Δv) = f·h/Δv  ⇒  ∂d/∂Δv = −f·h/Δv² = −d²/(f·h)

    σ_d = |∂d/∂Δv|·σ_v = d²·σ_v / (f·h)            relative:  σ_d/d = d·σ_v/(f·h)

Second order, d̂ = f·h/(Δv + e) ≈ d(1 − e/Δv + e²/Δv²), so E[d̂] ≈ d(1 + σ_v²/Δv²): the estimate is
biased long, because 1/x is convex. The filter's measurement variance is R = (σ_v·d²/(f·h))² (S3).

A pixel is worth d²/(f·h) meters of range. The same number is the ground footprint of one image
row, so it is also the far-field resolution of the bird's-eye view (§5).

### 3.3 Worked numbers (computed)

8 MP, 120° front camera, f = 1109 px [MBE-22, ON-AR0820]; h = 1.22 m [OP-CAL]; σ_v = 1 px
(assumption, §9):

| d | Δv below horizon | σ_d | σ_d/d | bias |
|---|---|---|---|---|
| 10 m | 135 px | 0.07 m | 0.7% | 0.01% |
| 20 m | 68 px | 0.30 m | 1.5% | 0.02% |
| 50 m | 27 px | 1.85 m | 3.7% | 0.14% |
| 100 m | 13.5 px | 7.4 m | 7.4% | 0.55% |
| 150 m | 9 px | 16.6 m | 11.1% | 1.2% |

At h = 1.42 m (CarlaLink windshield camera) σ_d at 100 m is 6.4 m. The CARLA default camera
(f = 400 px, h = 1.6 m) gives 3.9 m at 50 m.

**Slide line:** the lead car at 100 m sits 13.5 pixels below the horizon. Every pixel of error is
7 m.

### 3.4 Why ego pitch under braking hurts (computed)

A pitch change δ that the camera does not know about shifts every row by f·δ:

    one degree = f·π/180 = 19 px for f = 1109 px

That is more than the whole signal at 100 m (13.5 px) and most of it at 50 m (27 px). With the
exact formula d̂ = h/tan(α ∓ δ), h = 1.22 m:

| True d | δ = 0.5° nose-down | 1° nose-down | 0.5° nose-up | 1° nose-up |
|---|---|---|---|---|
| 20 m | 23.4 m | 28.0 m | 17.5 m | 15.5 m |
| 50 m | 77.9 m | 176 m | 36.8 m | 29.1 m |
| 100 m | 351 m | beyond horizon | 58.3 m | 41.1 m |

Sign: braking pitches the nose down, the camera tilts down, the image content moves up toward the
stored horizon row, and **the lead car looks farther away** just when the car brakes. The cures are
to re-estimate the horizon every frame (lane vanishing point, visual odometry, §4.3), to use the
pitch rate from the IMU, or to measure range with radar. The camera's own height also changes
under load: d ∝ h, so a 5 cm change at 1.22 m is a 4% scale error (computed); the CARLA notes
make the same point for a 10 cm error in the ground height [CG-jl].

How large ego pitch actually gets under braking was not found in a primary source here. Take it
from the course's own vehicle model rather than quoting a number. **(unverified)**

Combined (first order): σ_d = d²/(f·h)·√(σ_v² + f²·σ_θ²), with σ_θ in radians.

---

## 4. Calibration

### 4.1 Zhang's checkerboard method [Z00]

- Show a planar pattern in **at least two** orientations; neither the pattern's nor the camera's
  motion needs to be known.
- With the pattern at Z = 0 the projection collapses to a homography:
  s·(u, v, 1)ᵀ = K·[r1 r2 t]·(X, Y, 1)ᵀ, so H = λ·K·[r1 r2 t].
- r1 and r2 are orthonormal, which gives **two constraints on K per view**:
  h1ᵀK⁻ᵀK⁻¹h2 = 0 and h1ᵀK⁻ᵀK⁻¹h1 = h2ᵀK⁻ᵀK⁻¹h2. (A homography has 8 DOF; 6 go to the pose.)
- B = K⁻ᵀK⁻¹ is symmetric with 6 unknowns up to scale. With n ≥ 3 views the linear system has a
  unique solution; with n = 2, add skew = 0.
- Closed-form K and per-view [R|t], then a nonlinear maximum-likelihood refinement of all parameters
  (minimum reprojection error), including radial distortion k1, k2.
- **Estimates:** fx, fy, cx, cy, skew, k1, k2, and the pose of every board view.

### 4.2 Lens distortion

- **Brown–Conrady (radial + tangential).** In normalized coordinates (x, y), r² = x² + y²:

      x_d = x(1 + k1 r² + k2 r⁴ + k3 r⁶) + 2p1 xy + p2(r² + 2x²)
      y_d = y(1 + k1 r² + k2 r⁴ + k3 r⁶) + p1(r² + 2y²) + 2p2 xy

  Radial terms (k) model barrel and pincushion; tangential terms (p) model a decentered lens
  element. Conrady formulated decentering in 1919 [CON19]; Brown gave the form photogrammetry and
  OpenCV use [BRO66 **(unverified: bibliographic record only, full text not read)**]. Zhang's paper
  models k1 and k2 only [Z00]. The polynomial above is OpenCV's standard form; the OpenCV docs page
  refused automated fetches **(unverified as a quote; standard form)**.
- **Fisheye.** No perspective projection covers 180°; r = f·tan θ diverges at 90°. Fisheye lenses
  follow other projections, e.g. equidistance r = f·θ or stereographic r = 2f·tan(θ/2). Kannala and
  Brandt model the radial image distance as an odd polynomial in the angle of incidence,
  r(θ) = k1·θ + k2·θ³ + …, which covers conventional, wide-angle and fisheye lenses in one model
  [KB06]. It is the model behind OpenCV's fisheye module.
- **Slide line for S5:** surround cameras are fisheye. Undistort first (the LUT does it), then the
  pinhole and plane formulas apply.

### 4.3 Calibration in production

- **Intrinsics** are measured per camera at the supplier (lens-to-sensor alignment varies per unit).
- **Extrinsics at the plant (end of line):** fixed targets in a tunnel on the assembly line, with the
  vehicle's position controlled by the line; at service centers the target must be placed per
  vehicle and calibration fails if it is out of tolerance
  **(unverified: patent US 12,600,373 seen only as a search snippet; the PDF is a scanned image)**.
- **Windshield replacement:** the camera sits on a bracket bonded to the glass, so new glass is a new
  pose. FCA, 2019 position statement: "the camera must be recalibrated after the windshield has
  been installed" [FCA-19]. Tesla's service manual: after a camera or windshield replacement, clear
  the camera calibration and run the pitch verification (HW2+) or a target calibration (HW1)
  [TSLA-SM].
- **Static vs dynamic recalibration:** static = vehicle stationary with targets and equipment in a
  controlled bay; dynamic = drive under specified conditions while the system adjusts [PILK].
- **Online, target-free calibration** runs for the car's life because temperature and vibration move
  the camera [FG13]. openpilot is an open example: it starts from h = 1.22 m and, only when driving
  straight above 15 mph, takes the direction of the camera's translation from visual odometry as the
  car's forward axis: pitch = −atan2(t_z, t_x), yaw = atan2(t_y, t_x); roll is assumed zero
  [OP-CAL]. **Slide line:** "the direction you drive in is the calibration target."

---

## 5. Inverse perspective mapping (IPM)

### 5.1 The ground-plane homography

For points on the road plane Z = Z0 the third column of P multiplies a constant, and the 3 × 4
projection collapses to a 3 × 3 homography:

    (u, v, 1)ᵀ ~ H·(X, Y, 1)ᵀ,    H = K·[r1 r2 t]                (plane Z = 0, textbook form)

In CameraGeometry.jl: H = [m1 | m2 | Z0·m3 − M·t] with M = K·C·Rᵀ (`image_from_ground`); its
inverse maps image to ground [CG-jl, HZ04 ch. 13]. Same structure as Zhang's H (§4.1): a road is a
calibration board you drive on.

### 5.2 Warping to a bird's-eye view

For every pixel of the output raster (meters → BEV pixels via a scale in px/m), compute the ground
point, project it with H, and sample the camera image there. Output-to-input with interpolation,
so there are no holes. The whole chain is one 3 × 3 matrix per camera, recomputed only when the
camera moves relative to the road (`warp_matrix`) [CG-jl]. The Aly 2008 lane detector the old deck
shows does exactly this before filtering for lane markings [ALY08].

### 5.3 Assumptions and artifacts

- **Flat road.** Camber and grade bend the result at range; keep the far edge modest (20–30 m for
  lanes) [CG-jl].
- **Known, fixed pose.** Pitch and height errors scale and shift the view (§3.4).
- **Anything above the road is stretched (computed).** IPM sends a point at height Z along its
  ray to where the ray meets the road: X_ipm = X·h/(h − Z). For h = 1.22 m and a car 20 m ahead,
  a feature 0.3 m up maps to 26.5 m, 0.5 m up to 33.9 m, 1.0 m up to 111 m; anything at or above
  the camera height never meets the road. Cars become long streaks pointing away from the camera.
- **Resolution falls with distance squared.** One image row covers d²/(f·h) of road (§3.2): 0.3 m
  at 20 m, 1.85 m at 50 m for the front camera (computed). Far BEV pixels are interpolated blur.

---

## 6. Surround-view stitching

### 6.1 Pipeline

TI's reference system [TI-SV]:

1. **Four to six fisheye cameras:** front bumper, rear, one under each side mirror.
2. **Geometric alignment (calibration):** lens distortion correction, then a perspective transform
   of each camera onto a common bird's-eye ground plane, assuming the world is a flat 2D surface.
   Calibration uses charts placed around the car so that each chart is seen by two adjacent cameras;
   matched corners in the overlaps fix the four transforms jointly.
3. **One lookup table per output pixel** encodes distortion correction and perspective: which
   camera(s) and which input coordinates.
4. **Photometric alignment:** per-camera tone curves fitted on the overlap regions to remove
   brightness and color steps from different auto-exposure and white balance.
5. **Blending:** in the overlaps either pick one camera or alpha-blend with weights from a second
   LUT; outside the overlaps, one camera.

P2020 adds that wide fisheye lenses darken toward the edges (lens shading, sometimes below 50%),
and the gain that corrects it makes noise jump visibly at the seams [P2020].

### 6.2 Seams

- Put seams in the overlaps, roughly on the diagonals from the car's corners, where both cameras see
  the ground at moderate distance.
- A narrow alpha ramp hides photometric steps; a wide ramp turns geometric misalignment into ghosting
  (two half-transparent copies).
- Objects above the ground are stretched differently by each camera (§5.3), so a car or a post near
  a seam is doubled or cut no matter how good the calibration is. That is a limit of IPM, not a bug.

### 6.3 Why a small pose error tears the seam (computed)

Camera at height h; a ground point at horizontal distance D from the camera's foot is seen at
depression α = atan(h/D). An unmodeled pitch error δ moves the mapped point to D' = h/tan(α ∓ δ);
first order:

    ΔD ≈ (D² + h²)/h · δ

| Camera height | D | 1° error | 2° error |
|---|---|---|---|
| 0.7 m | 3 m | +0.26 / −0.22 m | +0.56 / −0.41 m |
| 0.7 m | 5 m | +0.73 / −0.57 m | +1.69 / −1.02 m |
| 1.0 m | 3 m | +0.18 / −0.17 m | +0.39 / −0.32 m |
| 1.0 m | 5 m | +0.50 / −0.42 m | +1.10 / −0.77 m |

(+ means the point lands farther out, when the camera tilts down; − when it tilts up. Heights 0.7 m and 1.0 m are illustrative for
bumper and mirror cameras, not sourced.) A yaw error δψ shifts the point sideways by about D·δψ:
5 cm at 3 m for 1° (computed).

**Slide line:** one degree on one mirror camera moves a parking line 18–50 cm across the seam at
3–5 m. Its neighbor still puts it in the right place, so the line breaks. That is the notebook's
pose slider (S5).

---

## 7. Sensors the car already has (one slide each)

### 7.1 Adaptive high beam / glare-free matrix high beam

- **Task for the camera:** at night, find headlamps of oncoming cars and tail lamps of preceding cars
  in the windshield camera image, and report their angular positions; the headlamp switches
  off or dims only the LED segments (matrix) or pixels aimed at them and keeps high beam
  everywhere else.
- **Regulation:** UN R123 (adaptive front-lighting systems) contains the adaptive driving beam
  requirements: during adaptation the beam must stay below limits along lines representing other
  road users. Oncoming vehicle at 50 m: ≤ 625 cd at 0.57° up; at 100 m: ≤ 1 750 cd at 0.3° up; at
  200 m: ≤ 5 450 cd at 0.15° up (Table 7, Part A); the approval documents the lighting units and
  "the sensor system" [R123]. UN R149 consolidates R19, R98, R112, R113, R119 and R123 into one
  road-illumination regulation with the same kind of adaptation table at 50, 100 and 200 m
  **(R149 read only in an Australian reproduction; the cd values above are from R123)** [R149-AU].
- **US:** NHTSA's final rule of 22 Feb 2022 amended FMVSS 108 to permit ADB; it notes ADB was
  first permitted in Europe by amendments to ECE R48 in 2006 and that "many current ADB systems
  utilize a camera with a typical field of view of approximately 25 degrees left and right"
  [NHTSA-ADB].
- **Geometry tie-in (computed):** with f = 1109 px, 0.15° is 3 px and 0.57° is 11 px. The camera
  must place a lamp to within a few pixels of the horizon at 200 m, which is the same pixel-budget
  argument as §3.

### 7.2 Rain and light sensor

- An IR LED shines into the windshield from inside; on dry glass the beam is totally internally
  reflected at the outer surface back to a photodiode. Water on the outside breaks the reflection,
  light leaks out, and the photodiode signal drops [US6084519, background].
- **Why it works (computed):** with n_glass ≈ 1.5, the critical angle is asin(1/1.5) = 41.8°
  against air and asin(1.33/1.5) = 62.5° against water. A beam at about 45° is between the two:
  total reflection when dry, partial transmission under a drop.
- The photodiode's DC level measures ambient light (light sensor for automatic headlamps); the LED
  is modulated and demodulated (lock-in near 10 kHz in that design) to reject sunlight [US6084519].
- Old deck 5:8 physics is correct (pptx-audit).

### 7.3 Occupant classification and child presence detection

- **Classic (seat-based):** decide empty / child seat / adult on the front passenger seat to
  suppress the passenger airbag. Example: Mazda uses weight sensors under both front passenger seat
  rails measuring the total seated weight, plus the buckle; when the system decides, it deactivates
  the passenger front, side and knee airbags and the pretensioner [MAZ-OCS]. Other designs use
  bladders in the seat cushion (pressure) [APT-AOC] or strain gauges in the seat structure (old deck
  4:17).
- **Camera-based:** Aptiv's AOC replaces seat bladders and wiring with an overhead or pillar camera
  that tells people from objects and judges posture, size, seat position and belt use [APT-AOC].
- **Euro NCAP Occupant Monitoring protocol (v1.2, July 2026, implementation January 2026)** [ENCAP-OM]:
  - Occupant classification: airbag OFF for any rearward-facing child seat, ON for a 5th percentile
    occupant and larger; status indicator within 10 s of a change.
  - **Child presence detection, 5 points:** must use **direct sensing**: "tracking heartbeat,
    respiration, movement, or any other sign of life"; default ON; children up to six years old;
    warning within 15 s of locking for a child left behind, within 10 min of door closure for a child
    who got into an unlocked car; escalation and intervention (climate, unlock, call for rescue).
- **Sensors for direct sensing:** 60 GHz in-cabin radar, which sees breathing micro-motion through
  seats and blankets. TI tested an overhead AWRL6432 in a two-row SUV detecting a breathing doll in
  rear- and forward-facing seats and footwells, at < 10 mW average [TI-CPD]; Infineon offers 60 GHz
  parts for CPD [IFX-60]. (The "through blankets" property is general radar physics, not stated in
  those sources.)

---

## 8. Misconceptions students bring

1. **"A camera measures distance."** A mono camera measures angles. Distance comes from an
   assumption (flat road, object size) or from a learned prior, and its error grows with d².
2. **"More megapixels means better range."** Range resolution depends on f in pixels, so on pixels
   per degree. 8 MP at 120° has about the same f (1109 px) as a 1920 px sensor at about 82°
   (computed).
3. **"Calibration is done once at the factory."** Windshield replacement, temperature, vibration
   and load all move the camera; production cars recalibrate online [FG13, OP-CAL, FCA-19].
4. **"Pitch is a small correction."** One degree is 19 px; the lead car at 100 m is 13.5 px below
   the horizon (§3.4).
5. **"The bird's-eye view is a photo from above."** It is a reprojection valid only on the road
   plane; everything with height is smeared away from the camera (§5.3).
6. **"Stereo is a different principle."** Stereo and flat-ground mono are the same triangulation
   with a different baseline (B vs h) and the same d² error law (§1.5).
7. **"HDR is about pretty pictures."** It decides whether the car ahead is visible at a tunnel exit;
   and the short exposures HDR needs are what make LEDs flicker.
8. **"The y-axis points up."** In the image it points down; in CARLA's vehicle frame y points right.
   A sign error mirrors the road and still looks plausible [CG-jl].

---

## 9. Recommended camera block parameters

| Parameter | Value | Source / basis |
|---|---|---|
| f (pixels) | **1100 px** (1109 computed) | 3840 px wide [ON-AR0820] over 120° [MBE-22, MBE-24]; f = (W/2)/tan(φ/2) |
| Mounting height h | **1.22 m** | openpilot's initial windshield-camera height [OP-CAL]; CarlaLink places its windshield camera at 1.42 m |
| σ_v (bottom-edge row noise) | **1 px**, sweep 0.5–2 px | assumption; no primary source for detector bottom-edge noise. Daimler stresses that sub-pixel accuracy is needed and limited by pixel locking [FG13] |
| Frame rate | **30 Hz** | AR0820AT 30 fps (4-exposure HDR) to 40 fps (3-exposure) [ON-AR0820]; Daimler requires > 15 Hz [FG13]; matches the probe's 30 Hz |
| Pitch | 0 in the block (S4 known limit) | §3.4 shows what 0.5–1° does, as a deck slide |

With these, σ_d = d²/(1100·1.22) m per pixel: 0.30 m at 20 m, 1.9 m at 50 m, 7.5 m at 100 m.

---

## 10. Figure ideas for notebook 1

1. **Side view with rays and a pitch slider.** Camera at h, road, lead car at d; rays to the bottom
   edge, the horizon row in the image; sliding pitch moves the horizon and the estimated d. Shows
   §3.1 and §3.4 in one picture.
2. **σ_d against d.** Curves for h = 1.22 and 1.42 m and σ_v = 0.5, 1, 2 px, with a shaded band for
   a ±0.5° pitch error and a horizontal line for a typical radar range error from the radar notes.
   This is where the filter's gain crossover comes from.
3. **IPM of the synthetic scene with a box on the road.** Checkerboard, lane lines and a parking box
   warp to a clean top view; a box (a "car") standing on the road turns into a long wedge.
4. **Four-camera stitch with seam overlay and pose slider.** Seam lines drawn on the BEV; one camera's
   pitch slider tears a lane line by the §6.3 amounts; toggle alpha ramp width to show ghosting.
5. (optional) **ADB mask.** Night scene with two lamp pairs; the matrix segments covering them go
   dark; the R123 lines at 50/100/200 m drawn as pixel offsets above the horizon.

---

## 11. Sources

All fetched and read for this note unless marked.

- [Z00] Z. Zhang, "A flexible new technique for camera calibration," *IEEE TPAMI* 22(11),
  1330–1334, 2000, https://doi.org/10.1109/34.888718. Text read from MSR-TR-98-71:
  https://www.microsoft.com/en-us/research/wp-content/uploads/2016/02/tr98-71.pdf
- [HZ04] R. Hartley, A. Zisserman, *Multiple View Geometry in Computer Vision*, 2nd ed., Cambridge
  University Press, 2004. Chapters checked against the contents:
  https://www.robots.ox.ac.uk/~vgg/hzbook/hzbook2/HZcontents.pdf (ch. 2 projective 2D, ch. 6 camera
  models, ch. 7.4 radial distortion, ch. 8.5 calibration and the absolute conic, ch. 13 scene planes
  and homographies).
- [SZ22] R. Szeliski, *Computer Vision: Algorithms and Applications*, 2nd ed., Springer, 2022; free
  PDF via https://szeliski.org/Book/ (image formation, calibration, stitching chapters; chapter
  numbers not checked).
- [KB06] J. Kannala, S. S. Brandt, "A generic camera model and calibration method for conventional,
  wide-angle, and fish-eye lenses," *IEEE TPAMI* 28(8), 1335–1340, 2006,
  https://doi.org/10.1109/tpami.2006.153; author PDF
  https://users.aalto.fi/~kannalj1/calibration/Kannala_Brandt_calibration.pdf
- [CON19] A. E. Conrady, "Decentred lens-systems," *MNRAS* 79(5), 384–390, 1919,
  https://doi.org/10.1093/mnras/79.5.384 (metadata only).
- [BRO66] D. C. Brown, "Decentering distortion of lenses," *Photogrammetric Engineering* 32(3),
  444–462, 1966. **(unverified: bibliographic record via search, full text not read)**
- [FG13] U. Franke, S. Gehrig, "How cars learned to see," *Photogrammetric Week '13*, Wichmann,
  2013, https://phowo.ifp.uni-stuttgart.de/publications/phowo13/010Franke.pdf
- [MBE-22] Mobileye, "Enhanced computer vision for more-advanced driver assistance," 23 Nov 2022,
  https://www.mobileye.com/blog/enhanced-computer-vision-driver-assistance/
- [MBE-24] Mobileye, "Mobileye EyeQ6 Lite launches to speed ADAS upgrades worldwide," 17 Apr 2024,
  https://www.mobileye.com/news/mobileye-eyeq6-lite-launches-to-speed-adas-upgrades-worldwide/
- [MBE-EP] Mobileye, EP 1806595 A1, "Estimating distance to an object using a sequence of images
  recorded by a monocular camera," eq. (1),
  https://data.epo.org/publication-server/rest/v1.2/patents/EP1806595NWA1/document.xml
- [ON-AR0820] onsemi, AR0820AT product overview,
  https://www.onsemi.com/parametrics/AR0820AT/create-overview-pdf (product page:
  https://www.onsemi.com/products/sensors/image-sensors/AR0820AT)
- [LUCID-490] LUCID Vision Labs, "Sony IMX490 HDR sensor and flicker mitigation" (tech brief),
  https://thinklucid.com/tech-briefs/sony-imx490-hdr-sensor-and-flicker-mitigation/ (vendor
  measurement of a Sony sensor)
- [P2020] IEEE P2020 Working Group, *IEEE P2020 Automotive Imaging White Paper*, IEEE-SA, Aug 2018,
  copy at https://www.imatest.com/wp-content/uploads/2021/09/P2020_white_paper.pdf (the standard is
  IEEE Std 2020-2024; not read).
- [SUB-13] Fuji Heavy Industries, "FHI reveals the next generation EyeSight," 2 Oct 2013,
  https://www.subaru.co.jp/en/news/archives/press/2013/13_10_02e_92140.html
- [CG-jl] `~/Projects/carla/src/CameraGeometry.jl` and `~/Projects/carla/research/02-sensors-camera-egress-and-ipc.md` §8 (local code and notes).
- [OP-CAL] commaai/openpilot, `openpilot/selfdrive/locationd/calibrationd.py` at 2feb7a8,
  https://github.com/commaai/openpilot/blob/2feb7a8ce84a809b92ea045fe8c668a77d161a0b/openpilot/selfdrive/locationd/calibrationd.py
  (HEIGHT_INIT = 1.22, MIN_SPEED_FILTER = 15 mph, pitch/yaw from translation direction).
- [ALY08] M. Aly, "Real time detection of lane markers in urban streets," IEEE IV 2008, 7–12,
  https://doi.org/10.1109/ivs.2008.4621152 (cited in the audit; not re-read).
- [FCA-19] Repairer Driven News, "FCA: Camera must be recalibrated for windshield install," 10 Dec
  2019, quoting FCA's 20 Nov 2019 position statement,
  https://www.repairerdrivennews.com/2019/12/10/fca-camera-must-be-recalibrated-for-windshield-install-aftermarket-glass-might-be-deficient/
- [TSLA-SM] Tesla Model X service manual, camera calibration after windshield/camera replacement,
  https://service.tesla.com/docs/ModelX/ServiceManual/en-us/GUID-BFFF4BD7-51B8-473D-9DA9-B88F1D36E6DF.html
- [PILK] Pilkington, "The difference between dynamic and static calibration,"
  https://www.pilkington.com/en-gb/uk/automotive/agr-news/martins-adas-blog/chapter-13--difference-between-dynamic-and-static-calibration
- [TI-SV] V. Appia et al., "Surround view camera system for ADAS on TI's TDAx SoCs," Texas
  Instruments, Oct 2015, https://www.ti.com/lit/pdf/spry270
- [R123] UN Regulation No. 123, adaptive front-lighting systems, Table 7 (Annex 3), bilingual
  copy by MLIT Japan: https://www.mlit.go.jp/jidosha/un/UN_R123.pdf
- [R149-AU] UN Regulation No. 149 as reproduced by the Australian Federal Register of Legislation,
  https://www.legislation.gov.au/F2026L00929/asmade/2026-07-08/text/original/epub/OEBPS/document_1/document_1.html
  (the UNECE and EUR-Lex texts did not load).
- [NHTSA-ADB] NHTSA, FMVSS 108 adaptive driving beam final rule, 87 FR 9916, 22 Feb 2022,
  https://www.govinfo.gov/content/pkg/FR-2022-02-22/html/2022-02451.htm
- [US6084519] Coulling et al., "Multi-function light sensor for vehicle," US 6,084,519,
  https://patents.google.com/patent/US6084519
- [MAZ-OCS] Mazda CX-70 owner's manual (2026), occupant classification system,
  https://www.mazdausa.com/static/manuals/2026/cx-70/contents/1655776779.html
- [APT-AOC] Aptiv, "A camera-based alternative to traditional occupant detection systems," 8 Jun 2026,
  https://www.aptiv.com/en/insights/article/a-camera-based-alternative-to-traditional-occupant-detection-systems
- [ENCAP-OM] Euro NCAP, *Safe Driving Occupant Monitoring Protocol* v1.2, July 2026,
  https://cdn.euroncap.com/cars/assets/Euro_NCAP_Protocol_Safe_Driving_Occupant_Monitoring_v1_2_aebbc7361f.pdf
- [TI-CPD] T. Persaud, TI technical article SSZT046 (AWRL6432 in-cabin radar), Jan 2023,
  https://www.ti.com/document-viewer/lit/html/SSZT046/GUID-5F214616-7EC0-4078-B14E-25E181E22B48
- [IFX-60] Infineon, 60 GHz radar sensors for automotive interior sensing,
  https://infineon.com/cms/en/product/sensor/radar-sensors/radar-sensors-for-automotive/60ghz-radar
  **(search result only, not fetched)**
