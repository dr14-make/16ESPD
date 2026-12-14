# Lecture 08: how real ACC, AEB and lane-keeping functions behave

Research notes for checking the simulation models and slides. Web research only, done 2026-12-10.

**Confidence tags**

- **primary**: I read the number or rule in the source text myself.
- **secondary**: it comes from a summary, and the summary is named.
- **unverified**: I could not confirm it from any source I opened.

Owner's manuals are primary for what that one car does. They say nothing about what regulations require.

## Sources used

| Short name | Document | Version / date | URL |
|---|---|---|---|
| R152 | UN Regulation No 152 (AEBS, M1/N1), EU OJ publication | Up to Suppl. 3 to the 02 series, in force 24 Sep 2023; OJ L 2024/2497, 27 Sep 2024 | https://eur-lex.europa.eu/eli/reg/2024/2497/oj/eng |
| FMVSS 127 | 49 CFR 571.127, final rule 89 FR 39686 | 9 May 2024 (reconsideration rule 26 Nov 2024; delay NPRM 2026) | https://www.govinfo.gov/content/pkg/FR-2024-05-09/html/2024-09054.htm |
| FMVSS 127 NPRM 2026 | NHTSA-2026-2476, proposed delay | Scheduled for publication 27 Nov 2026 | https://public-inspection.federalregister.gov/2026-24140.pdf |
| NCAP-FC 2026 | Euro NCAP Crash Avoidance Frontal Collisions Protocol | v1.2, July 2026 (implementation Jan 2026) | https://cdn.euroncap.com/cars/assets/Euro_NCAP_Protocol_Crash_Avoidance_Frontal_Collisions_v1_2_220d87e28a.pdf |
| NCAP-LD 2026 | Euro NCAP Crash Avoidance Lane Departure Collisions Protocol | v1.2, July 2026 | https://cdn.euroncap.com/cars/assets/Euro_NCAP_Protocol_Crash_Avoidance_Lane_Departure_Collisions_v1_2_4c2613beca.pdf |
| NCAP-VA 2026 | Euro NCAP Safe Driving Vehicle Assistance Protocol (ACC) | v1.2, July 2026 | https://cdn.euroncap.com/cars/assets/Euro_NCAP_Protocol_Safe_Driving_Vehicle_Assistance_v1_2_b6fb486fa6.pdf |
| ANCAP C2C 4.3.1 | ANCAP Test Protocol AEB Car-to-Car | v4.3.1, April 2024 (derived from Euro NCAP AEB C2C v4.3, 2023) | https://s3.amazonaws.com/cdn.ancap.com.au/app/public/assets/28ee209213a59a903c1996f80531ca85b942f093/original.pdf |
| ANCAP LSS 4.3 | ANCAP Test Protocol Lane Support Systems | v4.3, April 2024 (derived from Euro NCAP LSS v4.3) | https://s3.amazonaws.com/cdn.ancap.com.au/app/public/assets/08cca7ddfdb59e93fd52f5161d7d15ea7d8c24e0/original.pdf |
| R79 | UN Regulation No 79 (steering), UNECE documentation copy | Rev.4, 7 Nov 2018 (Suppl. 1 to 02 series + 03 series) | https://villanyautosok.hu/wp-content/uploads/2019/05/r079r4e.pdf (mirror of E/ECE/324/Rev.1/Add.78/Rev.4) |
| ISO 15622:2018 preview | Free preview pages (foreword, scope, clauses 1 to 6.1) | 2018, 3rd ed. | https://www.sis.se/api/document/preview/80006814/ and https://cdn.standards.iteh.ai/samples/71515/46b6e07bde1f4c6f91cd143563bdc70f/ISO-15622-2018.pdf |
| ISO 15622:2010 preview | Free preview pages (up to 6.2.4.1) | 2010, 2nd ed. | https://cdn.standards.iteh.ai/samples/50024/6d01413ee38948a894df2cb2df9747d7/ISO-15622-2010.pdf |
| ISO 22179:2009 preview | Free preview pages (up to 6.2.1) | 2009 | https://www.sis.se/api/document/preview/911490/ |
| ISO/DIS 15622 (1999) | Draft International Standard, full text (TC204/WG14 N143.17) | 19 Jul 1999 (draft, **not** the published edition) | https://www.oocities.org/hyoungjin2001/AVS/ACC.pdf |
| de Winkel 2023 | de Winkel, Irmak, Happee, Shyrokau, "Standards for passenger comfort in automated vehicles: Acceleration and jerk", Applied Ergonomics 106:103881 | 2023 | https://repository.tudelft.nl/record/uuid:843a40c2-0fc1-4478-b7ce-e1c9f1cc610e |
| NHTSA LDW | NCAP LDW Confirmation Test report, 2013 Ford Fusion (DRI, OCAS-DRI-LDW-13-007) | 20 Mar 2013 | https://nrd-static.nhtsa.dot.gov/reports/vehdb/v00000/v08900/v08969R001.pdf |
| Shen 2023 | Shen et al., "A New Scoring Method for the Evaluation of Vehicle Road Departure Detection Systems", arXiv:2306.04931 | 2023 | https://arxiv.org/pdf/2306.04931 |
| Toyota TSS | Toyota Safety Sense TSS-C/TSS-P feature sheet | undated, US | https://www.toyota.com/content/dam/toyota/brochures/pdf/tss/CFA_TSS_12_13_16.pdf |
| Toyota GH OM | Toyota Grand Highlander Owner's Manual OM0E349U (Toyota Canada) | 2024-era | https://www.toyota.ca/content/dam/toyota/documents/manuals/en/OM0E349U/OM0E349U.pdf |
| Kia OM | Kia owner's manual web page "Stopping vehicle and ending brake control" (NQ5 = Sportage, 2024, en_GB) | 2024 | https://ownersmanual.kia.com/full_webhelp/NQ5/2024/en_GB/topics/t00459.html |
| Tesla S OM | Tesla Model S Owner's Manual on manualslib, printed pp. 121–122 | edition not shown (older, pre-2021 layout) | https://www.manualslib.com/manual/2044361/Tesla-S.html?page=123 |

---

## 1. ACC (adaptive cruise control)

### 1.1 Standards landscape

- ISO 15622:2018 (3rd ed.) **replaces ISO 15622:2010 and ISO 22179:2009**. It now covers both FSRA (full-speed-range ACC, i.e. stop and go) and LSRA (limited-speed-range ACC). If the slides cite ISO 22179 for stop and go, also cite 15622:2018. — **primary** (ISO 15622:2018 preview, Foreword)
- Main changes in the 2018 edition: the curve-capability classification was removed, and "automatic start from hold is no longer prohibited". — **primary** (ISO 15622:2018 preview, Foreword)
- ISO says a 4th edition (ISO/DIS 15622) is in enquiry. — **secondary** (search summary of the iso.org listing; I did not open the page)
- I found **no UN regulation that type-approves ACC itself**. UNECE regulations reach ACC only indirectly, for example R13-H for braking and brake lights. — **unverified** (I did not search exhaustively)

### 1.2 Basic control strategy: speed mode vs. gap mode

- While ACC is active, it controls speed "either to maintain a clearance to a forward vehicle, or to maintain the set speed, whichever speed is lower". The switch between the two modes is **automatic**. — **primary** (ISO 15622:2018 §6.1 and ISO 22179:2009 §6.1 a); same text in 15622:2010 §6.1 and §6.2.1)
- When there is more than one forward vehicle, the system picks the one to follow automatically. — **primary** (ISO 15622:2018 §6.1)
- Time gap is defined as τ = c / v, where c is the clearance and v is the subject vehicle's speed. — **primary** (ISO 15622:2018 §3, ISO 22179 §3)
- ACC is **not required to react to stationary or slow-moving objects**. If it does not, the owner's manual must say so. — **primary** (ISO 15622:2018 Scope; ISO 15622:2010 §6.2.3)

### 1.3 Time gap

- Minimum selectable time gap: **τmin ≥ 0.8 s** under steady state, at all speeds. — **primary** (ISO 15622:2010 §6.2.4.1). For 15622:2018 the same 0.8 s is **secondary** (search summary of the 2018 text; the free preview stops before this clause).
- At least one selectable time gap must lie in **1.5 s to 2.2 s**. — **primary** for the 1999 draft (ISO/DIS 15622 §6.2.2). For the 2018 edition this is **secondary** (search summary of the 2018 text, which adds "for speeds higher than 8 m/s").
- If the system does not remember the last setting, the default must be **≥ 1.5 s**. — **primary** for the 1999 draft only (ISO/DIS 15622 §6.3.1). Not checked in later editions.
- In transients the gap may temporarily drop below the limit, and the system must restore it "within an appropriate time". — **primary** (ISO/DIS 15622 1999 §6.2.2)
- Real product example (Toyota Grand Highlander): four distance settings. At 100 km/h they are about 25 / 30 / 45 / 60 m, which works out to about **0.9 / 1.1 / 1.6 / 2.2 s**. — **primary** (Toyota GH OM, p. 289; the time conversion is mine)

### 1.4 Acceleration, deceleration and jerk limits

These limits are in the paywalled body of ISO 15622. Here is what I could confirm.

- **ISO/DIS 15622 (1999 draft), §6.4:**
  - mean fully developed automatic deceleration ≤ **3.0 m/s²** (averaged over 2 s)
  - mean rate of change of automatic deceleration (jerk) ≤ **2.5 m/s³** (averaged over 1 s)
  - automatic acceleration ≤ **2.0 m/s²**
  - automatic positive acceleration only above v_low ≥ 5 m/s
  - minimum set speed ≥ 7 m/s

  — **primary**, but this is a **1999 draft**, not a published edition.
- **ISO 22179:2009 (FSRA), now part of 15622:2018:** the limits depend on speed.
  - At low speed (< 5 m/s): acceleration up to **+4 m/s²**, deceleration up to **−5 m/s²**, negative jerk up to **−5 m/s³**.
  - At high speed (> 20 m/s): **+2 m/s²**, **−3.5 m/s²** and **−2.5 m/s³**.
  - The limits are interpolated in between.

  — **secondary** (de Winkel et al. 2023, Applied Ergonomics, Introduction). The paper's wording ("for vehicles travelling at 20 and 5 m/s, respectively") puts the speeds in the wrong order: the larger limits belong to low speed. The arXiv paper 2404.16046 summarizes it the same way, with the large limits at low speed. Neither paper says which averaging windows ISO uses. For deceleration a 2 s average is cited in a secondary arXiv summary (**secondary**).
- Whether ISO 15622:2018 changed the LSRA limits to the 3.5 m/s² / 2.5 m/s³ high-speed values — **unverified**.
- How much ACC deceleration Euro NCAP credits: ACC is scored only up to **5 m/s²** (+10 % tolerance on a 500 ms running average). Anything beyond that counts as AEB. — **primary** (NCAP-VA 2026 §2)

### 1.5 When braking authority is not enough

- The ISO scope says FSRA "will attempt to stop behind an already tracked vehicle **within its limited deceleration capabilities**". The driver stays responsible. — **primary** (ISO 15622:2018 Scope)
- A specific ISO-mandated "take-over request" signal for insufficient deceleration — **unverified**. The ISO previews and the 1999 draft I read do not contain one.
- **Driver override rules** (from the 1999 draft): the larger of the driver's and the ACC's power demands drives the throttle. If the driver's demand is larger, automatic braking must disengage with **immediate brake release**. Driver braking that exceeds the ACC brake demand must deactivate ACC to stand-by. — **primary** (ISO/DIS 15622 1999 §6.3.2)
- **Toyota Grand Highlander, as a product example:** if the vehicle approaches the car ahead and "the system cannot provide sufficient deceleration" (for example a cut-in), a warning flashes and a buzzer sounds, telling the driver to press the brake ("approach warning"). — **primary** (Toyota GH OM, pp. 286 and 291)
- **Euro NCAP's ACC tests now probe this directly** (NCAP-VA 2026 §2):
  - CCRs at 60–130 km/h, on a straight road and in an S-bend curve
  - CCRm at 60–130 km/h behind 20 km/h and 70–130 km/h behind 60 km/h
  - CCRb at 55 km/h behind a 50 km/h lead braking at **−4 m/s²**
  - cut-in at TTC 0 s (50 vs 10 km/h) and TTC 1.5 s (120 vs 70 km/h)
  - cut-out at TTC 3 s

  Scoring per point: full avoidance = 1 point; impact-speed reduction > 15 km/h **before AEB intervenes** = 0.5 points. — **primary**

### 1.6 Stop and go

- **FSRA must enter the hold state within 3 s** of coming to a stop. In hold, **automatic brake control keeps the vehicle stationary**. — **primary** (ISO 15622:2018 §6.1; ISO 22179:2009 §6.1 d), e))
- Moving off again: FSRA "will be able to start again after the driver has input a request to the system to resume". Since 2018, automatic start from hold is **no longer prohibited**. — **primary** (ISO 15622:2018 Scope and Foreword)
- Euro NCAP 2026 "ACC Auto-Resume" (1 point):
  - **Full credit** for an automatic resume that (a) confirms the surroundings with external sensors (a pedestrian dummy placed between the cars after a 5 s hold must keep the car stopped) **and** (b) checks eyes-on-road (no resume until ≥ 0.5 s after the driver looks back at the road).
  - **0.5 points** for "resume only after driver confirmation".

  — **primary** (NCAP-VA 2026 §2.5)
- **Toyota, as a product example:** after a controlled stop, the driver presses RES or the accelerator to move off. Otherwise "the controlled stop will continue". With Traffic Jam Assist on some highways, the car **auto-resumes if the lead moves off within about 3 minutes**. — **primary** (Toyota GH OM, p. 287)
- **Volvo, as a product example:** the ACC/Pilot Assist hold may hand over to the parking brake after about 5 minutes. — **secondary** (search summary of volvocars.com support pages; the pages returned 403 to me)

### 1.7 Target selection in curves

- ISO 15622:2010 classified curve capability by minimum radius: class I = no claim, II ≥ 500 m, III ≥ 250 m, IV ≥ 125 m. — **primary** (ISO 15622:2010 §5.2, Table 3). **This classification was removed in 2018.** — **primary** (2018 Foreword)
- The 1999 draft's curve test assumes the lead car is on the same constant-radius circle. Lateral acceleration limits were 2.0 m/s² (class II) and 2.3 m/s² (classes III and IV), and the sensor's horizontal detection area must cover τmax·v along the curved path. — **primary** (ISO/DIS 15622 §6.2.6 and Annex A.1)
- Euro NCAP tests ACC against a stationary car in the first turn of an S-bend. The target is positioned so that its rear corner touches the extrapolated straight. Slowing down before the bend is allowed if that strategy is always active. — **primary** (NCAP-VA 2026 §2.1.1)

---

## 2. AEB (automatic emergency braking)

### 2.1 What ends automatic emergency braking? (the open question)

**Short answer: no regulation or test protocol I read requires AEB to brake to standstill, and none sets a maximum braking duration.** They specify the outcome: no contact, or a maximum impact speed. Each test run ends once the subject vehicle is no longer closing on the target: it has stopped, or its speed has fallen to the target's speed. Real systems differ:

1. some brake to a stop and briefly hold (Toyota, Kia: about 2 s)
2. some hold until the driver acts (Volvo, secondary)
3. some (an older Tesla manual) release after a fixed speed reduction or when the target is no longer detected

All of them release when the driver overrides.

Evidence:

- **R152 (UN, M1/N1):**
  - Emergency braking is a demand of **≥ 5.0 m/s²** on the service brakes (§5.2.1.2).
  - Braking (and warning) **"may be aborted, or the demand reduced, if collision conditions no longer exist or the risk has decreased"** (§5.2.1.2 and the matching clauses for pedestrians and cyclists).
  - The word "standstill" does not appear in the regulation, and no hold-after-stop requirement exists.

  — **primary**
- **FMVSS 127 (US):**
  - The requirement is **no contact** in the defined tests (S5.1.3, S7).
  - Run-completion conditions: stopped lead (S7.3.4) and decelerating lead (S7.5.4): the run ends when the subject vehicle **stops** without contact, or when contact occurs. Slower-moving lead (S7.4.4): the run ends when subject speed **≤ lead speed** without contact.
  - Nothing in the rule text addresses holding the vehicle after the stop.

  — **primary**
- **Euro NCAP 2026 (NCAP-FC v1.2 §4.3):** for longitudinal (rear) AEB scenarios the test ends at **V_VUT = V_target**, at contact, or when the target leaves the path. For FCW-only runs it ends at V_VUT = V_target, at the FCW, or at TTC ≤ 1.5 s. — **primary**
- **ANCAP / Euro NCAP v4.3 (2023–2025 protocols):** the test ends at V_VUT = 0, at **V_VUT < V_GVT** for CCR, at contact, or when the target leaves the path (§8.4.3). — **primary** (ANCAP C2C 4.3.1); the Euro NCAP v4.3 wording is the same per ANCAP — **secondary**
- **Product behavior (owner's manuals, so evidence about that one car only):**
  - **Toyota TSS:** if pre-collision braking stops the car, "the pre-collision brake hold will be canceled (brake will be released) after the vehicle has been stopped for **approximately two seconds**". The driver then decides between brake and gas. — **primary** (Toyota TSS sheet)
  - **Kia (Sportage NQ5, 2024):** "Brake control will end after the vehicle is stopped by emergency braking for **approximately 2 seconds**". The driver should press the brake immediately. — **primary** (Kia OM)
  - **Volvo City Safety:** after preventing a collision, the car is **kept at a standstill until the driver acts**. — **secondary** (search summary of volvocars.com support pages; blocked to me)
  - **Tesla Model S (older manual):** brakes are **released after AEB has reduced speed by 50 km/h** (example: 90 → 40 km/h). Braking also stops if the target is "no longer detected ahead", or if the driver turns the wheel sharply, presses and releases the brake, or accelerates hard. "Designed to reduce the severity of an impact. It is not designed to avoid a collision." Operating range ~10–150 km/h. — **primary** (Tesla S OM pp. 121–122; edition unknown, probably out of date for current cars)
  - **Mercedes Active Brake Assist:** autonomous braking can be cancelled by kickdown or full throttle, by releasing the brake pedal, by an evasive swerve, or when the risk no longer exists. — **secondary** (search summary of moba.i.mercedes-benz.com manual pages, which returned 404 to me)

**Implication for the model:** a defensible simulation rule is "brake until relative speed ≤ 0 (or standstill behind a stopped lead), then hold briefly (~2 s) or until driver input". "Brake until collision avoided" matches the test end condition. "Brake for a fixed time" has no basis in any source.

### 2.2 Driver override

- **R152 §5.3.1:** the system must let the driver **interrupt both the warning and the emergency braking phase**. §5.3.2: by any "positive action" that shows awareness, e.g. kick-down or the direction indicator. The manufacturer lists these actions for the technical service. **No numeric thresholds.** — **primary**
- **FMVSS 127:** no override thresholds in the rule. In the tests, the accelerator must be **fully released within 500 ms** of FCW or braking onset. Manual-brake tests start pressing the brake 1.0 s after FCW onset. — **primary**
- **Euro NCAP 2026:** the accelerator pedal must not override the system during automatic braking in the test. It is released once speed has dropped by 5 km/h, and no other controls are touched (§4.3). Manufacturers must state their **override conditions** (steering angle and rate, pedal % and rate, driver-state link) for the "driver input pre-crash" robustness layer (§4.1.5). — **primary**
- **Manuals:** hard acceleration or a sharp steering input cancels braking (Toyota, Kia, Tesla — **primary**; Mercedes, Volvo — **secondary**). Tesla also lists "press and release the brake pedal". Mercedes: driver braking during an intervention is **boosted up to full braking** rather than cancelling it — **secondary**.

### 2.3 Warning timing and staging

- **R152 car-to-car:** collision warning **at the latest 0.8 s before** emergency braking starts. If the collision cannot be anticipated that early, the warning must come no later than the start of braking (§5.2.1.1). For pedestrians and cyclists: no later than the start of braking (§5.2.2.1, §5.2.3.1). Warning through at least **two of acoustic / haptic / optical** (§5.5.1). Braking above 5 m/s² is allowed briefly during the warning phase, e.g. as a haptic brake jerk. — **primary**
- **R152 operating range:** car-to-car **10–60 km/h**; pedestrian and cyclist 20–60 km/h. — **primary** (§5.2.1.3, §5.2.2.3, §5.2.3.3)
- **FMVSS 127:** FCW must be **auditory and visual** and operate from 10 to 145 km/h. AEB also covers 10–145 km/h for lead vehicles and 10–73 km/h for pedestrians. No required lead time between warning and braking; NHTSA's Nov 2024 reconsideration states the test does not evaluate activation timing. — **primary** (rule text); the reconsideration point is **secondary** (search summary of 89 FR 93199)
- **Euro NCAP 2026 FCW criterion:** green if **FCW TTC ≥ 1.7 s**, red if < 1.7 s. FCW tests use a braking robot that reacts **1.2 s** after the warning and brakes at about −4 m/s². — **primary** (NCAP-FC §4.3.3 and §5.2)
- **Typical staging in products:** (1) warning (optical + acoustic, optional brake jerk), (2) partial braking, (3) full braking. Mercedes trucks (ABA 5) describe partial braking at about 50 % before full braking. For passenger cars I found no manual with exact staged deceleration levels. — **secondary** (search summary of the Mercedes Econic page); car levels **unverified**
- **AEB deceleration levels:** regulation floor is ≥ 5 m/s² (R152). FMVSS 127 counts automatic braking ≥ 0.25 g above manual braking as a false activation (S5.3). Full-braking magnitudes (~8–10 m/s² on dry asphalt) — **unverified** from a primary source in this session.

### 2.4 Required performance (impact speed)

- **R152 car-to-car, M1:** maximum relative impact speed (km/h) per relative speed, for max mass / mass in running order. — **primary** (§5.2.1.4)

  | Relative speed (km/h) | Max mass | Mass in running order |
  |---|---|---|
  | ≤ 40 | 0 | 0 |
  | 42 | 10 | 0 |
  | 45 | 15 | 15 |
  | 50 | 25 | 25 |
  | 55 | 30 | 30 |
  | 60 | 35 | 35 |

  N1 values are slightly higher. Targets are stationary or moving at 20 km/h, and the tests start at TTC ≥ 4 s.
- **FMVSS 127 lead-vehicle test matrix** (Table 1 to S7.1): **no contact** in every case. — **primary**

  | Scenario | Subject speed | Lead | Notes |
  |---|---|---|---|
  | Stopped lead | 10–80 km/h without manual braking; 70–100 km/h with it | 0 km/h | |
  | Slower-moving lead | 40–80 km/h without; 70–100 km/h with | 20 km/h | |
  | Decelerating lead | 50 or 80 km/h | same speed | headway 12–40 m, lead decel 0.3–0.5 g |

- **Status:** compliance date is 1 Sep 2029. An **NPRM scheduled for 27 Nov 2026 proposes a delay to 1 Sep 2031** and asks for comment on further changes. — **primary** (FMVSS 127 NPRM 2026)

### 2.5 Euro NCAP CCRs / CCRm / CCRb (current = 2026 protocol)

From **NCAP-FC v1.2 (July 2026), §3.1.1.1** — **primary**:

| Scenario | VUT speed | Target | Function | Overlap |
|---|---|---|---|---|
| CCRs | 10–50 km/h | 0 km/h | AEB | −25 % … 125 % |
| CCRs | 60–80 km/h | 0 km/h | FCW (AEB may claim it) | −25 % … 125 % |
| CCRm | 30–80 km/h | 20 km/h | AEB | |
| CCRm | 90 / 100 / 110 / 120 / 130 km/h | 30 / 40 / 50 / 60 / 70 km/h | AEB | |
| CCRb | 30–130 km/h | same speed, then **−4 m/s²** | AEB | headway **1.0 s** |

- CCRb: the target must reach its deceleration within 1.0 s and then follow the reference profile within ±0.5 km/h down to 2 km/h.
- Points: CCRs 1.2 + 0.15 + 0.15; CCRm 2.4 + 0.3 + 0.3; CCRb 1.6 + 0.2 + 0.2 (standard / extended / robustness). Car-to-car rear totals 6.5 points.
- **Gate condition:** CCRs must be **fully avoided up to and including 20 km/h** for all standard-range impact locations, or no points at all (§5.1).
- Scoring KPI: **relative impact speed**, on a stepped "colour band" sliding scale (Fig. 5-1). The band edges are only in the figure, which did not extract as text — **unverified**.
- Robustness layers (driver input, target speed/acceleration variance, night 1 lux, glare, clutter, etc.) are credited through verification tests or self-claims (§5.2.1).

**Previous protocol (2023–2025)**, from ANCAP C2C v4.3.1 (= Euro NCAP v4.3) — **primary** for ANCAP:

- CCRs: AEB 10–50 km/h and FCW 55–80 km/h (combined systems), overlap −50 % … 50 %.
- CCRm: 30–80 km/h behind 20 km/h.
- **CCRb: both cars at 50 km/h, lead deceleration −2 or −6 m/s², headway 12 or 40 m.** T0 is 1 s before the lead starts braking.

> Note for slides: the CCRb lead-braking case changed between protocol generations. 2023–2025 used 50 km/h, −2 / −6 m/s², 12 / 40 m. 2026 uses 30–130 km/h, −4 m/s², 1.0 s headway.

### 2.6 How threat is assessed (literature and industry)

- **TTC = range / closing speed.** R152 defines TTC that way and starts its tests at TTC ≥ 4 s. — **primary** (R152 §2.12)
- **Required deceleration / Brake Threat Number (BTN):** BTN = required longitudinal deceleration to avoid the collision ÷ maximum available deceleration. **BTN ≥ 1** means braking alone can no longer avoid the crash ("point of no return"). Credited to Jansson (2005, PhD thesis, Linköping, "Collision avoidance theory with application to automotive collision mitigation"). Eidehall extended it to multiple objects. The car-following special case (DSSM, Tak 2015) **assumes the lead brakes at maximum** — i.e. the lead's deceleration enters the required-deceleration calculation. — **secondary** (criticality-metrics.readthedocs.io, BTN page)
- **Model-based threat assessment** (Volvo/Chalmers): Brännström, Coelingh, Sjöberg, "Model-based threat assessment for avoiding arbitrary vehicle collisions", IEEE T-ITS 11(3):658–669, 2010, doi:10.1109/TITS.2010.2048314. It evaluates the set of braking and steering manoeuvres that could still avoid the collision, using a bicycle model, and intervenes when none is left. The authors report better brake-activation timing than conventional TTC-type methods for rear-end collisions. — **secondary** (abstract via Chalmers research portal)
- **Does the lead's deceleration enter the threat?** In TTC-only logic, no. In required-deceleration / BTN logic, yes: it is the standard extension, and the US CAMP FCW work used lead deceleration in its alert timing. The Euro NCAP CCRb and FMVSS 127 decelerating-lead tests are designed to punish logic that ignores it. — The CAMP claim is **unverified** (the CAMP 1999 report, NHTSA DOT HS 808 964, did not download for me).

---

## 3. Lane keeping (LDW, LKA, ELK)

### 3.1 Definitions: departure prevention vs. centering

- **UN R79 Corrective Steering Function (CSF):** a control function that changes the steering angle "**for a limited duration**", among other purposes "to correct lane departure (e.g. to avoid crossing lane markings, leaving the road)". — **primary** (R79 Rev.4 §2.3.4.2)
- **UN R79 ACSF Category B1:** "assists the driver in **keeping the vehicle within the chosen lane**, by influencing the lateral movement of the vehicle". It is a continuous lane-keeping function, what marketing calls lane centering or lane-keeping assist with centering. B2 is the hands-off extended-period version. — **primary** (R79 Rev.4 §2.3.4.1.2–.3)
- **Euro NCAP LKA:** "heading correction that is applied automatically by the vehicle in response to the detection of the vehicle that is **about to drift beyond** a delineated edge line". **ELK** is the default-ON version that also acts at road edges and when there is oncoming or overtaking traffic. — **primary** (NCAP-LD 2026, Definitions)
- **So a regulatory "lane departure prevention" function (CSF / Euro NCAP LKA/ELK) only acts near the line**, for a limited time. **A centering system is regulated as ACSF B1.** B1's own requirement is only "does not cross a lane marking" up to the declared lateral acceleration, not "stays centered" (§5.6.2.1.1). — **primary**
- ISO 11270:2014 (LKAS) describes the system as driver support, not automation, with the driver responsible, for highway-type roads. A new ISO/AWI 11270 is in work, describing LKAS as an active safety system preventing lane/road-edge departures. — **secondary** (search summaries of iso.org; iso.org returned 403 to me)

### 3.2 R79 limits (Rev.4, 2018)

All items in this subsection are **primary** (R79 Rev.4).

**Corrective steering function (CSF), §5.1.6.1:**

- Every intervention is shown with an optical signal for at least 1 s or for as long as it lasts.
- For lane-marking-based CSF: if an intervention lasts **> 10 s** (M1/N1; 30 s for heavy vehicles), an acoustic warning sounds until it ends.
- Repeated interventions without a driver steering input (two or more in a **rolling 180 s window**) trigger acoustic warnings that get longer each time (+10 s from the third).
- Override effort **≤ 50 N** at the steering control.
- **No numeric lateral-acceleration limit is given for CSF in §5.1.6.1.**

**ACSF Category B1 (lane keeping), §5.6.2:**

- Must not let the vehicle cross a lane marking for lateral accelerations up to the manufacturer's declared **a_ysmax**. It may exceed a_ysmax by ≤ 0.3 m/s².
- a_ysmax limits for **M1/N1**:

  | Speed (km/h) | Max a_ysmax | Min a_ysmax |
  |---|---|---|
  | 10–60 | 3 m/s² | 0 m/s² |
  | > 60–100 | 3 m/s² | 0.5 m/s² |
  | > 100–130 | 3 m/s² | 0.8 m/s² |
  | > 130 | 3 m/s² | 0.3 m/s² |

  Heavy vehicles: max 2.5 m/s².
- **Lateral jerk ≤ 5 m/s³** (moving average over 0.5 s).
- **Override effort ≤ 50 N.**
- **Hands-on detection**, active from 10 km/h (or V_smin) up to V_smax:
  - optical hands-on warning after **≤ 15 s** hands-off
  - red pictogram + acoustic warning after **≤ 30 s**
  - automatic **deactivation ≤ 30 s** after the acoustic warning starts
  - then a distinct acoustic emergency signal for ≥ 5 s
- **Test (Annex 8 §3.2):** hands-off at constant speed on a curve requiring **80–90 % of a_ysmax**. Pass = no lane marking crossed and jerk ≤ 5 m/s³. The overriding-force test uses a curve at 80–90 % of the *minimum* a_ysmax.

**Version caveat:** the current consolidated R79 is up to Suppl. 6 to the **04 series** (EU OJ 2025/3, in force 10 Jan 2025). It did not download for me, so values may have changed since Rev.4. — **unverified** for the current text.

**UN R171 (DCAS, 2024)** now covers system-initiated combined longitudinal and lateral assistance. Not researched here. — **unverified**

### 3.3 Euro NCAP Lane Support

**Current protocol (NCAP-LD v1.2, July 2026)** — **primary**:

- Single-vehicle tests are run with the driver monitoring state "unknown".
- **ELK Road Edge:** VUT 50–100 km/h, **lateral speed 0.2–0.7 m/s** (0.1 m/s steps), passenger side only. Pass: **DTLE ≥ −0.1 m**, meaning "only … part of the front wheel outside of the road edge" (§5.2.2.1).
- **LDW credit** in the extended range: a haptic warning before DTLE −0.1 m, at lateral speeds up to 0.7 m/s.
- **ELK oncoming / overtaking (car and motorcycle):**
  - oncoming: 50–100 km/h, lateral 0.3–0.6 m/s
  - overtaking: target 10 km/h faster; lateral 0.3–0.6 m/s for unintentional and 0.5–0.7 m/s for intentional lane changes
  - criterion: **no impact** (for motorcycles, > 0.3 m clearance to the virtual box)
- **Driver acceptance / driveability:**
  - **overriding torque ≤ 3.0 Nm (+0.5 Nm)** at 70 km/h, lateral 0.2–0.6 m/s, against a solid line
  - correction must use **steering, not differential braking**
  - steering-wheel velocity limits for interventions needing ≥ 5° wheel angle (≥ 70 km/h):

    | Lateral speed | 0.2 m/s | 0.3 m/s | 0.4 m/s | 0.5 m/s | 0.6 m/s |
    |---|---|---|---|---|---|
    | Max steering-wheel velocity | ±20 °/s | ±25 °/s | ±30 °/s | ±35 °/s | ±40 °/s |

  - alternatively, the lateral position 2 s after minimum DTLE must lie within an offset "d" (value only in a figure — **unverified**)
- "For any system, the driver must be able to override any intervention".
- **Test end:** LDW at the warning. Road-edge tests end **2 s after** the system either fails or reaches a maximum lateral excursion and turns back. ELK target tests end at collision avoidance, or with no intervention by TTC 0.8 s.
- Lane-line LKA performance is referenced as the "**2023 LSS performance criteria**", which become the "Nominal" sensitivity required when driver state is unknown, inattentive, or at road edges and with oncoming traffic (§5.2.1.1.2).

**2023–2025 protocol (ANCAP LSS v4.3 = Euro NCAP LSS v4.3):**

- Tests at **72 km/h**:
  - ELK road edge: lateral 0.2–0.6 m/s
  - ELK solid line: both sides, 0.2–0.6 m/s
  - LKA dashed and solid line: both sides, 0.2–0.6 m/s
  - LKA single line: 0.6–1.0 m/s
  - ELK oncoming / overtaking: targets at 72 / 80 km/h
- Test end as above.
- LKA-based ELK without driver intention monitoring: overriding torque ≤ 3.5 Nm.

— **primary** (ANCAP LSS v4.3 §7)

- **Pass criterion for LKA against lines: DTLE ≥ −0.3 m** (tire may be at most 0.3 m past the inner edge of the line). Road edge: −0.1 m. — **secondary** (Shen et al. 2023, arXiv:2306.04931, summarizing the Euro NCAP LSS assessment protocol; the Euro NCAP v4.3 PDFs now return 404)
- DTLE = remaining lateral distance from the lane edge (the inner side of the marking, or the road edge) to the outer edge of the tire. Negative values are past the line. — **primary** (NCAP-LD 2026 definitions)

### 3.4 LDW reference values (ISO 17361 and the US NCAP)

- **US NCAP LDW confirmation test (2013):** 72.4 km/h, lateral velocity 0.1–0.6 m/s. Pass when the alert comes **no earlier than 0.75 m** inside the line and **no later than 0.3 m** past the line edge, in 3 of 5 trials per condition and 20 of 30 overall. — **primary** (NHTSA LDW report, §D)
- ISO 17361:2017 (LDWS): latest warning line 0.3 m outside the lane boundary for passenger cars (1 m for trucks and buses). The earliest warning line depends on the rate of departure: 0.75 m at low rates, 1.5 × v_lat for 0.5–1.0 m/s, and 1.5 m above 1.0 m/s. — **secondary** (unnamed search-engine summary; the standard is paywalled, so treat this as weak). The ISO page says the 2017 edition was confirmed in 2023 and amended in Dec 2023. — **secondary**

### 3.5 Typical control approaches (for the "how would you build it" slide)

- **Survey and comparison:** J. M. Snider, "Automatic Steering Methods for Autonomous Automobile Path Tracking", CMU-RI-TR-09-08, Carnegie Mellon Robotics Institute, Feb 2009. It compares pure pursuit, Stanley, kinematic and dynamic bicycle-model controllers, and finds that none works best in all conditions. — **secondary** (CMU catalog abstract and table of contents; full PDF not opened)
- **Pure pursuit / look-ahead (preview) steering:** R. C. Coulter, "Implementation of the Pure Pursuit Path Tracking Algorithm", CMU-RI-TR-92-01, 1992. Steering curvature κ = 2·sin(α)/L_d toward a look-ahead point. — **unverified** (citation from memory, not opened)
- **Stanley controller:** Hoffmann, Tomlin, Montemerlo, Thrun, "Autonomous Automobile Trajectory Tracking for Off-Road Driving", American Control Conference 2007. Steering δ = ψ_e + atan(k·e / v), using front-axle cross-track error e and heading error ψ_e. — **unverified** (citation from memory; Snider 2009 covers it)
- **MPC:** Falcone, Borrelli, Asgari, Tseng, Hrovat, "Predictive Active Steering Control for Autonomous Vehicle Systems", IEEE Trans. Control Systems Technology 15(3), 2007. — **unverified** (citation from memory, not opened)
- **Regulatory constraints a lane-keeping model should respect**, whatever the control law:
  - R79 B1: lateral acceleration ≤ 3 m/s² and lateral jerk ≤ 5 m/s³ (0.5 s average); the driver can always override with ≤ 50 N at the wheel
  - Euro NCAP: overriding torque ≤ 3 Nm; steering-wheel rate limits of 20–40 °/s

---

## 4. Not verified, or sources I could not open

- **ISO 15622:2018 body text.** Accel / decel / jerk limits, the exact τ range, and any take-over-request requirement come only from the 1999 draft (primary, but a draft), from de Winkel 2023 (secondary, for ISO 22179), or from search summaries.
- **ISO 22839:2013 (FVCMS):** only scope and table of contents found (warning and "mitigation braking" countermeasures). No thresholds.
- **ISO 11270:2014, ISO 17361:2017:** iso.org pages returned 403, so only search summaries.
- **UN R131 (heavy-vehicle AEBS):** not researched.
- **Current UN R79 (04 series, 2025 consolidated):** the EUR-Lex PDF returned empty. Values above are from Rev.4 (2018).
- **Euro NCAP AEB C2C v4.3 and LSS v4.3 PDFs:** 404 on euroncap.com, so ANCAP's derived v4.3.x copies were used instead.
- **Euro NCAP 2026 colour-band edges** (relative impact speed vs. test speed) and the correction-path offset "d": these appear only in figures.
- **Volvo, Mercedes and current Tesla manual pages:** blocked (403 / 404). Volvo and Mercedes statements are secondary (search summaries). The Tesla statements come from an older Model S manual of unknown edition.
- **CAMP FCW report (DOT HS 808 964, 1999):** download failed, so the claim that it uses lead deceleration in the required-deceleration alert timing is unverified.
- **Typical full-AEB deceleration (8–10 m/s²) and the decel levels of partial-braking stages in cars:** not found in a primary source.
