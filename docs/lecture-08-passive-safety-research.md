# Lecture 08 closing section: when everything else fails (crash and post-crash)

Research notes for the passive-safety closing section of Lecture 8 (after ACC, AEB, brake-or-steer,
reversible pretensioner, active suspension, LKA, ISA). Web research done 2026-12-13.

**Confidence tags**

- **primary**: I read the number or rule in the source text myself (regulation, protocol, supplier
  page, peer-reviewed paper, patent).
- **secondary**: it comes from a summary that cites a primary source, and the summary is named.
- **derived**: my own arithmetic from primary numbers. The working is shown.
- **unconfirmed**: I could not confirm it from any primary source I opened. Do not put it on a slide
  as a fact.

Regulation text was read from the EU Official Journal copies. Those say that only the original
UN/ECE text is legally binding. That does not change any number.

## Sources used

| Short name | Document | Version / date | URL |
|---|---|---|---|
| FMVSS 208 | 49 CFR 571.208 Occupant crash protection | CFR 10-1-2023 edition | https://www.govinfo.gov/content/pkg/CFR-2023-title49-vol6/pdf/CFR-2023-title49-vol6-sec571-208.pdf |
| FMVSS 226 | 49 CFR 571.226 Ejection mitigation | CFR 10-1-2023 edition | https://www.govinfo.gov/content/pkg/CFR-2023-title49-vol6/pdf/CFR-2023-title49-vol6-sec571-226.pdf |
| R16 | UN Regulation No 16 (safety belts, restraint systems, belt reminders), OJ L 109, 27.4.2018 | 07 series consolidated | https://eur-lex.europa.eu/legal-content/EN/TXT/PDF/?uri=CELEX:42018X0629 |
| R94 | UN Regulation No 94 (frontal offset), OJ 2018 | 03 series, in force 18 Jun 2016 | https://eur-lex.europa.eu/legal-content/EN/TXT/PDF/?uri=CELEX:42018X0178 |
| R137 | UN Regulation No 137 (full-width frontal) [2021/1862] | 02 series, in force 9 Jun 2021 | https://eur-lex.europa.eu/legal-content/EN/TXT/PDF/?uri=CELEX:42021X1862 |
| R95 | UN Regulation No 95 (lateral collision) [2026/1095] | Suppl. 1 to 06 series, in force 12 Jun 2025 | https://eur-lex.europa.eu/eli/datpro/2026/1095/oj/eng/pdf |
| R127 | UN Regulation No 127 (pedestrian) [2025/460] | Suppl. 2 to 04 series, in force 17 May 2025 | https://eur-lex.europa.eu/eli/reg/2025/460/oj/eng/pdf |
| R160 | UN Regulation No 160 (event data recorder) [2021/1215], OJ L 265, 26.7.2021 | 01 series | https://eur-lex.europa.eu/legal-content/EN/TXT/PDF/?uri=CELEX:42021X1215 |
| GSR | Regulation (EU) 2019/2144 (General Safety Regulation) | OJ L 325, 16.12.2019 | https://eur-lex.europa.eu/legal-content/EN/TXT/PDF/?uri=CELEX:32019R2144 |
| EDR DA | Commission Delegated Regulation (EU) 2022/545 (EDR for M1/N1) | 2022 | https://eur-lex.europa.eu/legal-content/EN/TXT/PDF/?uri=CELEX:32022R0545 |
| eCall | Regulation (EU) 2015/758 (112-based eCall) | OJ L 123, 19.5.2015 | https://eur-lex.europa.eu/legal-content/EN/TXT/PDF/?uri=CELEX:32015R0758 |
| eCall DA | Commission Delegated Regulation (EU) 2017/79 (eCall technical requirements, test procedures) | OJ L 12, 17.1.2017 | https://eur-lex.europa.eu/legal-content/EN/TXT/PDF/?uri=CELEX:32017R0079 |
| Dir 2003/20 | Directive 2003/20/EC (compulsory belt and child-restraint use) | OJ L 115, 2003 | https://eur-lex.europa.eu/legal-content/EN/TXT/PDF/?uri=CELEX:32003L0020 |
| eCall RP | EU Rolling Plan for ICT standardisation, eCall chapter | 2026 | https://interoperable-europe.ec.europa.eu/collection/rolling-plan-ict-standardisation/ecall-rp-2026 |
| NCAP-FI | Euro NCAP Crash Protection Frontal Impact Protocol | v1.2, July 2026 | https://cdn.euroncap.com/cars/assets/Euro_NCAP_Protocol_Crash_Protection_Frontal_Impact_v1_2_7f33c197c2.pdf |
| NCAP-SI | Euro NCAP Crash Protection Side Impact Protocol | v1.2, July 2026 | https://cdn.euroncap.com/cars/assets/Euro_NCAP_Protocol_Crash_Protection_Side_Impact_v1_2_310a585f8c.pdf |
| NCAP-PC | Euro NCAP Post Crash (Rescue and Extrication) Protocol | v1.2, August 2026 | https://cdn.euroncap.com/cars/assets/Euro_NCAP_Protocol_Post_Crash_v1_2_b04c4c3356.pdf |
| NCAP-VRU | Euro NCAP Crash Protection Vulnerable Road User Impact Protocol | v1.2, July 2026 | https://cdn.euroncap.com/cars/assets/Euro_NCAP_Protocol_Crash_Protection_Vulnerable_Road_User_Impact_v1_2_d8859cbe57.pdf |
| Bosch ACU | Bosch Mobility, airbag control unit product page | read 2026-12-13 | https://www.bosch-mobility.com/en/solutions/control-units/airbag-control-unit/ |
| Bosch history | Bosch Mobility news, "Groundbreaking passenger protection" (electronic airbag control unit) | read 2026-12-13 | https://www.bosch-mobility.com/en/company/current-news/groundbreaking-passenger-protection/ |
| Bosch PPS | Bosch peripheral pressure sensor (door) | read 2026-12-13 | https://www.bosch-mobility.com/en/solutions/sensors/peripheral-pressure-sensor/ |
| Bosch PTS | Bosch pressure tube sensor (pedestrian) | read 2026-12-13 | https://www.bosch-mobility.com/en/solutions/sensors/pressure-tube-sensor/ |
| Autoliv PSS | Autoliv Pyro Safety Switch brochure | 2026 | https://www.autoliv.com/sites/autoliv/files/2026-08/PSSfolder_2026_automotive_ENG.pdf |
| Autoliv airbags | Autoliv airbag product page | read 2026-12-13 | https://www.autoliv.com/products/airbags |
| Gabler 2008 | Gabler & Hinch, "Evaluation of advanced air bag deployment algorithm performance using event data recorders", Annals of AAAM 52 (2008) | 2008, abstract read via Europe PMC | https://pmc.ncbi.nlm.nih.gov/articles/PMC3256779/ |
| US5684701 | US patent 5,684,701 "Method and apparatus for sensing a vehicle crash" (the "5 inch minus 30 ms" sensing criterion) | 1997 | https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/5684701 |
| US7318607 | US patent 7,318,607 "Adaptive restraint system with retractor pretensioner", Autoliv ASP | filed 2004 | https://patents.google.com/patent/US7318607 |
| MB PRE-SAFE | Mercedes-Benz Group, "Accident-free driving" (PRE-SAFE history) | read 2026-12-13 | https://group.mercedes-benz.com/innovation/product-innovation/technology/accident-free-driving.html |
| IIHS belts | IIHS research topic "Seat belts" (cites NHTSA) | read 2026-12-13 | https://www.iihs.org/research-topics/seat-belts |
| IIHS airbags | IIHS research topic "Airbags" (cites NHTSA, Kahane) | read 2026-12-13 | https://www.iihs.org/research-topics/airbags |
| NHTSA 812683 | NHTSA, "Lives Saved in 2017 by Restraint Use and Minimum-Drinking-Age Laws", DOT HS 812 683 | March 2019 | https://crashstats.nhtsa.dot.gov/Api/Public/Publication/812683 |

Blocked for automated reading: nhtsa.gov, crashstats.nhtsa.dot.gov, www-nrd.nhtsa.dot.gov, ecfr.gov,
unece.org, volvocars.com media and press.zf.com all returned 403. Numbers from those sites are
marked secondary at best.

---

## 1. Crash physics

### 1.1 Test speeds that define "a typical frontal crash"

| Test | Speed | Source |
|---|---|---|
| FMVSS 208 belted rigid barrier, 50th male and 5th female | up to and including 56 km/h (35 mph) | FMVSS 208 S5.1.1(b), S16.1 (primary) |
| FMVSS 208 unbelted rigid barrier (advanced airbag rule) | 32 to 40 km/h (20 to 25 mph) | FMVSS 208 S5.1.2(b) (primary) |
| UN R94 offset deformable barrier, 40 % overlap | 56 km/h (−0/+1) | R94 Annex 3, overlap 40 % ± 20 mm; speed "56 − 0/+1 km/h" (primary) |
| UN R137 full-width rigid barrier | 50 km/h (−0/+1) | R137 Annex 3 (primary) |
| Euro NCAP 2026 offset MPDB (car vs moving trolley) | 50 km/h | NCAP-FI scoring table (primary); the 1400 kg trolley mass is in CP 101, which I could not open (**unconfirmed**) |
| Euro NCAP 2026 full-width deformable barrier | 50 km/h | NCAP-FI (primary for the test; speed from Euro NCAP 2026 press release, secondary) |
| Euro NCAP 2026 sled/virtual load cases | 35, 50 and 56 km/h with HIII 5th/50th/95th | NCAP-FI scoring table (primary) |

### 1.2 Crash pulse: a regulated one you can put in a model

UN R16 (belt approval sled test) gives a full deceleration corridor for a 50 km/h frontal pulse. It
is the cleanest primary-source "typical crash pulse" available.

R16 paragraph 7.7.1 and Annex 8 (primary):

- Trolley speed at impact 50 km/h ± 1 km/h. Stopping distance 40 cm ± 5 cm. Trolley mass with
  inert load 455 kg ± 20 kg.
- Deceleration must stay inside this corridor (CFC 60):

| Time (ms) | Low corridor (g) | High corridor (g) |
|---|---|---|
| 0 | – | 20 |
| 10 | 0 → 15 | – |
| 15 | 20 | – |
| 18 | – | 32 |
| 25 | 26 | – |
| 45 | 26 | – |
| 55 | 20 | – |
| 60 | 0 | 32 |
| 80 | – | 0 |

So the vehicle pulse is roughly a plateau of **20 to 32 g lasting 60 to 80 ms**, and the vehicle
stops in about **0.4 m**.

**Derived check** (simple trapezoid fitted inside that corridor: ramp to 29 g in 20 ms, hold to 50 ms,
ramp to 0 at 70 ms, from 50 km/h): vehicle stops at about 63 ms, mean deceleration about 22 g,
vehicle travel about 0.48 m. That travel is just outside R16's 0.45 m tolerance, so a real fit wants
a slightly more front-loaded pulse.

**Derived, 56 km/h**: if the front end crushes 0.6 m at constant deceleration, the mean is
v²/(2d) = 15.6²/(2 × 0.6) ≈ 202 m/s² ≈ **21 g over about 77 ms**. The 0.6 m crush depth is my
assumption, not a sourced number.

Mercedes-Benz states that an actual crash takes about **120 ms** (image caption on MB PRE-SAFE
page; primary but only a caption).

**Unconfirmed**: fleet statistics for US NCAP 56 km/h pulses (peak, mean, duration) are in Wu, Shi
and Beaudet, SAE 2020-01-0986, "Analysis of Vehicle Front Impact Pulse Severity in US NCAP". The
abstract has no numbers and the paper is paywalled.

### 1.3 Ride-down: why belt and airbag spread the stopping distance

The point for the slide: the occupant's speed has to go from 56 km/h to zero. The only question is
over what distance.

**Derived** (ΔV = 15.6 m/s, constant deceleration a = ΔV²/(2d)):

| Occupant stopping distance d | Mean deceleration |
|---|---|
| 0.05 m (unbelted, hits a stopped dash) | ≈ 250 g |
| 0.3 m (belt and airbag stroke only, vehicle already stopped) | ≈ 41 g |
| 0.6 m (perfectly coupled to the crushing car, no slack) | ≈ 21 g |
| 0.9 m (crush 0.6 m + restraint stroke 0.3 m) | ≈ 14 g |

A belted occupant couples to the car early ("rides down" the crush). Pretensioner removes slack so
the coupling starts earlier. Load limiter and airbag then add controlled stroke. Compare with the
chest limit of 60 g (below).

R16 paragraph 6.4.1.3.2 (primary): in the 50 km/h sled test, the dummy's forward displacement must
be **80 to 200 mm at the pelvis** and **100 to 300 mm at the chest**. Paragraph 6.4.1.3.3 allows more
chest travel on a seat with a frontal airbag, provided the chest reference point is at **no more than
24 km/h when it has moved 300 mm**.

### 1.4 Injury criteria and limits

FMVSS 208 (primary):

| Criterion | 50th male (Hybrid III) | 5th female | Section |
|---|---|---|---|
| HIC15 | ≤ 700 | ≤ 700 | S6.2(b), S15.3.2 |
| Chest resultant acceleration | ≤ 60 g, except intervals totalling ≤ 3 ms | same | S6.3, S15.3.3 |
| Chest deflection (sternum to spine) | ≤ 63 mm | ≤ 52 mm | S6.4(b), S15.3.4 |
| Femur axial force | ≤ 10 kN (2250 lb) | ≤ 6805 N | S6.5, S15.3.5 |
| Nij (each of 4 modes) | ≤ 1.0 | ≤ 1.0 | S6.6(a), S15.3.6 |
| Neck peak tension / compression | 4170 N / 4000 N | 2620 N / 2520 N | S6.6(b)(c), S15.3.6 |

HIC formula (FMVSS 208 S6.2): HIC = max over t1, t2 of (t2 − t1) · [ (1/(t2 − t1)) ∫ a_r dt ]^2.5,
with a_r the resultant head acceleration in g and (t2 − t1) ≤ 15 ms for HIC15 (≤ 36 ms for the older
HIC36 limit of 1000).

UN R94 03 series, paragraph 5.2.1 (primary): HPC ≤ 1000; head resultant ≤ 80 g for more than 3 ms
cumulative; **ThCC (thorax compression) ≤ 42 mm** (5.2.1.4); V·C ≤ 1.0 m/s (5.2.1.5); tibia
compression ≤ 8 kN (5.2.1.7). The 03 series lowered ThCC from 50 mm to 42 mm (globalautoregs
summary, secondary).

UN R137 02 series, paragraph 5.2.1 (primary): 50th male HPC ≤ 1000, 80 g/3 ms, neck tension ≤ 3.3 kN,
ThCC ≤ 42 mm, V·C ≤ 1.0 m/s, femur ≤ 9.07 kN. 5th female ThCC **≤ 34 mm** (M1) / 42 mm (N1), neck
tension ≤ 2.9 kN, femur ≤ 7 kN.

UN R95 06 series, paragraph 5.2.1 (primary, side impact, 950 kg MDB at 50 km/h): HPC ≤ 1000, rib
deflection ≤ 42 mm, VC ≤ 1.0 m/s, pubic symphysis ≤ 6 kN, abdominal ≤ 2.5 kN internal (4.5 kN
external). Barrier mass "950 ± 20 kg" (Annex 5 para 1.2), speed "50 ± 1 km/h" (Annex 4).

---

## 2. Restraint chain timeline in a frontal crash

### 2.1 What the sources actually give

| Event | Time | Tag and source |
|---|---|---|
| ACU fire decision, frontal | about 10 ms after impact | primary, Bosch history page ("the trigger algorithm ... decides in about 10 ms") |
| Frontal airbag fully inflated | within about 30 ms after the decision | primary, Bosch history page |
| Required time-to-fire rule of thumb | fire 30 ms before the unbelted occupant has moved 5 in (127 mm) relative to the car, because the bag needs about 30 ms to inflate | primary (industry patent), US5684701, background section |
| Side airbag fire decision | under 5 ms | primary, Bosch PPS page |
| Side and curtain airbags inflated | within the first 10 to 20 ms of the side crash | secondary, IIHS airbags page |
| Pedestrian (active hood/windshield airbag) trigger | 10 to 15 ms after impact | primary, Bosch PTS page |
| Advanced driver airbag, 50 % probability of first stage firing | longitudinal ΔV ≈ 9 mph (≈ 14 km/h) | primary, Gabler 2008 (164 NASS/CDS EDR cases) |
| Advanced driver airbag, 50 % probability of both stages firing | ΔV ≈ 26 mph (≈ 42 km/h) | primary, Gabler 2008 |
| Crash over | about 120 ms | primary (caption), MB PRE-SAFE page |

**Derived cross-check** with the R16-fitted pulse in 1.2 (unbelted occupant in free flight, vehicle
decelerating): relative displacement reaches 127 mm at about **39 ms** and 300 mm at about **56 ms**.
The 5 in − 30 ms rule then asks for a fire decision by about **9 ms**. This matches Bosch's
"about 10 ms" decision time.

### 2.2 Timeline for the slide (illustrative, 50–56 km/h rigid frontal)

| t (ms) | Event | Status |
|---|---|---|
| 0 | First contact | – |
| ~ 5–10 | Up-front sensors and central accelerometer cross threshold; ACU decision | Bosch 10 ms (primary) |
| ~ 10–20 | Pyrotechnic belt pretensioner fires, slack removed | timing **unconfirmed**, see 4.2 |
| ~ 10–40 | Driver bag inflates; full at about decision + 30 ms | Bosch (primary) |
| ~ 40–60 | Occupant chest reaches the bag (127 mm at ~39 ms, 300 mm at ~56 ms) | derived |
| ~ 40–80 | Load limiter yields at its set force; bag vents through vent holes | **unconfirmed** timing |
| ~ 60–80 | Vehicle at rest | R16 corridor (primary) |
| ~ 100–120 | Occupant rebounds; event over | MB caption (primary) |

**Unconfirmed**: separate inflation times for driver vs passenger bags (passenger bag is larger and
usually quoted as slower, around 40–50 ms, but I found no primary source), time of occupant contact
with the bag, venting start, and load-limiter onset. No supplier page I could open gives them.

---

## 3. Airbag control unit and sensing

### 3.1 Hardware (Bosch ACU page, primary)

- Central ACU contains high-g accelerometers; optional rollover sensors; "AB plus" variant shares
  ESP inertial sensors; optional 6-D set (angular rate and acceleration in all three axes).
- Up to **12 PSI5 peripheral sensor interfaces** (premium up to 18) and up to **32 firing loops**
  (premium up to 48).
- Pressure sensors detect side crashes. Acceleration sensors detect front, side and rear crashes and
  rollovers. Newer algorithm based on kinetic energy absorption in the crash (KEC).
- Can act as event data recorder; software extensions for occupant classification and pedestrian
  protection. Safety concept to ISO 26262.

Bosch history page (primary): first electronic airbag control unit in series production December
1980 (Mercedes-Benz S-Class), controlling one driver airbag and a belt tensioner. More than 250
million units built since. Current generation handles up to 48 restraint devices. More than 1.8
million crash simulations to calibrate a unit for one vehicle model. The algorithm classifies crash
type and severity and must tell hard braking or a curb strike from a severe crash.

### 3.2 Sensors

| Sensor | Where | What it measures | Source |
|---|---|---|---|
| Central accelerometers (x, y), safing/plausibility path | ACU, tunnel | vehicle deceleration, ΔV by integration | Bosch ACU (primary) |
| Up-front / peripheral acceleration sensor (PAS) | front structure, B-pillar, sills | one- or two-axis acceleration near the crush zone, early severity signal | Bosch PAS page (search summary, secondary) |
| Peripheral pressure sensor | inside door cavity | pressure rise from door deformation; range 50–126.5 kPa, change −5 % to +15 % | Bosch PPS (primary) |
| Angular rate (roll) + lateral/vertical acceleration | ACU | rollover | Bosch ACU (primary) |
| Pressure tube | front bumper | pedestrian leg impact | Bosch PTS (primary) |

Bosch PPS (primary): the side has a very short crumple zone, so the ACU must decide "in less than
five milliseconds". The door pressure sensors confirm the decision faster than lateral accelerometers
inside the ACU and separate a real impact from harmless impulses better. Two or four are used per
car, together with PAS on structural members.

### 3.3 How the fire decision works (principle)

- Thresholds on velocity change and its rate, computed from integrated acceleration, with crash type
  classified from front and central sensor signals. A patent example: once acceleration exceeds a
  threshold, the algorithm estimates deployment time and ΔV by integrating acceleration and decides
  first stage only or both stages (US 6,512,969, search summary, secondary).
- No-fire events the algorithm must reject: hard braking, curb strikes (Bosch history, primary),
  potholes, rough road, door slams (**unconfirmed** in a primary source, but standard).
- Plausibility: an independent safing sensor or second channel must agree before firing. Bosch says
  the safety concept follows ISO 26262 but gives no details (primary for ISO 26262, **unconfirmed**
  for the safing architecture).

### 3.4 Must-fire / no-fire boundary

| Statement | Number | Source |
|---|---|---|
| Frontal airbags designed for crashes equivalent to a rigid barrier at | 8 to 14 mph (13 to 23 km/h) or higher; ≈ striking a parked car of similar size at 16 to 28 mph | NHTSA consumer page, via search summary (secondary; nhtsa.gov blocked) |
| Unbelted occupant: typical deployment | rigid wall 10–12 mph (16–19 km/h) | IIHS airbags (secondary) |
| Belted occupant: typical deployment | about 16 mph (26 km/h) | IIHS airbags (secondary) |
| Narrow object (pole, tree) | as low as 8 mph | IIHS airbags (secondary) |
| Side airbags, vehicle-to-vehicle | about 18 mph | IIHS airbags (secondary) |
| Field data, first stage 50 % probability | ΔV 9 mph | Gabler 2008 (primary) |
| Field data, both stages 50 % probability | ΔV 26 mph | Gabler 2008 (primary) |
| Field anomalies | deployments at ΔV as low as 3–4 mph; non-deployments above 26 mph; possibly late deployments | Gabler 2008 (primary) |

### 3.5 Dual-stage inflators

Advanced (FMVSS 208 compliant) systems use multi-stage inflators: stage 1 alone for low severity,
both stages (simultaneous or with a short delay) for high severity. Belt use moves the threshold
(IIHS: belted occupants get a higher threshold). The 50 % both-stage point at 26 mph ΔV (Gabler
2008, primary) is the best field number. The stage-2 delay in ms is **unconfirmed**.

### 3.6 Time budget

Frontal: about 10 ms to decide, about 30 ms to inflate, within the roughly 40 ms before the occupant
has moved 127 mm (Bosch primary + derived). Side: under 5 ms to decide (Bosch primary) because
there are only a few centimeters of door and the occupant is struck almost immediately.

---

## 4. Seat belts

### 4.1 Retractor locking, UN R16 paragraph 6.2.5.3 (primary)

| Requirement | Type 4 (car) | Type 4N (commercial) |
|---|---|---|
| Must lock at vehicle deceleration of | 0.45 g | 0.85 g |
| Must not lock at webbing acceleration below | 0.8 g | 1.0 g |
| Must lock when webbing acceleration (multi-sensitivity) is at least | 3.0 g | 3.0 g |
| Must not lock when sensor tilted | ≤ 12° | ≤ 12° |
| Must lock when sensor tilted by more than | 27° | 40° |
| Webbing travel before lock | ≤ 50 mm | ≤ 50 mm |

So the belt has two sensors: **vehicle-sensitive** (pendulum or ball, 0.45 g) and **webbing-sensitive**
(fast pull-out, locks at 3.0 g webbing acceleration, and must stay free below 0.8 g so normal
movement is not blocked). Para 6.2.5.3.1.5: a retractor that depends on an external signal must lock
automatically if that signal or its power fails.

### 4.2 Pyrotechnic pretensioner

- Buckle pretensioner (pulls the buckle down, tightening lap and shoulder) vs retractor pretensioner
  (spins the spool back). Both are fired by the ACU. R160 records "time to deploy, pretensioner" as
  a data element (R160 para 2.41, primary).
- Timing and pull-in length: **unconfirmed**. Common teaching values are about 10 ms and about
  100 mm of webbing. The only primary text I found is patent prose: a Tsinghua University patent
  (US 7,635,150) implies roughly 100–150 mm of webbing for 50 mm of bracket travel. No supplier
  page gave a number.
- ZF's SPR8 "snake" pretensioner retractor family and ACR8 reversible motorized retractor exist
  (ZF press release 2018, title only from search; press.zf.com blocked, secondary).

### 4.3 Load limiter

| Number | Source |
|---|---|
| Two-level adaptive: low level preferably **2–3 kN**, high level preferably **5–6 kN**; the system picks between 5th percentile female and 50th percentile occupants | US7318607, Autoliv ASP, filed 2004 (primary, patent) |
| Typical single-level force about 4 kN (mid-size male) and 3 kN (small female) | a patent quoted in search results, assignee not confirmed (secondary) |
| ZF multi-stage load limiter (MSLL) that adapts to size and weight of the wearer, European launch expected 2025 | Autocar article (secondary) |

Physical idea for the slide: the torsion bar in the spool twists at a set torque, so shoulder belt
force flattens at the limit and the occupant moves forward into the airbag instead of the chest
taking the peak belt load.

### 4.4 Belt reminders, UN R16 paragraph 8.4 (primary)

- First level: visual warning for at least 30 s (front row) or 60 s (rear) when a belt is unfastened
  at ignition-on (8.4.2.3.1).
- Second level: visual plus audible for at least 30 s, triggered by one or more of: distance over a
  threshold of at most 500 m, speed over a threshold of at most 25 km/h, or running time over a
  threshold of at most 60 s (8.4.2.4.1).
- Short-term deactivation must be harder than buckling and unbuckling; it resets after 30 min off
  (8.4.5.1).

---

## 5. Occupant classification and suppression

### 5.1 FMVSS 208 advanced airbag options (primary)

For each front outboard passenger airbag, the manufacturer chooses per dummy:

| Occupant | Options | Section |
|---|---|---|
| Infant (12-month CRABI in rear-facing seats, newborn in car beds) | Option 1 automatic suppression, or Option 2 low-risk deployment | S19.2, S19.3 |
| 3-year-old child | automatic suppression, dynamic automatic suppression (DASS, out-of-position), or low-risk deployment | S21.2, S21.3, S21.4 |
| 6-year-old child | automatic suppression, DASS, or low-risk deployment | S23 |
| Driver, 5th female out-of-position | low-risk deployment (or DASS) | S25, S27.5.1 |

- Automatic suppression must deactivate the bag with the child dummies in the listed child seats and
  activate it with the 5th percentile adult female dummy (S21.2.1).
- Telltale: lights when the passenger bag is deactivated, labeled "PASSENGER AIR BAG OFF" or "PASS
  AIR BAG OFF" on or within 25 mm of the lamp; need not light when the seat is empty (S19.2.2).
- DASS (S27.2): a system that senses where the occupant is, moving or still, relative to the bag and
  suppresses it when the occupant is inside a manufacturer-defined automatic suppression zone.
- Manual passenger cut-off switch was allowed only for vehicles built before 1 Sep 2012 that have no
  usable rear seat (S4.5.4).

Inputs used in practice: buckle switch, seat-track position sensor, seat-weight or pressure mat
classification. IIHS (secondary) says weight sensors detect small occupants and child seats, and the
advanced rule was required by model year 2007.

### 5.2 EU rule on rear-facing child seats

- **Directive 2003/20/EC** amending 91/671/EEC, Art. 1, new Art. 2(2)(b) (primary): children may not
  be carried in a rear-facing child restraint on a passenger seat protected by a front airbag unless
  that airbag has been deactivated. The text adds "even in cases where the air bag is automatically
  deactivated in a sufficient manner", which reads oddly in the OJ. Check the consolidated text if
  you quote it.
- **UN R16 paragraphs 8.1.8–8.1.10** (primary): every seat with a frontal airbag needs a warning
  pictogram (at least 120 × 60 mm) against rear-facing child seats, on both faces of the passenger
  sun visor. The owner's manual must say "NEVER use a rearward facing child restraint on a seat
  protected by an ACTIVE AIRBAG in front of it, DEATH or SERIOUS INJURY to the CHILD can occur". Seats
  with automatic deactivation for rear-facing child seats are exempt.

### 5.3 Out-of-position risk

IIHS airbags (secondary, citing NHTSA): more than **290 deaths** from frontal airbag inflation in
low-speed crashes 1990–2008. Nearly 90 % were in vehicles built before 1998. Over 80 % of those
killed were unbelted or improperly restrained. More than 90 % of the passenger deaths were children
or infants. Depowered bags started with 1998 models.

---

## 6. Side, curtain, far-side airbags and rollover

- Side impact regulation: R95 MDB 950 kg at 50 km/h (primary, see 1.4).
- Euro NCAP 2026 (NCAP-SI, primary): AE-MDB test at **60 km/h** (15 points) and oblique pole at
  **32 km/h, 75°** (10 points), driver WorldSID 50th.
- **Far side** (NCAP-SI, primary): 10 points. Assessed by OEM virtual tests for AE-MDB and pole pulses
  (main and robustness load cases, impact angles 60°/75°/90°), validated by two sled tests. Score is
  based on head excursion against marked lines; the "yellow" limit is 125 mm inboard of the struck-side
  seat centerline. An occupant-to-occupant (driver vs passenger) head check in the full pole test
  rewards a center airbag. Failure of far-side restraints such as wrong center-airbag deployment
  disqualifies the far-side reward.
- Why side sensing must be faster: Bosch PPS says under 5 ms (primary); IIHS says side airbags inflate
  in the first 10–20 ms (secondary). Compare about 10 ms + 30 ms for frontal.
- **Rollover curtains**: rollover sensors can fire curtains before the car tips over, and curtains can
  stay inflated "10 or more seconds" (IIHS, secondary). The regulatory number: **FMVSS 226 S5.5**
  (primary) impacts a rollover-deploying curtain with an 18 kg headform at 20 km/h **1.5 s** after
  activation and at 16 km/h **6.0 s** after activation. The headform must not pass more than **100 mm**
  beyond the window plane (S4.2.1). Applies to all US vehicles built from 1 Sep 2017 (S4.1.2). (The
  18 kg impactor mass is from memory, **unconfirmed** here; speeds, times and the 100 mm limit are
  primary.)

---

## 7. Pedestrian protection: active bonnet and windshield airbag

- Regulation (R127, 04 series, primary): child and adult headforms at **9.7 m/s (35 km/h)** (Annex 5
  paras 4.6, 5.6); legform to bumper at **11.1 m/s (40 km/h)**. HIC ≤ 1000 over two thirds of the
  combined bonnet and windscreen test area and over two thirds of the bonnet area, ≤ 1700 elsewhere
  (para 5.2.1). R127 explicitly allows head-protection features such as "external airbag, deployable
  structure" if declared by the manufacturer.
- Sensing (Bosch PTS, primary): silicone air tube in the front bumper with a pressure sensor at each
  end, evaluated in the ACU over PSI5. Triggers an active hood or windshield airbag **within 10–15 ms**
  of impact. Bosch ACU page also lists acceleration-sensor-based pedestrian sensing.
- Continental: pressure tube system developed with Daimler, can be combined with acceleration
  sensing (Continental product page, search summary, secondary).
- Euro NCAP rules for deployable systems (NCAP-VRU section 3.2, primary):
  - Total response time TRT = sensing time + deployment time; it must be shown against the head
    impact time of each pedestrian stature (6-year-old, 5th female, 50th male, 95th male).
  - If the bonnet is fully deployed before head impact of the smallest relevant pedestrian at
    **45 km/h**, headform tests are done with the bonnet raised (3.2.3.2).
  - Must still protect just below the lower deployment threshold: HIC ≤ 1350 there, and ≤ 1000 on
    two thirds of the area (3.2.4.6–3.2.4.7).
  - Upper threshold: every deployable system must **initiate deployment at 50 km/h** or more; full
    deployment before head impact is not required at that speed (3.2.5.2).
  - Large-pedestrian check with a FlexPLI legform at 40 km/h (test matrix 3.2.2.5).
- Volvo pedestrian airbag (V40, 2012): seven sensors in the front, bonnet raised about 10 cm,
  pyrotechnic hinge release. The speed window of about 20–50 km/h appears on Volvo support pages,
  but the snippet was cut off (search summary, secondary; volvocars.com blocked, **unconfirmed**).
- Lower deployment threshold speed is manufacturer-specific; the common 20–25 km/h figure is
  **unconfirmed**.

---

## 8. After the crash

### 8.1 eCall

- Regulation (EU) 2015/758 (primary): all new M1/N1 **types** must have a permanently installed
  112-based eCall (Art. 4). It must trigger automatically "in the event of a severe accident, detected
  by activation of one or more sensors or processors" (Art. 5(2)) and also manually. It applies from
  **31 March 2018** (Art. 7 for type-approval, Art. 14 for application). Not traceable when idle; only the last three locations kept, to
  give position and direction of travel (Art. 6(4)–(5)). The MSD is defined by EN 15722 and nothing
  beyond it may be sent (Art. 6(8)).
- MSD content: time, location, driving direction and other vehicle data (eCall RP, primary for that
  phrase). EN 15722 fields also include the VIN, the propulsion/energy storage type, an optional
  number of passengers, and whether the call was automatic or manual (ETSI/CEN material via search,
  secondary; EN 15722 is paywalled).
- Survivability (2017/79, primary): the eCall unit must still send an MSD and hold a voice call after
  the R94 frontal and R95 side full-scale tests (Annex II, 2.3.1). Component sled pulse corridor:
  minimum curve 0 g at 10 ms, 65 g from 34 to 38 ms, 0 g at 46 ms; maximum curve 16 g at 0 ms, 77 g
  from 25 to 47 ms, 0 g at 60 ms (Annex I, 2.3 table).
- 4G/5G "NG eCall": new M1/N1 types from **1 January 2026** (Delegated Reg. (EU) 2024/1180), per eCall
  RP (primary). UN R144 is the UN equivalent (AECS), adopted 15 Nov 2017 (UN treaty listing via
  search, secondary); Euro NCAP accepts an R144 or 2015/758 approval (NCAP-PC 2.1, primary).
- Euro NCAP advanced eCall (NCAP-PC 2.1.1, primary): points for sending the likely number of
  occupants (from belt use), impact direction (front/side/rear/rollover) and ΔV. ΔV must match R160 or
  be recorded 0–0.25 s at 0.01 s intervals within ±10 %.

### 8.2 Doors, hazard lights, multi-collision braking, fuel

- R94 para 5.2.3–5.2.4 (primary): no door may open during the test; after impact the side doors must
  be **unlocked**. Cars with automatic door locking must be locked before impact and unlocked after.
  R94 5.2.5.1: after the test it must be possible to open at least one door per row (or move seats to evacuate occupants), for vehicles with a rigid roof.
- Euro NCAP (NCAP-PC 2.2.1, primary): hazard lights must come on automatically after **every** crash
  test (rear lights in MPDB/FW, non-struck-side lights in AE-MDB/pole).
- Multi-collision braking (NCAP-PC, primary): cannot be switched off; non-destructive test at 15 km/h
  must give at least **3 m/s²** with brake lights on from a simulated trigger signal.
- Euro NCAP extrication (NCAP-PC 3.2.1, primary): belt buckle must release at **no more than 60 N**
  after frontal tests and **100 N** after side tests. Points for opening doors from inside and outside
  after a low-voltage drop, tailgate opening, and window opening after submergence.
- Fuel supply cut-off: Bosch (history page, primary) says that after a collision the system can cut
  the fuel supply or, in an EV, disconnect the high-voltage battery, and that it passes crash data to
  systems such as eCall. R94 also limits fuel leakage after the test (not quoted here).

### 8.3 Electric vehicles: high-voltage disconnect and rescue

- Regulatory target (R94 para 5.2.8, Annex 11, primary): after the crash each HV bus must meet at least
  one of: voltage ≤ **30 V AC / 60 V DC**; low stored energy; physical protection; or isolation
  resistance ≥ **100 Ω/V (DC) or 500 Ω/V (AC)**. Measured **between 5 s and 60 s after impact**. "High
  voltage" means > 60 V DC or > 30 V AC (para 2.13). No more than 7 % of electrolyte (max 5.0 l
  outside the cabin) may spill in the 30 min after impact. R95 and R137 carry the same electrical
  safety block.
- How it is done: the ACU crash signal opens the battery contactors and/or fires a pyrotechnic fuse.
  Autoliv PSS brochure (primary): the trigger comes from the airbag control unit in a crash or from the
  BMS on a short circuit. Sequence: ECU/BMS signal at 0 ms, pyrotechnic charge about 0.35 ms, piston
  cuts busbar about 0.5 ms, arc at about 0.75 ms, current interrupted at about **1 ms**. Typical
  < 0.8 ms; other models < 2 ms.
- Euro NCAP extrication (NCAP-PC 3.1, primary): 11 points for energy isolation, of which 5 for
  **automatic** HV deactivation and 3 for two manual disconnects in different zones. Disconnect points
  must carry ISO 17840 markings. HV status must be visible to first responders. Points also for thermal
  propagation lead time under UN R100-03 (90 min treated as no propagation).
- Rescue sheets (NCAP-PC 1, primary): ISO 17840-1 layout, at most four A4 pages, one PDF per language.
  Emergency response guides follow ISO 17840-3.

### 8.4 Event data recorder

- Mandatory under GSR Art. 6(1)(g) (primary). Data "shortly before, during and immediately after a
  collision" must include speed, braking, position and tilt, the state of all safety systems, eCall,
  and active safety system inputs (Art. 6(4)(a)). It cannot be switched off, works as a closed loop
  that overwrites, is anonymized (no last four VIN digits, Art. 6(5)), and is readable by authorities
  only for accident research. Dates for M1/N1 (Annex II row E5, code B): new types from **6 July 2022**,
  all new registrations from **7 July 2024**.
- Technical content is UN R160 (EDR DA Art. 2, primary). R160 01 series (primary):
  - Pre-crash data: **−5.0 s to 0 s at 2 samples/s**: indicated speed, accelerator, service brake,
    engine rpm, ABS, ESC, steering input, longitudinal/lateral acceleration, and the status of
    **AEBS, ACC, cruise, lane-keeping and corrective steering** (Annex 4 Table 1). This links the EDR
    directly to the ADAS part of the lecture.
  - Crash data: ΔV longitudinal and lateral **0–250 ms at 100 samples/s**; deployment times of
    frontal, side and curtain airbags and pretensioners; belt status; passenger airbag suppression;
    occupant size class.
  - Trigger (para 5.3.1): ΔV > **8 km/h within 150 ms** (longitudinal or lateral), or firing of a
    non-reversible restraint or pedestrian system.
  - Lock (para 5.3.2): non-reversible restraint fired, or frontal ΔV > 25 km/h within 150 ms without a
    frontal restraint, or pedestrian system fired.
  - At least **3 events** stored (para 5.3). VIN, location, driver data and date/time are out of scope
    (para 1.3).

---

## 9. Link to the earlier ADAS sections

- **PRE-SAFE** (MB PRE-SAFE, primary): introduced **2002** (S-Class). When the car detects a critical
  situation before a crash, it tensions the front belts reversibly (first reversible belt
  tensioners), closes side windows and sunroof, and moves the passenger seat to a more upright
  position. 2005: linked to Brake Assist PLUS and inflates side bolsters of multicontour seats. 2006:
  radar-based; PRE-SAFE PLUS flashes the rear lights to warn following traffic of a rear-end crash.
  2016: **PRE-SAFE Impulse Side** moves the driver or passenger inward just before a side impact (air
  chambers in the seat backrest bolster, radar-triggered); **PRE-SAFE Sound** plays pink noise to
  trigger the ear's acoustic reflex before the airbag noise.
- Inputs: the same radar/camera brake-assist and AEB signals from earlier in the lecture. The
  reversible pretensioner is electric and can be reset; the pyrotechnic one is not. That is why the
  pre-crash stage can act on predictions and the in-crash stage cannot.
- EDR records AEBS/ACC/LKA status for the 5 s before the crash (R160, primary), so after-crash
  analysis can see what the ADAS was doing.
- Euro NCAP far-side and sled tests give points for restraint adaptivity (NCAP-FI, NCAP-SI, primary).
- **Predictive (pre-impact) airbag firing in production: none found.** ZF showed a "pre-crash external
  side airbag" prototype in June 2019. It deploys from the side sill about 150 ms before a predicted
  side impact, ZF claims up to 40 % lower injury severity, and no production date was given (ZF release
  on PR Newswire and trade press, secondary). PRE-SAFE Impulse Side inflates a seat bolster, not an
  airbag. Mercedes calls its rear-seat airbag reusable in a service note (secondary). Treat "no series
  car fires a pyrotechnic airbag before contact" as my finding (**unconfirmed** as a negative).

---

## 10. Effectiveness

| Number | Tag and source |
|---|---|
| Lap/shoulder belts cut fatal injury risk for front-seat car occupants by **45 %**, and in light trucks (SUVs, vans, pickups) by **60 %** | secondary: IIHS belts citing NHTSA (2017); same figures in NHTSA Traffic Safety Facts and Countermeasures That Work (search summaries) |
| Belts cut moderate-to-critical injury by **50 %** (cars) and **65 %** (light trucks) | secondary: IIHS belts citing NHTSA |
| Belts saved **14,955** lives in 2017 (occupants 5+); **2,549** more if everyone had been belted | secondary: NHTSA DOT HS 812 683 findings via search (crashstats blocked) |
| Frontal airbags saved **2,790** lives in 2017 (occupants 13+) | secondary: NHTSA DOT HS 812 683 via search |
| Frontal airbags cut driver deaths in frontal crashes by **29 %**, front passengers 13+ by **32 %** | secondary: IIHS airbags citing Kahane (2015), DOT HS 812 069 |
| Death-risk reduction, frontal crashes: belt + airbag **61 %**, belt alone 50 %, airbag alone 34 % | secondary: IIHS airbags citing "NHTSA estimate", no report named |
| Frontal airbags saved 4,330 lives in 2019; 70,059 total through 2019. Belts 20,443 in 2019; 457,578 in 1968–2019 | secondary: IIHS citing Kahane & Simons (2024). Different method from 812 683; do not mix the two series on one slide |
| Side curtain + torso airbags cut nearside death risk by **31 %**; combination head/torso bags 25 % | secondary: IIHS citing Kahane (2014) |
| All vehicle safety technologies saved **613,501** lives 1960–2012 | primary: Federal Register notice 80 FR (9 Feb 2015) of Kahane DOT HS 812 069 (https://www.govinfo.gov/content/pkg/FR-2015-02-09/pdf/2015-02547.pdf) |
| Autoliv: driver airbag reduces frontal fatalities about 25 % (belted) and serious head injury over 60 %; passenger airbag about 20 %; side airbags reduce chest injury risk about 25 % | primary (supplier claim, no study named): Autoliv airbags page |
| Bosch: airbag control units have saved up to 90,000 lives worldwide | primary (supplier claim citing WHO/NHTSA): Bosch ACU page |

---

## Suggested slide outline (7 slides, about 8 minutes)

1. **When everything else failed: 120 ms.** Bridge from AEB: the crash still happens, at reduced speed.
   R16 50 km/h pulse corridor (20–32 g, 60–80 ms, 0.4 m) as the one graph.
2. **Ride-down physics.** The stopping-distance table (250 g → 14 g). Injury limits: HIC15 700, chest
   60 g/3 ms, chest deflection 63/52 mm (FMVSS 208), ThCC 42/34 mm (R94/R137).
3. **The restraint chain in milliseconds.** Timeline: decision ~10 ms, bag full ~40 ms, chest into the
   bag ~40–55 ms, car stopped ~60–70 ms; the 5 in − 30 ms rule; pretensioner and load limiter (2–3 /
   5–6 kN two-level).
4. **The airbag control unit.** Sensors (central accelerometers, up-front, door pressure, roll rate),
   must-fire vs no-fire (8–14 mph barrier; Gabler 9 mph stage 1 / 26 mph both stages), side
   decision under 5 ms, suppression for child seats (FMVSS 208, EU rear-facing rule).
5. **Side, rollover and pedestrians.** R95 / Euro NCAP 60 km/h AE-MDB, far-side head excursion and
   center airbag, curtain still holding at 6 s (FMVSS 226), active bonnet triggered in 10–15 ms and
   deploying at up to 50 km/h.
6. **After the crash.** eCall MSD (time, position, direction, VIN, propulsion), doors unlock, hazard
   lights, multi-collision braking, HV battery disconnected within about 1 ms (pyro fuse), ≤ 60 V DC
   within 60 s, rescue sheet (ISO 17840), EDR 5 s before + 250 ms of ΔV, including AEB/ACC status.
7. **Closing the loop + numbers.** PRE-SAFE (2002) uses the ADAS sensors for reversible actions; no
   production pre-impact airbag. Belts −45 %/−60 % deaths, airbags −29 % drivers, ~15,000 + 2,800
   US lives in 2017.

## Simulation checks for a simple 1-D occupant model

| Check | Value | Source / tag |
|---|---|---|
| Vehicle crash pulse | R16 corridor: 50 km/h, 20–32 g plateau, 0 g by 60–80 ms, stopping distance 40 ± 5 cm | R16 7.7.1, Annex 8 (primary) |
| Pulse fit sanity | trapezoid 0→29 g in 20 ms, hold to 50 ms, 0 at 70 ms: stops ~63 ms, mean ~22 g, travel ~0.48 m (slightly long) | derived |
| Restrained occupant excursion | chest 100–300 mm, pelvis 80–200 mm forward in the 50 km/h sled; with airbag seat: chest ≤ 24 km/h relative at 300 mm | R16 6.4.1.3.2–3 (primary) |
| Unbelted relative displacement vs time | 127 mm at ~39 ms, 300 mm at ~56 ms for the fitted pulse | derived |
| Airbag fire time | decision ≤ ~10 ms; bag full ≤ decision + 30 ms; the 5 in − 30 ms rule | Bosch history (primary), US5684701 (primary, patent) |
| Load limiter force | two-level 2–3 kN low / 5–6 kN high; single level ~4 kN | US7318607 (primary, patent); 4 kN secondary |
| Belt retractor lock | lock by 0.45 g vehicle decel; webbing travel ≤ 50 mm before lock | R16 6.2.5.3 (primary) |
| Chest acceleration limit | ≤ 60 g (3 ms clip) | FMVSS 208 S6.3 (primary) |
| Chest deflection limit | 63 mm (50th) / 52 mm (5th); ThCC 42 / 34 mm | FMVSS 208 S6.4, S15.3.4; R94 5.2.1.4; R137 5.2.1.2.3 (primary) |
| Head criterion | HIC15 ≤ 700 (US), HPC36 ≤ 1000 + 80 g/3 ms (UN) | FMVSS 208 S6.2(b); R94 5.2.1.1 (primary) |
| Airbag force-deflection | no public primary number found. Tune a vented-bag spring-damper so that with the belt the chest stays ≤ 60 g and excursion stays in the R16 band | **unconfirmed** |
| Belt webbing stiffness | not found in a primary source I opened. Back-fit k so peak chest excursion lands in 100–300 mm with the R16 pulse | **unconfirmed** |
| Stopping-distance ideal | 56 km/h over 0.9 m → ~14 g; over 0.6 m → ~21 g | derived |

## Not confirmed from a primary source

- Passenger, side and curtain inflation times in ms from a supplier (only IIHS's 10–20 ms for side and
  curtain, secondary).
- Pretensioner firing time and pull-in length; occupant-to-bag contact time; venting and
  load-limiter onset times.
- Stage-2 inflator delay.
- NHTSA lives-saved and effectiveness numbers (NHTSA sites refused automated access; numbers come
  from search summaries of DOT HS 812 683 and from IIHS citing NHTSA/Kahane).
- Euro NCAP MPDB trolley mass (1400 kg) and FMVSS 226 impactor mass (18 kg).
- Volvo pedestrian airbag speed window (20–50 km/h) and typical lower thresholds of active bonnets.
- Absence of any production pre-impact (predictive) airbag.
- Belt stiffness and airbag force-deflection characteristics for the model.
