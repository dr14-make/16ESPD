---
routeAlias: levels
layout: section
---

###### Section 01

# Levels as a ladder

Who drives, who watches, who pays.

<!--
Section 01, ten minutes. The SAE levels everybody quotes, sorted by the one column the marketing
leaves out: who is liable.
-->

---
routeAlias: name-quiz
---

## Quiz: which level?

<div class="grid grid-cols-2 gap-8 mt-6">
<div>

| What the maker calls it | Level? |
|---|---|
| Škoda **Travel Assist** | <span v-click="1">2</span> |
| Tesla **Full Self-Driving** (Supervised) | <span v-click="1">2</span> |
| Mercedes **DRIVE PILOT** | <span v-click="1">3</span> |
| Waymo **Driver** | <span v-click="1">4</span> |

</div>
<div v-click="2">

The name says nothing.

"Full Self-Driving" is Level 2: the driver supervises it all the time and is the driver in law.

What decides the level is who is responsible when the system is on.

</div>
</div>

<!--
Ask each row, take a guess from the room, then reveal all four with one click.

**Say:** Tesla calls it Full Self-Driving. Which level? Most people say 4 or 5. It is 2: NHTSA
writes that Tesla itself characterizes FSD as "an SAE Level 2 partial automation system requiring
a fully attentive driver". The plainest name on the list, DRIVE PILOT, is the one at
Level 3.

So the name tells you nothing. The question that tells you the level is: when the system is on,
who has to watch the road, and who answers when it goes wrong?

Sources: NHTSA PE25-012 for Tesla's own characterization; sensor-maps note for the others.
-->

---
routeAlias: ladder
---

## The ladder

| Level | Who drives | Who watches | Who falls back | A real car |
|---|---|---|---|---|
| 0 | driver | driver | driver | warnings, emergency braking |
| 1 | driver, with steering **or** speed help | driver | driver | ACC, or lane keeping alone |
| 2 | system steers **and** holds speed | **driver, always** | driver | Škoda Octavia Travel Assist, Tesla FSD (Supervised) |
| 3 | system, inside its ODD | nobody; the driver must answer a request | **driver**, after a takeover request | Mercedes DRIVE PILOT (2021–2025 S-Class, EQS) |
| 4 | system, inside its ODD | nobody | **system**: stops the car safely | Waymo |
| 5 | system, everywhere | nobody | system | nobody |

<div v-click class="mt-4">

**ODD**, operational design domain: the conditions a system is built for. Roads, speeds, weather,
time of day. Outside it, the system is not allowed to drive.

</div>

<!--
**Say:** the six levels from SAE J3016, read by role. Levels 0 to 2: the driver drives or
supervises and catches every failure. Level 2 is the big step in comfort, the car steers and holds
speed, but not in responsibility: the driver watches all the time.

Level 3 is the real break. The system drives, and the person in the seat need not watch the road.
J3016's words: the user "need not supervise a Level 3 ADS while it is engaged". But they must stay
receptive: when the car asks, they take over.

Level 4 drops that last human duty: when something goes wrong, the car itself brings itself to a
stop. That is the primary difference between 3 and 4, in J3016's own words. Level 5 is the same,
everywhere, with no ODD. No car is Level 5.

Click: the ODD. Everything from Level 1 up has one. Keep it in mind for Mercedes and Waymo.

J3016 terms, 2021 edition: dynamic driving task (DDT), DDT fallback, minimal risk condition, ODD.
A 2026 revision (20 Sep 2026) rewrote the level descriptions around the roles, same six levels;
the new wording is not checked, so quote 2021.
-->

---
routeAlias: j3016-not-law
---

## J3016 says who drives, not who pays

- "SAE's levels … are descriptive and informative, rather than normative, and technical rather than
  legal."
- levels are "assigned, rather than measured": the maker declares one, no test checks it
- levels are not fractions: "Level 2+" is not a level

<div v-click class="mt-6">

So who pays is decided elsewhere: by the regulator who approves the car, and by a court after the
crash.

</div>

<div class="caption mt-8">SAE J3016, April 2021 edition, §4 and §8</div>

<!--
**Say:** a surprise for most engineers. The standard everybody quotes says itself that it is not
about law. It describes roles. It also says a level is assigned, not measured: the manufacturer
declares its design intent, and no test can verify a level. And "Level 2+" or "Level 2.5", which
you will see in every advert, do not exist in J3016.

The liability framing on the previous slide is ours, built on J3016's split of roles. Who actually
pays is decided by type approval and by courts. Two examples follow.
-->

---
routeAlias: drive-pilot
---

## Level 3: Mercedes DRIVE PILOT

<div class="grid grid-cols-[1.1fr_1fr] gap-8 items-start">
<div>

- approved under **UN R157** in December 2021, up to 60 km/h in congested traffic
- since 17 December 2024 up to **95 km/h** on German motorways, behind a lead car, in the right lane
- ODD: access-controlled highways, lane markings the machine can see, no tunnels, no toll booths,
  no traffic lights, no bad weather
- drives only where Mercedes' HD map exists
- the driver may turn away, but must take over when the car asks

</div>
<div>

<Youtube id="AiUUgVuqH98?start=451" width="480" height="270" />

<div class="caption">"We drove hands-free on the Autobahn with Drive Pilot", Mercedes-Benz, 31 Mar 2025 ·
<a href="https://www.youtube.com/watch?v=AiUUgVuqH98&t=451s">youtube.com/watch?v=AiUUgVuqH98</a></div>

</div>
</div>

<!--
Optional clip: the chapter "Experiencing Drive Pilot" runs 7:31 to 11:41. Play 30 seconds of hands
off on the Autobahn, or skip it if time is short. Journalist alternative with a liability chapter:
Edmunds, "DRIVEN: Mercedes-Benz Drive Pilot", sNhVHZ6T9k8, chapter "Vehicle Liability" at 7:28.

**Say:** Level 3, a car you could buy. Approved under UN Regulation 157, the automated lane keeping
regulation, first only in traffic jams up to 60 km/h, since December 2024 up to 95 km/h on German
motorways. Look at the ODD: motorways, visible lane markings, no tunnels, no rain. Inside that box
the driver may read or watch a film. And it drives only where Mercedes has mapped the road, to a few
centimeters: the map is a sensor, we come back to that in section 03.

Liability: German law combines driver, holder and manufacturer liability, and the manufacturer is
liable for product defects. In 2022 Mercedes was reported to accept liability for crashes the
system causes while engaged and used correctly. Mercedes' own legal page states only product
liability, not a blanket promise. Say "reported".

Sources: sensor-maps note §3 (approval, ODD from the VSSA), research note Part 1 §5.5.
-->

---
routeAlias: level-3-withdrawn
---

## Level 3 in Europe, end of 2026: none on sale

- **Mercedes** paused DRIVE PILOT: the S-Class facelift (January 2026) lists no lidar and no
  DRIVE PILOT; it gets a Level 2 system instead
- **BMW** dropped Personal Pilot L3 from the 7 Series facelift (spring 2026): too few buyers
- **Stellantis** shelved its Level 3 program in August 2025, citing low demand
- **China** went the other way: first Level 3 pilot permits on 15 December 2025, on set roads,
  50 and 80 km/h

<div v-click class="question">Mercedes reported the option at €6,000 to 9,000, with a lidar, for
motorways only. Would you pay it?</div>

<!--
**Say:** and here is the twist. At the end of 2026 you cannot order a new car in Europe with Level
3. Mercedes calls it a pause, not an exit; reports give the reasons as an option costing six to
nine thousand euros, the lidar's cost, and a motorway-only ODD, while the Level 2 replacement works
in cities and costs less. BMW's R&D said customers were not interested and named China as the
driving force. Stellantis stopped a program it had called ready six months earlier.

China gave its first Level 3 pilot permits in December 2025: two cars, single lane, set roads, 50
and 80 km/h, not sold to consumers yet.

So Level 3, where the maker takes on the risk, turned out to be expensive and hard to sell. Keep
that in mind as a data point for the bet: the sensor-rich side has costs too.

All of this is dated end of 2026 and comes from trade press (secondary): electrive, citing
Handelsblatt, for Mercedes; Automobilwoche and BMWBlog for BMW; Reuters via Automotive World for
Stellantis; CnEVPost for China. The S-Class press kit (29 Jan 2026) is primary. Check before each
run: this moves fast.
-->

---
routeAlias: who-pays-l2
---

## Level 2: the driver is the driver, and Tesla still paid

**Benavides v. Tesla**, federal jury in Miami, 1 August 2025

- 2019, Key Largo: a Model S on Enhanced Autopilot; the driver dropped his phone and reached for it
- the car ran through a T-intersection at just over 60 mph into a parked SUV; a 22-year-old died
- the jury: driver 67 % at fault, **Tesla 33 %**, plus punitive damages: about **$243 M** for Tesla
- upheld by the trial judge in February 2026; appeal pending at end of 2026

<div v-click class="mt-6 text-xl">

J3016 says who drives. A jury decides who pays.

</div>

<!--
**Say:** Level 2 says the driver is responsible. Here the driver was plainly at fault: he was
reaching for his phone. And still a jury put a third of the blame on Tesla, and added 200 million
dollars in punitive damages. About 243 million in total for Tesla. The trial judge refused to
overturn it in February 2026; Tesla has appealed, no ruling by the end of 2026.

Why? The jury found the design and the way it was marketed at fault too. Around the same time
California's DMV found Tesla's "Autopilot" and "Full Self-Driving" marketing broke state law, and
Tesla stopped using "Autopilot" in its California marketing.

The victim was Naibel Benavides Leon. All numbers are from news reports (CNBC, NPR, Fortune):
say "reported". First federal jury verdict against Tesla over Autopilot in a death case.
-->

---
routeAlias: who-pays-l4
---

## Level 4: nobody in the seat, so the company answers

<div class="grid grid-cols-2 gap-8">
<div>

### Germany, since 2021

- driverless only in a defined operating area
- a **technical supervisor**: a remote human who can switch the car off and approve maneuvers,
  not a driver
- the car's fallback: stop at the safest place it can, hazard lights on
- liability caps doubled for automated cars: €10 M for injury

</div>
<div>

### California, since 1 July 2026

- the police can issue a "notice of autonomous vehicle noncompliance" to the **manufacturer** when
  a driverless car breaks a traffic rule
- the maker reports to the DMV within 72 hours

</div>
</div>

<!--
**Say:** at Level 4 there is nobody in the seat to blame. So the law puts someone else in.

Germany's Act on Autonomous Driving, in force since July 2021: the car may drive without a driver,
but only in a defined operating area, and a technical supervisor, a person in a control room, must
be able to switch it off and release maneuvers. The car's own fallback, the minimal risk condition,
is to stop at the safest possible place and switch on the hazards. And the law doubles the
liability caps for cars with automated or autonomous functions: 5 to 10 million euros for injury, 1
to 2 million for property.

California: since July 2026, a police officer who sees a driverless car run a red light writes the
notice to the manufacturer. The maker reports within 72 hours, 24 for serious cases.

Sources: StVG §§ 1d, 1f, 12 (primary); California DMV, 28 April 2026 (primary for the rules, the
72-hour reporting from a DMV memo via search summary, secondary).
-->
