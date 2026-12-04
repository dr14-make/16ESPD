# Lectures 7–9 — active safety and driver assistance: audit of the source decks

Sources (primary checkout, untracked):

- `docs/materials/ActiveSafty/4. Active and Passive Safety systems.pptx` — 38 slides, 11 with
  speaker notes ("deck 4")
- `docs/materials/ActiveSafty/5. Driver comfort and assist system.pptx` — 27 slides, 8 with
  speaker notes ("deck 5")

Text, speaker notes and per-slide media lists were extracted with `zipfile` over
`ppt/slides/slideN.xml`, `ppt/slides/_rels/` and `ppt/notesSlides/`. Image-only slides were
checked by opening their media.

Destinations: L7 sensors and tracking, L8 ADAS functions, L9 autonomy, drop (headlamp optics,
HVAC, auxiliary heaters, airbag and seatbelt mechanics, light-physics history).

| Deck | Slides | L7 | L8 | L9 | Drop |
|---|---|---|---|---|---|
| 4 Active and passive safety | 38 | 4 | 1 | 0 | 33 |
| 5 Driver comfort and assist | 27 | 9 | 8 | 0 | 10 |
| Total | 65 | 13 | 9 | 0 | 43 |

## 1. Slide-by-slide inventory

### Deck 4 — Active and Passive Safety systems

Order: safety taxonomy (2) → Newton's laws (3) → seatbelts (4–7) → airbags and occupant
sensing (8–22) → light physics (23–26) → automotive lighting and headlamps (27–38).

| # | Title | Key content | Diagrams / pictures | Notes | Dest. |
|---|---|---|---|---|---|
| 1 | Active and Passive Safety systems | cover: SRS, seat belts, occupancy detection, information system | — | — | drop |
| 2 | Introduction to safety | active vs passive table (ABS, TC, handling, seeing/being seen, e-Call vs crush zone, belts, airbags) | — | — | drop |
| 3 | Law of motion… | Newton 1–3 applied to occupant at 45 mph; airbag as "outside force" | — | pigeons-in-a-truck riddle | drop |
| 4 | Seat belts | lap + shoulder belt, spreading the force | belt photo | — | drop |
| 5 | (retractor) | pendulum- and webbing-sensitive locking retractor | two retractor drawings | pendulum/pawl prose | drop |
| 6 | Load Limiters | sewn fold, torsion bar | — (YouTube link) | — | drop |
| 7 | The Pretensioner and Active Seatbelt | pyrotechnic vs motor pretensioner; active (reversible) belt using radar, camera, ESC | pretensioner pictures | pyrotechnic chamber prose; dead Autoliv URL | **L8** (pre-crash handover) |
| 8 | Airbags SRS | history, US MY1998 mandate, "~30 %" frontal-crash fatality reduction | airbag photo | — | drop |
| 9 | System description | ACU, occupant classification ECU, sensor list, bags, warning lamp | system picture (EMF) | — | drop |
| 10 | System layout | — | layout diagram only (EMF) | — | drop |
| 11 | AIRBAG sensors | front deceleration sensor, satellite sensor locations; braking alone does not deploy | sensor photo | — | drop |
| 12 | Seat Belt Buckle Switch | contact switch (reminder) + Hall IC (SRS) in buckle | buckle drawing (EMF) | — | drop |
| 13 | Hall sensor and IC | Hall 1879; Hall IC on/off; "graphene"; 100 kHz; no bounce | Hall animation (GIF) | Hall-voltage prose | drop |
| 14 | (untitled) | — | Hall IC block diagram (element → amplifier → Schmitt trigger), HowToMechatronics | — | drop |
| 15 | Seat Position Sensor | Hall IC on seat rail, two positions, dual-stage inflator | two EMF drawings | — | drop |
| 16 | FRONT PASSAGER OCCUPANT CLASSIFICATION SYSTEM | adult / child seat / empty from seat load + buckle; suppresses PAB, side bag, pretensioner; ON/OFF lamp | EMF diagram | NHTSA ~300 airbag deaths, "200 mph" | **L7** (one-slide occupant classification) |
| 17 | Occupant Classification Sensors | four strain-gauge brackets; weight, optical, respiration/heartbeat | EMF diagram | — | **L7** (merge with 16) |
| 18 | Airbag Inflation System | NaN3 + KNO3 → N2; "solid rocket fuel"; 322 km/h | three inflator pictures | — | drop |
| 19 | Airbag algorithm for front collision | dual-stage control inputs | flow diagram (EMF) | — | drop |
| 20 | Algorithm for side collision | side + curtain deployment logic | two EMF diagrams | — | drop |
| 21 | Deactivation off airbags | on/off switches for medical reasons | switch photo | — | drop |
| 22 | Pedestrian Airbags | seven bumper sensors, 20–50 km/h, bonnet lift (Volvo V40) | photo | autoevolution URL | drop |
| 23 | See and being seen | Greek rays, Huygens ether, "1794 Newton" corpuscles | — | Epicurus/Euclid | drop |
| 24 | Light properties used in automobiles | reflection, diffuse reflection, refraction, lenses | two photos | — | drop |
| 25 | (untitled) | — | four lens ray diagrams (diverging/converging) | — | drop |
| 26 | Negative properties | scattering, Rayleigh; "no magic color" | two pictures | fog scattering is wavelength-independent | drop |
| 27 | Automotive lighting | forward, conspicuity, lateral, rear lamp list | four photos | — | drop |
| 28 | Introduction | low vs high beam purpose | three pictures | — | drop |
| 29 | Headlight (History) | reflector + Fresnel lens optics | two pictures | — | drop |
| 30 | Reflector optics | CAD complex-surface reflectors | one picture | — | drop |
| 31 | Projector (polyellipsoidal) lamps | ellipsoid + shade cutoff; bi-xenon | one picture | — | drop |
| 32 | Light source | tungsten, halogen, HIR, HID, LED (Lexus LS 600h 2007) | four photos | — | drop |
| 33 | Additional Systems | AFS, leveling, auto beam switching, glare-free high beam & pixel light, adaptive brake light | — | — | **L7** (only the glare-free/pixel line, folded into 37) |
| 34 | Directional headlamps/Self-leveling | steering-linked swivel; level sensor | three photos | Tatra 1930s | drop |
| 35 | Advanced front-lighting system (AFS) | steering angle + speed swivel; GPS-predictive | — (hyperlink to Wikipedia GPS) | — | drop |
| 36 | Adaptive breaking light | progressive brightness by braking force | two photos | — | drop |
| 37 | Adaptive High beam Assist | windshield camera, 40 ms update, ≥ 55 km/h, low beam ≤ 300 m | two photos | — (CNBC YouTube) | **L7** (one-slide adaptive high beam) |
| 38 | Future of lightning (seeing through rain) | projector + camera blanking raindrops (CMU) | three photos | popsci 2013 URL | drop (optional L7 aside) |

### Deck 5 — Driver comfort and assist system

Order: tasks (2) → HVAC and heaters (3–7) → rain sensor (8) → DAS list (9) → detector
technologies, copied from a roadside traffic-detection course (10–18) → cruise control and ACC
(19–23) → EV consumption (20, misplaced) → lane departure (24–26) → ISA (27).

| # | Title | Key content | Diagrams / pictures | Notes | Dest. |
|---|---|---|---|---|---|
| 1 | Driver comfort and assist system | cover | — | — | drop |
| 2 | Tasks of comfort and assist systems | secondary task, attention, awareness | two photos | — | drop (L8 intro could reuse the list) |
| 3 | Climate control | HVAC functions and components; "first introduced early 1960s" | photo | — | drop |
| 4 | Air condition principles | phase change cycle | refrigeration cycle picture | — | drop |
| 5 | (A/C components) | compressor, expansion, evaporator (R134a −26 °C), condenser, receiver-drier | component picture | — | drop |
| 6 | Automotive Climate control system | sensors, DC-motor actuators, controller | two photos | — | drop |
| 7 | Auxiliary heaters | fuel-fired air and coolant heaters | — | — | drop |
| 8 | Precipitation sensors | total internal reflection; wet glass → less light back | four pictures (sensor, TIR geometry) | — | **L7** (one-slide rain sensor) |
| 9 | Driver assistance systems | 16-item list incl. GPS/TMC, ACC, LDW, "LATERAL SAFE", ISA "MobiBox", night vision | — | IEEE 4459434, ICE ISA pdf, YouTube | **L8** (function map) |
| 10 | Types of sensors used in DAS | microwave radar, ultrasonic, active/passive IR, video | detector picture | — | **L7** |
| 11 | Position within electromagnetic spectrum | acoustic … optical bands | spectrum chart | credit: Faltus, Přibyl traffic-flow lectures | **L7** |
| 12 | Connection to a central systems | 4–20 mA, 0–10 V, smart sensor | bus sketch | same credit | drop |
| 13 | Block scheme of smart sensor | A/D, RS-232/485, 4–20 mA | block diagram | same credit | drop |
| 14 | Microwave radar (MR) | CW Doppler, FMCW "presence detector", pulsed | four pictures (waveforms) | FMCW range prose (roadside) | **L7** |
| 15 | CW Doppler radar | Doppler principle; 10 GHz ≈ 19 "Hz/km", 24 GHz ≈ 44 "Hz/km"; no standing cars | Doppler formula (WMF), OLE object | Doppler 1842; acoustic one-way formula; "20° angle" | **L7** |
| 16 | Ultrasonic sensors I | 25–50 kHz, time of flight to road surface/vehicle | two pictures (overhead mount) | — | **L7** |
| 17 | Infrared detectors | active/passive; traffic-flow applications | picture (WMF) | — | **L7** (one line: passive FIR night vision) |
| 18 | Active infrared detectors | "10¹³ Hz, ~0.85 µm", "LED diodes", LIDAR = "Light-Imaging Detection and Ranging", rotating mirror | three pictures | YouTube | **L7** |
| 19 | Cruise control system | purpose; Teetor 1948; pros/cons (text cut off mid-sentence) | — | — | **L8** |
| 20 | Electric vehicle consumption | O_total = O_F + O_V + O_S + O_Z/η + O_aux with term formulas | seven formula images | — | drop (belongs to the EV lecture) |
| 21 | Simple CCS structure | speed sensor, 100 ms timer, five buttons, throttle actuator | block diagram (EMF) | — | **L8** |
| 22 | ADAPTIVE CCS (Intelligent CCS) | laser vs radar ACC; "2, 3, or 4 seconds"; "Spot and go" | two pictures | — | **L8** |
| 23 | (untitled) | — | Bosch "Adaptive Cruise Control (ACC)" video (media1.mp4) with radar poster | — | **L8** |
| 24 | Lane departure warning system | LDW vs LKS; video, laser, IR-under-vehicle sensors | two photos | Wikipedia cite link | **L8** |
| 25 | LDW system feedback | sound, visual, haptic; EPS steering, ESP braking | video (media2.mp4) | — | **L8** |
| 26 | Image processing for LDS (Caltech) | IPM with camera matrix, Gaussian filter, threshold, line detection, post-processing | Aly 2008 pipeline strip (image → IPM → kernel → filtered → thresholded) | — | **L7** (IPM bridge) |
| 27 | Intelligent speed adaptation | advisory vs "invention" (intervention); GPS, beacons, optical, dead reckoning | — | — | **L8** (one line) |

Observations on the two decks as a whole:

- Deck 4 is passive safety and lighting; only four slides touch perception (occupant
  classification, adaptive high beam) and one touches pre-crash (active belt).
- Deck 5 slides 10–18 are lifted from a roadside traffic-detection course (credit in the notes:
  Faltus, Přibyl, traffic-flow theory). The sensors point at the road from a gantry ("distance to
  the road surface", "presence detector", 4–20 mA loops). None of it describes an on-vehicle
  radar, lidar or camera.
- No camera slide exists in either deck apart from the lane-detection pipeline (deck 5, 26) and
  the high-beam camera (deck 4, 37). No calibration, no object detection, no tracking.
- ACC and LDW content dates from about 2005–2010 (laser ACC, IR lane sensors under the car,
  LATERAL SAFE, MobiBox, TMC). No AEB, no Euro NCAP, no EU GSR, no SAE levels.
- Many slides are copied prose (HowStuffWorks, Wikipedia, Toyota service manuals) with
  typos in technical terms (listed below).

## 2. Coverage against the settled lectures

| Topic (lecture) | Status | Slides | Remarks |
|---|---|---|---|
| Radar: FMCW, Doppler (L7) | partial, wrong context | 5:14, 5:15 | CW Doppler correct in substance; FMCW reduced to a roadside "presence detector". No chirp, beat frequency, range resolution c/2B, chirp-sequence velocity FFT, MIMO angle, 77 GHz band. |
| Lidar (L7) | partial, wrong facts | 5:18 | Time-of-flight with rotating mirror only. Wrong frequency/wavelength pair, "LED", wrong acronym. No 905 vs 1550 nm, eye safety, scanning vs flash, point clouds. |
| Camera physics (L7) | missing | — | No sensor, lens, exposure, HDR, rolling shutter, field of view. |
| Pinhole model, intrinsics K, extrinsics, calibration (L7) | mention only | 5:26 | "Camera matrix (calibration, needed), camera location" — one bullet. |
| Inverse perspective mapping / BEV (L7) | mention + picture | 5:26 | Aly 2008 pipeline picture shows IPM. No homography, no flat-ground assumption. |
| Four-camera surround view (L7) | missing | — | |
| Object detection (L7) | missing | 4:37 (one line) | "Intelligent image processing algorithm" only. |
| Kalman tracking (L7) | missing | — | Slide 5:22 "locks on to the car in a lane" is the only tracking reference. |
| Ultrasonic (L7 aside / L9 maps) | partial | 5:16 | Overhead roadside mount, not parking sensors. |
| Adaptive high beam (L7 item) | present, dated | 4:33, 4:37 | 2009 Mercedes Adaptive Highbeam Assist (range control); glare-free matrix/pixel ADB only named. |
| Rain/precipitation sensor (L7 item) | present | 5:8 | Physics correct (TIR). |
| Occupant classification (L7 item) | present | 4:16, 4:17 | Strain-gauge OCS correct; no regulation (FMVSS 208 suppression), no camera/radar in-cabin sensing, no child presence detection. |
| Time-gap ACC, ISO 15622 (L8) | partial, wrong numbers | 5:19, 5:21–23 | No time-gap law, no ISO 15622, wrong gap settings, no FSRA stop-and-go. |
| AEB with TTC staging, Euro NCAP (L8) | missing | 5:9 ("Collision avoidance system (Precrash)") | |
| Lane keeping with look-ahead controller (L8) | partial | 5:24, 5:25 | Feedback modes only; no controller, no ISO 11270/UN R79/ELKS. |
| String stability (L8) | missing | — | |
| AEB → pretensioner handover (L8) | partial | 4:7 | Active belt named; no timing, no link to AEB staging. |
| ISA (L8 one line) | present, dated | 5:27 | Now mandatory under EU GSR; slide predates it. |
| SAE levels, Tesla camera-only, fusion stacks, production sensor maps (L9) | missing | — | |

### Factual errors and outdated claims

Slides that feed L7/L8 first; dropped slides after, kept short because they will not be shown.

**Deck 5, L7/L8 slides**

- **5:15 "10 GHz … 19 Hz/km, 24 GHz … 44 Hz/km"** — unit wrong: the shift is per km/h. Two-way
  Doppler f_d = 2·v·f₀/c gives 19.5 Hz per km/h at 10.525 GHz, 44.7 Hz per km/h at 24.125 GHz,
  and 141.8 Hz per km/h at 76.5 GHz (current automotive band). The speaker-note formula (wave
  speed, source/receiver velocity) is the one-way acoustic Doppler form and lacks the factor 2
  of a reflected signal. Source: Iovescu & Rao, TI, *The fundamentals of millimeter wave radar
  sensors*, https://www.ti.com/lit/pdf/spyy005. Typo "angel" → angle.
- **5:14 FMCW "operates as a presence detector"** — roadside framing. Automotive FMCW measures
  range from the beat frequency (R = c·f_b·T_c / 2B) and velocity from the phase progression over
  a chirp sequence; range resolution is c/2B (3.75 cm at 4 GHz sweep). Sources: TI spyy005 above;
  Patole et al., "Automotive radars: A review of signal processing techniques", *IEEE Signal
  Processing Magazine* 34(2), 2017, https://doi.org/10.1109/MSP.2016.2628914. "Radio Detecting
  And Ranging" → Radio Detection And Ranging.
- **5:14–5:15 frequencies 10/24 GHz** — outdated for vehicles. Long-range automotive radar uses
  76–77 GHz, short/medium range 77–81 GHz. The EU 24 GHz UWB short-range-radar band was closed
  to new installations on 30 June 2013 (21.65–24.25 GHz) and 1 January 2018 (24.25–26.65 GHz), with four more years for
  vehicles type-approved before that date.
  Source: Commission Implementing Decision 2011/485/EU, https://eur-lex.europa.eu/eli/dec_impl/2011/485/oj.
- **5:18 "Frequency 10¹³ Hz, near infrared ~0.85 µm"** — inconsistent: 0.85 µm is
  3.5 × 10¹⁴ Hz; 10¹³ Hz is 30 µm (far infrared). Automotive lidar uses 905 nm (silicon
  detectors) or 1550 nm (InGaAs, higher eye-safe power).
- **5:18 "Using LED diodes"** — lidar uses pulsed laser diodes (edge-emitting or VCSEL arrays)
  or fiber lasers, not LEDs. Eye safety is set by IEC 60825-1 Class 1,
  https://webstore.iec.ch/en/publication/3587.
- **5:18 "LIDAR = Light - Imaging Detection and Ranging"** — the expansion is Light Detection
  and Ranging. Source for this and the two points above: Li & Ibanez-Guzman, "Lidar for
  autonomous driving", *IEEE Signal Processing Magazine* 37(4), 2020,
  https://doi.org/10.1109/MSP.2020.2973615 (open: https://arxiv.org/abs/2004.08467); Roriz et al.,
  "Automotive LiDAR Technology: A Survey", *IEEE T-ITS* 23(7), 2022,
  https://doi.org/10.1109/TITS.2021.3086804.
- **5:16 ultrasonic "distance to the road surface and vehicle"** — overhead roadside detector.
  On cars, ultrasonic sensors are bumper-mounted parking/near-field sensors (≈40–60 kHz; Bosch generation 6 runs 43–60 kHz,
  a few meters). Tesla removed them from Model 3/Y from October 2022 and replaced them with
  camera-based occupancy ("Tesla Vision"); relevant to L9. Source:
  https://www.tesla.com/en_eu/support/transitioning-tesla-vision (blocks scripted fetch; contents
  confirmed via search snippets and contemporary press, e.g.
  https://techcrunch.com/2022/10/04/tesla-is-now-building-model-3-and-model-y-vehicles-without-ultrasonic-sensors).
- **5:10 "Pasive", 5:11 roadside spectrum chart** — typo; chart fine but credited to a
  traffic-flow course; re-draw for on-vehicle sensors.
- **5:22 ACC "stay 2, 3, or 4 seconds behind"** — wrong. ISO 15622:2018 §6.2.3.1: minimum
  selectable time gap τ_min ≥ 0.8 s, and at least one setting in 1.5–2.2 s for speeds above
  8 m/s; production settings are about 1–2.5 s. Source: ISO 15622:2018,
  https://www.iso.org/standard/71515.html (clause text verified in the iTeh preview,
  https://cdn.standards.iteh.ai/samples/71515/46b6e07bde1f4c6f91cd143563bdc70f/ISO-15622-2018.pdf).
- **5:22 "Spot and go systems"** — Stop-and-go. ISO 15622:2018 now covers Full Speed Range
  ACC (FSRA, stops behind a tracked vehicle) and Limited Speed Range ACC; ISO 22179 FSRA was
  folded in. Same source.
- **5:22 "Cooperates with ABS system"** — ACC requests deceleration through the ESC/brake
  control unit (active brake pressure build-up), not ABS; ISO 15622 also lets a system ignore
  stationary targets if the owner's manual says so (§6.2.2), which explains classic ACC not
  braking for standing cars.
- **5:22 laser ACC** — historically correct (Mitsubishi 1995, Toyota 1997 lidar ACC) but
  obsolete; current ACC uses 77 GHz radar fused with a front camera.
- **5:21 Simple CCS structure** — a software-engineering textbook example (five buttons,
  100 ms timer, throttle actuator), not a vehicle architecture. Current cruise/ACC sends a
  torque or acceleration request over CAN to the powertrain and brake ECUs (drive-by-wire).
- **5:19 Teetor "invented in 1948"** — patent filed 11 Aug 1948, granted 22 Aug 1950
  (US 2,519,859), https://patents.google.com/patent/US2519859A/en. Slide text cut off
  mid-sentence ("could go into a skid (").
- **5:24 sensors "laser … infrared sensors (under the vehicle)"** — 2004-era (Citroën AFIL
  IR sensors). Current LDW/LKA uses a windshield camera with learned lane detection.
  Regulation: LDW is UN R130 (heavy vehicles) and emergency lane keeping (ELKS) is mandatory
  for M1/N1 under EU GSR 2019/2144 Art. 7(3), from 6 July 2022 for new types and 7 July 2024
  for all new registrations. Source: Regulation (EU) 2019/2144,
  https://eur-lex.europa.eu/eli/reg/2019/2144/oj (Annex II row C3, date code B; text read
  from https://legislation.gov.uk/eur/2019/2144/pdfs/eur_20192144_adopted_en.pdf).
  Performance requirements: Delegated Regulation (EU) 2021/646,
  https://eur-lex.europa.eu/eli/reg/2021/646/oj.
- **5:25 "Breaking wheels"** → braking.
- **5:26 "Image processing for LDS (Caltech)"** — correct attribution but uncited: Aly,
  "Real time detection of lane markers in urban streets", IEEE IV 2008,
  https://doi.org/10.1109/IVS.2008.4621152 (https://arxiv.org/abs/1411.7113). "road curvation"
  → curvature.
- **5:27 ISA "Invention system"** → intervention. Outdated status: ISA is mandatory in the EU
  (GSR Art. 6(1)(a), same dates as ELKS); speed-limit information from sign recognition and/or
  map data; driver can override and switch it off. Sources: Regulation (EU) 2019/2144 above;
  Delegated Regulation (EU) 2021/1958, https://eur-lex.europa.eu/eli/reg_del/2021/1958/oj.
- **5:9 DAS list** — dated items: TMC navigation, "LATERAL SAFE project" (EU FP6 PReVENT,
  2004–2008), "MobiBox". Missing the functions now mandated by GSR 2019/2144: AEB (vehicles
  2022/2024; pedestrians and cyclists, Annex II row B4, from 7 July 2024 new types / 7 July 2026
  all registrations), ELKS, ISA, driver drowsiness and attention warning, advanced driver
  distraction warning (7 July 2024 / 7 July 2026), emergency stop signal, reversing detection,
  event data recorder. Source: same Regulation, Annex II.

**Deck 4, L7/L8 slides**

- **4:37 Adaptive High beam Assist** — describes Mercedes' 2009 range-control system
  ("40 ms", "≥ 55 km/h", "300 m"). The 40 ms and 300 m figures could not be traced to a primary
  source; Mercedes' own page for the current system is
  https://shop.mercedes-benz.com/en-gb/connect/pdp/adaptive-highbeam-assist/546. The current
  technology is the adaptive driving beam (glare-free matrix LED or pixel headlamp masking
  detected vehicles), permitted in the US only since NHTSA's final rule amending FMVSS 108,
  87 FR 9916, 22 Feb 2022,
  https://www.govinfo.gov/content/pkg/FR-2022-02-22/html/2022-02451.htm. For L7 the slide should
  be about the camera task: detecting head- and tail-lamps at night, then the masking geometry.
- **4:16–17 occupant classification** — strain-gauge OCS is correct for Toyota-era systems.
  Missing: the US regulatory driver (FMVSS 208 advanced airbags: suppression or low-risk
  deployment for infants in rear-facing seats and 3- and 6-year-old children),
  https://www.ecfr.gov/current/title-49/subtitle-B/chapter-V/part-571/subpart-B/section-571.208;
  current in-cabin cameras and 60 GHz radar for occupant and child-presence detection (Euro NCAP
  scores child presence detection; the protocol year was not verified). Title typo "PASSAGER". Note claim "airbag
  inflating at more than 200 mph" is popular-press; no primary source found.
- **4:7 active seatbelt** — correct concept. First series application: Mercedes PRE-SAFE in
  the W220 S-Class, 2002, reversible electric belt tensioner triggered from ESC/brake-assist
  signals (later from radar). Source: Mercedes-Benz material reprinted at
  https://www.automotiveworld.com/news-releases/40-years-ago-mercedes-benz-launched-the-drivers-airbag-and-seat-belt-tensioner-in-series-production/;
  Euro NCAP Advanced award dossier, https://cdn.euroncap.com/media/2067/2010-mercedes-benz-pre-safe.pdf.
  Speaker-note Autoliv URL is dead. Typo "sea" → seat.

**Dropped slides (errors noted for completeness)**

- **4:3** — the airbag example illustrates Newton's second law / impulse (F·Δt = m·Δv, longer
  stopping time lowers force), not the third law. "visaversa" → vice versa. The pigeon riddle in
  the notes is unrelated.
- **4:4 "hurdling"** → hurtling; **4:5 "pool"** → spool.
- **4:8 "In the 1980s, the first commercial airbags appeared"** — GM offered airbags in 1973–76
  (Oldsmobile Toronado, Buick/Cadillac "Air Cushion Restraint"); Mercedes W126 S-Class, 1981, in
  Europe. Early car-airbag patents: Hetrick, US 2,649,311 (filed 1952, granted 1953),
  https://patents.google.com/patent/US2649311A/en. **"~30 %" fatality reduction** — NHTSA's
  evaluations give 25.3 % for belted drivers in frontal crashes with energy-absorbing steering
  columns: Kahane, *Lives Saved by Vehicle Safety Technologies…, 1960 to 2012*, DOT HS 812 069
  (2015), https://crashstats.nhtsa.dot.gov/Api/Public/ViewPublication/812069. "other vice" →
  otherwise.
- **4:9 "Seat Belt Bucket Switch"** → Buckle.
- **4:13 "Mostly graphene is used as a conductor in IC"** — wrong. Hall ICs are monolithic
  silicon (CMOS/BiCMOS); discrete Hall elements use GaAs or InSb. Source: Allegro, *Hall-Effect
  IC Applications Guide*,
  https://www.allegromicro.com/en/insights-and-innovations/technical-documents/hall-effect-sensor-ic-publications/hall-effect-ic-applications-guide.
  "Up to 100 kHz" is device-specific, not a property of Hall ICs.
- **4:18 sodium azide** — dated: azide propellants were replaced from the late 1990s by
  non-azide (guanidine nitrate and similar) and hybrid stored-gas inflators; the Takata
  recall concerned phase-stabilized ammonium nitrate. The NaN3 + KNO3 chemistry is also
  misstated (NaN3 decomposes to Na + N2; KNO3 consumes the sodium).
- **4:21 "Deactivation off airbags"** → of. US basis: 49 CFR Part 595,
  https://www.ecfr.gov/current/title-49/subtitle-B/chapter-V/part-595.
- **4:23 "1794 Newton"** — Newton's corpuscular theory is in *Opticks*, 1704; Huygens proposed a
  wave theory (1690), not just an ether.
- **4:26** — fog is Mie scattering (droplets ≫ wavelength), so the Rayleigh paragraph does not
  support the "no magic color" conclusion; the speaker note states the correct reason.
- **4:27 "Centre"** → Center (US English); **4:36 "breaking", "Break pedal"** → braking, brake.
  The regulated function in UN R48 is the emergency stop signal (stop lamps flashing at about
  4 Hz), not progressive brightness.
- **4:38 "Future of lightning"** → lighting. Underlying work: CMU Illumination and Imaging Lab,
  programmable headlight, https://www.cs.cmu.edu/~ILIM/projects/IL/smartHeadlight/.
- **5:3 "HVAC was first introduced into automobiles in the early 1960s … available in most of
  the high-end vehicles today"** — factory air conditioning dates from Packard, 1939–40; A/C is
  standard on nearly all new cars today.
- **5:5 R134a** — boiling point (−26 °C at 1 atm) correct, "celsia" typo; R134a is banned in new
  EU car models since 2011 and all new cars since 2017 (GWP > 150), replaced by R1234yf or R744.
  Source: Directive 2006/40/EC, https://eur-lex.europa.eu/eli/dir/2006/40/oj.
- **5:7 "emisions"** → emissions.
- **5:20 EV consumption** — units inconsistent: O_F and O_V are forces (missing ·v), O_Z and O_S
  are powers; O_Z omits the rotating-mass factor. Belongs to the EV lecture.

## 3. What can be reused as-is

| Slide | Reuse in | Why |
|---|---|---|
| 5:26 Aly pipeline picture | L7 IPM | real image → IPM → filter → threshold strip; cite the paper |
| 5:15 Doppler figure | L7 radar | fine after correcting units and adding the factor 2 |
| 5:8 TIR geometry | L7 rain sensor | physics correct |
| 4:16–17 OCS diagrams | L7 occupant classification | one combined slide |
| 5:23 Bosch ACC video | L8 ACC | check license and age (radar generation) before showing |
| 5:24–25 LDW/LKS feedback list | L8 lane keeping | as the HMI half; controller added from gaps |
| 4:7 active belt | L8 pre-crash slide | concept correct, add AEB timing |

## 4. Gaps to fill from outside sources

| Gap (lecture) | Suggested sources |
|---|---|
| FMCW radar: chirp, beat frequency, range/velocity FFT, resolution, MIMO angle; 77–81 GHz (L7) | Iovescu & Rao, TI, *The fundamentals of millimeter wave radar sensors*, https://www.ti.com/lit/pdf/spyy005; Patole et al., *IEEE SPM* 2017, https://doi.org/10.1109/MSP.2016.2628914; TI *Programming Chirp Parameters in TI Radar Devices* (SWRA553A), https://www.ti.com/lit/pdf/swra553 |
| Lidar: ToF, 905 vs 1550 nm, scanning/flash/FMCW lidar, eye safety (L7) | Li & Ibanez-Guzman, *IEEE SPM* 2020, https://arxiv.org/abs/2004.08467; Roriz et al., *IEEE T-ITS* 2022, https://doi.org/10.1109/TITS.2021.3086804; IEC 60825-1:2014, https://webstore.iec.ch/en/publication/3587 |
| Pinhole model, K, extrinsics, distortion, calibration (L7) | Hartley & Zisserman, *Multiple View Geometry*, 2nd ed., https://www.robots.ox.ac.uk/~vgg/hzbook/; Zhang, "A flexible new technique for camera calibration", *IEEE TPAMI* 22(11), 2000, https://doi.org/10.1109/34.888718 |
| Inverse perspective mapping / bird's-eye view (L7) | Mallot et al., "Inverse perspective mapping simplifies optical flow computation and obstacle detection", *Biol. Cybern.* 64, 1991, https://doi.org/10.1007/BF00201978; Bertozzi & Broggi, "GOLD", *IEEE TIP* 7(1), 1998, https://doi.org/10.1109/83.650851 |
| Four-camera surround view stitching (L7) | Zhang et al. (TI), "A Surround View Camera Solution for Embedded Systems", CVPR Workshops 2014, https://doi.org/10.1109/CVPRW.2014.103 |
| Object detection: hand-crafted → CNN (L7) | Viola & Jones, CVPR 2001, https://doi.org/10.1109/CVPR.2001.990517; Dalal & Triggs, HOG, CVPR 2005, https://doi.org/10.1109/CVPR.2005.177; Ren et al., Faster R-CNN, https://arxiv.org/abs/1506.01497; Redmon et al., YOLO, https://arxiv.org/abs/1506.02640 |
| Kalman tracking (L7) | Kalman, "A New Approach to Linear Filtering and Prediction Problems", *J. Basic Eng.* 82, 1960, https://doi.org/10.1115/1.3662552; Thrun, Burgard & Fox, *Probabilistic Robotics* (MIT Press, 2005), ch. 3 |
| Time-gap ACC, FSRA (L8) | ISO 15622:2018 §6.2, https://www.iso.org/standard/71515.html (preview with §6.2.3.1: https://cdn.standards.iteh.ai/samples/71515/46b6e07bde1f4c6f91cd143563bdc70f/ISO-15622-2018.pdf). Deceleration and jerk limits are in the paid part; not verified here |
| AEB with TTC staging, Euro NCAP test design (L8) | Euro NCAP *Crash Avoidance – Frontal Collisions Protocol* v1.1 (Oct 2025, applies from Jan 2026; TTC definition, T0 = TTC 4 s, FCW green band ≥ 1.7 s TTC), https://cdn.euroncap.com/cars/assets/euro_ncap_protocol_crash_avoidance_frontal_collisions_v11_bc661b4bdc.pdf; earlier *AEB Car-to-Car Test Protocol* v4.3, https://cdn.euroncap.com/media/79864/euro-ncap-aeb-c2c-test-protocol-v43.pdf; legal minimum: GSR 2019/2144 Art. 7(2), https://eur-lex.europa.eu/eli/reg/2019/2144/oj |
| Lane keeping with look-ahead controller (L8) | Snider, *Automatic Steering Methods for Autonomous Automobile Path Tracking*, CMU-RI-TR-09-08, 2009 (pure pursuit, Stanley), https://www.ri.cmu.edu/publications/automatic-steering-methods-for-autonomous-automobile-path-tracking/; Rajamani, *Vehicle Dynamics and Control*, 2nd ed. (Springer, 2012), lateral control chapters; ELKS requirements: Regulation (EU) 2021/646, https://eur-lex.europa.eu/eli/reg/2021/646/oj |
| String stability (L8) | Swaroop & Hedrick, "String stability of interconnected systems", *IEEE TAC* 41(3), 1996, https://doi.org/10.1109/9.486636; Ploeg, van de Wouw & Nijmeijer, "Lp string stability of cascaded systems: application to vehicle platooning", *IEEE TCST* 22(2), 2014, https://doi.org/10.1109/TCST.2013.2258346 |
| AEB → reversible pretensioner handover (L8) | Mercedes PRE-SAFE (2002 W220), https://www.automotiveworld.com/news-releases/40-years-ago-mercedes-benz-launched-the-drivers-airbag-and-seat-belt-tensioner-in-series-production/; Euro NCAP Advanced dossier, https://cdn.euroncap.com/media/2067/2010-mercedes-benz-pre-safe.pdf |
| EU mandatory ADAS set and dates (L8) | Regulation (EU) 2019/2144, Arts. 6–7 and Annex II (date codes: B = 6 Jul 2022 types / 7 Jul 2024 registrations; C = 7 Jul 2024 / 7 Jul 2026), https://eur-lex.europa.eu/eli/reg/2019/2144/oj; ISA: Delegated Regulation (EU) 2021/1958, https://eur-lex.europa.eu/eli/reg_del/2021/1958/oj |
| SAE levels (L9) | SAE J3016_202104, *Taxonomy and Definitions for Terms Related to Driving Automation Systems for On-Road Motor Vehicles*, https://www.sae.org/standards/content/j3016_202104/ |
| Level 3 in production, UN R157 (L9) | UN R157 (ALKS; 01 series, in force 4 Jan 2023, up to 130 km/h and lane changes), text via https://unece.org (blocks scripted fetch); Mercedes DRIVE PILOT 95 km/h KBA approval, lidar in the grille, https://group.mercedes-benz.com/innovation/product-innovation/autonomous-driving/drive-pilot-95-kmh.html |
| Tesla camera-only (L9) | Tesla, "Tesla Vision Update: Replacing Ultrasonic Sensors with Tesla Vision" (radar removed from Model 3/Y in 2021, ultrasonic from 2022), https://www.tesla.com/en_eu/support/transitioning-tesla-vision |
| Fusion stacks and production sensor maps (L9) | Waymo 6th-generation Driver (13 cameras, 4 lidar, 6 radar, external audio receivers), https://waymo.com/blog/2024/08/meet-the-6th-generation-waymo-driver; Mercedes DRIVE PILOT page above; Mobileye technology overview (camera-first, radar/lidar redundancy), https://www.mobileye.com/technology/ |
| Adaptive driving beam (L7 item) | NHTSA final rule, 87 FR 9916 (22 Feb 2022), https://www.govinfo.gov/content/pkg/FR-2022-02-22/html/2022-02451.htm |
| Occupant classification regulation (L7 item) | FMVSS 208, 49 CFR 571.208, https://www.ecfr.gov/current/title-49/subtitle-B/chapter-V/part-571/subpart-B/section-571.208 |
