# Lecture 7 theory: radar, lidar, ultrasonic and infrared

Theory notes for deck sections 3–5 (`docs/lecture-07-plan.md`). They also set the parameters of the
Dyad `RadarSensor` and `LidarSensor` blocks (`docs/research_notes/lecture-07-dyad-feasibility.md` §6).
The corrections to the old deck 5 slides are in `docs/research_notes/Active safety/pptx-audit.md`
and are not repeated here. Two of its numbers are corrected below (§8). Production sensor suites and
lidar prices are in `docs/research_notes/Autonomy/sensor-maps.md`.

Source tags such as [TI-1] point to §9. Every number below either cites a source or is computed
here from a formula, and the computed ones say so.

---

## 1. Radar: what it measures and how

### 1.1 Time of flight

A radar measures range from the round-trip delay τ:

    R = c·τ / 2

At 100 m, τ = 667 ns. Range needs timing at the nanosecond level, which is why automotive radars
do not time pulses directly. FMCW (§1.3) turns the delay into a frequency. [TI-1]

### 1.2 Doppler: two-way

A reflected wave is shifted twice, once on the way out and once on the way back:

    f_d = 2·v_r·f0 / c = 2·v_r / λ        (v_r = radial closing speed)

Worked numbers (computed with c = 299 792 458 m/s):

| f0 | λ | f_d per m/s | f_d per km/h |
|---|---|---|---|
| 24.125 GHz (old) | 12.4 mm | 161 Hz | 44.7 Hz |
| 76.5 GHz | 3.92 mm | 510 Hz | 141.8 Hz |
| 77 GHz | 3.89 mm | 514 Hz | 142.7 Hz |

Slide example: the ego car is at 30 m/s and the lead car at 20 m/s, so v_r = 10 m/s. At 77 GHz,
f_d = 2·10·77×10⁹ / 3×10⁸ ≈ **5.1 kHz**, a tiny shift on a 77 GHz carrier (about 7 parts in
10⁸). The radar measures it because the receiver mixes the echo with its own transmit signal.
[TI-1]

Only the **radial** component is measured. A car crossing perpendicular to the beam has
v_r ≈ 0 even at 50 km/h.

### 1.3 FMCW: chirps and the beat frequency

The transmitter sends a **chirp**: the frequency ramps linearly from f0 by a bandwidth B over a
time T_c, with slope S = B/T_c. The echo is the same chirp delayed by τ. Mixing the transmitted
and received signals gives a tone at the **beat (IF) frequency**:

    f_b = S·τ = 2·S·R / c      →      R = c·f_b / (2S)

Each target gives one tone, so an FFT over one chirp (the **range FFT**) gives a peak per target.
[TI-1], [TI-2]

Worked example, from TI's long-range configuration [TI-2, Table 1]:
- S = 10 MHz/µs, B = 300 MHz.
- A target at 100 m has τ = 667 ns, so f_b = 10 MHz/µs × 0.667 µs = **6.67 MHz** (computed).
- The maximum IF bandwidth of 15 MHz sets the maximum unambiguous range of **225 m**.

### 1.4 Range resolution

Two targets are separated if their beat tones differ by at least one FFT bin, 1/T_c. That gives:

    ΔR = c / (2B)

| B | ΔR (computed) | Where it is used |
|---|---|---|
| 300 MHz | 0.50 m | TI LRR example [TI-2] |
| 1 GHz | 0.15 m | — |
| 4 GHz (77–81 GHz band) | 3.75 cm | TI [TI-1] |

Resolution depends only on the bandwidth. This is why short-range radars moved to the wide 77–81
GHz band. **Resolution is not accuracy:** a single isolated target is located far better than ΔR
(compare ARS 408: resolution 1.79 m, accuracy ±0.40 m, far range [CONTI-408]).

### 1.5 Velocity from a chirp sequence

A frame is N chirps, repeated every T_c. A target moving at v_r changes its range by v_r·T_c
between chirps. The beat frequency hardly moves, but the phase of the range-FFT peak shifts by:

    Δφ = 4π·v_r·T_c / λ

A second FFT across the N chirps (the **Doppler FFT**) turns this phase progression into velocity.
[TI-1], [TI-2]

    v_max = λ / (4·T_c)          (unambiguous, ±)
    Δv   = λ / (2·N·T_c) = λ / (2·T_f)

Worked numbers, TI LRR example [TI-2, Table 1]: 77 GHz, chirp repetition 30 + 8 = 38 µs, 256
chirps, frame 9.73 ms. This gives v_max = 25.6 m/s = **92 km/h**, which matches TI's table, and a
computed Δv = **0.20 m/s**.

So a 92 km/h unambiguous limit is a real design constraint. Higher speeds alias; production radars
resolve them with multiple chirp configurations [TI-2, note 1].

### 1.6 The range–Doppler map

The data are arranged as a 2D array, with fast time (samples in a chirp) against slow time
(chirps). A 2D FFT turns it into a **range–Doppler map**: a picture whose axes are range and
radial velocity, with a bright cell for each target. Two cars at the same range but different
speeds sit in different cells. This is how radar separates targets that it cannot separate in
range alone. Detection (CFAR thresholding) runs on this map. [TI-1], [Patole]

### 1.7 Angle: antenna arrays and MIMO

The receive antennas are spaced d apart. A target at angle θ arrives with a phase step between
neighboring antennas:

    Δφ = 2π·d·sin θ / λ

A third FFT across the antennas gives the angle. With d = λ/2 and N antennas, the resolution at
boresight is about [TI-1], [TI-3]:

    θ_res ≈ 2/N rad

TI's numbers: 4 RX gives about 30°, 8 RX about 15° [TI-3].

**MIMO.** N_TX transmitters fire in turn (TDM) or with orthogonal codes. Each TX–RX pair acts as
one element of a **virtual array** of N_TX × N_RX elements [TI-3]. Computed examples:
- 3 TX × 4 RX = 12 virtual elements, θ_res ≈ 9.5°.
- A 192-element imaging radar (illustrative, 12 × 16) reaches about 0.6°.
- Continental ARS 408 uses 2 TX/6 RX per beam (far and near) with digital beam forming
  [CONTI-408].

### 1.8 Band: 76–81 GHz, and why 24 GHz is gone

- **Current bands:** 76–77 GHz (long-range, ACC) and 77–81 GHz (short and corner range, wide
  bandwidth). Bosch lists both bands for its front and corner radars [BOSCH-R]. Continental's
  ARS 408, ARS 540 and SRR52x use 76–77 GHz [CONTI-408], [CONTI-540], [CONTI-SRR].
- **24 GHz (EU):** Decision 2005/50/EC, as amended by Implementing Decision 2011/485/EU, set
  "reference dates" after which the 24 GHz ultra-wideband short-range radar band closes to new
  vehicles:
  - 30 June 2013 for 21.65–24.25 GHz.
  - 1 January 2018 for 24.25–26.65 GHz. This date is extended by 4 years for vehicles whose
    type approval was granted before 1 January 2018.

  The recitals name 79 GHz as the long-term band. [EU-24]
- **Unverified:** narrowband 24 GHz ISM radars (24.05–24.25 GHz, for example older blind-spot
  units) fall under different rules. Their current EU status was not checked here.

Why 77 GHz wins:
- λ is 3× shorter than at 24 GHz, so the same angular resolution needs an antenna 3× smaller.
- 4 GHz of bandwidth is available, which gives 3.75 cm range resolution.
- The Doppler shift per m/s is 3× larger.

### 1.9 What radar is bad at

- **Lateral (cross-range) resolution.** Cross-range cell ≈ R·θ_res (computed):
  - At 100 m, 1° is 1.75 m and 4° is 7 m. That is two lanes.
  - ARS 408 near range: azimuth *resolution* 3.2° at boresight, but azimuth *accuracy* for a
    single target ±0.3° [CONTI-408]. Far range prints "31.6°" for resolution. That cannot be
    right inside a ±9° FOV; it is probably 1.6° with a stray digit (**unverified**).

  Radar locates one target well but separates two targets at the same range and speed poorly.
- **Stationary objects.** A stationary object's radial velocity equals minus the ego speed, the
  same as for every bridge, gantry, manhole cover and parked car. Classic radars also had no
  elevation measurement, so they could not tell an overhead sign from a stopped car under it. ACC
  therefore usually discarded stationary returns that had never been seen moving.

  ISO 15622:2018 §6.2.2 allows this: "Generally, it is not a requirement that an ACC system is
  designed to respond to the presence of stationary or slow moving targets." The owner's manual
  must say so, and FSRA systems "will … attempt to stop behind an already tracked and stopping
  vehicle" [ISO-15622].

  Bosch now advertises detecting the end of traffic jams in tunnels and "obstacles under traffic
  sign gantries" [BOSCH-R]. Elevation (4D) is what makes this possible.
- **Ghost targets (multipath).** At mm wavelengths many surfaces (guardrails, tunnel walls, the
  road) act as mirrors. The echo then also arrives by an indirect path, which creates a phantom
  target at the wrong angle or range. Kraus et al. call these ghosts "a major source for potential
  false positive detections" [KRAUS].
- **Range falls off steeply.** The received power ∝ σ/R⁴ (radar equation, point target) [MITLL].
  Doubling the range costs 12 dB, so the maximum range scales as σ^(1/4). A pedestrian's small
  radar cross section σ shortens the range far more than a truck's large one.
- **Little class information.** A detection is a point with range, speed and angle, plus a radar
  cross section. "What is it" comes from tracking and micro-Doppler, or from the camera.

### 1.10 4D imaging radar

Large MIMO arrays add a vertical aperture, so each detection carries **range, Doppler, azimuth
and elevation**. Examples:
- Continental's ARS 540 measures "four dimensions (range, Doppler, azimuth, elevation)"
  directly, with ±0.1° accuracy in azimuth and elevation [CONTI-540]. Its first vehicle
  integration was the BMW iX (Continental BMW iX page, now offline; secondary: eeNews 2020,
  unverified).
- Bosch's premium radar outputs a "4D point cloud" of up to 1,024 locations per cycle
  [BOSCH-OHW].

Elevation is what lets radar keep a stopped car and drop a bridge.

### 1.11 Roles on the car

| Role | Typical unit | Range | FOV | Cycle |
|---|---|---|---|---|
| Front long-range (ACC, AEB) | Continental ARS 540 | 300 m | ±60° | 60 ms |
| Front long-range (ACC, AEB) | Bosch front radar | up to 300 m detection | — | — |
| Corner short-range (blind spot, lane change, cross traffic, door exit) | Continental SRR52x | 100 m at 0° | ±90° detection / ±75° measurement | 50 ms |

Sources: [CONTI-540], [BOSCH-R], [CONTI-SRR]. Bosch [BOSCH-R] describes the same split: the front
radar handles long-range detection and tracking, the corner radars handle blind-spot, lane-change,
rear cross-traffic and exit warnings.

---

## 2. Lidar

### 2.1 Pulsed time of flight

    r = c·Δt / (2n),   n ≈ 1 in air       [LI]

Computed numbers: 200 m takes 1.33 µs, and 1 cm of range is 67 ps of round trip. Lidar timing is
therefore far finer than radar's, and the narrow beam gives the angular resolution directly. No
array processing is needed.

Received power for an extended Lambertian target of reflectivity Γ [LI]:

    P_r = E_p · (c·η·A_r / 2r²) · (Γ/π) · T_r

- Lidar falls off as **1/r²** (the target fills the beam). Radar falls off as 1/R⁴ for a point
  target.
- Max range scales as √Γ (computed from the above, ignoring T_r and detector effects).
- A 10% target seen at 210 m would be seen at about 590 m if it were 80% reflective. The
  instrumented range caps this: AT128P stops at 260 m [HESAI-AT128P].

### 2.2 The 10% convention

Lidar range is quoted **at 10% reflectivity** (a dark car, tire or asphalt is around this value),
because range depends on Γ:
- Hesai AT128P: 210 m at 10% [HESAI-AT128P].
- Hesai ATX: 230 m at 10% [HESAI-ATX].
- MicroVision (ex-Luminar) Iris: 200 m at 10% Lambertian, PoD > 90%, FAR 0.1% [IRIS].

A range without a reflectivity, a detection probability and a false-alarm rate is a marketing
number. Iris lists all three; its 280 m "instrumented range" is a different quantity [IRIS].

### 2.3 905 nm vs 1550 nm, and eye safety

| | 905 nm (NIR) | 1550 nm (SWIR) |
|---|---|---|
| Detector | silicon APD/SPAD/SiPM, cheap, mature | InGaAs, expensive, less efficient |
| Eye-safe power (IEC 60825-1 Class 1) | lower (light reaches the retina) | much higher (absorbed before the retina) |
| Water absorption | lower | higher (hurts in rain and fog) |
| Examples | Hesai AT128P (905 nm, Class 1) | Iris (1550 nm, Class 1 per IEC/EN 60825-1:2014) |

Li & Ibanez-Guzman [LI]: 905 nm "are still the mainstream". 1550 nm permits more power "which
means a larger range could be achieved", but needs "expensive InGaAs" detectors and suffers
stronger water absorption. The datasheets in the last row are [HESAI-AT128P] and [IRIS].

Every production automotive lidar is **Class 1**: safe under all reasonably foreseeable use
[IEC-60825].

### 2.4 Scanning architectures

| Type | How | Pros / cons | Example |
|---|---|---|---|
| Mechanical spinning | whole laser/detector stack rotates | 360°, proven; bulky, moving parts | Velodyne (in [LI]) |
| Rotating mirror ("hybrid solid-state") | fixed lasers, a spinning polygon or mirror sweeps horizontally | automotive-grade, compact | Hesai AT128P: "1-D rotating mirror" [HESAI-AT128P]; Valeo SCALA |
| MEMS mirror | a chip-scale mirror steers the beam in 1D or 2D | small, few moving parts; limited aperture | Luminar (1550 nm) in [LI] |
| Flash | one diffused pulse lights the whole FOV, SPAD array images it | no moving parts, no motion skew; short range (< 100 m) because the eye-safe energy is spread | Continental HFL (in [LI]) |
| OPA (optical phased array) | phase-steered beam, true solid state | still mostly research | [LI] |

### 2.5 FMCW (coherent) lidar

Coherent lidar uses the same chirp-and-mix principle as FMCW radar, on an optical carrier. It
measures **range and radial velocity in one shot** and resists interference from sunlight and
other lidars. It needs lasers with long coherence. [LI]

Pulsed ToF lidar has **no velocity in one scan**. Velocity comes from differencing scans in a
tracker, and that is exactly what the L7 lidar block models.

### 2.6 Resolution and point rate

Hesai AT128P [HESAI-AT128P]:
- 128 channels, 120° × 25.4° FOV.
- Far-field resolution 0.1° (H) × 0.2° (V) at 10 Hz. The horizontal resolution coarsens to 0.2°
  at 20 Hz.
- 1,536,000 points/s in single return. Hesai shows the arithmetic: 120°/0.1° = 1200 points per
  channel per frame, × 128 channels × 10 Hz.

Cross-range cell at 100 m (computed): 0.1° ≈ 17 cm, against about 1.7 m for a 1° radar.

The point budget is fixed. Frame rate, resolution and FOV trade against each other, as the
AT128P's resolution halving at 20 Hz shows.

### 2.7 Weather

Fog, rain and snow scatter and absorb light (the T_r term) [LI]. Bijelic, Gruber & Ritter (Daimler)
tested four 905 nm scanners in a fog chamber [BIJELIC]:
- Performance of all four "breaks down in fog".
- Below about 40 m visibility, the viewing distance is "significantly less than 25 m".

Radar at 77 GHz is barely affected by fog. This is the core case for fusion.

### 2.8 Cost

See `docs/research_notes/Autonomy/sensor-maps.md` § "Lidar price trend":
- RoboSense's average ADAS lidar unit price fell from about RMB 4,300 (2022) to RMB 1,500 (Q4 2025).
- Hesai targeted the ATX at under $200 (secondary source).

The Hesai ATX itself is 256 channels, 230 m at 10% and 8 W [HESAI-ATX].

---

## 3. Ultrasonic parking sensors

- Piezo transducer in the bumper; pulse–echo time of flight; R = a·t/2.
- **Frequency:** Bosch generation 6 uses "a variable ultrasonic frequency in the range of 43 kHz –
  60 kHz" [BOSCH-USS6]. At 48 kHz, λ = 7 mm (computed).
- **Range** [BOSCH-USS6]:
  - minimum measuring range 15 cm for all variants;
  - maximum 2.5 m (gen 6.0), 4.5 m (6.1) and 5.5 m (6.5), with a 75 mm pole as the reference
    object;
  - object presence down to 3–6 cm.
- **Speed of sound** a = √(γ·R·T) [NASA-a]. With γ = 1.4 and R = 287 J/(kg·K) (computed):

  | T | a |
  |---|---|
  | −20 °C | 319 m/s |
  | 0 °C | 331 m/s |
  | 20 °C | 343 m/s |
  | 40 °C | 355 m/s |

  An uncompensated sensor calibrated at 20 °C reads **7% long at −20 °C**: 7 cm at 1 m. Sensors
  therefore use the car's outside-temperature signal (a CAN link back to L6).
- **Slow:** a 5 m round trip takes 29 ms (computed), so one sensor gives at most about 30
  measurements per second. That is fine at parking speed and useless at road speed.
- **Context for L9:** Tesla removed the ultrasonic sensors from the Model 3/Y in 2022 (audit,
  Tesla Vision source).

## 4. Infrared: night vision

- **Active NIR**: IR emitters near the headlights light the scene, and a CCD/CMOS camera (cheap,
  stamp-sized) images it. Range is about 150–200 m. Examples: Mercedes S-Class, Lexus.
- **Passive FIR (thermal)**: images the heat that bodies emit, with no illumination needed.
  Pedestrians and animals stand out against a cool background. BMW's system reaches about 300 m,
  and some systems detect pedestrians beyond 400 m. The camera was about the size of a paperback
  in 2006.
- **Cost (2006):** FIR more than $1,200 per unit to carmakers, NIR about $300.
- Source for all of the above: IEEE Spectrum, Jones, 1 March 2006 [SPECTRUM-NV].
- **Unverified (not from a fetched source):** current FIR cameras use 8–14 µm uncooled
  microbolometers.
- Correct the deck's "10¹³ Hz ≈ 0.85 µm": 0.85 µm is 3.5×10¹⁴ Hz (NIR), and 10¹³ Hz is 30 µm
  (computed; see the audit).

---

## 5. Reality anchors: datasheet values

"Accuracy" in a datasheet is usually a ± bound, and the sheet rarely says whether it is 1σ. Only
the lidar sheets state 1σ explicitly. Treat ± accuracies as roughly 1–2σ.

### 5.1 Radar

| Unit | Role | Max range | Range accuracy | Range resolution / separability | Velocity accuracy | Velocity resolution | Cycle | FOV (az) | Angular accuracy | Src |
|---|---|---|---|---|---|---|---|---|---|---|
| Continental ARS 408-21 (77 GHz, gen 4 "entry", industrial) | long-range | 250 m far; 70/100 m near | ±0.40 m far, ±0.10 m near (point targets, no tracking) | 1.79 m far, 0.39 m near | ±0.1 km/h (0.03 m/s) | 0.37 km/h far, 0.43 km/h near | ≈72 ms ("17/sec" in the text) | ±9° far, ±60° near | ±0.1° far; ±0.3°…±5° near | [CONTI-408] |
| Continental ARS 540 (4D) | long-range | 300 m | not published | not published | not published | not published | 60 ms | ±60° | ±0.1° az and el | [CONTI-540] |
| Bosch off-highway premium radar (4D, 76–77 GHz) | front | 0.21–300 m | 0.11–0.22 m | 0.41–0.83 m | 0.04 m/s | 0.17 m/s | not published | ±60° (±12° el) | 0.1° az, 0.2° el | [BOSCH-OHW] |
| Bosch front / corner radar (passenger car) | front, corner | "up to 300 m" detection | not published | — | — | — | — | — | — | [BOSCH-R] |
| Continental SRR52x | corner | 100 m at 0° | not published | — | ±0.07 km/h (0.02 m/s) | — | 50 ms | ±90° det. / ±75° meas. | not published | [CONTI-SRR] |

Notes:
- **Bosch MRR, LRR4 and Gen5/Gen6:** no public datasheet with accuracy figures was found. Bosch's
  passenger-car one-pager PDFs are behind a bot check, and the premium one-pager URL returned 404.
  The off-highway premium datasheet is the closest public Bosch sheet with accuracies. It says the
  sensor offers "precision and reliability at automotive level", but that it shares the
  passenger-car hardware is **not verified**.
- **Continental ARS 548 RDI** (the industrial 4D unit): its datasheet host failed TLS
  verification, so it was not read. A third-party listing of ±0.1–0.3 m range accuracy remains
  **unverified**.

### 5.2 Lidar

| Unit | λ | Range at 10% | Instrumented range | Range accuracy | Range precision (1σ) | Frame rate | FOV | Resolution | Points/s | Src |
|---|---|---|---|---|---|---|---|---|---|---|
| Hesai AT128P | 905 nm | 210 m | 0.5–260 m | ±5 cm typ. | 3 cm | 10 / 20 Hz | 120° × 25.4° | 0.1° × 0.2° (10 Hz) | 1.536 M | [HESAI-AT128P] |
| Hesai ATX | not stated | 230 m | — | not stated | not stated | not stated | 120° × 20° | 0.08° × 0.05° finest | 3.84 M max | [HESAI-ATX] |
| MicroVision Iris (ex-Luminar) | 1550 nm | 200 m (PoD > 90%, FAR 0.1%) | 2–280 m | not stated | 4 cm (at 50 m, 10%) | 1–30 Hz, configurable | 120° × 26° | 0.12° H, 0.05° V min | not stated | [IRIS] |
| Valeo SCALA 3 | not stated | "more than 200 m" | — | — | — | 25 scans/s | "wide" | — | — | [VALEO] |

SCALA 2 (Mercedes DRIVE PILOT) has no published range; see `sensor-maps.md`.

---

## 6. Recommended Dyad block parameters

The blocks model a **tracked** object output (one range, one range rate per cycle), not raw
detections. Datasheet accuracies for point targets are the right order for that.

| Block | Parameter | Value | Anchor |
|---|---|---|---|
| `RadarSensor` | `period` | **0.06 s** (≈16.7 Hz) | ARS 540 60 ms [CONTI-540]. The 50–72 ms span: SRR52x 50 ms [CONTI-SRR], ARS 408 ≈72 ms [CONTI-408]. The probe's 0.05 s (20 Hz) is also within the real span. |
| `RadarSensor` | `sigma_r` | **0.25 m** | between Bosch 0.11–0.22 m [BOSCH-OHW] and ARS 408 ±0.40 m far range [CONTI-408] |
| `RadarSensor` | `sigma_rr` | **0.05 m/s** | Bosch 0.04 m/s [BOSCH-OHW]; ARS 408 ±0.1 km/h = 0.03 m/s [CONTI-408]; SRR52x 0.02 m/s [CONTI-SRR]. Rounded up, a choice made here. |
| `RadarSensor` | valid range | 0.2–250 m | ARS 408 far range [CONTI-408] |
| `LidarSensor` | `period` | **0.1 s** (10 Hz) | AT128P 10/20 Hz [HESAI-AT128P]; Iris 1–30 Hz [IRIS] |
| `LidarSensor` | `sigma_r` | **0.05 m** | AT128P precision 3 cm (1σ) plus accuracy ±5 cm [HESAI-AT128P]; Iris 4 cm (1σ) [IRIS]. 0.05 m folds the systematic part into white noise, a choice made here. A purist uses 0.03 m. |
| `LidarSensor` | valid range | 1–200 m | 210 m / 200 m at 10% [HESAI-AT128P], [IRIS] |
| `LidarSensor` | range rate | none | pulsed ToF [LI] |

Notes for the build (these are judgments, not datasheet facts):
- **Fusion crossover.** With `sigma_r = 0.25 m`, the camera's σ_d = σ_px·d²/(f·h) beats the radar
  only at short range. For example, f = 1000 px, h = 1.2 m and σ_px = 1 px give
  σ_d = 0.25 m at d ≈ 17 m. That is the gain hand-over the lecture wants students to see. The
  camera numbers are illustrative and belong to the camera research.
- **Rate is almost free.** `sigma_rr = 0.05 m/s` makes radar range rate so good that the filter's
  rate state just follows it. To make tracking visibly matter, a degraded radar with
  `sigma_rr = 0.2 m/s` is defensible: it equals the computed Doppler resolution of TI's LRR chirp
  (§1.5). Offer it as the "cheap radar" scenario.
- **Lidar vs radar.** Lidar range is about 5× tighter than radar but arrives at 10 Hz with no
  rate. Step 5 of the build should show the gap RMS drop and the rate estimate unchanged.

---

## 7. Misconceptions students bring

1. **"Doppler is f·v/c."** That is the one-way form. A reflection doubles it: f_d = 2v/λ.
2. **"Radar measures the target's speed."** It measures the **radial** speed only. A crossing
   car reads about 0.
3. **"Range resolution = accuracy."** Resolution is set by c/2B and is about separating two
   targets. One target is located 5–10× better (ARS 408: 1.79 m vs ±0.40 m).
4. **"Radar sees stopped cars fine, so ACC must brake for them."** Classic ACC filtered stationary
   returns by design, and ISO 15622 permits that.
5. **"Lidar measures speed."** Pulsed ToF lidar does not. Only FMCW lidar does.
6. **"Lidar range is a single number."** It depends on reflectivity (quoted at 10%), detection
   probability and false-alarm rate.
7. **"1550 nm lidar is always better."** It allows more eye-safe power, but water absorbs it more
   and the detectors cost more.
8. **"More antennas only need more RX."** MIMO multiplies: N_TX × N_RX virtual elements.
9. **"Ultrasonic is precise at any temperature."** The speed of sound changes about 0.17%/K
   (computed), about 7% over 40 K.

## 8. Corrections to the audit

- At **76.5 GHz** the shift is **141.8 Hz per km/h**. The audit's 142.6 Hz per km/h belongs to
  77 GHz (computed: 142.7).
- The ISO 15622:2018 clause on stationary targets is **§6.2.2**, not §6.2.1. §6.2.1 is "Control
  modes" (read in the iTeh preview).
- The 24 GHz 1 January 2018 date has a 4-year extension for vehicles type-approved before that
  date [EU-24].

## 9. Figure ideas for a Pluto notebook

1. **Chirp and beat frequency.**
   - Top: TX and RX chirps as frequency vs time, the RX shifted by τ. A slider for target range
     shows f_b = S·τ growing.
   - Bottom: the range FFT of the beat signal, the peak moving along the range axis.
   - A second target and a bandwidth slider show the two peaks merging when ΔR < c/2B.
2. **Range–Doppler map.** Simulate the N × M beat-signal cube for three targets: the lead car
   (40 m, −3 m/s), an overtaking car (40 m, +5 m/s) and a stationary sign (60 m, v = −v_ego).
   - Show the 2D FFT as a heat map. The two cars at the same range separate in velocity.
   - Mark v_max and show aliasing when a target exceeds it.
3. **Range vs reflectivity and weather.** Plot P_r(r) for lidar (∝ Γ/r²) and radar (∝ σ/R⁴)
   against a detection threshold. Sliders for Γ, σ and a fog attenuation term show the maximum
   range moving: √Γ for lidar, σ^(1/4) for radar.

---

## Sources

All fetched during this research on 2026-11-29 unless marked otherwise.

- [TI-1] Iovescu & Rao, *The fundamentals of millimeter wave radar sensors*, TI SPYY005,
  https://www.ti.com/lit/pdf/spyy005. FMCW, IF frequency, c/2B, the 77 GHz / 4 GHz / 3.75 cm
  example, two-chirp velocity, v_max, angle.
- [TI-2] TI, *Programming Chirp Parameters in TI Radar Devices*, SWRA553A (2017, rev. 2020),
  https://www.ti.com/lit/pdf/swra553. Table 1: LRR/MRR/SRR/USRR chirp configurations.
- [TI-3] Rao, *MIMO Radar*, TI SWRA554A (2018), https://www.ti.com/lit/pdf/swra554. Angle
  resolution vs RX count; virtual array N_TX × N_RX.
- [Patole] Patole et al., "Automotive radars: A review of signal processing techniques",
  *IEEE SPM* 34(2), 2017, https://doi.org/10.1109/MSP.2016.2628914. The DOI resolves to IEEE
  Xplore 7870764; the content was not re-read here (paywalled; cited via the audit).
- [MITLL] O'Donnell, *Introduction to Radar Systems: The Radar Equation*, MIT Lincoln Laboratory,
  https://www.ll.mit.edu/media/6946. The (4π)³R⁴ form.
- [EU-24] Decision 2005/50/EC consolidated with Implementing Decision 2011/485/EU, Art. 2(5)
  reference dates and the 4-year extension,
  https://www.legislation.gov.uk/eudn/2005/50/pdfs/eudn_20050050_2011-07-30_en.pdf. The EUR-Lex
  page https://eur-lex.europa.eu/eli/dec_impl/2011/485/oj returned no text to the fetcher.
- [ISO-15622] ISO 15622:2018, §6.2.2, iTeh preview,
  https://cdn.standards.iteh.ai/samples/71515/46b6e07bde1f4c6f91cd143563bdc70f/ISO-15622-2018.pdf
- [KRAUS] Kraus, Scheiner, Ritter & Dietmayer, "The Radar Ghost Dataset", IROS 2021,
  https://arxiv.org/abs/2404.01437
- [CONTI-408] Continental ARS 408-21 datasheet (white label),
  https://platformselect.autonomoustuff.com/wp-content/uploads/2020/08/ARS-408-21-whitelabel.pdf
- [CONTI-540] Aumovio (formerly Continental Automotive), ARS540,
  https://www.aumovio.com/en/solutions/driver-assistance/automated-assisted-driving/radar-technology/ars540.html.
  The "four dimensions" quote and the BMW iX first integration come from a search snippet of
  https://continental.com/en/products-and-innovation/innovation/electric-mobility/bmw-ix, which
  returned 404 when fetched. **Unverified.**
- [CONTI-SRR] Aumovio, SRR52x,
  https://www.aumovio.com/en/solutions/driver-assistance/automated-assisted-driving/radar-technology/srr52x.html
- [BOSCH-R] Bosch Mobility, front and corner radar,
  https://bosch-mobility.com/en/solutions/sensors/radar-sensor/
- [BOSCH-OHW] Bosch Engineering, *Radar off-highway premium* datasheet (2024),
  https://www.bosch-engineering.com/media/industries/construction/bosch_engineering_ohw_premiumradar_datasheet_en_1125.pdf
- [HESAI-AT128P] Hesai, *AT128P User Manual* A02 (2026-01), §1.5,
  https://www.hesaitech.com/wp-content/uploads/2026/01/AT128P_User_Manual_A02-en-260110.pdf. Also
  the product page https://www.hesaitech.com/product/at128/.
- [HESAI-ATX] Hesai ATX product page, https://www.hesaitech.com/product/atx/
- [IRIS] MicroVision, *IRIS data sheet* (2026-06),
  https://cdn.microvision.com/resources/persistent/c2e60a8d9ae946038d7ea051298919b7b5bce81e/IRIS_Datasheet.pdf
- [VALEO] Valeo SCALA lidar page, https://valeo.com/en/valeo-scala-lidar/
- [LI] Li & Ibanez-Guzman, "Lidar for autonomous driving", *IEEE SPM* 37(4), 2020,
  https://arxiv.org/abs/2004.08467. Eq. 1 (received power), Eq. 2 (ToF), coherent detection,
  905/1550, detectors, MEMS/flash/OPA.
- [BIJELIC] Bijelic, Gruber & Ritter, "A Benchmark for Lidar Sensors in Fog: Is Detection
  Breaking Down?", https://arxiv.org/abs/1912.03251 (read via ar5iv)
- [IEC-60825] IEC 60825-1:2014, https://webstore.iec.ch/en/publication/3587. Cited via the audit;
  not re-fetched. Class 1 compliance is confirmed in [HESAI-AT128P] and [IRIS].
- [BOSCH-USS6] Bosch, *Ultrasonic Sensors Generation 6* factsheet (03/2023),
  https://www.boschaftermarket.com/xrm/media/images/services/news_3/23_1_ultrasonic_sensors_generation_6/factsheet_bosch_uss6_en.pdf
- [NASA-a] NASA Glenn, *Speed of Sound*,
  https://www1.grc.nasa.gov/beginners-guide-to-aeronautics/speed-of-sound-interactive/
- [SPECTRUM-NV] Jones, "Safer Driving in the Dead of Night", *IEEE Spectrum*, 1 Mar 2006,
  https://spectrum.ieee.org/safer-driving-in-the-dead-of-night
- Not fetched (paywalled): Winner, "Automotive RADAR", in Winner et al. (eds.), *Handbook of
  Driver Assistance Systems*, Springer 2016, ch. 17, https://doi.org/10.1007/978-3-319-12352-3_17.
  It is the recommended textbook reading for §1. No number in this note depends on it.
