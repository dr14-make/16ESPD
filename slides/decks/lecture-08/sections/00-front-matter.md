---
routeAlias: front-matter
layout: cover
---

# Driver assistance

<h1 class="!text-5xl !-mt-4 opacity-70">The car follows, brakes and steers by itself</h1>

Vehicle Systems &amp; Components — Lecture 8

Lecture 7 gave the car a belief about the world. Today it acts on it: it holds a gap, brakes before
a collision and keeps its lane, and you design the controllers that do it.

<div class="text-xs opacity-60 mt-12">

<kbd>→</kbd> <kbd>Space</kbd> next &nbsp;·&nbsp; <kbd>←</kbd> previous &nbsp;·&nbsp;
<kbd>O</kbd> overview &nbsp;·&nbsp; <kbd>G</kbd> go to slide &nbsp;·&nbsp;
presenter mode from the nav bar, bottom left

</div>

<!--
Welcome to Lecture 8. Last time the car learned to see: radar, camera and a tracker that turns
noisy samples into a belief about the world.

Today the car acts on that belief. It holds a safe gap behind the car in front, it brakes on its
own when a collision is close, and it keeps its lane. These are the driver-assistance functions
every new car in the EU has to carry.

And this time you do not fill in a given law. In the practical you get requirements and tests, the
same kind a supplier gets, and you design the controller that passes them.
-->

---

## The sections

| # | Section | What it covers | Min |
|---|---|---|---|
| <Link to="recap">01</Link> | What perception hands to control | the signals the controllers read; ideal sensors | 3 |
| <Link to="function-map">02</Link> | The function map | which function does what; what EU law makes mandatory | 5 |
| <Link to="acc">03</Link> | From cruise control to ACC | two control levels, the constant time gap, ISO 15622 | 20 |
| <Link to="string-stability">04</Link> | String stability | why the gap grows with speed: five cars in a row | 8 |
| <Link to="aeb">05</Link> | Emergency braking | time to collision, staging, the Euro NCAP rear tests | 15 |
| <Link to="brake-or-steer">06</Link> | Brake or steer | stopping distance against swerve distance | 7 |
| <Link to="pre-crash">07</Link> | Pre-crash | the reversible belt pretensioner | 3 |
| <Link to="active-suspension">08</Link> | Active suspension | skyhook, anti-dive, preview | 8 |
| <Link to="lane-keeping">09</Link> | Lane departure and lane keeping | warning, then steering: the look-ahead law | 15 |
| <Link to="crash">10</Link> | When it all fails | belts, airbags, eCall and the event data recorder | 8 |
| <Link to="wrap-up">11</Link> | Speed limits and wrap-up | intelligent speed assistance; how the practical is scored | 6 |

<!--
Here is the plan for the ninety minutes.

Section 01 is a short recap: what Lecture 7's perception hands to control. Section 02 maps the
functions and shows which ones the EU now makes mandatory under the General Safety Regulation.

Then the core, three functions in depth. Section 03, adaptive cruise control (ACC), the longest: how
a cruise control became a gap controller, and the law it follows. Section 04 shows why that law
grows the gap with speed: with five cars in a row, the wrong spacing policy turns one brake tap into
a jam. Section 05, autonomous emergency braking (AEB): when to warn, when to brake, and how Euro
NCAP, the European New Car Assessment Programme, tests it.

Sections 06 to 08 follow the emergency stop further. Is braking even the right answer, or should
the car swerve? What happens to the people inside, and what the belt does before the crash? And how
an active suspension keeps the body flat while it brakes.

Section 09 turns to the lane: warning first, then steering. Section 10 asks what happens when all
of it fails: the belt and the airbags in the tenth of a second of the crash, and the call for help
after it. Section 11 closes with intelligent speed assistance (ISA) and with how your practical is
scored.
-->
