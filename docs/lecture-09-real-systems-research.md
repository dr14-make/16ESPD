# Lecture 09: autonomy, the facts behind the deck

Research notes for the Lecture 9 deck (#367; design in `lecture-09-plan.md`). Web research only,
done 2026-12-28. Sensor suites, the DRIVE PILOT approval history, Waymo's generations and lidar
prices are in `research_notes/Autonomy/sensor-maps.md` and are not repeated here.

**Confidence tags**

- **primary**: I read the number or rule in the source text myself.
- **secondary**: it comes from a summary or a news report, and the summary is named.
- **unverified**: I could not confirm it from any source I opened.
- **estimate** (Part 3 only): a number made for a demo, with what it rests on.

Facts about levels, approvals, investigations, verdicts and fleets move fast: each is dated, and
the deck is checked against this note before each run.

| Part | Holds | Deck sections |
|---|---|---|
| 1 | J3016, UN R157 and R171, the global ADS regulation, Level 3 and 4 status, liability cases | 01, 06 |
| 2 | Tesla timeline, argument and NHTSA cases; Waymo crash rates; RAND's miles | 04, 07 |
| 3 | Sensor ranges in rain, fog, night and glare; the planner's approach and parameters | 03, 05 |
| 4 | YouTube clips: IDs, timestamps, embedding checked, alternates, content warnings | 00, 04, 05, 06 |

---

## Part 1. Levels, the law, Level 3 and 4 status, and liability cases

Research notes for the "who drives, who watches, who pays" framing. Web research only, done 2026-12-28.


Not redone here (see `research_notes/Autonomy/sensor-maps.md`): sensor suites, DRIVE PILOT approval
history (60 → 95 km/h), Waymo generations, lidar prices.

Access notes: unece.org (Cloudflare) and eur-lex.europa.eu returned nothing to the fetch tools. UNECE
and EU facts therefore come from UN treaty notices, a UNECE documentation copy on a mirror, national
documents, or named summaries.

### Sources used

| Short name | Document | Version / date | URL |
|---|---|---|---|
| J3016-2021 | SAE J3016 APR2021, Taxonomy and Definitions for Terms Related to Driving Automation Systems (full text, copy hosted by LA Times) | April 2021 | https://ca-times.brightspotcdn.com/54/02/2d5919914cfe9549e79721b12e66/j3016-202104.pdf |
| J3016-2026 news | ETRI / Korean Ministry of Science and ICT announcement, via Digital Today and Money Today | 29 Oct 2026 (revision published 20 Sep 2026) | https://www.digitaltoday.co.kr/en/view/121282/south-korea-leads-revision-of-sae-j3016-autonomous-driving-standard-clarifies-six-level-criteria ; https://www.mt.co.kr/en/tech/2026/10/29/2026102909515047023 |
| R157-01 | UN R157 (ALKS), 01 series, documentation copy E/ECE/TRANS/505/Rev.3/Add.156/Amend.4 (marklines mirror) | 3 Mar 2023; 01 series in force 4 Jan 2023 | https://www.marklines.com/statics/unece/pdf_202311/R157am4e.pdf |
| UN CN.288.2026 | UN depositary notification, draft UN Regulation No. [185] on ADS | 30 Jul 2026 | https://treaties.un.org/doc/Publication/CN/2026/CN.288.2026-Eng.pdf |
| Covington ADS | Global Policy Watch (Covington), "UN Regulation and GTR on ADS: current state of play" | May 2026 | https://www.globalpolicywatch.com/2026/05/un-regulation-and-gtr-on-automated-driving-systems-current-state-of-play/ |
| GAR R171 | GlobalAutoRegs, R171 modification table | read 28 Dec 2026 | https://globalautoregs.com/rules/269/modifications |
| MLIT R171 | Japan MLIT, Vehicle Safety Committee doc 安全-資料3-4, "DCAS (UN-R171)" | 4 Nov 2026 | https://www.mlit.go.jp/jidosha/content/002044686.pdf |
| TeslAnt R171 | TeslAnt, "UN R171 02 series in force" | Nov 2026 (updated) | https://teslant.com/en/news/un-r171-02-series-in-force-24-december-tesla-assisted-driving-2026-11 |
| ETSC TAD | ETSC, "Q&A: EU approval of Tesla Assisted Driving" | 1 Dec 2026 | https://etsc.eu/qa-eu-approval-of-tesla-assisted-driving-formerly-tesla-fsd/ |
| Honda 2021 | Honda press release, Legend with Honda SENSING Elite | 4 Mar 2021 | https://global.honda/en/newsroom/news/2021/4210304eng-legend.html |
| BMW 2023 | BMW Group press release, Level 3 in the new 7 Series | 2023 (orders from Dec, delivery from Mar 2024) | https://www.press.bmwgroup.com/global/article/detail/T0438214EN/level-3-highly-automated-driving-available-in-the-new-bmw-7-series-from-next-spring |
| AutoWorld BMW | Automotive World, "BMW drops Level 3 ADAS as industry backing ebbs away" (cites Automobilwoche, Reuters) | 24 Feb 2026 | https://www.automotiveworld.com/news/bmw-drops-level-3-adas-as-industry-backing-ebbs-away/ |
| BMWBlog Nov 2026 | BMWBlog, Joachim Post to Motor1 Germany | 23 Nov 2026 | https://www.bmwblog.com/2026/11/23/bmw-admits-customers-uninterested-level-3-autonomous-driving/ |
| electrive MB | electrive, "Mercedes pauses Level 3" (cites Handelsblatt, JESMB) | 12 Jan 2026 | https://www.electrive.com/2026/01/12/mercedes-pauses-level-3-driving-assistance-for-now/ |
| MB legal | Mercedes-Benz Group, "Automated and Autonomous Driving. Legal Framework." | updated Nov 2025 | https://group.mercedes-benz.com/innovation/case/autonomous/legal-framework.html |
| CnEVPost L3 | CnEVPost, first and second batch L3 approvals | 15 Dec 2025; 22 Oct 2026 | https://cnevpost.com/2025/12/15/china-grants-1st-l3-autonomous-driving-permits-passenger-cars/ ; https://cnevpost.com/2026/10/22/china-advances-2nd-batch-level-3-approvals/ |
| StVG | German Road Traffic Act, §§ 1b, 1d, 1f, 12 (gesetze-im-internet.de) | current consolidated | https://www.gesetze-im-internet.de/stvg/ |
| AFGBV | Autonome-Fahrzeuge-Genehmigungs-und-Betriebs-Verordnung | 24 Jun 2022, amended 12 May 2026 | https://www.gesetze-im-internet.de/afgbv/BJNR098610022.html |
| BMV AFG | German transport ministry page on the Act on Autonomous Driving (via search summary) | — | https://www.bmv.de/SharedDocs/EN/Articles/DG/act-on-autonomous-driving.html |
| EU 2022/1426 | Commission Implementing Regulation (EU) 2022/1426, ADS of fully automated vehicles; amended by (EU) 2026/481 | 2022; amendment 3 Mar 2026 | https://eur-lex.europa.eu/eli/reg_impl/2022/1426 ; https://eur-lex.europa.eu/eli/reg_impl/2026/481/oj/eng |
| CA DMV 2026 | California DMV, "New AV Regulations Strengthen Oversight and Enforcement, Authorize Trucks and Transit" | 28 Apr 2026 | https://www.dmv.ca.gov/portal/news-and-media/new-autonomous-vehicle-regulations-strengthen-oversight-and-enforcement-authorize-trucks-and-transit/ |
| NHTSA SGO FR | NHTSA ICR notice on the Standing General Order (NHTSA-2026-0529), Federal Register | scheduled 26 May 2026 | https://public-inspection.federalregister.gov/2026-10363.pdf |
| NTSB HAR-19/03 | NTSB investigation page HWY18MH010, Uber ATG, Tempe | report HAR-19/03 (2019) | https://www.ntsb.gov/investigations/Pages/HWY18MH010.aspx |
| CA DMV Cruise | California DMV statement on Cruise LLC suspension | 24 Oct 2023 | https://www.dmv.ca.gov/portal/news-and-media/dmv-statement-on-cruise-llc-suspension/ |
| DOJ Cruise | US Attorney N.D. Cal. press release (via CBS, TechCrunch summaries; page did not load) | 14 Nov 2024 | https://www.justice.gov/usao-ndca/pr/cruise-admits-submitting-false-report-influence-federal-investigation-and-agrees-pay |
| CNBC Tesla | CNBC, "Tesla loses bid to toss $243 million verdict" | 20 Feb 2026 | https://www.cnbc.com/2026/02/20/tesla-loses-bid-toss-243-million-verdict-fatal-autopilot-crash-suit.html |
| CA DMV Tesla | California DMV, "Tesla Takes Corrective Action to Avoid DMV Suspension" (via search summary) | 17 Feb 2026 | https://www.dmv.ca.gov/portal/news-and-media/tesla-takes-corrective-action-to-avoid-dmv-suspension/ |

---

### 1. SAE J3016: levels, terms, roles

#### 1.1 What J3016 says it is (and is not)

- "SAE's levels of driving automation are descriptive and informative, rather than normative, and technical rather than legal." — **primary** (J3016-2021 §4, text above Table 1)
- Table 2 roles: "This assignment of roles refers to technical aspects of vehicle operation rather than to legal aspects." — **primary** (J3016-2021 §4)
- "Terms such as 'drive,' 'operate,' 'driver,' and 'operator' may have legal meanings that are different from their technical meanings." — **primary** (J3016-2021 §3.20 Note 3)
- §8.1: "This document is not a specification and imposes no requirements." It also says a level does not mean a feature is "non-compliant" or "unsafe". — **primary** (J3016-2021 §8.1)
- §8.2: levels are "assigned, rather than measured" and reflect the manufacturer's design intent. No test can verify a level. — **primary** (J3016-2021 §8.2)
- §8.3: levels are nominal, not ordinal, and never fractional. So "Level 2+" is not a J3016 level. — **primary** (J3016-2021 §8.3 heading)
- Slide point: J3016 itself says it is **not** about liability. The liability framing is the lecture's, built on J3016's role split. — **primary** (quotes above)

#### 1.2 Core terms (J3016-2021)

- **DDT (§3.10):** "All of the real-time operational and tactical functions required to operate a vehicle in on-road traffic", excluding strategic functions (trip scheduling, destinations). Subtasks: lateral control, longitudinal control, OEDR (monitoring), object/event response, maneuver planning, conspicuity (lights, horn, signals). — **primary**
- **DDT fallback (§3.12):** the response by the user (perform the DDT or reach a minimal risk condition) or by the ADS (reach a minimal risk condition) after a DDT-relevant system failure or on ODD exit. — **primary**
- **Minimal risk condition (§3.16):** "A stable, stopped condition to which a user or an ADS may bring a vehicle after performing the DDT fallback in order to reduce the risk of a crash when a given trip cannot or should not be continued." — **primary**
- **ODD (§3.21):** "Operating conditions under which a given driving automation system or feature thereof is specifically designed to function", including environmental, geographic and time-of-day limits and required traffic or roadway features. — **primary**
- ODD note on weather: "inclement weather, obscured lane lines" can change fast; such changes are not automatically an ODD exit, the ADS decides when fallback is needed. — **primary** (§3.21 Note 1)
- **Request to intervene (§3.25):** an alert from a Level 3 ADS telling the fallback-ready user to promptly perform the DDT fallback. — **primary**
- Section numbering note: in the 2021 text, DDT fallback is §3.12, minimal risk condition §3.16, user roles §3.31 (not 3.11 / 3.17 / 3.32 as in the 2018 edition). — **primary**

#### 1.3 User roles (§3.31)

- Five non-overlapping roles: driver, passenger, DDT fallback-ready user, driverless operation dispatcher, remote assistant. — **primary** (§3.31 Notes 1–2)
- **Driver (§3.31.1):** "A user who performs in real time part or all of the DDT and/or DDT fallback." — **primary**
- **Passenger (§3.31.2):** "A user in a vehicle who has no role in the operation of that vehicle." The person in the driver's seat of an engaged Level 4 freeway feature is a passenger. — **primary**
- **Fallback-ready user (§3.31.3):** the user of an engaged Level 3 feature "who is properly qualified and able to operate the vehicle and is receptive to ADS-issued requests to intervene and to evident DDT performance-relevant system failures". A Level 3 ADS assumes one is available; Levels 4 and 5 do not. — **primary**
- Role follows design, not behavior: a driver who does not watch the road during Level 1 ACC is still the driver. — **secondary** (Koopman, CMU J3016 user guide, https://users.ece.cmu.edu/~koopman/j3016/)

#### 1.4 The levels (J3016-2021 §5)

- **L0 No Driving Automation:** "The performance by the driver of the entire DDT, even when enhanced by active safety systems." — **primary**
- **L1 Driver Assistance:** sustained, ODD-specific lateral **or** longitudinal control; "the driver performs the remainder of the DDT." — **primary**
- **L2 Partial Driving Automation:** lateral **and** longitudinal control; "the driver completes the OEDR subtask and supervises the driving automation system." — **primary**
- **L3 Conditional Driving Automation:** the ADS performs the entire DDT; the fallback-ready user is "receptive to ADS-issued requests to intervene" and to evident failures. Note 2: the user "need not supervise a Level 3 ADS while it is engaged". — **primary**
- L3 timing: the ADS keeps driving "for at least several seconds" after a request to intervene (§3.12 Note 3). J3016 gives no number; R157 gives 10 s (section 2.1). — **primary**
- **L4 High Driving Automation:** the ADS performs the entire DDT **and** the DDT fallback within its ODD. "The user does not need to supervise a Level 4 ADS feature or be receptive to a request to intervene." Automated fallback is "the primary difference between Level 4 and Level 3". — **primary**
- **L5 Full Driving Automation:** entire DDT and fallback, "unconditional (i.e., not ODD-specific)". — **primary**
- Who drives / watches / falls back, straight from J3016: L0–2 driver drives-or-supervises and falls back; L3 ADS drives, nobody supervises, human falls back; L4–5 ADS drives and falls back. — **primary** (derived from §5.1–5.6)

#### 1.5 Later revision (2026)

- A J3016 revision was published on **20 Sep 2026**, led by a Korean ETRI team (Cha Hong-gi), after about 3.5 years of work. — **secondary** (J3016-2026 news; ANSI store also lists "SAE J3016-2026")
- Still six levels (0–5). The level descriptions were rewritten around the roles of driver and vehicle to stop confusion between assistance and automation, citing unofficial terms like "Level 2+". — **secondary** (J3016-2026 news)
- I did not see the 2026 text. Exact new wording is **unverified**. Cite the 2021 text for definitions, and mention 2026 as "reworded, same six levels". **Changed in 2026.**

---

### 2. UN regulations: R157, R171, the new ADS regulation

#### 2.1 UN R157 (ALKS, Level 3)

- Original R157 (00 series): first binding UN rule for Level 3, in force January 2021, motorway, up to 60 km/h, no lane changes. — **secondary** (EU OJ 2021/389 and UNECE press, via search summary; sensor-maps.md)
- 01 series: ALKS defined for "travelling speed of 130 km/h or less" (§2.1); adds regular lane changes and MRM lane changes; in force **4 Jan 2023**. — **primary** (R157-01, cover page and §2.1)
- Regular (non-MRM) lane changes only for M1 and N1 vehicles. — **primary** (R157-01 §5.2.6.5 footnote 3)
- **Transition demand timing:**
  - Escalate the transition demand "latest after 4 s". — **primary** (R157-01 §5.4.3.2)
  - System keeps driving during the transition phase; may slow, but not stop unless needed. — **primary** (§5.4.3)
  - If the driver does not respond, "a minimum risk manoeuvre shall be started, earliest 10 s after the start of the transition demand." — **primary** (§5.4.4.1)
  - Severe ALKS or vehicle failure: MRM may start immediately. — **primary** (§5.4.4.1.1)
- **MRM:** bring the vehicle to standstill, aim for ≤ 4.0 m/s² deceleration, hazard lights on; ALKS can only be reactivated after a new engine start. — **primary** (§5.5.1–5.5.5)
- **Driver availability:**
  - Transition demand if the driver is out of the seat for more than 1 s, or the belt is unbuckled. — **primary** (§6.1.2)
  - Driver is "deemed to be unavailable unless at least two availability criteria (e.g. input to driver-exclusive vehicle control, eye blinking, eye closure, conscious head or body movement) have individually determined that the driver is available in the last 30 seconds." — **primary** (§6.1.3.1)
  - If unavailable: distinct warning, and a transition demand at the latest after **15 s** of warning. — **primary** (§6.1.3.1)
  - "Other activities than driving" on built-in displays are suspended as soon as a transition demand starts. — **primary** (§6.1.4)
- Data recorder (DSSAD) must be operational to activate. — **primary** (§6.2.3 (d))
- Current status: still the Level 3 approval route in UN/EU law until the new ADS regulation applies (section 2.3). The ADS regulation covers Level 3+, and R157 stays for ALKS. — **secondary** (Covington ADS)

#### 2.2 UN R171 (DCAS, Level 2 incl. hands-off)

- R171 treats DCAS as Level 2: the system assists but never replaces the driver; the driver stays responsible. — **secondary** (search summaries of the EU OJ text; EUR-Lex did not load)
- 00 series in force **22 Sep 2024**. 01 series in force **26 Sep 2025**. — **primary** (GAR R171 table)
- The 01 series added system-initiated maneuvers; the driver stays responsible and can reject or override. — **secondary** (EU AI Alliance blog on futurium, via search summary)
- "UN R171 already allows hands-off driving on motorways." — **secondary** (ETSC TAD, 1 Dec 2026)
- **02 series** adopted by WP.29 at its 199th session (22–26 Jun 2026, document WP.29/2026/86). — **secondary** (TeslAnt R171; GAR lists it "Adopted")
- 02 series content, as Japan transposes it:
  - Hands-off allowed on "quasi-motorways" (multi-lane, divided, no intersections or crosswalks), if hands-on/off does not toggle often and cyclists are detected and followed. — **primary** (MLIT R171, my translation)
  - Lane changes **without driver approval** extended to general roads, if a gaze-monitoring function is fitted. — **primary** (MLIT R171, my translation)
  - Japan: rule change planned Dec 2026, applies (if fitted) from Sep 2032. — **primary** (MLIT R171)
- 02 series entry into force: **January 2027**. GAR gives 13 Jan 2027; TeslAnt says probably 28 Jan 2027; an earlier UK estimate said 24 Dec 2026. — **secondary**, dates conflict. **Changed in 2026.**
- Related 2026 event: the Dutch RDW gave Tesla's "Tesla Assisted Driving" (ex-FSD Supervised) provisional approval on 10 Apr 2026 under an Article 39 exemption (EU 2018/858), for behavior R171 does not yet allow. Czechia was one of 11 states that recognized it. — **secondary** (ETSC TAD)
- An EU committee (TCMV) voted on 15 Dec 2026 to back EU-wide authorization; the Commission is expected to adopt it in January 2027. — **secondary** (Tesla Oracle, notanfsdtracker, quoting a Commission spokesperson; no official record seen). **Changed in 2026.**

#### 2.3 Global ADS regulation (WP.29 / GRVA)

- GRVA adopted the draft UN Regulation and recommended the draft GTR in January 2026 (session 19–23 Jan 2026). — **secondary** (Covington ADS; connectedautomateddriving.eu)
- Scope: vehicles whose ADS performs the entire DDT within an ODD, i.e. Level 3 and higher. ALKS (R157) stays separate. — **secondary** (Covington ADS)
- WP.29 adopted both at its 199th session, June 2026: a UN Regulation (1958 Agreement) and a GTR (1998 Agreement). — **secondary** (FIA, Xinhua, People's Daily, via search summary)
- The UN Secretary-General received draft **UN Regulation No. [185]**, "Uniform provisions concerning the approval of motor vehicles with regard to their Automated Driving Systems", on 28 Jul 2026. Notified 30 Jul 2026. — **primary** (UN CN.288.2026)
- It is adopted unless more than one fifth of Contracting Parties object within six months, and enters into force on adoption. So **about end of January 2027**, if nobody blocks it. — **primary** for the rule (UN CN.288.2026); the date is my arithmetic.
- Content: safety management system across the lifecycle, data storage, in-service monitoring; critical occurrences reported within 30 days. — **secondary** (search summary of the EUR-Lex draft and trade press)
- EU expected to put it into its type-approval framework soon after adoption; China says national standards will add L3/L4 detail. — **secondary** (Covington ADS; Xinhua)
- Status at end of 2026: adopted by WP.29, in the six-month notification window, **not yet in force**. — **primary** (UN CN.288.2026). **Changed in 2026.**

---

### 3. Level 3 status at end of 2026

Headline: **in Europe, no new car can be ordered with Level 3 at the end of 2026.** Mercedes and BMW
both dropped it in 2026; China started its first L3 pilots. **Changed in 2026.**

#### 3.1 Mercedes DRIVE PILOT

- Not offered in the S-Class facelift (unveiled 29 Jan 2026) or the EQS facelift (planned October 2026). Both get MB.DRIVE ASSIST PRO, a Level 2 system with eyes on the road. — **secondary** (electrive MB, citing Handelsblatt and JESMB)
- Reasons given: €6,000–9,000 option, lidar cost, motorway-only ODD; the Level 2 system works in cities and at junctions for less money. — **secondary** (electrive MB)
- Mercedes calls it a pause, not an exit from Level 3/4; the next S-Class is reported to target Level 4 around 2028–2030. — **secondary** (electrive MB)
- Existing DRIVE PILOT cars (2021–2025 S-Class and EQS) keep working. — **secondary** (search summaries of WardsAuto and others; not confirmed by Mercedes)
- Facelift press kit lists 10 cameras, 5 radars, 12 ultrasonics and no lidar. — **primary** (already in sensor-maps.md)

#### 3.2 BMW Personal Pilot L3 (7 Series)

- Ordered from December 2023 for €6,000, delivered from March 2024, Germany only; up to 60 km/h on motorways with separated carriageways. — **primary** (BMW 2023) / **secondary** for the March 2024 date (trade press)
- The driver "has to be ready to reassume the task of driving at any time." — **secondary** (search summary of BMW 2023)
- Dropped with the 7 Series facelift (spring 2026). Replaced by a Level 2 Motorway Assistant, hands-off up to 130 km/h, option about €1,450. — **secondary** (AutoWorld BMW, citing Automobilwoche)
- Reason: too few buyers. Joachim Post (BMW R&D, Nov 2026): "We continue to focus on Level 3 systems. However, it won't be widely adopted." He named China as "the driving force". — **secondary** (BMWBlog Nov 2026). **Changed in 2026.**

#### 3.3 Honda Legend (2021)

- World's first approved Level 3 production car: MLIT type designation announced 11 Nov 2020. — **primary** (Honda 2021)
- Lease sales in Japan from 5 Mar 2021; **100 units**; ¥11,000,000. — **primary** (Honda 2021)
- Traffic Jam Pilot: expressway congestion only. The driver may watch TV or DVD on the navigation screen. — **primary** (Honda 2021)
- No response to takeover requests → escalating alarms and belt vibration, then slow and stop with hazards and horn, lane change to the shoulder if possible. — **primary** (Honda 2021)
- Production ended in January 2022. — **unverified** (not checked)

#### 3.4 Stellantis

- Shelved its "AutoDrive" Level 3 program in August 2025, citing low demand, six months after calling it ready. Sources told Reuters the stop was "permanent rather than a postponement". — **secondary** (AutoWorld BMW, citing Reuters)

#### 3.5 China

- **15 Dec 2025:** MIIT gave the first conditional Level 3 road-access approvals:
  - Changan Deepal SL03: single lane, congested traffic, up to **50 km/h**, set roads in Chongqing.
  - BAIC Arcfox Alpha S: single lane, up to **80 km/h**, set expressways in Beijing.
  - Pilot permits on set routes, not national approval; not sold directly to consumers in the pilot phase. — **secondary** (CnEVPost L3; TechNode; CarNewsChina)
- A second batch was "underway" in October 2026; no models named. — **secondary** (CnEVPost L3, quoting MIIT's Guo Shougang)
- Mandatory national standard "Safety Requirements for Autonomous Driving Systems of ICVs" (announced Aug 2026) applies from **1 Jul 2027**, covers L3 and L4, and requires performance at least equal to "a competent and attentive human driver". — **secondary** (CnEVPost L3). **Changed in 2026.**
- MIIT draft (20 Oct 2026): turquoise "ADS active" exterior lights for L3+, from 1 Jan 2028. — **secondary** (CnEVPost L3)

#### 3.6 Others

- Mercedes DRIVE PILOT in Nevada and California (up to 40 mph) is also reported paused for the 2026 S-Class. — **secondary** (bike-ev.com, via search summary)
- No other production Level 3 approvals found for Europe or the US in 2026. — **unverified**

---

### 4. Level 4 laws and oversight

#### 4.1 Germany: Act on Autonomous Driving (2021) and AFGBV (2022)

- Published 27 Jul 2021, in force **28 Jul 2021**. Ministry calls it a stopgap until international rules are harmonized. — **secondary** (BMV AFG and ADAC, via search summary)
- Autonomous driving function (§1d(1) StVG): the vehicle can do the driving task "ohne eine fahrzeugführende Person selbstständig in einem festgelegten Betriebsbereich" (without a driver, on its own, in a defined operating area). — **primary** (StVG §1d)
- **Technische Aufsicht** (§1d(3)): "diejenige natürliche Person, die dieses Kraftfahrzeug während des Betriebs" deactivate it and release driving maneuvers. A remote human, not a driver. — **primary** (StVG §1d)
- Minimal risk condition (§1d(4)): stop "an einer möglichst sicheren Stelle" and switch on the hazard lights. — **primary** (StVG §1d)
- Duties of the technical supervisor (§1f(2)): deactivate the function without delay when the system signals it; assess and release alternative maneuvers; contact the occupants without delay when the vehicle reaches a minimal risk condition. — **primary** (StVG §1f)
- The holder (Halter) must ensure the supervisor's duties are fulfilled. — **primary** (StVG §1f(1))
- Extra liability insurance for the technical supervisor, on top of the holder's motor insurance. — **secondary** (search summary of BMV/ADAC)
- **Liability caps double** for cars with automated (§1a) or autonomous (§1e) functions: personal injury €5 M → **€10 M**, property €1 M → **€2 M**. — **primary** (StVG §12(1))
- AFGBV (approval and operation ordinance) dated **24 Jun 2022**; amended 12 May 2026. It points to ISO 26262 and ISO/PAS 21448 (SOTIF) as the state of the art. — **primary** (AFGBV header and text). What the 2026 amendment changed: **unverified**.
- Level 3 rule in German law, for the contrast (§1b StVG): the driver may turn away from traffic but must stay "wahrnehmungsbereit" and take over "unverzüglich" when the system asks or when it is obvious the conditions no longer hold. — **primary** (StVG §1b)

#### 4.2 EU Regulation 2022/1426 (ADS of fully automated vehicles)

- Implementing regulation for type approval of the ADS of fully automated vehicles. Use cases: driverless vehicles in predefined areas, hub-to-hub routes, automated valet parking. — **secondary** (search summary of EUR-Lex; InterRegs)
- Adopted 5 Aug 2022. — **unverified** (from memory, EUR-Lex did not load)
- "Small series" only: under (EU) 2018/858 an approved type is limited to **1,500 vehicles per year**. — **secondary** (InterRegs)
- Amended by **(EU) 2026/481** of 3 Mar 2026 (in force 24 Mar 2026): adds an Annex V with technical rules for automated valet parking. — **secondary** (ERTICO; EUR-Lex search listing). **Changed in 2026.**
- Whether 2026/481 lifts the small-series cap: ERTICO speaks of "the shift away from restricted 'small-series' approvals" but does not give the rule. — **unverified**

#### 4.3 California AB 1777 and the 2026 DMV rules

- AB 1777 (signed 2024) lets police issue a "notice of autonomous vehicle noncompliance" to the **manufacturer** when a driverless AV commits a moving violation. — **secondary** (CA DMV 2025 highlights; CalMatters)
- DMV approved the implementing regulations on **28 Apr 2026**. They also lift the ban on AVs of 10,001 lb GVWR and over (heavy trucks), with 500,000 test miles per phase vs 50,000 for light duty. — **primary** (CA DMV 2026)
- Notices effective **1 Jul 2026**; manufacturer reports to DMV within 72 h (24 h for serious cases); DMV decides on remediation. — **secondary** (DMV memo AVIM 2026-002 and CA Gazette, via search summary). **Changed in 2026.**
- First-responder rules: a two-way link that answers within **30 s**; manual override access for responders; emergency geofences that fleets must leave within **2 minutes**. — **primary** (CA DMV 2026)

#### 4.4 NHTSA Standing General Order 2021-01

- First issued June 2021 (order PDF dated 29 Jun 2021). Third Amended SGO issued 24 Apr 2025, effective 16 Jun 2025. — **secondary** (NHTSA URL date; Mayer Brown/Sidley summaries)
- Applies to named manufacturers and operators, for crashes on US public roads where ADS or Level 2 ADAS was engaged at or within **30 s** before the crash. — **primary** (NHTSA SGO FR)
- Report within **5 days**: any ADS or L2 crash with hospital transport, fatality, air-bag deployment, or a vulnerable road user hit; for ADS also any tow-away. Less severe ADS crashes are reported monthly (with a property-damage threshold). — **primary** (NHTSA SGO FR)
- The 2025 changes cut burden: no duplicate reports, no monthly "nil" reports, fewer data fields. — **primary** (NHTSA SGO FR)
- 2026: NHTSA asked OMB for a three-year renewal of the SGO information collection (60-day notice 4 Mar 2026; 30-day notice May 2026). — **primary** (NHTSA SGO FR)

---

### 5. Liability cases

#### 5.1 Uber ATG, Tempe, Arizona (18 Mar 2018)

- An Uber test Volvo XC90 in autonomous mode struck and killed Elaine Herzberg, who was walking a bicycle across N. Mill Avenue outside a crosswalk. — **primary** (NTSB HAR-19/03 page) / **secondary** for the name (NPR)
- NTSB probable cause: "the failure of the vehicle operator to monitor the driving environment and the operation of the automated driving system because she was visually distracted throughout the trip by her personal cell phone." — **primary** (NTSB HAR-19/03)
- Contributing: Uber ATG's "inadequate safety risk assessment procedures", ineffective oversight of operators, and poor handling of automation complacency, all from an inadequate safety culture; the pedestrian's impaired crossing; Arizona DOT's "insufficient oversight". — **primary** (NTSB HAR-19/03)
- The system detected her about 6 s before impact. It decided emergency braking was needed only 1.3 s before impact. Volvo's own AEB was disabled under computer control. — **secondary** (NTSB preliminary report, via NPR and CBS, 24 May 2018)
- Board meeting 19 Nov 2019. — **secondary** (press reports)
- Uber was **not** criminally charged (Yavapai County Attorney, March 2019). Uber settled with the family within days of the crash. — **secondary** (NPR 2023, Reuters via search summary)
- Safety driver Rafaela Vasquez: charged with negligent homicide (Aug 2020); pleaded guilty to **endangerment** on 28 Jul 2023; sentenced to **3 years supervised probation**. — **secondary** (NPR, azfamily, 28 Jul 2023)
- Who paid: the human backup driver, criminally; Uber civilly (settlement). — **secondary**

#### 5.2 Cruise, San Francisco (2 Oct 2023)

- A human-driven car hit a pedestrian and threw her into the path of a driverless Cruise. The Cruise braked, then started a pullover and **dragged her about 20 feet**. — **secondary** (NHTSA consent order coverage, ABC/CBS)
- **24 Oct 2023:** California DMV suspended Cruise's driverless deployment and testing permits. Grounds: vehicles "not safe for the public's operation"; Cruise "misrepresented any information related to safety"; "unreasonable risk to the public". Testing with a safety driver was not affected. — **primary** (CA DMV Cruise)
- **30 Sep 2024:** NHTSA consent order, **$1.5 M** penalty for incomplete crash reports that left out the drag; 2-year term (plus an optional third). — **secondary** (CBS, TechCrunch, ABC; NHTSA page returned 403)
- **14 Nov 2024:** Cruise admitted filing a false report to influence a federal investigation; deferred prosecution agreement, **$500,000** fine, 3-year term with a safety compliance program. — **secondary** (DOJ release via CBS and TechCrunch)
- **10 Dec 2024:** GM stopped funding Cruise robotaxis and folded the team into its driver-assistance work, after more than $10 B spent since 2016. — **secondary** (NPR, TechCrunch, 11 Dec 2024)
- Who paid: the company (regulator fines, criminal DPA, loss of permits). No driver to blame; the hit-and-run human driver was not identified. — **secondary** / **unverified** for the hit-and-run detail

#### 5.3 Benavides v. Tesla, Miami (verdict 1 Aug 2025)

- Crash: April 2019, Key Largo, Florida. George McGee, driving a Model S on Enhanced Autopilot, dropped his phone and reached for it. The car went through a T-intersection at just over 60 mph and hit a parked Tahoe; Naibel Benavides Leon (22) died, Dillon Angulo was badly injured. — **secondary** (CNBC Tesla)
- Federal jury (S.D. Florida), 1 Aug 2025: **$129 M** compensatory, Tesla **33 %** at fault (about **$42.6 M**), plus **$200 M** punitive against Tesla. Total for Tesla about **$243 M** (judgment $242.57 M). Driver 67 % at fault; he was not a defendant (settled earlier). — **secondary** (NPR, 2 Aug 2025; Fortune)
- First federal jury verdict against Tesla over Autopilot in a death case. — **secondary** (Fortune, NPR)
- Tesla refused a $60 M settlement offer before trial. — **secondary** (TechCrunch, 25 Aug 2025; Litigation Sentinel)
- **20 Feb 2026:** Judge Beth Bloom denied Tesla's motions for judgment or a new trial: "evidence admitted at trial more than supports the jury verdict." — **secondary** (CNBC Tesla). **Changed in 2026.**
- Appeal: notice filed 16 Mar 2026, 11th Circuit No. 26-10858; Tesla's reply brief filed about 6 Nov 2026; Florida AG and the US Chamber filed amicus briefs for Tesla. **No appellate ruling by end of 2026.** — **secondary** (law-firm blogs, settlementinsight; not checked on PACER)
- Who paid: Tesla, for a Level 2 system, although the driver was "the driver" in J3016 terms. Good slide: J3016 says who drives, a jury decides who pays.

#### 5.4 Other notable decisions

- California DMV (Dec 2025) adopted a judge's finding that Tesla's "Autopilot" and "Full Self-Driving" marketing broke state law. Tesla stopped using "Autopilot" in California marketing, and on **17 Feb 2026** the DMV dropped the 30-day sales suspension. — **secondary** (CA DMV Tesla, via search summary; The Register, TechCrunch). **Changed in 2026.**
- Tesla is reported to have settled at least four more Autopilot cases after the Benavides verdict. — **secondary** (search summary of legal blogs)
- No 2026 jury verdict against a robotaxi operator (Waymo, Zoox) found. — **unverified**

#### 5.5 Mercedes' liability position for DRIVE PILOT

- German law combines "driver, holder and manufacturer liability". The manufacturer "may be liable for damage caused by a product defect"; this "applies to both automated and conventional vehicles." — **primary** (MB legal, updated Nov 2025)
- In Level 3, "the person at the wheel may turn away from the driving task under certain conditions" but "must take over the driving task again at any time if the system requests them to do so." — **primary** (MB legal)
- In 2022, Mercedes was reported to accept liability for crashes caused by the system while DRIVE PILOT is engaged and used correctly. — **secondary** (CleanTechnica, 23 Mar 2022; already in sensor-maps.md). Mercedes' own legal page states only product liability, not a blanket promise.

---

### Slide-ready summary: who drives, who watches, who pays

| | Who drives | Who watches | Who falls back | Who pays (in practice) |
|---|---|---|---|---|
| L2 (R171, Autopilot) | System (steer + speed) | Driver, always | Driver | Driver, **and** maker if the design or marketing is defective (Benavides: Tesla 33 %) |
| L3 (R157, DRIVE PILOT) | System, in ODD | Nobody; driver stays "receptive" | Driver, ≥10 s after transition demand | Holder (strict, caps doubled in DE) + maker for product defects |
| L4 (StVG §1d, EU 2022/1426) | System | Remote technical supervisor (DE) | System (minimal risk condition) | Operator/holder; maker (Cruise: fines + DPA) |
| Test vehicle with safety driver | System | Safety driver | Safety driver | Safety driver, criminally (Uber: Vasquez plea) |

### What changed in 2026

- SAE J3016 revised (20 Sep 2026), levels reworded around roles. — **secondary**
- WP.29 adopted the global ADS regulation (UN R[185]) and GTR (June 2026); R185 enters force about late January 2027 if no objections. — **primary/secondary**
- R171 02 series adopted (June 2026): hands-off beyond motorways, system lane changes on general roads; in force January 2027. — **secondary**
- Mercedes and BMW both dropped Level 3 from new cars; no Level 3 new-car option in Europe at year end. — **secondary**
- China's first L3 pilots running (since Dec 2025); national L3/L4 standard from July 2027. — **secondary**
- EU 2022/1426 amended for automated valet parking (Mar 2026). — **secondary**
- California: police notices to AV makers from 1 Jul 2026; heavy-duty AVs allowed. — **primary/secondary**
- Benavides verdict upheld by the trial judge (Feb 2026); appeal pending. — **secondary**
- Tesla Assisted Driving: RDW exemption (Apr 2026), EU committee vote for EU-wide approval (15 Dec 2026). — **secondary**

---

## Part 2. Tesla's bet, its costs, Waymo's numbers, and the miles problem

Research notes for the Autonomy lecture. Web research only, done 2026-12-28.


tesla.com refused automated fetches (HTTP 403 / Access Denied), so Tesla's own pages (blog, support
page, FSD safety page) are reached only through news reports here. A Wayback Machine fetch was
blocked by this session's auto-mode check, so I did not retry it. If a slide needs a Tesla page
quoted, open it in a browser.

### Sources used

| Short name | Document | Version / date | URL |
|---|---|---|---|
| PE22-002 open | NHTSA ODI Resume, PE22-002 "Unexpected Brake Activation" (opening) | Opened 16 Feb 2022 | https://static.nhtsa.gov/odi/inv/2022/INOA-PE22002-4385.PDF |
| PE22-002 close | NHTSA ODI Resume, PE22-002 (closing) | Closed 29 Jun 2026 | https://static.nhtsa.gov/odi/inv/2022/INCLA-PE22002-25796.pdf |
| 23V-838 | Tesla Part 573 Safety Recall Report 23V-838 (Autosteer) | Submitted 12 Dec 2023 | https://static.nhtsa.gov/odi/rcl/2023/RCLRPT-23V838-8276.PDF |
| PE24-031 open | NHTSA ODI Resume, PE24-031 "FSD Collisions in Reduced Roadway Visibility Conditions" | Opened 17 Oct 2024 | https://static.nhtsa.gov/odi/inv/2024/INOA-PE24031-23232.pdf |
| PE24-031 close | NHTSA ODI Resume, PE24-031 (closed by upgrade) | Closed 18 Mar 2026 | https://static.nhtsa.gov/odi/inv/2024/INCLA-PE24031-87755.pdf |
| EA26-002 | NHTSA ODI Resume, EA26-002 (same subject, Engineering Analysis) | Opened 18 Mar 2026 | https://static.nhtsa.gov/odi/inv/2026/INOA-EA26002-10023.pdf |
| PE25-012 | NHTSA ODI Resume, PE25-012 "Traffic safety violations while FSD is engaged" | Opened 7 Oct 2025 | https://static.nhtsa.gov/odi/inv/2025/INOA-PE25012-19171.pdf |
| RAND 2016 | Kalra & Paddock, *Driving to Safety*, RR-1478 | 12 Apr 2016 | https://www.rand.org/pubs/research_reports/RR1478.html |
| RAND 2026 | Morgan, *Update to Driving to Safety*, RR-1478-2 | Dec 2026 (web page 22 Dec 2026) | https://www.rand.org/pubs/research_reports/RR1478-2.html |
| NHTSA 2025 | NHTSA, Early Estimate of Motor Vehicle Traffic Fatalities and Fatality Rate in 2025, DOT HS 813 800 | Apr 2026 | https://crashstats.nhtsa.dot.gov/Api/Public/ViewPublication/813800 |
| Waymo hub | Waymo Safety Impact hub | Data through Sep 2026 | https://waymo.com/safety/impact |
| Waymo 339M | Waymo blog "339 Million Miles Later" | 16 Dec 2026 | https://waymo.com/blog/shorts/dec2026safetyhub/ |
| Waymo YIR | Waymo blog "From 5 cities to 15: How Waymo scaled in 2026" | 22 Dec 2026 | https://waymo.com/blog/2026/12/2026-year-in-review/ |
| Swiss Re 2024 | Waymo blog on the first Swiss Re study (25.3M miles) | Dec 2024 | https://waymo.com/blog/2024/12/new-swiss-re-study-waymo/ |
| Swiss Re 2026 | Waymo blog on the Swiss Re 220.7M-mile study | 10 Dec 2026 | https://waymo.com/blog/2026/12/swissre220milestudy/ |
| Kusano 2025 | Kusano et al., "Comparison of Waymo Rider-Only crash rates by crash type to human benchmarks at 56.7 million miles", Traffic Injury Prevention 26(S1) | 2025 | https://arxiv.org/abs/2505.01515 |
| RDW 2026 | RDW, "Explanation of the type approval of FSD Supervised" | 17 Jun 2026 | https://www.rdw.nl/en/news/2026/explanation-of-the-type-approval-of-fsd-supervised |
| EMMA | Hwang et al., "EMMA: End-to-End Multimodal Model for Autonomous Driving", arXiv:2410.23262 | 30 Oct 2024 (TMLR 2025) | https://arxiv.org/abs/2410.23262 |
| UniAD | Hu et al., "Planning-oriented Autonomous Driving", CVPR 2023 | Jun 2023 | https://openaccess.thecvf.com/content/CVPR2023/html/Hu_Planning-Oriented_Autonomous_Driving_CVPR_2023_paper.html |
| Nissan–Wayve | Nissan press releases | 10 Apr 2025; 10 Dec 2025 | https://global.nissannews.com/en/releases/250410-01-e and https://global.nissannews.com/en/releases/251210-01-e |
| Karpathy CVPR 2021 | CVPR 2021 Workshop on Autonomous Driving, full-day video (Karpathy from ~7h51m) | 20 Jun 2021 | https://www.youtube.com/watch?v=eOL_rCK59ZI&t=28296s |
| News | TechCrunch, Electrek, CleanTechnica, TNW, GCN, CBS, Bloomberg Law (named per bullet) | various | per bullet |

---

### 1. Tesla timeline

#### 1.1 Hardware and sensors

- **Oct 2014**: Autopilot hardware 1 on Model S. Mobileye EyeQ3 camera chip, one forward camera, forward radar, 12 ultrasonic sensors. Hardware dates vary by source (one timeline says 17 Sep 2014). — **secondary** (notateslaapp.com and InsideEVs hardware timelines)
- **19 Oct 2016**: Tesla says all cars now built have "the hardware needed for full self-driving capability at a safety level substantially greater than that of a human driver". HW2: 8 cameras (360°, up to 250 m), 12 ultrasonic sensors, forward radar. Tesla's Nvidia-based computer replaces Mobileye. — **secondary** (TechCrunch, Fortune, NPR, 19–20 Oct 2016)
- **Mar–Apr 2019**: HW3, Tesla's own "FSD computer", shown at Autonomy Day on **22 Apr 2019**. — **secondary** (notateslaapp.com timeline; TechCrunch 22 Apr 2019)
- **May 2021**: "Tesla Vision". Radar removed from Model 3 and Model Y built for North America; Model S/X follow in 2022. — **secondary** (TechCrunch 4 Oct 2022; Tesla support page as quoted in search results). The exact day, 25 May 2021, is **unverified** (Tesla page blocked).
- NHTSA's own wording: Tesla began "transitioning away from using both cameras and radars to an exclusively camera-based approach, known as Tesla Vision, in mid-2021". — **primary** (EA26-002)
- **Oct 2022**: ultrasonic sensors removed from Model 3/Y for North America, Europe, Middle East, Taiwan; Model S/X in 2023. Park Assist, Autopark, Summon limited or inactive at first, to be restored over the air. Replaced by a camera "occupancy network". — **secondary** (TechCrunch 4 Oct 2022)
- **2023**: HW4 ("AI4") starts on Model S/X (early 2023), Model Y around May 2023. HW3 cars cannot be retrofitted. — **secondary** (notateslaapp.com, autopilotreview.com; sources disagree by a few months)

#### 1.2 Software

- **Oct 2020**: FSD Beta to a small group of owners. — **unverified** (not re-checked; widely reported)
- **Jan–Mar 2024**: FSD v12, "end-to-end" neural network. Reported to replace "over 300k lines of explicit C++ code". Rollout to a few customers in Jan 2024, wide release in Mar 2024. — **secondary** (Electrek 22 Jan 2024 and 16 Mar 2024; Teslarati)
- **Mar–Apr 2024**: "FSD Beta" renamed "FSD (Supervised)" with v12.3.x. — **secondary** (notateslaapp.com, InsideEVs). Exact date **unverified**.
- NHTSA: "Tesla characterizes FSD as an SAE Level 2 partial automation system requiring a fully attentive driver". — **primary** (PE25-012)

#### 1.3 Robotaxi and Cybercab

- **10 Oct 2024**: "We, Robot" event, Burbank. Cybercab (two seats, no wheel or pedals) and Robovan shown. Target price under $30,000. — **secondary** (CBT News, notateslaapp.com)
- **22 Jun 2025**: Robotaxi launch in South Austin. About 10 Model Ys, invite-only, $4.20 flat fare, **Tesla safety monitor in the front passenger seat**. — **secondary** (TechCrunch 22 Jun 2025, Engadget, TechSpot)
- **Dec 2025**: Tesla starts testing with no one inside in Austin. — **secondary** (TechCrunch 15 Dec 2025)
- **22 Jan 2026**: first public rides with no monitor inside, in Austin. Musk: "Starting with a few unsupervised vehicles mixed in with the broader robotaxi fleet with safety monitors". Riders saw chase cars with monitors following. — **secondary** (TechCrunch and Electrek, 22 Jan 2026)
- Unsupervised share stayed small. Electrek counted 4 to 12 unsupervised Model Ys out of about 80 in Austin (spring 2026). — **secondary** (Electrek 31 Mar 2026; Jalopnik)
- Missed targets: Musk promised 500 cars in Austin and over 1,000 in the Bay Area by end of 2025; the counts were about 42 and 130, nearly all with monitors. — **secondary** (Electrek, via search summary)
- **Apr 2026**: Cybercab production starts at Giga Texas (Musk, Q1 2026 earnings call). — **secondary** (Quartz, Electrek 6 Jul 2026)
- **Oct 2026**: Tesla says its Austin Cybercab fleet went from under 40 to over 300 in about a month. Elluswamy: "one million miles of unsupervised Robotaxi operation". Texas registrations reported by Reuters show far fewer Cybercabs (45). — **secondary** (Motley Fool 15 Oct 2026; TechRadar)
- **Status by Nov 2026**: unsupervised service in **8 US markets**: Austin, Dallas, Houston, Fort Worth, San Antonio (TX); Miami, Orlando, Tampa (FL). Fleet sizes not disclosed. Bay Area is a **supervised** pilot with a safety driver; no California driverless permit. — **secondary** (GCN 12 Nov 2026). I found no December 2026 update.
- Musk ties wide unsupervised rollout to FSD v15, "certainly" by early 2027. Robotaxi "likely will not see material revenue until at least 2027". — **secondary** (Motley Fool / Electrek)
- Robotaxi crashes: 17 SGO-reported ADS crashes July 2025 to March 2026; at least 2 while a teleoperator was driving remotely. Tesla first redacted all narratives, then released them in May 2026. — **secondary** (TechCrunch and Electrek, 15 May 2026)

#### 1.4 Europe

- **10 Apr 2026**: Dutch RDW grants a European type approval for FSD (Supervised), "valid for use in the Netherlands", under UN R171 (DCAS), provisional validity. First in Europe. — **secondary** for date and R171 (Electrek 10 Apr 2026, CBS); **primary** for "valid for use in the Netherlands" (RDW 2026)
- RDW tested "over a period of more than 18 months"; raised Tesla's in-use reporting "from annually to monthly"; reports nearly 40,000 cars, about 24 million km in NL "without any relevant incidents". — **primary** (RDW 2026)
- **15 Dec 2026**: EU Technical Committee on Motor Vehicles (TCMV) votes by qualified majority to extend the approval EU-wide. Conditions: renamed **"Tesla Assisted Driving"**, speed margin cut from 50% to 10% over the detected limit, stricter driver monitoring, hands on wheel above 130 km/h, **HW4 cars only**. Not live until the Commission publishes it (expected early 2027). 12 countries had recognized it nationally before the vote. — **secondary** (Electrek 15 Dec 2026; Commission spokesperson via Bloomberg). Not checked against an official Commission text.

#### 1.5 China

- **4 Dec 2026**: "partial approval" of supervised features (automatic lane change, roundabouts, intersections), about 64,000 yuan. Neither Tesla nor MIIT published what was approved. Since a Feb 2025 MIIT/SAMR notice, L2 functions and OTA updates are part of each model's type approval. — **secondary** (Electrek 4 Dec 2026)

### 2. Tesla's argument, in their words

- Musk, Q4 2017 earnings call, **7 Feb 2018**: lidar is "a crutch that will drive companies to a local maximum that they will find very hard to get out of". — **secondary** (Futurism; TechCrunch's transcript has "hard corner")
- Musk, Autonomy Day, **22 Apr 2019**: "Lidar is a fool's errand." "Anyone relying on lidar is doomed. Doomed!" "[They are] expensive sensors that are unnecessary. It's like having a whole bunch of expensive appendices." — **secondary** (TechCrunch 22 Apr 2019)
- Karpathy, same event: "lidar is really a shortcut … It sidesteps the fundamental problems, the important problem of visual recognition, that is necessary for autonomy. It gives a false sense of progress, and is ultimately a crutch." — **secondary** (TechCrunch 22 Apr 2019). Note: on that day "crutch" was Karpathy's word, not Musk's.
- Musk on X, **10 Apr 2021**: "When radar and vision disagree, which one do you believe? Vision has much more precision, so better to double down on vision than do sensor fusion." — **secondary** (Gizmodo, CleanTechnica 10 Apr 2021). Karpathy reads this tweet aloud at CVPR 2021.
- Karpathy, CVPR 2021 WAD keynote, **20 Jun 2021**: "Three weeks ago, we started to ship cars that have no radar at all." "We've deleted the radar and we are driving on vision alone in these cars." "We are really doubling down on the vision-only approach." — **secondary** (CleanTechnica 21 Jun 2021). Video link in the sources table is primary; I did not watch it.
- Karpathy's data claim in that talk: about 1.5 PB, 1 million 10-second clips from 8 cameras, 6 billion labeled objects, auto-labeled offline. — **secondary** (VentureBeat; reporter's summary, not a verbatim quote)
- Musk later on X (2025): "If lidars/radars disagree with cameras, which one wins?" — sensor contention reduces safety. In 2021 private messages to Electrek he also wrote: "A very high-resolution radar would be better than pure vision, but such a radar does not exist." — **secondary** (Electrek 28 Aug 2025)
- "Humans drive with eyes and biological neural nets, so cameras and silicon neural nets are the way." Musk has said this in several forms. — **unverified** for exact wording and date. Use the 2019/2021 quotes above if a dated source matters.
- Fleet data scale (Tesla's FSD safety page counter): about 8 billion FSD (Supervised) miles in Feb 2026, 10 billion around 3 May 2026, 15 billion by late Sep 2026. About 4.25 billion miles in 2025 alone. — **secondary** (Electrek 3 May 2026; Zacks via Finviz; DriveTesla Canada). A later "17 billion" figure is undated.
- For scale: Waymo's rider-only total is 339 million miles (Sep 2026). Tesla's supervised fleet drives roughly 40 times that per year, but with a human responsible. — derived from the two lines above.

### 3. The costs: NHTSA cases

#### 3.1 Phantom braking, PE22-002

- Opened **16 Feb 2022**. 2021–2022 Model 3 and Y, 416,000 cars at opening. 354 complaints in 9 months: the car "unexpectedly applies its brakes while driving at highway speeds … without warning, at random, and often repeatedly in a single drive cycle". — **primary** (PE22-002 open)
- Closed **29 Jun 2026** without a recall. Population 695,000. Typical event: 10–20 mph drop at highway speed over 1–3 s, no collisions. Often "in sunny conditions with shadows on the roadway". — **primary** (PE22-002 close)
- Key line for the lecture: "Tesla's complaint and field data exhibited some behavior that aligned with the transition from a radar-vision fusion system to vision-only in mid-2021." — **primary** (PE22-002 close)
- Incidents fell after software updates: 45 in 2024, 19 in 2025, 3 in 2026 to date. — **primary** (PE22-002 close)

#### 3.2 Autopilot recall 23V-838

- Submitted **12 Dec 2023**. **2,031,220** vehicles: Model S 2012–2023, X 2016–2023, 3 2017–2023, Y 2020–2023 with Autosteer. — **primary** (23V-838)
- Defect: "the prominence and scope of the feature's controls may not be sufficient to prevent driver misuse". Fix by OTA software (more alerts, driver-monitoring checks). — **primary** (23V-838)
- Path: PE21-020 (13 Aug 2021, 11 crashes into stationary first-responder vehicles) → EA22-002 (8 Jun 2022) → recall. Tesla recalled "while not concurring with the agency's analysis". — **primary** (23V-838 chronology)

#### 3.3 Low visibility, PE24-031 → EA26-002

- PE24-031 opened **17 Oct 2024**. 2.41 million cars with FSD. 4 SGO crashes after "entering an area of reduced roadway visibility conditions … such as sun glare, fog, or airborne dust". "In one of the crashes, the Tesla vehicle fatally struck a pedestrian." — **primary** (PE24-031 open)
- Upgraded to Engineering Analysis **EA26-002** on **18 Mar 2026**. **3,203,754** cars. Now 9 crashes, 1 fatal, 1 injury. — **primary** (EA26-002)
- Problem as NHTSA states it: "Failure of the FSD's degradation detection system, when encountering reduced roadway visibility conditions, to detect a degraded state and to warn the driver appropriately." — **primary** (EA26-002)
- NHTSA on the design: FSD "relies exclusively on vision-based cameras". The system "did not detect common roadway conditions that impaired camera visibility and/or provide alerts … until immediately before the crash occurred". "In each of these crashes, FSD also lost track of or never detected a lead vehicle in its path." — **primary** (EA26-002, PE24-031 close)
- Tesla's own analysis: its updated degradation detector "may have affected 3 of the 9 incidents". Tesla cited "data and labeling limitations"; NHTSA thinks this "could have led to under-reporting". — **primary** (EA26-002)
- NHTSA notes Tesla's April 2025 claim of a "direct photon-counting" camera capability that removes glare degradation, and that NHTSA does not know which cars have the update. — **primary** (PE24-031 close)
- **2 Jul 2026**: NHTSA information request asks for an internal Tesla document titled **"Radar Saves Us"**, "particularly relevant to related design changes to the degradation detection system". — **secondary** (Electrek 21 Jul 2026; I did not see the letter)
- Status at end of 2026: EA open, no recall found. — **secondary** (absence in search results)

#### 3.4 Traffic-law violations, PE25-012

- Opened **7 Oct 2025**. **2,882,566** cars with FSD (Supervised) or FSD (Beta). 58 incidents, 14 crashes, 23 injuries at opening. — **primary** (PE25-012)
- Two main patterns: running red lights (incl. after a full stop; several at one intersection in Joppa, Maryland) and lane changes into opposing traffic / wrong-way turns. Railroad crossings also in scope. — **primary** (PE25-012)
- Focus: whether FSD maneuvers "forestall the driver's supervision when they are unexpectedly performed". — **primary** (PE25-012)
- By Dec 2025 NHTSA counted about 80 violations. Jan 2026: Tesla got a five-week extension to respond. No outcome found. — **secondary** (TechCrunch 5 Dec 2025; Bloomberg Law 16 Jan 2026)

### 4. Waymo safety data

- **339.1 million rider-only miles** through **Sep 2026**, 11 regions (Phoenix 102M, SF Bay 99M, LA 82M, Austin 27M, Atlanta 12M, then Miami, Dallas, Orlando, Nashville, Houston, San Antonio). — **primary** (Waymo hub)
- Versus human benchmarks on the same roads: **serious injury or worse −95% (71 fewer)**, airbag deployment −83% (467 fewer), injury crashes −84% (1,080 fewer), pedestrian injury crashes −93%, cyclist −89%, motorcyclist −93%. — **primary** (Waymo hub)
- Waymo's headline: "95% fewer (20x fewer) serious-injury-or-worse crashes than humans driving in the same areas"; "over two injury crashes" prevented per day. — **primary** (Waymo 339M)
- Caveats Waymo states: all crashes counted regardless of fault; any-injury benchmark adjusted for 32% under-reporting; few freeway miles; no snow cities; **no fatality comparison yet** because there are not enough miles for significance. — **primary** (Waymo hub)
- Peer-reviewed: Kusano et al. 2025, Traffic Injury Prevention, 56.7M RO miles to Jan 2025. No crash type with a significant disbenefit; V2V intersection injury crashes −96%. — **secondary** (arXiv abstract and Waymo research page via search summary)
- Swiss Re study 1 (Dec 2024): 25.3M miles, **−88% property damage claims, −92% bodily injury claims** (9 and 2 claims vs. about 78 and 26 expected). — **secondary** (Waymo blog Dec 2024, Engadget)
- Swiss Re study 3 (**10 Dec 2026**): 220.7M miles to Mar 2026, **−95.2% bodily injury** (20.8×) and **−93.7% property damage** (15.9×) liability claims vs. insured human drivers in the same ZIP codes. Versus newer (MY2020+) cars with ADAS: −94.3% and −91.9%. — **primary** (Swiss Re 2026 blog)
- Scale at year end (**22 Dec 2026**): "more than 925,000 rides" last week, "more than 7 million miles every week", "over 7,000 vehicles", 5 → **15 US cities**, 6 airports. Short of the 1 million rides/week goal. — **primary** (Waymo YIR)
- The 15 cities: Atlanta, Austin, Dallas, Denver, Houston, Las Vegas, Los Angeles, Miami, Nashville, Orlando, Phoenix, San Antonio, San Diego, Tampa, SF Bay Area. — **secondary** (TNW 23 Dec 2026; Waymo YIR names only the 10 new ones)

### 5. The miles problem

#### 5.1 RAND 2016 (Kalra & Paddock)

Assumptions: human rate **1.09 fatalities per 100 million miles (US 2013)**, 77 reported injuries and 190 reported crashes per 100M miles. Test fleet of **100 cars driving 24/7/365 at 25 mph** (≈ 21.9M miles per year). Normal approximation, 95% confidence. — **primary** (RAND 2016 Table 1)

| Question | Fatalities | Injuries | Crashes |
|---|---|---|---|
| Miles with zero failures to show rate ≤ human (95%) | **275 million** (12.5 yr) | 3.9 M (2 mo) | 1.6 M (1 mo) |
| Miles to estimate rate within 20% | **8.8 billion** (400 yr) | 125 M (5.7 yr) | 51 M (2.3 yr) |
| Miles to show 20% better than humans (95% conf., 80% power) | **11 billion** (500 yr; text says 518 yr) | 161 M (7.3 yr) | 65 M (3 yr) |

— **primary** (RAND 2016 Table 1 and text)

- Only 5% better instead of 20%: **215 billion miles**, "nearly 10,000 years" for 100 cars. — **primary** (RAND 2016)
- Conclusion: "test-driving alone cannot provide sufficient evidence for demonstrating autonomous vehicle safety". — **primary** (RAND 2016 web page)

#### 5.2 RAND update, December 2026 (Morgan, RR-1478-2)

- Uses 2023 data, **vehicle-level involvement rates for passenger vehicles**, and an exact Poisson model. Human benchmark: **1.58 vehicles in fatal crashes per 100M miles**; 9.19 serious injury+; 95 any injury reported. — **primary** (RAND 2026 Table 1)
- New numbers: **190 million** failure-free miles for fatal (95% conf.); **4.4 billion** miles to show 20% better on fatalities (50% power); **8.9 billion** with 80% power; **1.2 billion** to show 50% better. 19.5M miles to show 50% better on injuries. — **primary** (RAND 2026 Figs. 1, 3, 4)
- Core finding still holds: miles for "higher severity crashes are very large and would be out of reach for small-scale pre-deployment testing by any single AV operator". — **primary** (RAND 2026)
- Slide use: Waymo's 339M miles are past the 190M zero-failure line in size, but a fatality comparison needs 1–9 billion. Matches Waymo's own "not enough mileage" note. — derived

#### 5.3 Current human rate (US)

- **2025: 36,640 deaths (early estimate), 1.10 per 100 million VMT**, second lowest on record (lowest 1.08 in 2014). 2024: 39,254 deaths, 1.19 per 100M VMT. — **primary** (NHTSA 2025, DOT HS 813 800, Apr 2026)
- So one US fatality per roughly **91 million miles** of human driving (1 / 1.10e-8). — derived

### 6. "It's not only Tesla": other end-to-end work

- **UniAD** (Shanghai AI Lab / OpenDriveLab, CVPR 2023): one network that runs perception, prediction and planning toward the plan. CVPR 2023 **Best Paper**. — **secondary** for the award (project README; CVPR's page I saw calls it a "Top Paper Nominee", one of 12 candidates)
- **Waymo EMMA** (arXiv 30 Oct 2024, TMLR 2025): built on **Gemini**; maps raw camera images straight to planner trajectories, objects and road graph, outputs as text. Limits named by the authors: few frames, no lidar. Research, not the production driver. — **secondary** (arXiv abstract and Waymo blog via search summary)
- **Wayve + Nissan**: Apr 2025 announcement, definitive agreement **10 Dec 2025**. Next-gen ProPILOT with Wayve's end-to-end "AI Driver", from **FY2027 in Japan**. Level 2, driver supervised, and it **keeps lidar** (Ariya prototype: 11 cameras, 5 radars, 1 lidar). — **secondary** (Nissan releases via search summary; TechCrunch 9 Apr 2025)
- Point for the slide: end-to-end learning and a rich sensor suite are separate choices. Waymo (EMMA research) and Nissan/Wayve learn end to end and keep lidar. Tesla is the one that learns end to end and also drops it. — derived

---

## Part 3. Numbers for the weather demo and the planner demo

Research notes for two in-browser demos in Lecture 9 ("Autonomy"): the weather slider (#369) and
the brake-or-swerve planner (#370). Web research and my own arithmetic, done 2026-12-28.


Already covered elsewhere, reused here and not repeated:
`docs/research_notes/Autonomy/sensor-maps.md` (published per-car sensor ranges) and
`docs/research_notes/Lecture 7 theory/radar-lidar-ultrasonic.md` (radar R⁴ and lidar R² range laws,
the 10 % reflectivity convention, 905 vs 1550 nm table, Bijelic fog benchmark §2.7, datasheets
for ARS 408, AT128P, Iris).

### Sources used

| Short name | Document | Version / date | URL |
|---|---|---|---|
| STF | Bijelic et al., "Seeing Through Fog Without Seeing Fog: Deep Multimodal Sensor Fusion in Unseen Adverse Weather", CVPR 2020 (DENSE dataset) | arXiv 1902.08913 | https://arxiv.org/abs/1902.08913 |
| BIJ-FOG | Bijelic, Gruber, Ritter, "A Benchmark for Lidar Sensors in Fog: Is Detection Breaking Down?" (Cerema fog chamber) | IV 2018, arXiv 1912.03251 | https://arxiv.org/abs/1912.03251 |
| HAHNER | Hahner et al., "Fog Simulation on Real LiDAR Point Clouds for 3D Object Detection in Adverse Weather", ICCV 2021 | arXiv 2108.05249v3 | https://arxiv.org/html/2108.05249v3 |
| RASS | Rasshofer, Spies, Spies, "Influences of weather phenomena on automotive laser radar systems", Adv. Radio Sci. 9, 49–60 | 2011 | https://ars.copernicus.org/articles/9/49/2011/ars-9-49-2011.pdf |
| HEINZ | Heinzler et al., "Weather Influence and Classification with Automotive Lidar Sensors" (Cerema chamber, 55 mm/h rain) | IV 2019, arXiv 1906.07675 | https://arxiv.org/abs/1906.07675 |
| P.838 | ITU-R P.838-3, specific attenuation model for rain | 03/2005 (in force) | https://www.itu.int/rec/R-REC-P.838-3-200503-I/en |
| P.840 | ITU-R P.840-9, attenuation due to clouds and fog | 08/2023 | https://www.itu.int/rec/R-REC-P.840 |
| P.1814 | ITU-R P.1814-1, prediction methods for terrestrial free-space optical links (fog and rain in the near IR) | 09/2025 | https://www.itu.int/rec/R-REC-P.1814 |
| ZANG | Zang et al., "The Impact of Adverse Weather Conditions on Autonomous Vehicles", IEEE VT Magazine 14(2), 103–111 | 2019 | doi 10.1109/MVT.2019.2892497 (full text behind a login; abstract and citing papers only) |
| LI-2023 | Li et al., "The Effect of Rainfall and Illumination on Automotive Sensors Detection Performance", Sustainability 15(9), 7260 (Mobileye 6, ARS 408, RS-16 in a rain hall) | 2023 | https://www.mdpi.com/2071-1050/15/9/7260 |
| MOHAMMED | Mohammed et al., "The Perception System of Intelligent Ground Vehicles in All Weather Conditions: A Systematic Literature Review", Sensors 20(22), 6532 | 2020 | https://www.mdpi.com/1424-8220/20/22/6532 |
| KUTILA | Kutila et al., "Automotive LiDAR performance verification in fog and rain", ITSC 2018 (Cerema chamber, 905 and 1550 nm) | 2018 | https://cris.vtt.fi/en/publications/automotive-lidar-performance-verification-in-fog-and-rain/ (abstract only) |
| ESV-NCAP | Perez et al. (IDIADA, Euro NCAP), "Effect of the robustness layers defined by Euro NCAP for the new Crash Avoidance 2026 protocol on perception capabilities of vehicle sensors", paper ESV26-169 | PDF dated 30 Jan 2026 | https://cdn.euroncap.com/cars/assets/ESV_26_169_EFFECT_OF_THE_ROBUSTNESS_LAYERS_DEFINED_BY_EURO_NCAP_FOR_THE_NEW_CRASH_AVOIDANCE_2026_PROTOCOL_ON_PERCEPTION_CAPABILITIES_OF_VEHICLE_SENSORS_6a07dacc5d.pdf |
| IIHS | IIHS news, "New ratings show most headlights need improvement" | 2016 | https://www.iihs.org/news/detail/new-ratings-show-most-headlights-need-improvement |
| GLARE | Gray et al., "GLARE: A Dataset for Traffic Sign Detection in Sun Glare" | arXiv 2209.08716 | https://arxiv.org/abs/2209.08716 |
| WERLING | Werling, Ziegler, Kammel, Thrun, "Optimal trajectory generation for dynamic street scenarios in a Frenét Frame", ICRA 2010, pp. 987–993 | 2010 | doi 10.1109/ROBOT.2010.5509799 (paper itself not reachable: IEEE and ResearchGate refuse fetches) |
| PYROB | PythonRobotics, `FrenetOptimalTrajectory/frenet_optimal_trajectory.py` (an implementation of WERLING) | master, read 2026-12-28 | https://github.com/AtsushiSakai/PythonRobotics/blob/master/PathPlanning/FrenetOptimalTrajectory/frenet_optimal_trajectory.py |
| MOGHADAM | Moghadam & Elkaim, "An Autonomous Driving Framework for Long-term Decision-making and Short-term Trajectory Planning on Frenet Space" (Frenet lattice in CARLA) | arXiv 2011.13099 | https://arxiv.org/abs/2011.13099 |
| PADEN | Paden, Čáp, Yong, Yershov, Frazzoli, "A Survey of Motion Planning and Control Techniques for Self-driving Urban Vehicles", IEEE T-IV 1(1), 33–55 | 2016, arXiv 1604.07446 | https://arxiv.org/abs/1604.07446 |
| BOSS | Urmson et al., "Autonomous Driving in Urban Environments: Boss and the Urban Challenge", J. Field Robotics 25(8), 425–466 | 2008 | https://www.ri.cmu.edu/pub_files/pub4/urmson_christopher_2008_1/urmson_christopher_2008_1.pdf |
| JUNIOR | Montemerlo et al., "Junior: The Stanford Entry in the Urban Challenge", J. Field Robotics 25(9) | 2008 | http://robots.stanford.edu/papers/junior08.pdf |
| L8 | Lecture 8 slides `06-brake-or-steer.md` and `docs/lecture-08-real-systems-research.md` §1.4 (comfort limits) | this repo | — |

---

### Part A. Weather demo

#### A1. Clear-weather ranges to start from

The demo needs one "typical" clear range per sensor. Each is a round number inside the published
spread.

| Sensor | Demo value | What backs it | Tag |
|---|---|---|---|
| Front long-range radar, 77 GHz | **200 m** | STF test car's 77 GHz FMCW radar: "distances up to 200 m". ARS 408: 250 m far range. ARS 540: 300 m. LI-2023 calls the ARS 408's useful range "about 200 m". | **primary** (STF, L7 note); LI-2023 **secondary** (via fetch summary) |
| Lidar, 905 nm | **200 m at 10 % reflectivity** | Hesai AT128P 210 m @10 %, ATX 230 m @10 % (L7 note). | **primary** (L7 note) |
| Lidar, 1550 nm | **200 m at 10 % reflectivity** | MicroVision Iris 200 m @10 %, PoD > 90 % (L7 note). Same number as 905 nm on today's datasheets. | **primary** (L7 note) |
| Front camera (vehicle detection) | **150 m** | Tesla HW2/3: main camera 150 m, narrow 250 m (sensor-maps.md). LI-2023: Mobileye 6 "effective range is about 100 m", error grows beyond. | Tesla **primary** (sensor-maps.md); Mobileye **secondary** |

Note for the slide: the 905 and 1550 nm lidars start from the same 200 m because 1550 nm uses its
higher eye-safe power budget to pay for its costlier, less sensitive InGaAs detector (L7 note §2.3).

#### A2. Physics the factors come from

- **Visibility (MOR) definition.** Meteorological optical range is the path that cuts a beam's
  irradiance to 5 %. That gives specific attenuation γ = 13/V dB/km (V in km), which is
  α ≈ 3/V per meter. — **primary** (P.1814 §4.1.2.1, eq. 4)
- RASS uses the same α = 3/V, with backscatter β = 0.046/V sr⁻¹, and matches measured lidar
  returns at 50, 100, 150 and 200 m visibility. — **primary** (RASS Fig. 7)
- HAHNER simulates fog with α = 0.005, 0.01, 0.02, 0.03, 0.06 m⁻¹, which they pair with MOR ≈ 600,
  300, 150, 100, 50 m. That is α ≈ 3/MOR again. — **primary** (the pairs, via fetch); the 3/MOR
  reading is mine.
- **Fog is nearly wavelength-blind from 0.6 to 1.5 µm.** Ijaz et al. found fog and smoke attenuation
  "not wavelength dependent" for visibility below 500 m between 600 and 1500 nm. — **secondary**
  (as cited in BIJ-FOG §II). P.1814 Table 1 gives heavy fog (≲ 0.5 km visibility) droplets of
  1–100 µm, in the Mie regime. — **primary**
- **Rain in the near IR is wavelength-blind too.** "The specific attenuation γrain is independent of
  the wavelength" in the 0.78–0.85 and 1.52–1.60 µm bands; γrain = k·R^α with k = 1.2924,
  α = 0.6436 for a Gamma drop-size distribution with μ = 0. — **primary** (P.1814 §4.1.2.2, Table 4)
- **Rain at 77 GHz.** γ = k·R^α dB/km with, at 77 GHz, k_H = 1.1320, α_H = 0.7177
  (k_V = 1.1276, α_V = 0.7073). — **primary** (P.838-3 Table 5, row 77 GHz)

  | Rain rate | Meaning | γ at 77 GHz (one way) | Two-way loss over 200 m |
  |---|---|---|---|
  | 4 mm/h | moderate | 3.1 dB/km | 1.2 dB |
  | 10 mm/h | heavy | 5.9 dB/km | 2.4 dB |
  | 25 mm/h | very heavy | 11.4 dB/km | 4.6 dB |
  | 50 mm/h | cloudburst | 18.8 dB/km | 7.5 dB |
  | 100 mm/h | tropical | 30.9 dB/km | 12.3 dB |

  Computed from P.838-3. The words in column 2 are mine.
- **Fog at 77 GHz.** P.840-9: liquid water is "about 0.05 g/m³ for medium fog (visibility of the
  order of 300 m) and 0.5 g/m³ for thick fog (visibility of the order of 50 m)". — **primary**.
  Its Rayleigh model gives K_l ≈ 3.2 (dB/km)/(g/m³) at 77 GHz and 10 °C, so thick fog costs about
  1.6 dB/km: 0.6 dB two-way over 200 m. — computed from P.840-9 eqs. 2–10.
- **Range laws** (L7 note): lidar on an extended target P ∝ e^(−2αR)/R², radar P ∝ σ·e^(−2αR)/R⁴.
  I solved each for the range where the received power falls back to the clear-weather threshold.

**Model check against measurement.** The lidar model with α = 3/V predicts 31 m at V = 50 m and
22 m at V = 30 m (200 m clear). BIJ-FOG measured: "At fog densities with V < 40 m, dmax is
significantly less than 25 m". STF: lidar is limited "at fog densities below 50 m to 25 m". —
**primary** (both). So the simple model lands within a few meters of the chamber data. Good enough
for a slide.

#### A3. What each condition does, per sensor

**Fog**
- Lidar breaks down. All four 905 nm scanners in the Cerema chamber "break down in fog"; below
  40 m visibility perception is limited to less than 25 m. — **primary** (BIJ-FOG)
- STF: "in foggy or snowy conditions, state-of-the-art pulsed lidar systems are restricted to less
  than 20 m range due to backscatter". — **primary**
- MOHAMMED quotes a field test at Sodankylä airport: "fog reduces the sensor range by 25%" (lidar;
  fog density not given in the summary). — **secondary** (MOHAMMED, via fetch)
- Radar: "Millimeter-wave radar waves do not strongly scatter in fog". — **primary** (STF). P.840
  numbers above agree: under 1 dB over a 200 m round trip.
- Camera: by the MOR definition, a dark object against the sky is barely visible at V. A camera's
  useful range is at most about V, and less for low-contrast targets. — **estimate** from P.1814's
  definition. MOHAMMED: a camera "is not recommended ... under foggy conditions". — **secondary**
- 905 vs 1550 nm in fog: KUTILA's abstract says "no reason to not use 1550 nm" and notes 1550 nm may
  emit about 20× more power. — **secondary** (abstract via search). HEINZ cites Wojtanowski 2014:
  "Considering only the attenuation by fog, rain and wet surfaces, lidar sensors with a wavelength
  of 905 nm are outperforming sensors with 1550 nm", but also cites Kutila: the 1550 nm sensor
  outperforms "due to the lower restrictions on emitted light power". — **primary** (HEINZ text).
  The literature disagrees; the extinction itself is close to equal.

**Rain**
- Radar: ZANG's abstract: mm-wave radar detection range "can be reduced by up to 45%" under severe
  rainfall. — **secondary** (abstract via search; full text behind a login). LI-2023 cites ZANG at
  "150 mm/h". — **secondary**. My P.838 model gives −36 % at 100 mm/h from attenuation alone; ZANG
  also models rain backscatter, which explains the rest.
- MOHAMMED: higher-frequency radar range drops "about 45–50%" in heavy and very heavy rain. —
  **secondary**
- Lidar: RASS measured maximum detection range against rain rate (0–20 mm/h, two sensors, 7 % and
  20 % targets) in an indoor rain simulator; the range falls with rain rate (Fig. 9). Their whole
  scale is below 40 m, so it does not transfer to a 200 m sensor. — **primary** (figure caption;
  values only on the plot)
- RASS gives snow too: α_snow,dry ≈ 15·R + 1 dB/km and α_snow,wet ≈ 2·R − 0.1 dB/km (R in mm/h of
  water). Dry snow is far worse than rain per mm/h. — **primary**
- Camera: LI-2023 (Mobileye 6): rain raised detection outliers by at least 23 %, moderate rain by
  41.7 %; lateral accuracy 1.57× worse in rain and 4.6× worse in rain at night. — **secondary**
  (via fetch summary). Rain is not an attenuation problem for a camera (rain visibility is
  0.5–10 km per P.1814 Table 1, **primary**); the loss comes from drops on the windshield, wipers and
  spray. — **estimate**

**Night**
- Camera: the illumination layer has "a larger impact on perception" than any other Euro NCAP 2026
  robustness layer; "The camera has a very significant performance degradation at night". Radar:
  "illumination level does not affect" it in LI-2023, and ESV-NCAP finds radars "not
  significantly affected". — **primary** (ESV-NCAP); LI-2023 **secondary**
- Euro NCAP 2026 defines darkness as 1 lux. — **primary** (ESV-NCAP)
- What a camera sees at night is set by the headlights. IIHS: a poor low beam lights "only about
  130 feet" (40 m) of the right side of a straight; a good one "nearly 400 feet" (120 m); high beams
  "more than 500 feet" (150 m). — **primary**. Lit vehicles (tail lights) stay visible further.
- Lidar and radar bring their own light. STF: "relying on lidar measurements might be a solution for
  night driving". — **primary**. Lidar loses no range at night; if anything, less sunlight means less
  background noise. — **estimate**

**Sun glare**
- No study I found gives a range factor. GLARE: traffic-sign detectors that do well without glare
  drop to an average mAP of 19.4 on glare images. — **secondary** (search summary)
- Euro NCAP 2026 lists sun glare and headlight glare in its lighting robustness layer, but the
  ESV-NCAP study tested only darkness on the proving ground. — **primary**
- Glare is directional: it blinds the camera only when the sun is low and inside its field of view.
  Lidar sees the sun as added background noise in its own band. Radar is unaffected. — **estimate**

#### A4. Proposed table for the demo

Fraction of the clear-weather range. Clear ranges: radar 200 m, both lidars 200 m (10 %
reflectivity), camera 150 m. "Order of magnitude" is honest for every red cell.

| Condition | Radar 77 GHz | Lidar 905 nm | Lidar 1550 nm | Camera | Basis |
|---|---|---|---|---|---|
| Clear, day | 1.0 | 1.0 | 1.0 | 1.0 | — |
| Rain, heavy, 10 mm/h | **0.9** | **0.8** | **0.8** | **0.8** | radar: P.838 model (177 m); lidar: P.1814 model (162 m); camera: **estimate** from LI-2023 |
| Rain, cloudburst, 50 mm/h | **0.7** | **0.6** | **0.6** | **0.5** | radar: P.838 (146 m), consistent with ZANG's "up to 45 %" at higher rates; lidar: P.1814 (126 m), attenuation only, real sensors also lose to spray and a wet window; camera: **estimate** |
| Fog, light, V = 500 m | **1.0** | **0.5** | **0.5** | **0.8** | radar: P.840; lidar: model (106 m); camera: **estimate**, 41 % contrast left at 150 m |
| Fog, dense, V = 50 m | **1.0** | **0.15** | **0.15** | **0.3** | radar: STF, P.840; lidar: model 31 m, measured < 25 m (BIJ-FOG, STF); camera ≈ V (MOR definition), **estimate** |
| Night (low beam, unlit target) | **1.0** | **1.0** | **1.0** | **0.5** | camera: IIHS low beam 40–120 m, ESV-NCAP qualitative; lidar/radar active (STF) |
| Sun glare, low sun ahead | **1.0** | **0.9** | **0.9** | **0.3** | all **estimates**; no published range factor found |

Model ranges behind the numbers (my arithmetic, from the laws in A2):

| Lidar, 200 m clear | V = 1000 m | 500 m | 200 m | 100 m | 50 m | 30 m |
|---|---|---|---|---|---|---|
| Fog range | 134 m | 106 m | 70 m | 48 m | 31 m | 22 m |

| 200 m clear | 4 mm/h | 10 mm/h | 25 mm/h | 50 mm/h | 100 mm/h |
|---|---|---|---|---|---|
| Radar 77 GHz in rain | 187 m | 177 m | 162 m | 146 m | 127 m |
| Lidar (near IR) in rain | 176 m | 162 m | 143 m | 126 m | — |

Points for the slide and the caption:

- **Same factor for 905 and 1550 nm.** P.1814 says rain attenuation is wavelength-independent over
  both bands, and fog barely depends on wavelength. The 905 vs 1550 difference in the literature
  is about power budget and water absorption on wet surfaces, and the papers disagree on who wins.
  I would draw both lidars the same and say so, rather than invent a difference. If the demo must
  show one, make it a caption: "1550 nm can emit more power; water absorbs it more. Measured
  differences in fog are small."
- **Night inverts the ranking.** Lidar and radar lose nothing, the camera loses half. Fog inverts it
  the other way: camera and lidar collapse, radar does not.
- **Lidar collapses in fog faster than the camera.** Lidar loses light twice (out and back), so its
  range falls below V once fog is dense; the camera needs only one way.
- **Do not show a smooth "fog %" slider for lidar.** Range falls steeply with visibility (table
  above). If the slider is continuous, drive it by V and compute R from e^(−2αR)/R² with α = 3/V;
  that model is the one checked against BIJ-FOG.
- **CARLA**: its weather presets change only the camera image; the lidar and radar sensors ignore
  them (established earlier, not re-verified). That is why the comparison is on a slide.

#### A5. Not found

- A primary, numeric range factor for automotive cameras in sun glare.
- ZANG's full text (rain rate behind "up to 45 %", and its fog and snow numbers).
- Wojtanowski 2014 full text; the "4–5× worse at 1550 nm" claim circulates only through a lidar
  vendor's blog. — **unverified**
- Hahner's per-α detection results: the paper reports AP only for training with mixed fog. —
  **primary** (absence)

---

### Part B. Planner demo

#### B1. Where the planner sits (one line each)

- **Hierarchy.** Self-driving software is "hierarchically structured into route planning, behavioral
  decision making, local motion planning and feedback control". — **primary** (PADEN §I)
- **Taxonomy of motion planners.** PADEN groups them as variational (optimization) methods,
  graph-search methods (lane graph, geometric, sampling-based) and incremental search (RRT
  family). — **primary** (PADEN table of contents, §IV-C to IV-E). One-line version for a slide:
  "optimize one path, or sample many and pick the cheapest".

#### B2. Sampling in the Frenet frame (Werling et al. 2010)

- The method generates traffic-adapted trajectories for highway and city, handles velocity keeping,
  merging, following and stopping, and combines them with reactive collision avoidance by optimal
  control in the street's Frenét frame. — **secondary** (WERLING abstract via the ISC index)
- Coordinates: s along the lane center, d lateral offset from it. Lateral motion d(t) is a quintic
  polynomial (6 boundary conditions), longitudinal s(t) a quartic for velocity keeping (5). —
  **secondary** (MOGHADAM §III, which builds on WERLING)
- The lattice: vary end time T, end offset d_f and end speed v_f over a grid; each triple is one
  candidate. Drop candidates that collide with any predicted obstacle (circle of radius r_c around
  each) or break speed and acceleration limits; pick the lowest cost among the rest by "a simple
  linear search". — **primary** (MOGHADAM §III text)
- Cost terms in WERLING, as implemented in PYROB:
  `lat_cost = K_J·Σ d⃛² + K_T·T + K_D·d_f²`,
  `lon_cost = K_J·Σ s⃛² + K_T·T + K_S_DOT·(v_target − v_f)²`,
  total `K_LAT·lat_cost + K_LON·lon_cost`. In words: jerk (comfort), time (be quick), end offset
  from the lane center (stay in lane), speed error (progress). — **primary** for PYROB's code;
  **secondary** for WERLING itself (I could not open the paper).
- PYROB's highway defaults: lateral samples every 1.0 m across a 7 m road, T from 4 to 5 s in
  0.2 s steps, target speed 30 km/h, max acceleration 5 m/s², car radius 2 m. — **primary** (PYROB)
- MOGHADAM adds safety terms the original lacks: offset from the target lane, speed error,
  acceleration², jerk², yaw rate². — **primary**

#### B3. How the DARPA Urban Challenge cars did it (2007)

- **Boss (CMU, winner).** Behaviors split into "lane driving, intersection handling, and goal
  selection". The motion planner generates trajectories to local goals "placed at a fixed
  longitudinal distance down the centerline path but vary in lateral offset", two per goal (smooth
  and sharp), scores them on obstacles, distance from the centerline and smoothness, and executes
  the best. — **primary** (BOSS §3, §3.2)
- **Junior (Stanford, 2nd).** Behavior is a finite state machine with "13 states" (FORWARD DRIVE,
  STOP SIGN WAIT, CROSS INTERSECTION, ..., plus ESCAPE and TRAFFIC JAM for getting unstuck). —
  **primary** (JUNIOR Fig. 21 and its text)
- Junior's road planner "rolls out trajectories that undergo lateral shifts"; a trajectory's score
  is the time to follow it, "infinite if a path is blocked", plus the route cost at its end; the
  car takes the minimum. A slow car in the right lane makes the left lane cheaper "even though lane
  changes come with a small penalty cost". — **primary** (JUNIOR §6.2)

Slide line: both cars did exactly what the demo does: a state machine picks the behavior, a fan of
laterally shifted paths is scored, the cheapest one that does not hit anything wins.

#### B4. Brake or swerve, and what the cost does to it (my derivation)

From Lecture 8: s_brake = v²/(2a_x), s_steer = v·√(2w/a_y), crossover v* = 2a_x·√(2w/a_y), with
w = 3.5 m and a_x = a_y = μg; at the crossover both distances equal 4w = 14 m for any μ (L8 slide).

Turn it around for a stopped car at distance D:

- braking needs a_x = v²/(2D);
- swerving one lane needs a_y = 2w·v²/D² (from w = a_y·t²/2, t = D/v).

So a_x / a_y = D/(4w). **If the cost only penalizes peak acceleration, the choice flips at
D = 4w = 14 m, whatever the speed.** Closer than 14 m swerving needs less grip, farther braking
does. That is the same statement as L8's crossover, seen from the obstacle. It is a trap for the
demo: with a fixed obstacle distance, a speed slider will not flip the choice through the cost.
It flips through **feasibility**:

- braking is feasible while v²/(2μg) ≤ D − margin;
- swerving is feasible while v·√(2w/μg) ≤ D and the next lane is free over that time.

Example, D = 40 m, μ = 0.9 (a = 8.8 m/s²), w = 3.5 m: braking works up to 26.6 m/s (96 km/h),
swerving up to 44.9 m/s (162 km/h). Between them only the swerve avoids the crash. Drag the
oncoming car into the swerve window and the planner falls back to the strongest braking, which
no longer stops in time: it picks the lowest impact speed. That is the honest flip.

#### B5. Suggested demo parameters

| Parameter | Value | Why |
|---|---|---|
| Lane width w | 3.5 m, two lanes | L8 |
| Ego speed | slider 30–130 km/h, default 100 km/h | covers both sides of v* (57 km/h dry) |
| Obstacle | stopped car in own lane, distance D slider 15–80 m, default 40 m | 40 m: brake works below 96 km/h, swerve up to 162 km/h |
| Grip μ | 0.9 dry / 0.5 wet toggle | L8 |
| Emergency limit | friction circle √(a_x² + a_y²) ≤ μg | L3/L8; hard constraint |
| Comfort reference | a_y 2 m/s², a_x 3 m/s², jerk 2.5 m/s³ | L8 research §1.4 (ISO 15622 ACC 3.0 m/s², 2.5 m/s³; ISO curve 2.0–2.3 m/s²) |
| Other car | draggable, in the next lane, its own speed (0 = parked, negative = oncoming), predicted at constant speed | the swerve is legal only if this lane is free over the maneuver time |
| Car footprint | 4.5 × 1.8 m, plus 0.5 m safety margin | typical compact car; **estimate** |
| Horizon | 4 s | PYROB uses 4–5 s |
| Candidates | 6 braking levels in own lane (0, 2, 4, 6, 8 m/s², μg), plus 2 lateral end offsets (½w, w) × 3 maneuver times (1.5, 2.5, 3.5 s) × 2 speed profiles (hold, brake 3 m/s²): 18 paths | few enough to draw and read; ½w is a partial swerve that only clears a half-overlapping car |

Cost function, in words (lowest wins; collision or a friction-circle violation removes the path):

1. **Safety**: penalty that grows as the minimum gap to any car shrinks below a few meters
   (e.g. 1/clearance). Lets the planner prefer a wide swerve over a tight one.
2. **Comfort**: peak acceleration as a fraction of μg, squared, plus jerk. This term alone puts
   the flip at D = 4w (B4).
3. **Progress**: speed lost by the end of the horizon. Pushes toward swerving at speed.
4. **Lane**: small penalty for ending outside the own lane (Junior's "small penalty cost" for a
   lane change). Pushes toward braking when braking is comfortable.

Default weights so that with an empty next lane the result follows L8: braking below about
v*, swerving above it at D near the crossover distance. Show the cost of each candidate on hover,
so students can see which term decided it.

If no candidate survives, pick the one with the lowest impact speed and label it "mitigation".
That is what AEB does (L8).

---

## Part 4. The clips

Checked 2026-12-28. For every video below, the oEmbed call
(`https://www.youtube.com/oembed?url=...&format=json`) returned **200 with the title shown**. The
watch page also reported `playabilityStatus=OK` and `playableInEmbed=true`. Upload dates and lengths
come from the watch page's own metadata.

Timestamps: **[chapters]** means they come from the uploader's chapter list. **[unverified]** means
I could not check them: YouTube serves no transcripts without a browser token, so these are guesses
from the title, the description and news write-ups. Open each video once before class.

Embed form: `https://www.youtube-nocookie.com/embed/<ID>?start=<s>&end=<s>&rel=0`

---

### 1. Cold open A: Waymo, nobody in the driver's seat

**Primary: "Taking a rider-only trip with the Waymo Driver in San Francisco"**
- Channel: Waymo (official). Uploaded 2022-09-08. Length 8:47.
- URL: https://www.youtube.com/watch?v=ospoTAyEdDQ
- oEmbed: 200 "Taking a rider-only trip with the Waymo Driver in San Francisco"
- Useful part: the whole video is a condensed cut of an hour-long rider-only ride, so any 20 to
  40 s stretch works. A start around 0:00 to 0:40 is a guess **[unverified]**.
- Shows: co-CEO Dolgov in the back seat of a rider-only Jaguar I-PACE in SF. The empty driver's
  seat and wheel are in frame, and the car handles cyclists, pedestrians and unprotected turns.

**Alt 1: "How the Waymo Driver navigates San Francisco streets"**
- Channel: Waymo. Uploaded 2021-10-28. Length 1:21.
- URL: https://www.youtube.com/watch?v=2CVInKMz9cA
- oEmbed: 200
- Useful part: the whole clip, 0:00 to 1:21.
- Shows: short SF montage with I-PACE footage, including a cyclist riding against traffic and the
  car nudging over on a narrow street. It is tighter than the primary but not explicitly rider-only.

**Alt 2 (newest official, 6th-gen era): "Behind the Ride: Navigating London's Streets"**
- Channel: Waymo. Uploaded 2026-12-16. Length 1:30.
- URL: https://www.youtube.com/watch?v=3zU5731uj2Q
- oEmbed: 200
- Useful part: 0:00 to 1:30 **[unverified]**.
- Shows: the Waymo Driver on London roundabouts and in crowded pedestrian zones. Mostly a narrated
  explainer, so it works less well as a silent cold open.

Note: I found no official Waymo upload of a rider-only Ojai (6th-gen) ride. The Waymo channel is
now mostly talk shows and ads. CNBC's "Inside Waymo's New Robotaxi — The Ojai"
(https://www.youtube.com/watch?v=RQaW3iMue3M, 2026-05-28, 6:16, oEmbed 200) shows the 6th-gen
vehicle if you need it.

---

### 2. Cold open B: Tesla FSD (Supervised), comparable city drive

**Primary: "Full Self-Driving (Supervised) | Tesla"**
- Channel: Tesla (official). Uploaded 2024-09-10. Length 1:21.
- URL: https://www.youtube.com/watch?v=TUDiG7PcLBs
- oEmbed: 200 "Full Self-Driving (Supervised) | Tesla"
- Useful part: the whole clip, 0:00 to 1:21.
- Shows: Tesla's own montage of FSD (Supervised) in "common and complex scenarios" (city streets,
  turns, parking). A driver sits behind the wheel, which is the contrast with slot 1. The
  description carries the "requires driver attention" disclaimer.

**Alt 1, closest match to the Waymo shot: "Tesla Delivers Itself to New Owner"**
- Channel: Tesla. Uploaded 2025-06-27. Length 3:26.
- URL: https://www.youtube.com/watch?v=GU16hXSSGKs
- oEmbed: 200
- Useful part: any city or intersection stretch, roughly 1:30 to 2:30 **[unverified]**.
- Shows: a Model Y driving itself from Giga Texas to the buyer's home with nobody in the car,
  through parking lots, highway and city. Caveat: it ran Tesla's robotaxi software, not customer
  FSD (Supervised). The full 1x drive is https://www.youtube.com/watch?v=lRRtW16GalE (30:16,
  oEmbed 200) if you want an unedited intersection.

**Alt 2, current version: "Introducing Tesla Self-Driving V15"**
- Channel: Tesla. Uploaded 2026-11-21. Length 0:36.
- URL: https://www.youtube.com/watch?v=eNBqkc7V1nU
- oEmbed: 200
- Useful part: 0:00 to 0:36.
- Shows: the V15 launch ad, mostly the new "Reality View" visualization. Less driving footage.

Robotaxi or Cybercab options: Tesla "The Future Has Arrived | Cybercab"
(https://www.youtube.com/watch?v=grdt05okn3Q, 2026-09-03, 0:56, oEmbed 200). For neutral coverage,
CNBC's "We Went To Austin For Tesla's Robotaxi Launch"
(https://www.youtube.com/watch?v=nyEZrjWrMlM, 2025-06-27, 7:56, oEmbed 200).

---

### 3. Tesla costs

#### 3a. Phantom braking

**Primary: "Hundreds of #Tesla owners complain of unexpected 'phantom braking'"**
- Channel: KGW News (Portland NBC affiliate). Uploaded 2023-10-11. Length 1:00.
- URL: https://www.youtube.com/watch?v=0zJt4IWo19g
- oEmbed: 200
- Useful part: 0:00 to 1:00.
- Shows: owner dashcam clips of Teslas braking hard on open road for imagined hazards, from KGW's
  investigation of NHTSA complaints.

**Alt 1: KGW long version, "Hundreds of Tesla owners complain of unexpected 'phantom braking'"**
- Uploaded 2023-10-11. Length 10:19.
- URL: https://www.youtube.com/watch?v=6HDbDXeRSPw
- oEmbed: 200
- Useful part: the moment it happens during their own 750-mile test drive **[unverified]**.

**Alt 2: "Tesla 'Phantom Braking' Complaints Spur Formal NHTSA Probe"**
- Channel: Bloomberg News. Uploaded 2022-02-17. Length 0:41.
- URL: https://www.youtube.com/watch?v=Tzl20gwkIjs
- oEmbed: 200
- Shows: news brief on NHTSA's 2022 preliminary evaluation (354 complaints).

Also relevant: Arizona's Family, "How 'phantom braking' could be causing Tesla self-driving
crashes" (https://www.youtube.com/watch?v=8fDS4lTNKjc, 2026-09-14, 2:19, oEmbed 200). It covers a
fatal Mesa Loop 202 crash after an unexplained stop. **CW: fatal crash.**

#### 3b. Sun glare and fog (NHTSA PE24-031 and the follow-up EA)

**Primary: "Tesla's Full Self-Driving Factored in Fatal Crash"**
- Channel: Bloomberg Tech. Uploaded 2025-06-04. Length 3:52.
- URL: https://www.youtube.com/watch?v=OcX7qNncBho
- oEmbed: 200
- Useful part: the crash footage near the start, roughly 0:00 to 1:15 **[unverified]**.
- Shows: Tesla's own video of the November 2023 Rimrock, Arizona crash, where a Model Y on FSD drove
  into low sun and killed a pedestrian. This is the crash that triggered PE24-031.
  **CW: fatal crash footage.**

**Alt: "Tesla faces federal investigation into self-driving feature"**
- Channel: The Washington Examiner. Uploaded 2026-03-19. Length 1:19.
- URL: https://www.youtube.com/watch?v=gFdG2fo-i6Q
- oEmbed: 200
- Shows: NHTSA upgrading the reduced-visibility probe to an engineering analysis of FSD's
  "degradation detection". It is a talking-head brief, and the Examiner is a weaker source than
  Reuters or AP.

I found no Reuters, AP or CNBC upload specifically on PE24-031.

#### 3c. WSJ Autopilot crash investigation (2024)

**Primary: "The Hidden Autopilot Data That Reveals Why Teslas Crash | WSJ"**
- Channel: The Wall Street Journal. Uploaded 2024-12-13. Length 11:06.
- URL: https://www.youtube.com/watch?v=mPUGh0qAqWA
- oEmbed: 200 (embedding allowed)
- Useful part **[chapters]**:
  - 0:00 to 2:00: crash clips
  - 3:32 to 7:36: why it happens, Tesla's camera-only system (best fit for a sensors lecture)
  - 8:49 to 9:56: how humans interact with the systems
- Shows: analysis of more than 200 Autopilot crashes, with dashcam footage and data.
  **CW: crash footage, including fatal crashes.**

**Alt: "Tesla Dashcam Footage Suggests Reasons for Autopilot Crashes | WSJ Exclusive"**
- Uploaded 2023-08-09. Length 6:00.
- URL: https://www.youtube.com/watch?v=V2u3dcH2VGM
- oEmbed: 200
- Useful part **[chapters]**: 2:20 to 4:52, the drive breakdown and then "What went wrong?" at 3:42.
- Shows: a Model X on Autopilot hitting a stopped police car (emergency-vehicle pattern).
  **CW: crash with injuries.**

---

### 4. A real cut-in or close call

**Primary: "Waymo is reducing serious crashes and making streets safer for those most at risk"**
- Channel: Waymo (official). Uploaded 2025-05-01. Length 0:47.
- URL: https://www.youtube.com/watch?v=nAuna_qzf6k
- oEmbed: 200
- Useful part: 0:00 to 0:47. Which clip, if any, is a cut-in is **[unverified]**.
- Shows: Waymo's own camera and visualization clips of the car reacting to hazards and avoiding
  collisions. It is the same footage KRON reported as "Waymos avoid disaster in new dashcam videos".

**Alt 1: "Waymo vehicle narrowly avoids crash in downtown L.A."**
- Channel: KTLA 5. Uploaded 2025-02-27. Length 0:20.
- URL: https://www.youtube.com/watch?v=957EE5Fsd1c
- oEmbed: 200
- Useful part: 0:00 to 0:20.
- Shows: a Waymo swerving away from two recklessly driving cars, one of which veers across its path.
  This is the most "cut-in"-like clip I found.

**Alt 2: "Waymo driverless car avoids crash on 10 Freeway in L.A."**
- Channel: ABC7 (Los Angeles). Uploaded 2026-05-13. Length 0:29.
- URL: https://www.youtube.com/watch?v=b3Mr6tMy5E4
- oEmbed: 200
- Shows: freeway footage, posted by Waymo's co-CEO, of a Waymo avoiding a crash unfolding ahead.
  Whether it is a true cut-in is **[unverified]**.

Other option: KRON 4, "Watch Waymos avoid disaster in new dashcam videos"
(https://www.youtube.com/watch?v=7RwLDtJlxuE, 2025-05-02, 0:47, oEmbed 200), a news re-cut of
the primary. I found no Mobileye-official cut-in clip.

---

### 5. Uber ATG, Tempe 2018 (Tempe Police dashcam)

**CW: fatal pedestrian crash. Every upload stops at or just before impact but shows the pedestrian
in the headlights.** Name the victim (Elaine Herzberg) on the slide.

**Primary: "Police Release Uber Self-Driving SUV Crash Video"**
- Channel: Associated Press. Uploaded 2018-03-21. Length 1:14.
- URL: https://www.youtube.com/watch?v=sFrZLVjueXo
- oEmbed: 200
- Useful part: the released footage, exterior then interior, about 0:00 to 0:30 **[unverified]**.
- Shows: the unedited Tempe Police release, with the forward camera (pedestrian pushing a bicycle
  on the dark road) and the cabin camera (safety driver looking down). AP's own description warns
  that some may find it disturbing.

**Alt 1: "New video shows moments before fatal self-driving Uber crash"**
- Channel: ABC News. Uploaded 2018-03-22. Length 1:59.
- URL: https://www.youtube.com/watch?v=ufNNuafuU7M
- oEmbed: 200
- Shows: both police views with anchor framing.

**Alt 2: "Tempe Police Release Video Of Fatal Crash Involving Self-Driving Uber Car"**
- Channel: KPIX / CBS News Bay Area. Uploaded 2018-03-21. Length 2:16.
- URL: https://www.youtube.com/watch?v=eYUNEgn5KVQ
- oEmbed: 200

Follow-up, if wanted: Arizona's Family, "Report on deadly self-driving Uber crash in Tempe showed
software flaws" (https://www.youtube.com/watch?v=cU2fYM3LxT0, 2019-11-06, 2:12, oEmbed 200). It
covers the NTSB finding that the classifier flipped between vehicle, bicycle and other, and is a
good bridge to perception.

---

### 6. Waymo failures and oddities

**Primary: "Passenger in self-driving car gets stuck circling in parking lot"**
- Channel: Fox News. Uploaded 2025-01-07. Length 0:51.
- URL: https://www.youtube.com/watch?v=HhGyYFhGhfU
- oEmbed: 200
- Shows: the Phoenix airport rider filming his Waymo looping a parking lot ("I've got a flight to
  catch"). Funny and harmless.
- Same clip, shorter: USA TODAY (https://www.youtube.com/watch?v=1nyS0Ee71II, 2025-01-08, 0:38,
  oEmbed 200).

**Alt 1, school-bus recall: "Massive Waymo recall after close calls between robotaxis and school buses"**
- Channel: ABC News. Uploaded 2025-12-07. Length 2:11.
- URL: https://www.youtube.com/watch?v=k0gL47zAAZI
- oEmbed: 200
- Shows: Waymos passing stopped school buses (Austin), the NHTSA probe and the voluntary software
  recall.
- Short version: NBC News (https://www.youtube.com/watch?v=bLGdSrdOui4, 2025-12-05, 0:16,
  oEmbed 200).

**Alt 2, honking depot: "Waymo cars honk at each other throughout the night, disturbing SF neighbors"**
- Channel: ABC7 News Bay Area. Uploaded 2024-08-13. Length 1:51.
- URL: https://www.youtube.com/watch?v=Xvs0K1LG1ac
- oEmbed: 200
- Shows: the SoMa parking-lot honking at 4 a.m.

More oddities, all oEmbed 200:
- Wrong way into oncoming traffic, Tempe: ABC 7 Chicago,
  https://www.youtube.com/watch?v=6uj6DqIQ0iM (2024-08-28, 0:59).
- Drives into an active police scene: NBC News, https://www.youtube.com/watch?v=p2XoMKwZE3o
  (2025-12-02, 1:43).
- Empty Waymos circling an Atlanta cul-de-sac for hours: WSB-TV,
  https://www.youtube.com/watch?v=BYkv6jvTpCc (2026-05-14, 1:47).

---

### 7. Cruise, October 2023 (optional)

**CW: pedestrian seriously injured, dragged under the vehicle. News uploads do not show the drag
footage, which Cruise withheld at first.**

**Primary: "GM's Cruise recalling all 950 robotaxis after SF pedestrian dragging incident"**
- Channel: ABC7 News Bay Area. Uploaded 2023-11-08. Length 2:55.
- URL: https://www.youtube.com/watch?v=cGnj5lY42FY
- oEmbed: 200
- Shows: the recall and the "pullover maneuver" that dragged the victim about 20 ft. Best for the
  engineering point (post-collision logic).

**Alt 1: "DMV suspends Cruise's permits determining they are not safe for public's operation"**
- Channel: KPIX / CBS News Bay Area. Uploaded 2023-10-24. Length 3:27.
- URL: https://www.youtube.com/watch?v=ESUJXVp26IE
- oEmbed: 200

**Alt 2: "GM may face big fine over Cruise robotaxi accident"**
- Channel: Reuters. Uploaded 2023-12-04. Length 1:18.
- URL: https://www.youtube.com/watch?v=-xNLpQVWzcI
- oEmbed: 200
- Shows: the CPUC fine and nondisclosure of the drag video.

Same-night report: KTVU, https://www.youtube.com/watch?v=mSNfC2AKJws (2023-10-02, 2:51, oEmbed
200), with scene footage.

---

### 8. Mercedes DRIVE PILOT (Level 3)

**Primary: "How To: DRIVE PILOT"**
- Channel: Mercedes-Benz USA (official). Uploaded 2023-10-05. Length 2:37.
- URL: https://www.youtube.com/watch?v=SICXp60PSms
- oEmbed: 200
- Useful part: 0:00 to 2:37. That it covers activation, hands off, and the takeover request is
  **[unverified]**; the description only says "get to know DRIVE PILOT", certified in NV/CA.
- Shows: the official explainer for the U.S. S-Class and EQS.

**Alt 1, longer official: "How To: DRIVE PILOT - Next Level Driving"**
- Channel: Mercedes-Benz USA. Uploaded 2023-11-28. Length 7:57.
- URL: https://www.youtube.com/watch?v=9XsEavnp6gQ
- oEmbed: 200
- Shows: the full walk-through. Per the description it covers "the important role you play behind
  the wheel", i.e. the takeover request **[unverified timestamps]**.

**Alt 2, official, on the road in Germany: "We drove hands-free on the Autobahn with Drive Pilot | Because it's Mercedes-Benz Episode 3"**
- Channel: Mercedes-Benz (global). Uploaded 2025-03-31. Length 12:13.
- URL: https://www.youtube.com/watch?v=AiUUgVuqH98
- oEmbed: 200
- Useful part **[chapters]**:
  - 7:31 to 11:41: "Experiencing Drive Pilot", hands off on the Autobahn
  - 5:02 to 7:30: the drive simulator, the validation angle

Journalist option with chapters: Edmunds, "DRIVEN: Mercedes-Benz Drive Pilot"
(https://www.youtube.com/watch?v=sNhVHZ6T9k8, 2023-09-27, 10:37, oEmbed 200). **[chapters]**:
2:00 "Drive Pilot Engaged", 4:40 "Conditions and Safety Measures" (takeover), 7:28 "Vehicle
Liability". This is the clearest independent view of the hands-off moment and the liability
point.

---

### 9. Optional: Wayve end-to-end

**Primary: "Riding the Wayve with Sir Richard Branson"**
- Channel: Wayve (official). Uploaded 2025-05-08. Length 2:36.
- URL: https://www.youtube.com/watch?v=PYYsNB8fW_s
- oEmbed: 200
- Useful part **[chapters]**:
  - 0:30 to 0:42: how the car learns to drive
  - 0:42 to 1:50: unprotected turns
  - 1:50 to 2:05: crowded street
- Shows: a learned, mapless driver in central London traffic.

**Alt 1: "Wayve LINGO-2 London Drive"**
- Channel: Wayve. Uploaded 2024-04-18. Length 8:57.
- URL: https://www.youtube.com/watch?v=mU3TFv9Zi4I
- oEmbed: 200
- Shows: the vision-language-action model narrating its own driving decisions live. Pick any 30 s
  **[unverified]**.

**Alt 2: "Wayve & Mercedes-Benz in London"**
- Channel: Wayve. Uploaded 2026-09-22. Length 7:55.
- URL: https://www.youtube.com/watch?v=j4X_IFEATFg
- oEmbed: 200
- Shows: the same AI driver running on a Mercedes production architecture in Stuttgart, London and
  SF. It shows generalization across cars and cities.

Also: Bill Gates, "Putting an autonomous vehicle to the test in downtown London"
(https://www.youtube.com/watch?v=ruKJCiAOmfg, 2023-03-29, 2:44, oEmbed 200). It has very high
views and is a good non-technical intro.
