// Prints the numbers the Lecture 9 planning notes quote, from the same core the planner demo runs:
//   node decks/lecture-09/lib/check-planner.ts      (from slides/; Node ≥ 22.18 strips types)
// Slide brake-or-swerve-again quotes, for a stopped car 40 m ahead on a dry road: braking works up to
// 96 km/h, swerving one lane up to 162 km/h. Lecture 8's crossover: 57 km/h dry, 42 km/h wet, both at
// 14 m.
import { type Candidate, DEMO, G, LANE, type Scene, plan } from "./planner.ts"

const kmh = (v: number) => (3.6 * v).toFixed(1)
const EMPTY = { x: -100, speed: 0 }
const scene = (speed: number, gap: number, mu: number, other = EMPTY): Scene => ({ speed, gap, mu, other })

type Kind = (c: Candidate) => boolean
// Lecture 8's two maneuvers: braking in the own lane, and a lane change at constant speed.
const BRAKE: Kind = (c) => c.offset === 0
const SWERVE: Kind = (c) => c.offset === LANE && c.brake === 0
const SWERVE_BRAKING: Kind = (c) => c.offset === LANE && c.brake > 0

/** The highest speed at which a candidate of this kind still passes, by bisection. */
function limit(gap: number, mu: number, kind: Kind): number {
  let lo = 1, hi = 120
  for (let k = 0; k < 40; k++) {
    const mid = (lo + hi) / 2
    if (plan(scene(mid, gap, mu)).outcomes.some((o) => o.verdict === "ok" && kind(o.candidate))) lo = mid
    else hi = mid
  }
  return lo
}

console.log("Feasibility limits from the planner's candidates, next lane empty")
for (const [road, mu] of [["dry", DEMO.mu.dry], ["wet", DEMO.mu.wet]] as const) {
  const a = mu * G
  for (const gap of [15, 40, 80]) {
    console.log(`  ${road} μ ${mu}, stopped car ${gap} m ahead: brake up to ${kmh(limit(gap, mu, BRAKE))} km/h`
      + ` (v²/2μg: ${kmh(Math.sqrt(2 * a * gap))}), swerve up to ${kmh(limit(gap, mu, SWERVE))} km/h`
      + ` (v√(2w/μg): ${kmh(gap / Math.sqrt((2 * LANE) / a))}),`
      + ` swerve braking 3 m/s² up to ${kmh(limit(gap, mu, SWERVE_BRAKING))} km/h`)
  }
}

console.log("\nCrossover: the gap at which braking and the constant-speed swerve reach the same speed")
for (const [road, mu] of [["dry", DEMO.mu.dry], ["wet", DEMO.mu.wet]] as const) {
  let lo = 5, hi = 40
  for (let k = 0; k < 30; k++) {
    const mid = (lo + hi) / 2
    if (limit(mid, mu, BRAKE) > limit(mid, mu, SWERVE)) lo = mid
    else hi = mid
  }
  console.log(`  ${road}: ${lo.toFixed(1)} m at ${kmh(limit(lo, mu, BRAKE))} km/h`
    + ` (Lecture 8: 4w = ${4 * LANE} m at 2√(2wμg) = ${kmh(2 * Math.sqrt(2 * LANE * mu * G))} km/h)`)
}

console.log(`\nThe plan at the slide's default, stopped car ${DEMO.gap.value} m ahead, dry, next lane empty`)
for (let v = 30; v <= 130; v += 10) {
  const p = plan(scene(v / 3.6, DEMO.gap.value, DEMO.mu.dry))
  console.log(`  ${v} km/h: ${p.mitigation ? "mitigation, " : ""}${p.best.label}`
    + ` (cost ${p.best.cost.total.toFixed(2)}${p.best.impact ? `, ${p.best.reason}` : ""})`)
}

console.log("\nA parked car dragged into the swerve window, 100 km/h, stopped car 40 m ahead, dry")
for (const x of [-8, 20, 40, 60, 100, 140]) {
  const p = plan(scene(100 / 3.6, DEMO.gap.value, DEMO.mu.dry, { x, speed: 0 }))
  console.log(`  parked car at ${x} m: ${p.mitigation ? "mitigation, " : ""}${p.best.label}${p.best.reason ? `: ${p.best.reason}` : ""}`)
}

console.log("\nThe trap: costing peak acceleration alone, braking needs v²/2D, swerving 2wv²/D²")
for (const gap of [10, 14, 20, 40]) {
  const v = 15, ax = (v * v) / (2 * gap), ay = (2 * LANE * v * v) / (gap * gap)
  console.log(`  D ${gap} m: a_x / a_y = ${(ax / ay).toFixed(2)} (D/4w = ${(gap / (4 * LANE)).toFixed(2)}), at any speed`)
}
