// Prints the numbers the Lecture 8 speaker notes quote, from the same core the demos run:
//   node decks/lecture-08/lib/check-car-following.ts      (from slides/; Node ≥ 22.18 strips types)
// The string-stability figures come from notebooks/lecture08/string_figures.jl; their notes quote
// constant distance 47 m: peaks 8.1 / 9.8 / 12.0 / 15.7 m, car 5 down to 26 and back up to 98 km/h;
// time gap 2 m + 1.8 s: peaks 1.8 / 1.2 / 0.9 / 0.8 m.
import {
  type Fleet, desiredGap, ringEquilibrium, simulateColumn, simulateRing, speedRange, stringGain,
} from "./car-following.ts"
import { COLUMN, RING, SPRING } from "./scenes.ts"

const kmh = (v: number) => (3.6 * v).toFixed(1)
const fmt = (xs: number[], d = 1) => xs.map((x) => x.toFixed(d)).join(" / ")

console.log("String-stability column: 5 cars at 90 km/h, lag 0.5 s, k1 0.2, k2 0.5, leader −3 m/s² for 2 s")
for (const policy of ["distance", "timeGap"] as const) {
  const fleet = COLUMN.fleet(policy, COLUMN.defaults)
  const run = simulateColumn(fleet, COLUMN.options(COLUMN.defaults))
  const label = policy === "distance" ? `constant distance ${fleet.law.d0.toFixed(0)} m` : `time gap ${fleet.law.d0} m + ${fleet.law.h} s`
  console.log(`  ${label}: peaks ${fmt(run.peaks.map((p) => p.value))} m;`
    + ` lowest speeds ${fmt(run.vMin.map((v) => 3.6 * v), 0)} km/h;`
    + ` car ${fleet.n} back up to ${kmh(run.vMaxAfterMin[fleet.n - 1])} km/h; max |Γ| ${stringGain(fleet.law, fleet.tau).toFixed(3)}`)
}
{
  const p = { ...COLUMN.defaults, h: 0.5 }
  const run = simulateColumn(COLUMN.fleet("timeGap", p), COLUMN.options(p))
  console.log(`  time gap 2 m + 0.5 s: peaks ${fmt(run.peaks.map((q) => q.value))} m (notes: 5.7 at car 2 to 7.6 at car 5)`)
}

console.log("\nRing road, 300 s, set speed 15 m/s, k1 0.2, k2 0.5, d0 2 m, clamps −5…+2 m/s²")
const TAP = { car: 0, start: 20, duration: 1, decel: 5 }
for (const preset of RING.presets) {
  const fleet = RING.fleet(preset)
  for (const taps of [[], [TAP]]) {
    const run = simulateRing(fleet, { length: preset.length, duration: 300, taps })
    const [lo, hi] = speedRange(run.trace, 240, 300)
    const tr = run.trace
    let firstStop = -1
    for (let s = 0; s < tr.samples && firstStop < 0; s++)
      for (let i = 0; i < tr.n; i++) if (tr.v[s * tr.n + i] < 0.3) { firstStop = s * tr.sampleDt; break }
    const verdict = lo < 0.3 ? "stop-and-go" : lo > 0.95 * run.vEq ? "smooth" : "waves, no stops"
    console.log(`  ${preset.label} (N ${preset.n}, ${preset.length} m, h ${preset.h} s, lag ${preset.tau} s)`
      + `${taps.length ? ", brake tap at 20 s" : ""}: equilibrium ${kmh(ringEquilibrium(fleet, preset.length))} km/h;`
      + ` last 60 s ${kmh(lo)}–${kmh(hi)} km/h; first stop ${firstStop < 0 ? "never" : `${firstStop.toFixed(0)} s`}; ${verdict}`)
  }
}

console.log("\nSpring slide: lead 20 → 16 → 20 m/s, follower k1 0.2, closed loop with no drive lag")
for (const preset of SPRING.presets) {
  const fleet = SPRING.fleet(preset)
  const run = simulateColumn(fleet, SPRING.options())
  const e = run.peaks[0]
  const zeta = (fleet.law.k2 + fleet.law.h * fleet.law.k1) / (2 * Math.sqrt(fleet.law.k1))
  console.log(`  ${preset.label}: ζ = (k2 + h k1)/(2√k1) = ${zeta.toFixed(2)}; largest gap error ${e.signed.toFixed(2)} m at ${e.t.toFixed(1)} s`)
}

// The closed-loop claim on the spring slide: with the lead at constant speed and no lag,
// ë = −k1 e − (k2 + h k1) ė. A free decay from a 5 m offset must match its damping ratio.
{
  const law = { k1: 0.2, k2: 0, h: 1.8, d0: 2 }
  const fleet: Fleet = { n: 2, law, tau: 0, carLength: 4.5, aMin: -Infinity, aMax: Infinity }
  const zeta = (law.k2 + law.h * law.k1) / (2 * Math.sqrt(law.k1))
  const tr = freeDecay(fleet, 20, 5)
  const peaks: number[] = []
  for (let k = 1; k < tr.length - 1; k++) if (tr[k] > tr[k - 1] && tr[k] >= tr[k + 1] && tr[k] > 0) peaks.push(tr[k])
  const measured = peaks.length >= 2 ? Math.log(peaks[0] / peaks[1]) : NaN
  const theory = (2 * Math.PI * zeta) / Math.sqrt(1 - zeta * zeta)
  console.log(`  algebra check, k2 0, h 1.8 s: log decrement measured ${measured.toFixed(3)}, from ζ ${theory.toFixed(3)}`)
}

/** The gap error e = d − d0 − h v_lead of one follower released `offset` m behind its desired gap,
 * the lead at constant speed: plain Euler at 1 ms, independent of the core. */
function freeDecay(fleet: Fleet, v0: number, offset: number): number[] {
  const dt = 0.001, L = fleet.carLength
  let xl = desiredGap(fleet.law, v0) + L + offset, x = 0, v = v0
  const out: number[] = []
  for (let k = 0; k < 60000; k++) {
    const gap = xl - x - L
    const a = fleet.law.k1 * (gap - desiredGap(fleet.law, v)) + fleet.law.k2 * (v0 - v)
    out.push(gap - fleet.law.d0 - fleet.law.h * v0)
    v += a * dt
    x += v * dt
    xl += v0 * dt
  }
  return out
}
