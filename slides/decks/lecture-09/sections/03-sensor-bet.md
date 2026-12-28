---
routeAlias: sensor-bet
layout: section
---

###### Section 03

# The sensor bet

Five cars, one scale. Then the map, and the weather.

<!--
Section 03, twelve minutes. What the five cars actually carry, why lidar is no longer the
expensive part, why a map is a sensor, and what weather does to each sensor.
-->

---
routeAlias: five-cars
class: big-figure
---

## Five cars, top-down, same scale

<SensorMaps />

<!--
**Say:** five cars, drawn from above at the same scale, every exterior sensor in its place. Left to
right roughly by level: the Octavia, Level 2, one front radar and one windshield camera for the
driving task. The Tesla, Level 2, seven or eight cameras and nothing else. The Mercedes with DRIVE
PILOT, Level 3: radars, cameras, a lidar in the grille, microphones, a wetness sensor in the wheel
arch. Waymo, Level 4: 29 cameras, 5 lidars, 6 radars on the 5th generation.

And the odd one out, the Li Auto L9: a Chinese family SUV, Level 2, with a roof lidar.

Ranges are drawn only where a maker publishes one; most do not. Positions and counts are to scale.

Three cars have a published range, on the bars under them: the Octavia's rear radars, Side Assist,
70 m behind (Škoda press kit, March 2020); Waymo's roof lidar over 300 m and its long-range cameras
over 500 m (Waymo blog, 4 March 2020); the Li L9's roof lidar 200 m on a 10 % target (Hesai, April
2022). Tesla publishes no range for HW4 cameras; Mercedes publishes none per sensor.

Markers sit at the mount the maker names; Waymo names only "roof dome and perimeter", so its
markers are spread evenly there. The Li L9's 11 cameras have no published mounts and are not
drawn. Body sizes are from the makers, except the S-Class and I-PACE, from secondary listings.
Every number, with its source, is in the sensor-maps research note; hover a marker for its source.
-->

---
routeAlias: sensor-counts
---

## Counted

<div class="tight">

| | Octavia | Tesla 3/Y HW4 | Mercedes DRIVE PILOT | Waymo 5th gen | Li Auto L9 |
|---|---|---|---|---|---|
| level | 2 | 2 | 3 | 4 | 2 |
| cameras | 1 front | 7–8 | stereo, 4 surround, rear window, mirrors | 29 | 11 |
| radars | 1 front, rear corners | 0 | 5 | 6 (reported) | 1 |
| lidars | 0 | 0 | 1, grille | 5 | 1, roof |
| also | | | wetness sensor, microphones, HD map | | |
| who is liable when on | driver | driver | driver, holder, maker | Waymo | driver |

</div>

<div v-click class="mt-4">

Only where the maker carries the risk is lidar on the car. Waymo's 6th generation cut 40 sensors to 23.

</div>

<!--
**Say:** the same in numbers. Read the last row against the lidar row. The two cars where the
manufacturer or operator carries the risk, Mercedes and Waymo, carry lidar. Mercedes says lidar "is
essential" at Level 3 and above. The Level 2 cars, where the driver is liable, mostly do without,
with one exception, the Li L9, next slide.

Also: Waymo's 6th generation dropped from 40 sensors to 23 (13 cameras, 4 lidars, 6 radars), for
"significantly reduced cost". Even the sensor-rich side economizes.

Waymo's radar count of 6 for the 5th generation is from 9to5Google, not Waymo. Mercedes says "more
than 35 sensors" in total. Source: sensor-maps note.
-->

---
routeAlias: lidar-price
---

## Lidar got cheap

<div class="grid grid-cols-[1.3fr_1fr] gap-8 items-start">
<LidarPrice />
<div>

RoboSense's average automotive lidar price, from its filings:

| | RMB per unit |
|---|---|
| 2022 | about 4,300 |
| 2023 | about 3,200 |
| 2024 | about 2,600 |
| 2025 | about 1,800 |
| Q4 2025 | about 1,500 |

About 1,500 RMB is roughly $200. The Li L9's roof lidar sees 200 m at 10 % reflectivity.

</div>
</div>

<!--
**Say:** "lidar is too expensive" was true in 2016. Look at the average price RoboSense, one of the
big Chinese makers, reports in its annual filings: about 4,300 yuan per unit in 2022, about 1,500 in
the last quarter of 2025. Nearly three times cheaper in three years. That is about 200 dollars,
which matches Hesai's target for its ATX lidar, reported by Reuters as under 200 dollars.

So a Chinese family SUV at Level 2 carries a 128-channel roof lidar, the Hesai AT128, and Li Auto
was reported to make a roof lidar standard on every trim from 2025 (CarNewsChina).

Sources: RoboSense annual reports on HKEX (primary); Hesai price via Reuters (secondary).
-->

---
routeAlias: map-as-sensor
---

## The HD map is a sensor

<div class="grid grid-cols-3 gap-6 mt-4">
<div>

### Mercedes

drives only where its HD map exists: centimeter-accurate, updated from a server, a copy in the car

</div>
<div>

### Waymo

drives only inside its geofence: a city area that is its ODD

</div>
<div>

### Tesla

drives everywhere, with no HD map

</div>
</div>

<div v-click class="mt-8">

A map tells the car what it cannot see yet: the lane geometry behind the crest, the junction behind
the truck. The price: the car must know where it is on the map, to a few centimeters.

</div>

<!--
**Say:** a map is information the car does not have to sense. Behind a hill crest or a truck, the
map already knows where the lane goes. Mercedes' DRIVE PILOT locates itself with GNSS plus live
correction plus landmarks matched against its HD map, to "a few centimeters", and it switches off
where the map ends. Waymo goes further: its geofence is the ODD.

Tesla bets the other way: drive everywhere, see everything live. No map to build, no map to keep
up to date, and no geofence. But everything the car knows, it sees now.

Source for Mercedes: VSSA (6 Mar 2023) and the DRIVE PILOT pages, in the sensor-maps note.
-->

---
routeAlias: scan-matching
---

## Where am I on the map?

<img src="/figures/03-scan-matching.svg" alt="Two top views of a street, its recorded point map in gray: building fronts with recesses and side streets, and poles on both curbs. Left: the car's scan in blue, placed where a guess 1 m and 5 degrees off puts it, lies skewed across the map. Right: after ICP the blue scan lies on the gray map and the car's estimated pose is off by 2 mm."/>

<div class="caption">From Lecture 7: <code>notebooks/lecture07/03-scan-matching.pluto.jl</code></div>

<!--
**Say:** you saw this in Lecture 7. The car's lidar scan, in blue, starts where a rough guess puts
it, one meter and five degrees off. Scan matching slides and turns it until it lies on the recorded
map. Then the car knows its pose to millimeters in this simulation.

That is the whole idea of localization for today. No method. The point is: a car with a lidar and a
map knows where it is without GNSS; a car without either has to infer the lane from the camera
image every frame.
-->

---
routeAlias: weather-demo
class: big-figure
---

## Weather: typical sensors, not any brand

<WeatherDemo />

<!--
The demo is interactive: drag the condition slider slowly and let them call out which sensor
shrinks.

**Say:** a typical radar, lidar and camera, not any brand's. Clear day: radar 200 m, lidar 200 m on
a dark target, camera 150 m. Now drag.

Heavy rain: everyone loses a little, about 10 to 20 percent. Dense fog, 50 m visibility: the radar
does not care, the camera sees about as far as you would, and the lidar collapses to about 30 m,
because its light crosses the fog twice. Night: lidar and radar bring their own light and lose
nothing; the camera loses half, it sees what the headlights light. Low sun ahead: only the camera
is blinded.

Every factor is in the research note, Part 3 A4, with what backs it; the glare numbers and the
camera's rain and fog numbers are estimates, starred on the slide. One lidar stands for both
905 and 1550 nm: rain and fog attenuation barely depend on the wavelength, so both lose the same.
These are typical values, not any car's: the sourced per-car numbers stay on the maps.

CARLA cannot show this: its weather changes only the camera image, not the lidar, radar or tire
grip. That is why it is on a slide.
-->

---
routeAlias: weather-lesson
---

## No sensor wins every weather

| Condition | Radar | Lidar | Camera |
|---|---|---|---|
| heavy rain | small loss | small loss | small loss, more from drops on the glass |
| dense fog | **unaffected** | **collapses** | about as far as you see |
| night | unaffected | unaffected | **halves**: sees what the headlights light |
| low sun ahead | unaffected | slight | **blinded** |

<div v-click class="mt-6">

Night ranks them one way, fog the other. A cameras-only car has no second opinion in either.

</div>

<!--
**Say:** the summary. Night ranks the camera last; fog ranks the lidar last; the radar is the only
one that barely cares about either, and it is the sensor Tesla removed in 2021. Hold that thought
for the next section.

Sources: Bijelic et al. 2018 and 2020 (fog chamber: below 40 m visibility, lidar under 25 m);
Euro NCAP ESV paper 2026 (camera at night); IIHS (headlights). Glare has no published range factor:
it is an estimate.
-->
