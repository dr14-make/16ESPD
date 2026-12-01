# Sensor maps: five cars from Level 2 to Level 4

Research for L9 (autonomy). Goal: one table per car listing every exterior perception
sensor (type, count, mount, horizontal field of view, rated range) so the lecture can
draw top-down diagrams at the same scale.

Conventions:

- **Primary** = manufacturer, supplier, regulator or company filing. **[secondary]** marks a
  number that comes only from press or a reseller.
- **unpublished** = no published value found. Nothing here is estimated.
- "Valid for" gives the date of the source. Sensor sets change between model years.
- HFOV = horizontal field of view. Range is the manufacturer's rated or marketed figure;
  for lidar the target reflectivity is given where the datasheet states it.
- Some tesla.com and globenewswire.com pages refuse automated fetches (HTTP 403). For those
  pages the wording was checked through search-engine extracts of the same URL. They are
  still primary sources, but they were not read in full.

---

## 1. Škoda Octavia (Mk4, 2020 launch and 2024 facelift): Travel Assist, SAE Level 2

| Sensor | Type / model | Count | Mount | HFOV | Range | Source |
|---|---|---|---|---|---|---|
| Front radar | Radar ("Front Assist radar"); supplier unpublished | 1 | Front, behind the badge/grille area | unpublished | unpublished (ACC follows traffic "at speeds of up to 210 km/h", which is a speed limit, not a range) | [Škoda hardware infographic, 2023](https://www.skoda-storyboard.com/direct-download/2023/07/02_Active_safety_Hardware_infographic_b6783c76.pdf); [Octavia press kit, 11 Nov 2019](https://cdn.skoda-storyboard.com/2019/11/Press_Kit_SKODA_OCTAVIA.pdf) |
| Windshield camera | Mono multifunction camera; supplier unpublished | 1 | Windshield, behind the mirror | unpublished for Octavia | unpublished | [Octavia press kit, 16 Mar 2020](https://www.skoda-storyboard.com/en/press-kits/skoda-octavia-press-kit-2/new-technology-shift-by-wire-full-led-matrix-headlights-as-well-as-numerous-new-safety-assistance-systems/) |
| Rear corner radars (Side Assist, Rear Traffic Alert) | Radar; supplier unpublished | count unpublished for Octavia ("radar sensors at the rear") | Rear bumper | unpublished | Side Assist covers "up to 70 m behind the vehicle" | [Octavia press kit, 16 Mar 2020](https://www.skoda-storyboard.com/en/press-kits/skoda-octavia-press-kit-2/new-technology-shift-by-wire-full-led-matrix-headlights-as-well-as-numerous-new-safety-assistance-systems/) |
| Area View cameras (option) | Surround cameras | 4 | Front, rear, both mirrors | unpublished | near field | [Octavia press kit, 16 Mar 2020](https://www.skoda-storyboard.com/en/press-kits/skoda-octavia-press-kit-2/new-technology-shift-by-wire-full-led-matrix-headlights-as-well-as-numerous-new-safety-assistance-systems/); mount positions from the [infographic](https://www.skoda-storyboard.com/direct-download/2023/07/02_Active_safety_Hardware_infographic_b6783c76.pdf) |
| Rear-view camera | Camera | 1 | Tailgate | unpublished | near field | [Octavia facelift press kit, 14 May 2024](https://www.skoda-storyboard.com/en/press-kits/skoda-octavia-media-launch-press-kit/safety-new-safety-and-assistance-systems-for-even-more-effective-protection/) |
| Park Distance Control / Park Assist | Ultrasonic | count unpublished for Octavia | Front and rear bumpers, plus Park Assist side sensors | unpublished | unpublished | [infographic](https://www.skoda-storyboard.com/direct-download/2023/07/02_Active_safety_Hardware_infographic_b6783c76.pdf) |

Context from sister models (not the Octavia):

- Škoda Superb/Kodiaq (2024): nano radars in the front-bumper corners; with newer rear radars,
  Side Assist reaches 90 m instead of 70 m.
  [Superb Combi press kit, 28 Aug 2024](https://www.skoda-storyboard.com/en/press-kits/skoda-superb-combi-driving-experience-press-kit/safety-new-nano-sensors-for-more-advanced-and-accurate-assistance-systems/),
  [Kodiaq press kit](https://www.skoda-storyboard.com/en/press-kits/skoda-kodiaq-press-kit/safety-new-and-further-improved-state-of-the-art-assistance-systems-for-maximum-protection/)
- VW Tayron (MQB evo): "five radar sensors and a 120° multifunctional camera".
  [VW newsroom](https://www.volkswagen-newsroom.com/en/the-new-t-roc-world-premiere-19761/assist-systems-19767)
  (search-extract wording; the T-Roc page itself gives no counts).

- **Level and liability:** SAE Level 2. Hands-on Detect checks "at least every 15 seconds"
  that the driver's hands are on the steering wheel
  ([2019 press kit](https://cdn.skoda-storyboard.com/2019/11/Press_Kit_SKODA_OCTAVIA.pdf)).
  The driver supervises the system and is liable.
- **Valid for:** Octavia Mk4, 2019–2024 press material. Škoda has not published a
  per-sensor spec sheet. The Octavia rows above therefore give no ranges or angles beyond
  ACC speed and Side Assist distance.

---

## 2. Tesla Model 3 / Model Y with HW4: cameras only, SAE Level 2

| Sensor | Type / model | Count | Mount | HFOV | Range | Source |
|---|---|---|---|---|---|---|
| Forward windshield cameras | Camera (HW4) | 2 (HW3 Model 3 2017–2023 had 3) | Windshield, above the mirror | unpublished for HW4 | unpublished for HW4 | Model 3 2024+ and 2017–2023 owner's manuals, ["Cameras"](https://www.tesla.com/ownersmanual/model3/en_us/GUID-682FF4A7-D083-4C95-925A-5EE3752F4865.html) |
| Front bumper camera | Camera | 1 ("if equipped"; Model Y 2025+, Model 3 2024+ in some markets) | Front bumper above the grille, with a washer nozzle | unpublished | unpublished | [Model Y manual](https://www.tesla.com/ownersmanual/modely/en_us/GUID-682FF4A7-D083-4C95-925A-5EE3752F4865.html) |
| B-pillar cameras (forward/side looking) | Camera | 2 | One in each door pillar | unpublished | HW2/HW3 era: 80 m | Manual (as above); range from [tesla.com/autopilot](https://tesla.com/autopilot/requirements) (HW2/3 figures) |
| Fender (repeater) cameras (rearward/side looking) | Camera | 2 | One on each front fender | unpublished | HW2/HW3 era: 100 m | as above |
| Rear camera | Camera | 1 | Above the rear license plate | unpublished | HW2/HW3 era: 50 m | as above |
| Radar | — | 0 | — | — | — | Radar removed from Model 3/Y in 2021: [Tesla Vision support page](https://www.tesla.com/en_eu/support/transitioning-tesla-vision) |
| Ultrasonic | — | 0 | — | — | — | USS removed from Model 3/Y in 2022 ("for most global markets"), Model S/X in 2023: [same page](https://www.tesla.com/en_eu/support/transitioning-tesla-vision) |

HW2/HW3 forward cameras, for comparison, as Tesla published them on
[tesla.com/autopilot](https://tesla.com/autopilot/requirements): narrow 250 m, main 150 m,
wide 60 m ("120 degree fisheye"); "Eight cameras … 360 degrees of visibility at up to
250 meters of range". The narrow (35°) and main (50°) HFOVs circulate only in press
[secondary: Electrek 2017](https://electrek.co/2017/05/16/tesla-autopilot-2-0-can-see/), and
forum users have questioned them. **Tesla publishes no range or HFOV for HW4 cameras.**

- **Total:** 7 exterior cameras on Model 3 2024+ without a bumper camera, 8 with one (Model Y 2025+).
  No radar, no ultrasonic, no lidar.
- **Radar on HW4:** Model 3/Y with HW4 have no radar. HW4 **Model S/X** carry a high-definition
  radar module ("Phoenix", FCC ID 2AEIM-1541584, filed June 2022), confirmed by teardown
  [secondary: InsideEVs 2023](https://insideevs.com/news/671961/tesla-model-x-hardware-4-radar-confirmed/),
  [secondary: CleanTechnica 2022](https://cleantechnica.com/2022/06/08/tesla-registers-new-high-res-radar-unit-with-fcc/).
  Whether the software uses it is unpublished.
- **Level and liability:** SAE Level 2. "Full Self-Driving (Supervised)" needs an attentive
  driver, who is liable. A cabin camera above the mirror monitors driver attention (owner's manual).
- **Valid for:** owner's manuals for software 2026.x (Model 3 2024+, Model Y 2025+); Tesla
  Vision page as of 2026.

---

## 3. Mercedes-Benz S-Class / EQS (W223 / V297, 2021–2025) with DRIVE PILOT: SAE Level 3 under UN R157

Base layout is the S-Class Driving Assistance Package, with the DRIVE PILOT additions below it.

| Sensor | Type / model | Count | Mount | HFOV | Range | Source |
|---|---|---|---|---|---|---|
| Long-range radar | Radar; supplier unpublished | 1 | Front | 90° and 9° (two lobes) | unpublished | [secondary, quoting the 2020 Mercedes press kit: ComputerBase, Sep 2020](https://www.computerbase.de/2020-09/neue-s-klasse-223-vorstellung/) |
| Front multi-mode (corner) radars | Radar | 2 | Front corners | 130° | unpublished | same |
| Rear multi-mode (corner) radars | Radar | 2 | Rear corners | 130° | unpublished | same |
| Stereo multi-purpose camera | Stereo camera | 1 | Behind the windshield | 70° | unpublished | same; mount position: [Mercedes DRIVE PILOT page](https://group.mercedes-benz.com/innovation/product-innovation/autonomous-driving/drive-pilot.html) |
| 360° cameras | Camera, 180° lens | 4 | Front, rear, both mirrors | 180° | near field | ComputerBase (as above) |
| Ultrasonic | Ultrasonic | 12 | Bumpers | 120° | near field | ComputerBase (as above) |
| **DRIVE PILOT:** lidar | Valeo SCALA 2 (second-generation lidar) | 1 | Radiator grille | 133° [secondary: Clearpath reseller sheet]; Valeo publishes none | unpublished for SCALA 2. Valeo gives ">200 m" only for SCALA Gen 3 | [Valeo, 22 Mar 2022](https://www.valeo.com/en/valeos-lidar-technology-the-key-to-conditionally-automated-driving-part-of-the-mercedes-benz-drive-pilot-sae-level-3-system/); [Valeo SCALA page](https://valeo.com/en/valeo-scala-lidar/); [Mercedes DRIVE PILOT page](https://group.mercedes-benz.com/innovation/product-innovation/autonomous-driving/drive-pilot.html); [secondary: Clearpath](https://store.clearpathrobotics.com/products/scala-3d-laser-scanner) (16 layers, 10° vertical, 25 Hz) |
| **DRIVE PILOT:** rear-window camera | Camera | 1 | Rear window | unpublished | unpublished | [Mercedes DRIVE PILOT page](https://group.mercedes-benz.com/innovation/product-innovation/autonomous-driving/drive-pilot.html) |
| **DRIVE PILOT:** mirror cameras for lane markings | Camera | count unpublished ("cameras in the exterior mirrors") | Exterior mirrors | unpublished | unpublished | same |
| **DRIVE PILOT:** microphones | Microphones for emergency-vehicle sirens and blue lights | count unpublished | unpublished | — | — | same; [VSSA, 6 Mar 2023](https://group.mercedes-benz.com/dokumente/innovation/sonstiges/2023-03-06-vssa-mercedes-benz-drive-pilot.pdf) |
| **DRIVE PILOT:** road-wetness sensor | Moisture sensor | 1 (stated in the singular) | Wheel arch | — | — | [Mercedes DRIVE PILOT page](https://group.mercedes-benz.com/innovation/product-innovation/autonomous-driving/drive-pilot.html) |
| **DRIVE PILOT:** high-precision positioning | GNSS with live correction data, plus landmark matching against the HD map | 1 antenna unit | Roof (S-Class) | — | Lane-level, "in the range of a few centimetres" | [VSSA](https://group.mercedes-benz.com/dokumente/innovation/sonstiges/2023-03-06-vssa-mercedes-benz-drive-pilot.pdf); [95 km/h page](https://group.mercedes-benz.com/innovation/product-innovation/autonomous-driving/drive-pilot-95-kmh.html) |
| **DRIVE PILOT:** HD map | Centimeter-accurate 3D map; defines the geofence; backend-updated with a local copy in the car | — | — | — | — | [Mercedes DRIVE PILOT page](https://group.mercedes-benz.com/innovation/product-innovation/autonomous-driving/drive-pilot.html) |

Mercedes gives the total as "more than 35 sensors"
([95 km/h page, Dec 2024](https://group.mercedes-benz.com/innovation/product-innovation/autonomous-driving/drive-pilot-95-kmh.html)).
The 2022 page says "more than 30". The VSSA lists the suite as "radar, LiDAR, camera, road
moisture, ultrasonic sensors, and microphones … 360-degree field of view". Neither the VSSA
nor any other Mercedes document publishes per-sensor ranges.

- **Approval and speed:**
  - UN R157 approval in December 2021 for congested traffic up to 60 km/h.
  - On 17 Dec 2024 the KBA approved up to **95 km/h** on German Autobahns, in flowing traffic
    behind a lead vehicle in the right lane, with sales from early 2025. Option price from
    €5,950. ([Mercedes](https://group.mercedes-benz.com/innovation/product-innovation/autonomous-driving/drive-pilot-95-kmh.html),
    [TÜV Rheinland](https://www.tuv.com/press/en/press-releases/automated-lane-keeping-system.html)).
  - German law allows up to 130 km/h. UN R157 was amended in June 2022 to permit 130 km/h
    and lane changes, in force from January 2023 for contracting parties that apply it
    ([UNECE](https://unece.org/sustainable-development/press/un-regulation-extends-automated-driving-130-kmh-certain-conditions)).
- **ODD (VSSA):** access-controlled highways; machine-detectable lane markings; no tunnels,
  toll booths or traffic lights; no inclement weather.
- **Level and liability:** SAE Level 3. While the system is engaged the driver may turn away
  but must take over on request.
  - Mercedes states that German law combines "driver, holder and manufacturer liability". The
    manufacturer "may be liable for damage caused by a product defect"
    ([Mercedes legal-framework page, updated Nov 2025](https://group.mercedes-benz.com/innovation/case/autonomous/legal-framework.html)).
  - In March 2022 press, Mercedes was reported to accept liability for crashes caused by
    system malfunction while engaged
    [secondary: CleanTechnica](https://cleantechnica.com/2022/03/23/mercedes-will-be-legally-responsible-while-drive-pilot-system-is-engaged).
- **Status as of Nov 2026:**
  - The facelifted S-Class (press kit dated 29 Jan 2026) lists "ten external cameras, five
    radar sensors and twelve ultrasonic sensors" with MB.DRIVE ASSIST (PRO) and does not
    mention DRIVE PILOT or lidar
    ([press kit](https://media.mercedes-benz.be/download/9ce22245-5d02-4016-a26b-fa64863a0299/pre-media_pk_the_new_s-class_refined-every-detail_en.pdf)).
  - Trade press reports that Level 3 was dropped for the facelift, citing hardware limits
    above 95 km/h
    [secondary: WardsAuto](https://wardsauto.com/news/mercedes-benz-shifts-autonomous-driving-tech-in-2026-s-class/811431),
    [secondary: auto motor und sport](https://www.auto-motor-und-sport.de/tech-zukunft/keine-level-3-autonomie-mehr-mercedes-s-klasse-facelift-mit-technik-pause/).
  - The table above therefore describes the 2021–2025 cars.

---

## 4. Waymo Driver: SAE Level 4 robotaxi (no human driver)

### 4a. 5th generation on the Jaguar I-PACE (announced 4 Mar 2020)

| Sensor | Type / model | Count | Mount | HFOV | Range | Source |
|---|---|---|---|---|---|---|
| Long-range 360° lidar | Waymo in-house | 1 | Roof dome | 360° | "> 300 meter range" | [Waymo blog, 4 Mar 2020](https://waymo.com/blog/2020/03/introducing-5th-generation-waymo-driver/) |
| Perimeter lidars | Waymo in-house, short range | 4 | "four points around the sides of the vehicle" | unpublished | unpublished ("short-range") | same |
| Cameras | Waymo in-house (long-range, 360° vision, perimeter, peripheral) | 29 | Roof dome and perimeter | 360° combined | long-range cameras see "greater than 500 meters" | count: [waymo.com/tech](https://waymo.com/tech/); range: [2020 blog](https://waymo.com/blog/2020/03/introducing-5th-generation-waymo-driver/) |
| Imaging radars | Waymo in-house | 6 [secondary; Waymo gives no count] | Perimeter | 360° combined; per-unit unpublished | "hundreds of meters" (no number) | [2020 blog](https://waymo.com/blog/2020/03/introducing-5th-generation-waymo-driver/); count: [secondary: 9to5Google](https://9to5google.com/2024/08/19/waymo-6th-generation-hardware/) |

### 4b. 6th generation on the Zeekr-built "Ojai" (and Hyundai IONIQ 5, announced)

| Sensor | Type / model | Count | Mount | HFOV | Range | Source |
|---|---|---|---|---|---|---|
| Cameras | Waymo in-house, "17 megapixel imager" | 13 | unpublished | 360° combined, "overlapping fields of view" | up to 500 m (whole suite) | [Waymo blog, 19 Aug 2024](https://waymo.com/blog/2024/08/meet-the-6th-generation-waymo-driver/); imager: [Waymo blog, 12 Feb 2026](https://waymo.com/blog/2026/02/ro-on-6th-gen-waymo-driver/) |
| Lidar | Waymo in-house | 4 | unpublished | 360° combined | up to 500 m (whole suite) | [Waymo blog, 19 Aug 2024](https://waymo.com/blog/2024/08/meet-the-6th-generation-waymo-driver/) |
| Radar | Waymo in-house | 6 | unpublished | 360° combined | up to 500 m (whole suite) | same |
| External audio receivers (EARs) | Microphones | "an array" (count unpublished) | unpublished | — | — | same |

- **Timeline:**
  - Fully autonomous (rider-only) operation on 6th gen began for employees, announced
    12 Feb 2026.
  - Select public riders in San Francisco, Phoenix and Los Angeles from 28 May 2026
    ([Waymo blog](https://waymo.com/blog/2026/05/welcoming-riders-in-the-ojai/)).
  - IONIQ 5 deployment date unpublished.
- **Level and liability:** SAE Level 4, with no human driver. Waymo as the operator holds the
  dynamic driving task.
  - In California, from 1 Jul 2026 police can issue a "notice of AV noncompliance" to the
    manufacturer under AB 1777 instead of a ticket to a driver
    ([CA DMV, Apr 2026](https://www.dmv.ca.gov/portal/news-and-media/new-autonomous-vehicle-regulations-strengthen-oversight-and-enforcement-authorize-trucks-and-transit/)).
  - Civil crash liability falls under state tort law. No single published rule covers it.
- **Not published:** per-sensor ranges and HFOV for both generations, per-sensor mount
  positions for 6th gen, and perimeter-lidar range for 5th gen.

---

## 5. Li Auto L9 (China, AD Max): roof lidar, SAE Level 2

Li Auto was chosen because the L9 launch release (21 Jun 2022) lists the complete perception
set. The lidar supplier also publishes the car, the mount and the lidar datasheet.

| Sensor | Type / model | Count | Mount | HFOV | Range | Source |
|---|---|---|---|---|---|---|
| Lidar | Hesai AT128, 128-channel hybrid solid-state | 1 | Roof front edge, forward facing | 120° (25.4° vertical) | 200 m @10% (2022 launch); the current datasheet says 210 m @10% | [Li Auto L9 release, 21 Jun 2022](https://www.globenewswire.com/news-release/2022/06/21/2466277/0/en/Li-Auto-Inc-Unveils-Li-L9-Its-Flagship-Smart-SUV.html); [Hesai, 6 Apr 2022](https://www.hesaitech.com/?p=645); [Hesai AT128 datasheet](https://www.hesaitech.com/product/at128/) |
| 8 MP cameras | Camera | 6 | unpublished per camera | unpublished | unpublished | [Li Auto L9 release](https://www.globenewswire.com/news-release/2022/06/21/2466277/0/en/Li-Auto-Inc-Unveils-Li-L9-Its-Flagship-Smart-SUV.html) |
| 2 MP cameras | Camera (surround view) | 5 | unpublished per camera | unpublished | unpublished | same |
| Front radar | Millimeter-wave radar | 1 | Front | unpublished | unpublished | same (some press reports 5 radars; the official release says one forward) |
| Ultrasonic | Ultrasonic | 12 | Bumpers | unpublished | near field | same |

The 2022 IR release says the lidar is forward-facing. The "roof" location comes from photos
and Hesai material.

Later Li Auto configurations:

- **2025 L-series refresh:** all trims, including Pro, get a roof lidar, now the Hesai **ATL**,
  built on the ATX platform
  [secondary: CarNewsChina, 8 May 2025](https://carnewschina.com/2025/05/08/li-auto-launched-updated-l-series-erev-crossovers-in-china/).
- **2026 L6/L9:** in-house Mach M100 chip. A front ATL-P lidar is standard; an option adds
  3 side lidars for 4 in total
  [secondary: Gasgoo](https://autonews.gasgoo.com/articles/news/next-generation-li-auto-l6-scheduled-for-july-16-launch-li-xiang-calls-it-leader-in-experience-2075393854935973889).
  The 2026 L6 launch release is dated 16 Jul 2026
  ([GlobeNewswire](https://www.globenewswire.com/news-release/2026/07/16/3328515/0/en/Li-Auto-Inc-Launches-the-New-Li-L6-a-Versatile-All-Wheel-Drive-SUV.html)).

For the successor platform, the Hesai ATX datasheet gives 230 m @10%, 120° × 20°, 256
channels, 8 W, 360 g ([Hesai ATX](https://www.hesaitech.com/product/atx/)).

- **Level and liability:** SAE Level 2 (driver assistance, NOA). The driver is responsible.
  - In April 2025 China's MIIT banned "autonomous driving" and "smart driving" marketing
    terms for driver assistance.
  - It required SAE-level labels and banned public beta testing
    [secondary: Reuters via AOL](https://www.aol.com/china-bans-smart-autonomous-driving-045739841.html),
    [secondary: electrive](https://www.electrive.com/2025/04/17/china-bans-advertising-ban-on-misleading-autonomous-driving-functions/).
- **Valid for:** L9 launch configuration, June 2022. Later trims as noted.

### Lidar price trend ("lidar got cheap")

| Year | Data point | Source |
|---|---|---|
| 2022 | RoboSense average unit price, ADAS lidar: ≈ RMB 4,300 | [RoboSense 2023 annual report (HKEX)](https://www1.hkexnews.hk/listedco/listconews/sehk/2024/0426/2024042600628.pdf) |
| 2023 | RoboSense average unit price, ADAS lidar: ≈ RMB 3,200 | same |
| 2024 | RoboSense average unit price, ADAS lidar: ≈ RMB 2,600 | [RoboSense FY2025 results (HKEX, 25 Mar 2026)](https://www1.hkexnews.hk/listedco/listconews/sehk/2026/0325/2026032501102.pdf) |
| 2025 | RoboSense average unit price, ADAS lidar: ≈ RMB 1,800 for the full year, ≈ RMB 1,500 in Q4 2025, "resulting from the increase in sales of our lower-priced MX and EM series" | same |
| Nov 2024 → 2025 | Hesai: ATX to sell for **under $200** in 2025, "half the price" of the AT128 | [secondary: Reuters via AOL, 27 Nov 2024](https://aol.com/news/exclusive-chinas-hesai-halve-lidar-060141748.html) (Hesai lists no price on its site) |
| 2024 | Hesai shipped 501,889 lidars in 2024 (ADAS 456,386) | [Hesai Q4/FY2024 results, 10 Mar 2025](https://investor.hesaitech.com/node/7556/pdf) |

RoboSense's average unit price fell about 2.4× from 2022 to 2025, and its Q4 2025 figure is
about 2.9× below 2022. RMB 1,500 is roughly USD 200 at 2025 exchange rates, close to Hesai's
ATX target.

---

## Comparison

| | Škoda Octavia | Tesla Model 3/Y HW4 | Mercedes S-Class/EQS DRIVE PILOT | Waymo 5th gen (I-PACE) | Waymo 6th gen (Ojai) | Li Auto L9 AD Max (2022) |
|---|---|---|---|---|---|---|
| SAE level (certified/marketed) | 2 | 2 ("FSD (Supervised)") | 3 (UN R157, KBA) | 4 | 4 | 2 |
| Who drives / is liable when engaged | Driver | Driver | System drives; driver must take over on request; driver, holder and manufacturer liability combined (product defect → manufacturer) | Waymo (operator); no driver | Waymo (operator); no driver | Driver |
| Cameras | 1 front (+4 surround, +1 rear, optional) | 7–8 | 1 stereo + 4 surround + rear-window + mirror cameras (S-Class facelift: 10 exterior) | 29 | 13 | 11 (6 × 8 MP, 5 × 2 MP) |
| Radars | 1 front + rear corner radars (count unpublished) | 0 | 5 (1 long-range + 4 corner) | 6 [secondary] | 6 | 1 |
| Lidars | 0 | 0 | 1 (Valeo SCALA 2, grille) | 5 (1 roof + 4 perimeter) | 4 | 1 (Hesai AT128, roof) |
| Ultrasonic | yes (count unpublished) | 0 | 12 | — | — | 12 |
| Other | nav map (predictive ACC) | — | wetness sensor, microphones, GNSS + HD map | — | audio receivers (EARs) | — |
| Longest published range | Side Assist 70 m (rear) | 250 m (HW2/3 narrow camera; HW4 unpublished) | unpublished | camera > 500 m, lidar > 300 m | 500 m (suite) | lidar 200 m @10% |
| Speed envelope | ACC up to 210 km/h | — | ≤ 95 km/h (Germany, from Dec 2024) | urban + freeway, geofenced | urban + freeway, geofenced | — |
| Valid for | 2019–2024 press | 2026 manuals | Dec 2024 approval; facelift (Jan 2026) has no L3 | Mar 2020 | Aug 2024 / May 2026 | Jun 2022 |

## What the maps show

- **Sensor count rises with SAE level, then falls again.** The Octavia (L2) has one front radar and one
  camera for the driving task. DRIVE PILOT (L3) adds lidar, more cameras, microphones and a
  wetness sensor to the same car. Waymo 5th gen (L4) used 40 sensors (29 + 5 + 6). Waymo
  6th gen cut that to 23 (13 + 4 + 6), which Waymo describes as "significantly reduced
  cost" without compromising safety.
- **Only the systems where the manufacturer is responsible use lidar.** Mercedes says lidar "is
  essential" at Level 3 and above. Both Waymo generations use it. Tesla removed radar in 2021
  and ultrasonics in 2022 and remains Level 2 with the driver liable.
- **Published ranges stop where certification starts.** Škoda and Tesla publish
  comfort-function figures such as ACC speed, Side Assist distance and HW2/3 camera ranges.
  Mercedes and Waymo publish counts and totals ("more than 35 sensors", "up to 500
  meters") but no per-sensor ranges. Lidar suppliers (Hesai) publish full datasheets.
- **A mass-market Level 2 car now carries a roof lidar.** The Li L9 has a 200 m, 120° lidar
  with a public datasheet. The grille lidar of the Level 3 Mercedes has no published range or
  HFOV. Reported lidar
  prices fell from about RMB 4,300 (2022) to RMB 1,500 (Q4 2025) per unit at RoboSense, and
  Hesai's sub-$200 ATX target points the same way.
- **Level 3 has stalled in the S-Class.** DRIVE PILOT reached 95 km/h in Dec 2024, but the
  Jan 2026 S-Class facelift ships a Level 2 system with cameras, radars and ultrasonics and
  no lidar.
