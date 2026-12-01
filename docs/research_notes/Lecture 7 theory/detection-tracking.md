# Lecture 7 theory: object detection and tracking

Theory for deck sections 7 (detection) and 8 (tracking) and for hands-on steps 2–4. It builds
on `lecture-07-plan.md` (S3, S6), `lecture-07-dyad-feasibility.md` (the clocked filter) and
`lecture-07-detector-feasibility.md` (YOLOX on CPU), and does not repeat them.

Notation used throughout:

| Symbol | Meaning | Unit |
|---|---|---|
| $d$ | gap to the lead car (`gap`) | m |
| $\dot d$ | gap rate (`rate`); closing speed is $v_c = -\dot d$ | m/s |
| $T$ | time between two filter ticks (0.01 s in the hands-on) | s |
| $P = \begin{bmatrix} p_{11} & p_{12} \\ p_{12} & p_{22}\end{bmatrix}$ | state covariance (`p11`, `p12`, `p22`) | m², m²/s, m²/s² |
| $q$ | process-noise intensity (continuous white acceleration) | m²/s³ |
| $\sigma_a$ | process-noise standard deviation (discrete white acceleration) | m/s² |
| $\sigma_r, \sigma_v$ | radar range and range-rate noise | m, m/s |
| $f$ | camera focal length | px |
| $h$ | camera height above the road | m |
| $v$ | pixel row of the lead car's bottom edge below the horizon | px |
| $\sigma_{px}$ | noise on $v$ | px |
| $\nu$, $S$ | innovation (measurement minus prediction) and its variance | |

Sign check for the build: the Continental ARS 408 datasheet counts relative velocity as
"− leaving objects … + approximation", the opposite of $\dot d$. Map the radar port to $\dot d$
explicitly.

---

## Part A — Detection (deck section 7)

### A1. From hand-made features to networks

| Year | Detector | Idea in one line |
|---|---|---|
| 2001 | **Viola–Jones** | Haar-like features computed in constant time from an *integral image*, AdaBoost picks a few, a *cascade* rejects most windows early; faces at 15 fps on a 700 MHz Pentium III. |
| 2005 | **HOG + linear SVM** (Dalal & Triggs) | Histograms of oriented gradients in overlapping, contrast-normalized blocks, scored by a linear SVM in a sliding window; pedestrians; introduced the INRIA person set ("over 1800 annotated human images"). |
| 2004–2007 | **Early Mobileye** | Monocular camera, hand-designed local features and a two-stage set of simple classifiers per image, then decisions *pooled over many frames*; ran on a PowerPC prototype at 10 Hz, "being ported onto … EyeQ" at 20–25 Hz. Mobileye dates the EyeQ launch to 2007. |
| 2013 | **R-CNN** | ~2000 bottom-up region proposals, each warped and classified by a CNN; +30 % relative mAP on VOC 2012 (53.3 %). Slow. |
| 2015 | **Fast / Faster R-CNN** | Share one CNN pass across proposals (Fast); learn the proposals too with a Region Proposal Network (Faster), ~5 fps with VGG-16. *Two-stage* detectors. |
| 2015 | **YOLO** | One network, one pass, regress boxes and class probabilities on a grid; 45 fps. *Single-shot.* |
| 2015 | **SSD** | Single shot with *default (anchor) boxes* on several feature-map scales; 72.1 % mAP VOC2007 at 58 fps (300×300). |
| 2021 | **YOLOX** (Ge et al.) | YOLO made *anchor-free*, with a decoupled head and SimOTA label assignment; YOLOX-Nano 0.91 M parameters, 25.3 % COCO AP; YOLOX-L 50.0 % AP at 68.9 fps on a V100. The notebook's model. |
| 2020 | **DETR** | A transformer predicts a *set* of boxes matched one-to-one to the objects, so no anchors and no NMS. |

The arc for one slide: **features were designed by hand until 2012; since then they are learned,
and the remaining hand-made parts (proposals, anchors, NMS) are being removed one by one.**

### A2. What a detector hands over

Per frame, a list of detections, each:

- a **box** $(x_1, y_1, x_2, y_2)$ in pixels,
- a **class** (car, truck, pedestrian, …),
- a **score** in $[0, 1]$: for YOLOX, objectness × class probability.

No identity, no memory of the last frame, no distance. Distance comes from geometry (S4: the box's
bottom edge row $v$ gives $d = f h / v$ on flat ground; the same formula is eq. (1) of Mobileye's
US 9,223,013), identity and memory from the tracker (Part B).

**IoU** (intersection over union) of two boxes $A$, $B$:

$$\mathrm{IoU}(A,B) = \frac{|A \cap B|}{|A \cup B|} \in [0, 1].$$

**Non-maximum suppression (NMS)**, greedy, per class: sort detections by score; keep the best;
drop every remaining one whose IoU with it exceeds a threshold (0.45 in the probe); repeat on what
is left. It removes the many overlapping boxes a dense detector fires around one object. DETR-style
detectors do without it.

**mAP in one paragraph.** For one class, a detection is a true positive if it overlaps an
unmatched ground-truth box with IoU ≥ $t$, otherwise a false positive. Sweeping the score
threshold traces a precision–recall curve; **AP** is the area under its (interpolated) curve;
**mAP** averages AP over classes. PASCAL VOC used $t = 0.5$. COCO's "AP" also averages over ten
thresholds $t = 0.50, 0.55, \dots, 0.95$ with 101 recall points (`cocoeval.py`: `iouThrs`
`[.5:.05:.95]`, `recThrs` `[0:.01:1]`), so it rewards tight boxes; "AP50" is the VOC-style number.

### A3. Why scores flicker and detections drop out

- **No memory.** Each frame is scored independently; a few pixels of change, motion blur, a
  partial occlusion or a headlight flare move the score, and a fixed threshold turns a score of
  0.31 → 0.29 into a missed detection.
- **Small objects are few pixels.** A car 1.8 m wide at 80 m with $f = 1000$ px is
  $1000 \cdot 1.8/80 = 22.5$ px wide. YOLOX-Nano letterboxes a 1280-px frame to 416 px, a factor
  0.325: the car is **7.3 px** at the network input, under one cell of the finest (stride-8) grid.
  At 20 m it is 90 px, 29 px at the input.
- **Out of distribution.** Classes and views rare in training get low, unstable scores. In the
  probe the trailer rear scored 0.28 as `truck` and the same box 0.14 as `bus`.
- **False positives.** The probe's YOLOX-s fired a `kite` at 0.24 on a sky artifact. Lowering
  the threshold to keep far cars admits more of these: precision against recall, per frame.
- **Scores are not calibrated probabilities.** 0.5 does not mean "right half the time".

The fix is not a better threshold but **time**: Mobileye's 2004 pedestrian paper argued that
single-frame classification cannot reach system-level performance and that decisions must be
pooled over many frames. That pooling is tracking.

### A4. What production front cameras do today

- Mobileye's EyeQ SoCs carry Mobileye's own vision accelerators and "a full suite of hardware
  accelerated algorithms and applications" (EyeQ page). The perception runs on the chip as
  delivered; the car maker integrates the outputs.
- **EyeQ6 Lite** (launched 17 Apr 2024): "an 8-megapixel camera and 120-degree lateral field of
  vision, a 20-degree increase over the camera available with the EyeQ4M"; "4.5 times more
  computing power than the EyeQ4M"; "set to be installed in 46 million vehicles over the next few
  years". Mobileye describes it as using "only computer vision and on-board software".
- Earlier generations used "1.7-megapixel cameras" with "52-degree" fields of view; the newer
  systems use neural-network semantic segmentation that "automatically labels objects in an
  image" (Mobileye blog, 23 Nov 2022).
- Mobileye's milestone page: "Over 200 million Mobileye EyeQ SoCs shipped" (2025).
- Not found in a primary source, so not claimed: the network architecture inside EyeQ, the
  detection rate of any production camera, or which car makers run their own networks on the
  chip. For Tesla's in-house hardware see `research_notes/Autonomy/sensor-maps.md`.

---

## Part B — Tracking (deck section 8, hands-on steps 2–4)

### B1. The alpha-beta filter (lead-in, `DiscreteComponents.AlphaBetaFilter`)

Predict with constant rate, correct with fixed gains:

$$\hat d^- = \hat d + T \hat{\dot d}, \qquad \nu = z - \hat d^-,$$
$$\hat d \leftarrow \hat d^- + \alpha\,\nu, \qquad \hat{\dot d} \leftarrow \hat{\dot d} + \frac{\beta}{T}\,\nu .$$

$\alpha \in (0,1)$ trades smoothing against lag; $\beta$ sets how fast the rate follows.
This is exactly the Kalman filter below **after it has converged**: for the discrete
white-noise-acceleration model and one position sensor, the Kalman gain settles at
$K = [\alpha,\ \beta/T]^\top$, with (Kalata 1984)

$$\Lambda = \frac{\sigma_a T^2}{\sigma_r}, \quad
\alpha = -\frac{\Lambda^2 + 8\Lambda - (\Lambda+4)\sqrt{\Lambda^2 + 8\Lambda}}{8}, \quad
\beta = \frac{\Lambda^2 + 4\Lambda - \Lambda\sqrt{\Lambda^2 + 8\Lambda}}{4},$$

and, eliminating $\Lambda$, $\beta = 2(2-\alpha) - 4\sqrt{1-\alpha}$, which is the default `beta` in
`AlphaBetaFilter`. $\Lambda$, the *tracking index*, is maneuver uncertainty over sensor
uncertainty: the only number the steady-state gains depend on.

Checked numerically ($T = 0.05$ s, $\sigma_r = 0.4$ m; Riccati iterated to convergence):

| $\sigma_a$ [m/s²] | $\Lambda$ | $\alpha$ (formula = KF) | $\beta$ (formula = KF = `AlphaBetaFilter` rule) |
|---|---|---|---|
| 0.5 | 0.00313 | 0.0760 | 0.00300 |
| 1.0 | 0.00625 | 0.1058 | 0.00591 |
| 3.0 | 0.01875 | 0.1760 | 0.01702 |

**One-liner for the slide:** an alpha-beta filter is a Kalman filter that stopped adapting. It
cannot weight two sensors by their changing accuracy, cannot skip a missing sample correctly
and cannot tell you how sure it is. The Kalman filter can, because it keeps $P$.

### B2. The 2-state constant-velocity model

State and transition over one filter tick $T$:

$$x = \begin{bmatrix} d \\ \dot d \end{bmatrix}, \qquad
x_{k+1} = F x_k + w_k, \qquad F = \begin{bmatrix} 1 & T \\ 0 & 1 \end{bmatrix}.$$

The relative acceleration $\ddot d$ (lead car braking, ego car accelerating) is the unknown
input, modeled as noise. Two standard choices (Bar-Shalom et al., ch. 6):

**Discrete white-noise acceleration (DWNA)**: acceleration constant over each tick, independent
between ticks, variance $\sigma_a^2$:

$$Q_{\text{DWNA}} = \sigma_a^2 \begin{bmatrix} T^4/4 & T^3/2 \\ T^3/2 & T^2 \end{bmatrix}.$$

**Continuous white-noise acceleration (CWNA)**: white acceleration with power spectral density
$q$, integrated over the tick:

$$Q_{\text{CWNA}} = q \begin{bmatrix} T^3/3 & T^2/2 \\ T^2/2 & T \end{bmatrix}.$$

**The probe and the hands-on skeleton use CWNA** (`q*Ts^3/3`, `q*Ts^2/2`, `q*Ts`). Its
advantage here: the noise added over 0.05 s is the same whether the filter ticks at 100 Hz or
20 Hz, so $q$ does not have to be retuned when the filter clock changes. DWNA is the model behind
Kalata's closed form. Use one name on the slides and keep it; this note uses CWNA from here on.
A first choice for $q$: $\sqrt{q \cdot 1\,\text{s}}$ is the rate change the filter expects in one
second without being told, so $q = 1$ m²/s³ means "about 1 m/s per second", gentle braking.

**Measurement models**, all scalar, all linear in $x$:

| Sensor | $z$ | $H$ | $R$ |
|---|---|---|---|
| radar range | $d + n_r$ | $[1\ \ 0]$ | $\sigma_r^2$ |
| radar range rate | $\dot d + n_v$ | $[0\ \ 1]$ | $\sigma_v^2$ |
| camera range | $d_c = f h / v$ | $[1\ \ 0]$ | $R_c(d) = \left(\dfrac{\sigma_{px}\, d^2}{f h}\right)^2$ |
| lidar range (extension) | $d + n_\ell$ | $[1\ \ 0]$ | $\sigma_\ell^2$ |

The camera row comes from $v = f h / d$: $\partial d / \partial v = -f h / v^2 = -d^2/(f h)$, so a
pixel error $\sigma_{px}$ maps to $\sigma_d = \sigma_{px} d^2/(f h)$. Evaluate $R_c$ at the
**predicted** gap, not at the measured one: using the measurement makes long readings look less
reliable than short ones and biases the estimate short. Inverting the noisy $v$ also biases
$d_c$ long by about $d\,(\sigma_{px} d/(f h))^2$ (second-order term), 0.04 m at 40 m and 0.36 m
at 80 m in the worked scenario: small against $\sigma_d$ (1.3 m, 5.3 m), so the linear model is
kept. Measuring $v$ directly with a nonlinear $h(x) = f h/d$ is the EKF route (B9).

### B3. Predict and update, written as the students code them

**Predict** (every filter tick; $P \leftarrow F P F^\top + Q$ expanded):

$$
\begin{aligned}
\hat d^- &= \hat d + T\,\hat{\dot d}, & \hat{\dot d}^- &= \hat{\dot d}, \\
p_{11}^- &= p_{11} + 2T p_{12} + T^2 p_{22} + q T^3/3, \\
p_{12}^- &= p_{12} + T p_{22} + q T^2/2, \\
p_{22}^- &= p_{22} + q T .
\end{aligned}
$$

**Range update** ($H = [1\ 0]$: radar range, camera, lidar), with valid flag $s \in \{0,1\}$:

$$
\begin{aligned}
\nu &= z - \hat d, & S &= p_{11} + R, \\
k_1 &= s\, p_{11}/S, & k_2 &= s\, p_{12}/S, \\
\hat d &\leftarrow \hat d + k_1 \nu, & \hat{\dot d} &\leftarrow \hat{\dot d} + k_2 \nu, \\
p_{11} &\leftarrow (1-k_1)\, p_{11}, & p_{12} &\leftarrow (1-k_1)\, p_{12}, \\
p_{22} &\leftarrow p_{22} - k_2\, p_{12}\ \ (\text{old } p_{12}).
\end{aligned}
$$

**Range-rate update** ($H = [0\ 1]$):

$$
\begin{aligned}
\nu &= z - \hat{\dot d}, & S &= p_{22} + R, \\
g_1 &= s\, p_{12}/S, & g_2 &= s\, p_{22}/S, \\
\hat d &\leftarrow \hat d + g_1 \nu, & \hat{\dot d} &\leftarrow \hat{\dot d} + g_2 \nu, \\
p_{11} &\leftarrow p_{11} - g_1\, p_{12}\ \ (\text{old } p_{12}), & p_{12} &\leftarrow (1-g_2)\, p_{12}, \\
p_{22} &\leftarrow (1-g_2)\, p_{22}.
\end{aligned}
$$

These are $K = P H^\top / S$ and $P \leftarrow P - K H P$ written out (check: for $H = [1\ 0]$,
$HP = [p_{11}\ p_{12}]$, so $KHP = \frac{1}{S}\begin{bmatrix} p_{11}^2 & p_{11}p_{12} \\ p_{11}p_{12} & p_{12}^2\end{bmatrix}$,
and $p_{22} - p_{12}^2/S = p_{22} - k_2 p_{12}$). In Dyad each line is a new clocked variable
(`xp1`, `pa11`, …), so "old $p_{12}$" is simply the variable from the previous line; there is no
in-place overwrite to get wrong. With $s = 0$ both gains vanish and state and $P$ pass through
unchanged: that is the whole gating mechanism.

The order inside a tick is predict, then updates in any fixed order (the probe: radar range,
then camera).

**Why sequential scalar updates equal the joint update.** If the noises of the measurements taken
at one tick are independent ($R$ diagonal), the likelihood factors,
$p(z_1, z_2 \mid x) = p(z_1 \mid x)\, p(z_2 \mid x)$, so Bayes' rule can absorb them one at a time.
In information form the posterior is

$$P^{-1}_{\text{post}} = P^{-1} + \sum_i H_i^\top R_i^{-1} H_i,$$

a sum whose order does not matter, and the mean follows the same way. For linear $H$ the result
is exact, not an approximation; numerically, a joint 3-measurement update and three sequential
scalar ones agree to $4 \times 10^{-15}$ (worked check, $d = 40$ m). It stops being exact when the
noises are correlated (decorrelate first) and, slightly, when $R$ or $h$ depends on the state,
as the camera's $R_c(\hat d)$ does, because the second update sees the first one's estimate.

### B4. Worked scenario and checkpoint numbers

**Parameters.**

| | Value | Basis |
|---|---|---|
| radar $\sigma_r$ | 0.4 m | ARS 408-21 datasheet: distance accuracy "±0.40 m far range, ±0.10 m near range", point targets, no tracking. Treated as 1σ (assumption; the sheet does not say). |
| radar $\sigma_v$ | 0.1 m/s | Same sheet: velocity accuracy "±0.1 km/h" = 0.028 m/s for point targets. A car is an extended target whose strongest reflection wanders; rounded up to 0.1 m/s (assumption). |
| radar rate | 20 Hz | the plan's probe; ARS 408 cycle "app. 72 ms" (≈14 Hz) |
| camera $f$ | 1000 px | probe value. Cross-check: an 8 MP, 120° camera (EyeQ6L class) with 3840 px across has $f = 1920/\tan 60° = 1108$ px; the sensor width is an assumption. |
| camera $h$ | 1.2 m | windshield camera height, assumption (probe value) |
| camera $\sigma_{px}$ | 1 px | assumption (probe value); real bottom-edge errors include pitch and horizon errors (US 9,223,013) |
| camera rate | 30 Hz | probe |
| filter tick $T$ | 0.01 s | probe |
| $q$ | 1 m²/s³ | probe |

**Camera range noise against range**, $\sigma_d = d^2/(f h) = d^2/1200$ m:

| $d$ [m] | 10 | 20 | 40 | 60 | 80 |
|---|---|---|---|---|---|
| $\sigma_d$ [m] | 0.083 | 0.333 | 1.333 | 3.000 | 5.333 |
| $R_c$ [m²] | 0.0069 | 0.111 | 1.78 | 9.00 | 28.4 |

Per sample, camera and radar are equally good where $d^2/1200 = 0.4$:
$d^\ast = \sqrt{0.4 \cdot 1200} = 21.9$ m. Counting rates (30 Hz camera, 20 Hz radar), the
information per second is equal where $30/R_c = 20/\sigma_r^2$, $R_c = 0.24$ m², $\sigma_d = 0.49$ m,
**$d^\ast \approx 24$ m**. Inside it the camera leads, beyond it the radar.

**(a) Radar range only, single rate (step 2; also the alpha-beta link).** $T = 0.05$ s, CWNA
$q = 1$, iterate predict + range update to convergence:

- prior $p_{11}^- = 0.0427$ m², $p_{12}^- = 0.1007$, $p_{22}^- = 0.449$
- $k_1 = 0.0427/(0.0427 + 0.16) = 0.211$; $k_2 = 0.1007/0.2027 = 0.497$ s⁻¹, so $\alpha = 0.211$,
  $\beta = k_2 T = 0.0248$ (the DWNA rule $2(2-\alpha) - 4\sqrt{1-\alpha}$ would give 0.0249:
  for these numbers CWNA and DWNA gains nearly coincide)
- posterior $\sigma_d = \sqrt{(1-0.211)\cdot 0.0427} = 0.184$ m, $\sigma_{\dot d} = 0.63$ m/s

**Checkpoint 2:** filtered gap error ≈ 0.18–0.19 m against 0.40 m raw, a factor about 2. The
measured RMS will match only if the scripted lead car's acceleration is consistent with $q$;
harder braking than $q$ assumes shows as lag and a larger RMS.

Sensitivity of the same case to $q$: $q = 0.1 \to k_1 = 0.12$, $\sigma_d = 0.14$ m;
$q = 10 \to k_1 = 0.34$, $\sigma_d = 0.23$ m. Larger $q$, larger gain, noisier but faster.

**(b) Radar range + camera, multirate (step 3).** Filter at 100 Hz; radar fresh on ticks 0 and 5
of each 10-tick period, camera on ticks 0, 4, 7 (30 Hz samples taken at the next filter tick).
The filter settles to a periodic steady state; numbers below are from it. Arithmetic shown for
one radar tick (5) and one camera tick (4):

| $d$ [m] | camera tick: prior $p_{11}$ → gain $l_1 = p_{11}/(p_{11}+R_c)$ | radar tick: prior $p_{11}$ → gain $k_1 = p_{11}/(p_{11}+0.16)$ | mean $\sigma_d$ fused | radar alone | camera alone |
|---|---|---|---|---|---|
| 10 | 0.0033/(0.0033+0.0069) = **0.32** | 0.0025/0.1625 = **0.016** | 0.050 m | 0.193 m | 0.050 m |
| 20 | 0.0180/(0.0180+0.111) = **0.14** | 0.0165/0.1765 = **0.094** | 0.125 m | 0.193 m | 0.144 m |
| 40 | 0.0372/(0.0372+1.78) = **0.020** | 0.0383/0.1983 = **0.19** | 0.184 m | 0.193 m | 0.41 m |
| 80 | 0.0405/(0.0405+28.4) = **0.0014** | 0.0424/0.2024 = **0.21** | 0.192 m | 0.193 m | 1.16 m |

("Mean $\sigma_d$" is $\sqrt{\overline{p_{11}}}$ over the period; "radar alone" and "camera alone"
rerun the same filter with the other sensor's flag at 0.)

**Checkpoint 3:** the camera gain falls by more than two orders of magnitude from 10 m to 80 m
while the radar gain rises from 0.016 to 0.21; they cross near 20–25 m. RMS improves clearly at
10–20 m and not at all beyond 40 m. **This is fusion by gain:** nobody wrote "trust the radar far
away"; it falls out of $R_c \propto d^4$.

**(c) Adding radar range rate.** With $\sigma_v = 0.1$ m/s at 20 Hz the rate measurement pins
$\dot d$ ($g_2 \approx 0.85$) and, through $p_{12}$, the gap too: radar alone gives
$\sigma_d \approx 0.049$ m at every range, and the camera gain drops to 0.055 at 10 m, 0.012 at
20 m, 0.001 at 40 m. The camera then matters only inside ~10 m. **Consequence for the build:**
do step 3 with radar range only, so the gain shift is visible, and add range rate afterward as
"what a direct speed measurement buys" (σ_d 0.19 → 0.05 m, σ of $\dot d$ 0.65 → 0.17 m/s).

**(d) Camera dropout (step 4).** Camera flag at 0, radar range only: $\sigma_d$ goes from the
fused value to the radar-alone column, 0.125 → 0.193 m at 20 m ($p_{11}$ 0.016 → 0.037 m²,
×2.4), 0.050 → 0.193 m at 10 m (×15 in $p_{11}$), and stays at 0.19 m at 40 m and beyond.
**Checkpoint 4 is only visible if the dropout window falls at short range** (under ~25 m). The
probe's modest rise (mean $p_{11}$ 0.045 → 0.052) fits this.

**(e) Full outage, both sensors off** (predict only, from the range + rate steady state at 40 m,
$\sigma_d = 0.048$ m, $\sigma_{\dot d} = 0.22$ m/s, $p_{12} = 0.0014$):

$$p_{11}(t) = p_{11} + 2t\,p_{12} + t^2 p_{22} + q t^3/3$$

| outage | 0.5 s | 1 s | 2 s | 3 s |
|---|---|---|---|---|
| $\sigma_d$ [m] | 0.24 | 0.62 | 1.69 | 3.07 |
| $\sigma_{\dot d}$ [m/s] | 0.74 | 1.02 | 1.43 | 1.75 |

Check at 1 s: $0.0023 + 2(0.0014) + 0.048 + 1/3 = 0.387$ m², $\sqrt{\ } = 0.62$ m. The $t^3$ term
dominates after about half a second: an unseen car's position uncertainty grows with the cube of
time because its speed uncertainty keeps growing.

### B5. Missing measurements and confidence

- A missing sample is handled by **not updating**: the gain is multiplied by $s = 0$, the
  prediction runs, $P$ grows by $Q$ each tick. Nothing is invented.
- The result is a sawtooth: $p_{11}$ climbs between samples and drops at each update; in a
  dropout the teeth stop and $p_{11}$ climbs along the curve of B4(e).
- **$\sqrt{p_{11}}$ is a confidence signal for free.** A downstream function can compare it with
  what it needs: ACC can tolerate 1 m of gap uncertainty, AEB at 2 s time-to-collision much
  less. L9's degradation rule ("if $\sqrt{p_{11}}$ exceeds X for longer than Y, hand back to the
  driver") is this comparison.
- Caveat for that rule: in the linear filter **$P$ does not depend on the measured values**, only
  on which flags were 1 (and, weakly, on $\hat d$ through $R_c$). A sensor delivering confident garbage keeps $P$ small. $P$ says "how
  sure the model is", not "how right it is"; catching a lying sensor needs the innovation test of
  B7.

### B6. Multirate sensors and out-of-sequence measurements

Each sensor updates when its sample is fresh, so different rates need nothing beyond the valid
flags: the filter ticks at the fastest rate it needs and predicts in between. Real sensors also
have **latency**: a camera frame may be processed 50–100 ms after exposure (order of magnitude,
not a sourced figure), and by then a newer radar sample has been fused. Such an
**out-of-sequence measurement** must not be applied as if it were current. The options: drop it;
buffer recent states and re-run the filter from the measurement's timestamp (simple, costs
memory and compute); or update directly with the delayed measurement using the exact
retrodiction equations (Bar-Shalom 2002). In the hands-on each sample reaches the filter within
one 10 ms tick, and the delay is ignored. This is why every sensor block outputs its sample time.

### B7. Filter consistency (for the tuning notebook)

A filter is **consistent** if its errors are as large as $P$ says, no larger and no smaller
(Bar-Shalom et al., ch. 5). Two tests:

- **NEES** (needs ground truth, which the simulation has):
  $\epsilon_k = (x_k - \hat x_k)^\top P_k^{-1} (x_k - \hat x_k)$; its mean over time should be
  near the state dimension, 2.
- **NIS** (needs no truth, works on the car): for each scalar update
  $\epsilon_\nu = \nu^2 / S$; its mean should be near 1. Averaged over $N$ samples, the 95 %
  band for $\bar\epsilon_\nu$ is about $[0.74, 1.30]$ for $N = 100$ ($\chi^2_N/N$; $[0.65, 1.43]$
  for $N = 50$, $[0.81, 1.21]$ for $N = 200$).
- **Innovations should be white**: their autocorrelation at nonzero lags should be near zero.
  A slowly wandering innovation means the model is missing dynamics ($q$ too small, lag).

Reading the plot: mean NIS ≫ 1, filter overconfident ($q$ or $R$ too small); ≪ 1, filter too
cautious ($R$ too large). Per sensor: a camera NIS that grows with range means $R_c$ is too
small far away. The same $\nu^2/S$ with a threshold (e.g. 6.63 for 1 % on $\chi^2_1$) is the
**validation gate** that rejects an implausible measurement.

### B8. Fusion by gain, stated plainly

The gain is the ratio of what the filter is unsure about to the total uncertainty of the
innovation, $k_1 = p_{11}/(p_{11} + R)$. Each sensor's gain is computed from its own $R$ and the
current $P$, so:

- a sensor much noisier than the current belief gets almost no weight (camera at 80 m: 0.0014);
- a sensor much better than the current belief nearly replaces it (camera at 10 m after the
  radar: 0.32 per sample, at 30 Hz);
- weights move automatically when $R$ changes with range, weather or the detection score, and
  when $P$ grows because another sensor dropped out.

### B9. Beyond the lecture (one line each)

- **EKF / UKF**: nonlinear motion or measurement ($v = f h/d$, radar azimuth) linearized at the
  estimate (EKF) or propagated through sigma points (UKF; Julier & Uhlmann 2004).
- **Data association**: which detection belongs to which track; **GNN** takes the single best
  assignment, **JPDA** weights all feasible ones by probability (Fortmann, Bar-Shalom & Scheffe
  1983). L9's cut-ins.
- **Track management**: create a tentative track on a new detection, confirm after M hits in N
  frames, delete after misses; this is where detection flicker is absorbed.
- **IMM**: several motion models (cruise, brake, turn) run in parallel and mixed by Markov
  switching probabilities (Blom & Bar-Shalom 1988).

---

## Part C — Misconceptions

| Claim | What is true |
|---|---|
| "The Kalman filter averages the sensors." | It weights each measurement against the *current prediction* by $p_{11}/(p_{11}+R)$, sample by sample. With a good prediction even a good sensor gets a small gain (radar at 10 m: 0.016). Weights depend on $P$ and $R$, never on the measured values. |
| "More sensors always help." | Adding an independent, correctly modeled sensor never increases $P$. But $P$ is computed, not measured: a sensor with a bias (camera pitch error, a wrong $h$), an $R$ that is too small, correlated errors, or an unhandled delay makes the *actual* error worse while $P$ shrinks. In B4(c) the camera adds nothing beyond 20 m once range rate is in. |
| "Small $P$ means the estimate is right." | $P$ is the model's belief. Only consistency checks (NIS, NEES) tie it to reality. |
| "The Kalman filter needs Gaussian noise." | It is the best *linear* estimator for any noise with the given means and covariances; Gaussian noise makes it the best estimator of all. |
| "Q is about sensor noise." | $Q$ is about the *target*: how much its motion departs from constant velocity. $R$ is the sensor. |
| "A score of 0.8 means 80 % sure." | Detector scores are not calibrated; they rank detections within a model. |
| "Missed detections need a better detector." | Some always happen. Tracking with gating and M-of-N confirmation is the system-level answer (Shashua et al. 2004). |
| "The alpha-beta filter is a different method." | It is the Kalman filter's steady state for one sensor at one rate. |

## Part D — Figure ideas

1. **Gains against range** (deck §8 and step 3 check). Log-scale y: camera $l_1$ and radar $k_1$
   from table B4(b) over 5–80 m, with the per-sample crossover at 21.9 m and the
   rate-weighted one at 24 m marked; underneath, $\sigma_d$ of camera and radar on the same x-axis.
   One picture carries the thesis.
2. **The covariance sawtooth through a dropout.** Gap error and $\pm 2\sqrt{p_{11}}$ band against
   time, camera off for 3 s at short range: the teeth at 20 and 30 Hz, the band widening during
   the dropout and snapping back after, the error staying inside the band. Second panel: the
   full outage of B4(e), band growing as $t^{3/2}$.
3. **Score flicker to track.** For one object over a YOLOX frame sequence (CARLA later; the CC0
   still gives one frame): per-frame score as dots with the threshold line, missed frames marked;
   below it the track's existence (tentative / confirmed / coasting) and the gap estimate,
   continuous through the misses. Detection is per frame; tracking is over time.

---

## Sources

Fetched and checked unless marked.

**Detection**
- P. Viola, M. Jones, "Rapid object detection using a boosted cascade of simple features",
  CVPR 2001. <https://www.cs.cmu.edu/~efros/courses/LBMV07/Papers/viola-cvpr-01.pdf> (PDF read:
  integral image, AdaBoost, cascade, 15 fps on a 700 MHz Pentium III)
- N. Dalal, B. Triggs, "Histograms of oriented gradients for human detection", CVPR 2005.
  <https://lear.inrialpes.fr/people/triggs/pubs/Dalal-cvpr05.pdf> (PDF read)
- R. Girshick et al., "Rich feature hierarchies…" (R-CNN), 2013. <https://arxiv.org/abs/1311.2524>
- R. Girshick, "Fast R-CNN", ICCV 2015. <https://arxiv.org/abs/1504.08083>
- S. Ren et al., "Faster R-CNN", 2015. <https://arxiv.org/abs/1506.01497>
- J. Redmon et al., "You Only Look Once", 2015. <https://arxiv.org/abs/1506.02640>
- W. Liu et al., "SSD: Single Shot MultiBox Detector", ECCV 2016. <https://arxiv.org/abs/1512.02325>
- N. Carion et al., "End-to-End Object Detection with Transformers" (DETR), 2020.
  <https://arxiv.org/abs/2005.12872>
- Z. Ge et al., "YOLOX: Exceeding YOLO Series in 2021". <https://arxiv.org/abs/2107.08430>
- COCO evaluation code, `cocoeval.py` (IoU and recall thresholds).
  <https://github.com/cocodataset/cocoapi/blob/master/PythonAPI/pycocotools/cocoeval.py>
  (the cocodataset.org evaluation page renders by script and could not be read)

**Mobileye and sensors**
- A. Shashua, Y. Gdalyahu, G. Hayun, "Pedestrian detection for driving assistance systems:
  single-frame classification and system level performance", IEEE IV 2004,
  doi:10.1109/IVS.2004.1336346. <https://www.cvlibs.net/projects/autonomous_vision_survey/literature/Shashua2004IV.pdf>
  (PDF read)
- G. P. Stein et al., US 9,223,013 B2, "Estimating distance to an object using a sequence of
  images recorded by a monocular camera", assignee Mobileye (eq. (1), $Z = fH/y$; error sources).
  <https://patentimages.storage.googleapis.com/0f/d9/0b/201d4b9945c23e/US9223013.pdf> (PDF read)
- G. P. Stein, O. Mano, A. Shashua, "Vision-based ACC with a single camera: bounds on range and
  range rate accuracy", IEEE IV 2003, doi:10.1109/IVS.2003.1212895. **Not read** (paywalled);
  listed because it is the original analysis of the $d^2$ error. No number in this note comes
  from it.
- Mobileye, "The Evolution of EyeQ". <https://www.mobileye.com/eyeq-chip/>
- Mobileye, "Mobileye EyeQ6 Lite Launches to Speed ADAS Upgrades Worldwide", 17 Apr 2024.
  <https://www.mobileye.com/news/mobileye-eyeq6-lite-launches-to-speed-adas-upgrades-worldwide/>
- Mobileye blog, "Enhanced computer vision driver assistance", 23 Nov 2022.
  <https://www.mobileye.com/blog/enhanced-computer-vision-driver-assistance/>
- Mobileye, About (milestones). <https://www.mobileye.com/about/>
- Continental ARS 408-21 data sheet (AutonomouStuff white-label copy).
  <https://platformselect.autonomoustuff.com/wp-content/uploads/2020/08/ARS-408-21-whitelabel.pdf>
  (PDF read: ±0.40 m / ±0.10 m distance, ±0.1 km/h velocity, ~72 ms cycle)

**Estimation and tracking**
- R. E. Kalman, "A New Approach to Linear Filtering and Prediction Problems", *J. Basic Eng.*
  82(1):35–45, 1960, doi:10.1115/1.3662552. DOI resolves to the ASME page; page returned 403,
  bibliographic data only.
- Y. Bar-Shalom, X. R. Li, T. Kirubarajan, *Estimation with Applications to Tracking and
  Navigation*, Wiley, 2001, ISBN 978-0-471-41655-5. Bibliographic data from library and
  publisher listings found by search; dblp and Wiley pages refused automated fetches; **chapter numbers cited here (ch. 5
  consistency, ch. 6 CWNA/DWNA and alpha-beta, ch. 11 IMM) are from memory, not checked against
  the book.**
- S. Thrun, W. Burgard, D. Fox, *Probabilistic Robotics*, MIT Press, 2005, ISBN 978-0-262-20162-9.
  <https://robots.stanford.edu/probabilistic-robotics/> (Bayes filter and Kalman filter
  derivation; book not re-read for this note)
- P. R. Kalata, "The tracking index: a generalized parameter for α-β and α-β-γ target trackers",
  *IEEE TAES* AES-20(2):174–182, 1984, doi:10.1109/TAES.1984.310438.
  <https://researchdiscovery.drexel.edu/esploro/outputs/journalArticle/The-Tracking-Index-A-Generalized-Parameter/991019173672304721>
  (abstract only; the closed-form $\alpha(\Lambda)$, $\beta(\Lambda)$ above were verified
  numerically against the Riccati iteration, not read from the paper)
- Y. Bar-Shalom, "Update with out-of-sequence measurements in tracking: exact solution",
  *IEEE TAES* 38(3):769–777, 2002, doi:10.1109/TAES.2002.1039398. Bibliographic record only.
- S. J. Julier, J. K. Uhlmann, "Unscented filtering and nonlinear estimation", *Proc. IEEE*
  92(3):401–422, 2004, doi:10.1109/JPROC.2003.823141. Bibliographic record only.
- T. E. Fortmann, Y. Bar-Shalom, M. Scheffe, "Sonar tracking of multiple targets using joint
  probabilistic data association", *IEEE J. Oceanic Eng.* 8(3):173–184, 1983,
  doi:10.1109/JOE.1983.1145560. Bibliographic record only.
- H. A. P. Blom, Y. Bar-Shalom, "The interacting multiple model algorithm for systems with
  Markovian switching coefficients", *IEEE TAC* 33(8):780–783, 1988, doi:10.1109/9.1299.
  Bibliographic record only.

**Local**
- `DiscreteComponents` `filters.dyad:298-330` (`AlphaBetaFilter`, default
  `beta = 2*(2-alpha) - 4*sqrt(1-alpha)`), installed package.
- Worked numbers: a ~100-line Python script iterating the scalar equations of B3 (session
  scratchpad, not kept). Sequential-vs-joint check, Kalata check and all tables in B4 come from it.
