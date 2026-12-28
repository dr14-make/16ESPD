// Prints what the five-cars, sensor-counts and lidar-price slides quote, from the tables the figures
// draw, and fails where a figure would contradict the slides:
//   node decks/lecture-09/lib/check-sensor-maps.ts      (from slides/; Node ≥ 22.18 strips types)
import { CARS, PRICES, type Kind, markers, ranges, tally, tallyText, unplaced } from "./sensor-maps.ts"

const KINDS: Kind[] = ["radar", "lidar", "camera", "ultrasonic"]
const failures: string[] = []
const expect = (what: string, ok: boolean) => { if (!ok) failures.push(what) }

for (const car of CARS) {
  console.log(`\n${car.name}, Level ${car.level}, ${car.length} × ${car.width} m${car.size.secondary ? " [secondary]" : ""}`)
  console.log(`  ${KINDS.map((k) => `${k} ${tallyText(car, k) ?? "0"}`).join(" · ")}`)
  for (const r of ranges(car)) console.log(`  range: ${r.label}, ${r.over ? "> " : ""}${r.m} m (${r.source.label})`)
  for (const g of unplaced(car)) console.log(`  not placed: ${g.what}, ${g.count ?? "count unpublished"}`)

  const ms = markers(car)
  const placed = car.groups.filter((g) => !("unpublished" in g.mount))
  const want = placed.reduce((n, g) => n + (g.count ?? ("at" in g.mount ? g.mount.at.length : 0)), 0)
  expect(`${car.name}: ${ms.length} markers placed, ${want} expected`, ms.length === want)
  for (const r of ranges(car)) expect(`${car.name}: range "${r.label}" rests on a secondary source`, !r.source.secondary)
}

// The counts the sensor-counts slide and the five-cars notes state.
const count = (id: string, kind: Kind) => tally(CARS.find((c) => c.id === id)!, kind)
expect("Tesla: 7 cameras, 1 optional", count("tesla", "camera").known === 7 && count("tesla", "camera").optional === 1)
expect("Tesla: no radar, lidar or ultrasonic", ["radar", "lidar", "ultrasonic"].every((k) => tallyText(CARS[1], k as Kind) === null))
expect("Mercedes: 5 radars, 1 lidar", count("mercedes", "radar").known === 5 && count("mercedes", "lidar").known === 1)
const waymo = ["camera", "lidar", "radar"].map((k) => count("waymo", k as Kind).known)
expect(`Waymo 5th gen: 29 cameras, 5 lidars, 6 radars (got ${waymo.join(", ")})`, waymo.join() === "29,5,6")
expect("Waymo 5th gen: 40 sensors", waymo.reduce((a, b) => a + b) === 40)
expect("Li L9: 11 cameras, 1 radar, 1 lidar", count("li", "camera").known === 11 && count("li", "radar").known === 1 && count("li", "lidar").known === 1)
expect("Octavia: 1 front radar plus rear radars of unpublished count", count("octavia", "radar").known === 1 && count("octavia", "radar").unknown)

console.log("\nRoboSense average ADAS lidar price, RMB per unit")
for (const p of PRICES) console.log(`  ${p.period.padEnd(8)} ${p.rmb}  (${p.source.label})`)
const first = PRICES[0], last = PRICES[PRICES.length - 1]
const fall = first.rmb / last.rmb
console.log(`  ${first.period} → ${last.period}: ${fall.toFixed(1)}× cheaper`)
expect(`"nearly three times cheaper": ${fall.toFixed(2)}×`, fall > 2.5 && fall < 3)

if (failures.length > 0) {
  console.error(`\n${failures.join("\n")}`)
  process.exit(1)
}
