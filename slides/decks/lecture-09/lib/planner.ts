// A brake-or-swerve motion planner for the planner-demo slide: a stopped car ahead in the own lane,
// one more car in the next lane, and a fan of candidate paths. Each path is checked for grip and
// collision and scored; the cheapest that passes is the plan, and when none passes, the one that
// hits slowest ("mitigation"). Free of Vue so check-planner.ts can print the numbers the speaker
// notes quote.
//
// Frame: x along the road, y to the left, both in m. The ego's center starts at (0, 0), the next
// lane's center is y = LANE. Cars are boxes aligned with the road, and every other car is predicted
// at constant speed.

export const G = 9.81
export const LANE = 3.5
export const CAR_LENGTH = 4.5
export const CAR_WIDTH = 1.8
export const HORIZON = 4

// The room a car passing another keeps sideways. With the bang-bang lane change below, a full-grip
// swerve then clears the stopped car exactly where Lecture 8's v·√(2w/a) says: at t = √(2w/a) the
// lane change has moved (2√2 − 2)·w = 2.90 m sideways, the two half-widths plus this gap.
export const SIDE_GAP = (2 * Math.SQRT2 - 2) * LANE - CAR_WIDTH

/** Below this gap to another car the safety cost starts to grow, m. */
export const SAFE_GAP = 3
/** A lane change costs as much as the worst stop, so the planner leaves its lane only when no
 * braking avoids the crash: the flip between braking and swerving comes from feasibility. */
export const LANE_CHANGE = 3

const DT = 0.002
const PATH_DT = 0.05

/** The defaults and ranges the slide starts from; the check script reads the same values. */
export const DEMO = {
  speedKmh: { value: 100, min: 30, max: 130 },
  gap: { value: 40, min: 15, max: 80 },
  mu: { dry: 0.9, wet: 0.5 },
  other: { x: -6, speedKmh: 0, min: -80, max: 130 },
}

export interface Candidate {
  /** constant deceleration over the whole horizon, m/s² */
  brake: number
  /** sideways acceleration of the lane change, m/s²; 0 keeps the lane */
  side: number
  /** where the lane change ends, m to the left */
  offset: number
}

export interface Scene {
  /** ego speed, m/s */
  speed: number
  /** from the ego's front to the stopped car's rear, m */
  gap: number
  mu: number
  /** the car in the next lane: its center relative to the ego's at the start, and its speed, m/s,
   * negative when oncoming */
  other: { x: number; speed: number }
}

export type Verdict = "ok" | "grip" | "midSwerve" | "hit" | "close" | "cannotStop"

export interface Cost {
  safety: number
  comfort: number
  progress: number
  lane: number
  total: number
}

export interface Outcome {
  candidate: Candidate
  label: string
  verdict: Verdict
  /** why the path is out, in words; empty when it passes */
  reason: string
  /** combined acceleration as a fraction of μg */
  gripUsed: number
  /** smallest gap to either car over the horizon, m */
  clearance: number
  /** speed relative to what it hits, m/s; 0 when it hits nothing */
  impact: number
  endSpeed: number
  cost: Cost
  /** the ego's center every PATH_DT until it stops or the horizon ends */
  path: { x: number[]; y: number[] }
}

export interface Plan {
  outcomes: Outcome[]
  best: Outcome
  mitigation: boolean
}

/** 6 braking levels in the own lane, and lane changes to half a lane and one lane at 4 sideways
 * accelerations (the last at the grip limit), each holding speed or braking at 3 m/s². */
export function candidates(mu: number): Candidate[] {
  const grip = mu * G
  const out: Candidate[] = [0, 2, 4, 6, 8, grip].map((brake) => ({ brake, side: 0, offset: 0 }))
  for (const offset of [LANE / 2, LANE])
    for (const brake of [0, 3])
      for (const side of [2, 4, 6, Math.sqrt(grip * grip - brake * brake)]) out.push({ brake, side, offset })
  return out
}

export function describe(c: Candidate): string {
  if (c.offset === 0) return c.brake === 0 ? "keep lane, no braking" : `brake ${c.brake.toFixed(1)} m/s²`
  const lane = c.offset === LANE ? "one lane" : "half a lane"
  return `swerve ${lane}, ${c.side.toFixed(1)} m/s² sideways, ${c.brake ? `braking ${c.brake} m/s²` : "holding speed"}`
}

/** Where the ego is at time t on candidate c from speed v0: braking at a constant rate until it
 * stops, and a lane change at ±side, accelerating sideways for the first half, so it ends parallel
 * to the lane. */
export function motion(c: Candidate, v0: number, t: number) {
  const stop = c.brake > 0 ? v0 / c.brake : Infinity
  const tl = Math.min(t, stop)
  const x = v0 * tl - (c.brake * tl * tl) / 2
  const vx = t < stop ? v0 - c.brake * t : 0
  if (c.side === 0) return { x, y: 0, vx, vy: 0 }
  const T = laneChangeTime(c)
  if (t < T / 2) return { x, y: (c.side * t * t) / 2, vx, vy: c.side * t }
  if (t < T) {
    const r = T - t
    return { x, y: c.offset - (c.side * r * r) / 2, vx, vy: c.side * r }
  }
  return { x, y: c.offset, vx, vy: 0 }
}

const laneChangeTime = (c: Candidate) => 2 * Math.sqrt(c.offset / c.side)

interface Car { name: string; x0: number; y: number; v: number }

export function cars(scene: Scene): Car[] {
  return [
    { name: "the stopped car", x0: CAR_LENGTH + scene.gap, y: 0, v: 0 },
    { name: "the other car", x0: scene.other.x, y: LANE, v: scene.other.speed },
  ]
}

export function evaluate(c: Candidate, scene: Scene): Outcome {
  const grip = scene.mu * G
  const v0 = scene.speed
  const gripUsed = Math.hypot(c.brake, c.side) / grip
  const others = cars(scene)

  const path = { x: [] as number[], y: [] as number[] }
  const stop = c.brake > 0 ? v0 / c.brake : Infinity
  for (let t = 0; t <= HORIZON + 1e-9; t += PATH_DT) {
    const p = motion(c, v0, Math.min(t, stop))
    path.x.push(p.x)
    path.y.push(p.y)
    if (t >= stop) break
  }

  let clearance = Infinity
  let close: Car | null = null
  let hit: Car | null = null
  let impact = 0
  for (let k = 0; k * DT <= HORIZON + 1e-9 && !hit; k++) {
    const t = k * DT
    const e = motion(c, v0, t)
    for (const o of others) {
      const dx = Math.abs(o.x0 + o.v * t - e.x), dy = Math.abs(o.y - e.y)
      const gx = dx - CAR_LENGTH, gy = dy - CAR_WIDTH
      clearance = Math.min(clearance, Math.hypot(Math.max(gx, 0), Math.max(gy, 0)))
      if (gx < 0 && gy < 0) {
        hit = o
        impact = Math.hypot(e.vx - o.v, e.vy)
        break
      }
      if (gx < 0 && dy < CAR_WIDTH + SIDE_GAP && !close) close = o
    }
  }

  const end = motion(c, v0, HORIZON)
  // At the horizon the ego must still be able to stop behind any car ahead in its lane, braking at
  // full grip while that car brakes as hard; else the collision only lies beyond the horizon.
  let blocked: Car | null = null
  if (!hit) {
    for (const o of others) {
      const ahead = o.x0 + o.v * HORIZON - end.x - CAR_LENGTH
      if (ahead < 0 || Math.abs(o.y - end.y) >= CAR_WIDTH + SIDE_GAP) continue
      const vo = Math.max(o.v, 0)
      const need = o.v < 0 ? Infinity : (end.vx * end.vx - vo * vo) / (2 * grip)
      if (need > ahead) {
        blocked = o
        impact = o.v < 0 ? end.vx - o.v : Math.sqrt(Math.max(0, end.vx * end.vx - vo * vo - 2 * grip * ahead))
        break
      }
    }
  }

  let verdict: Verdict = "ok", reason = ""
  if (gripUsed > 1 + 1e-9) { verdict = "grip"; reason = `needs ${(100 * gripUsed).toFixed(0)} % of the grip` }
  else if (c.side > 0 && stop < laneChangeTime(c)) { verdict = "midSwerve"; reason = "stops before the lane change ends" }
  else if (hit) { verdict = "hit"; reason = `hits ${hit.name} at ${(3.6 * impact).toFixed(0)} km/h` }
  else if (close) { verdict = "close"; reason = `passes ${close.name} closer than ${SIDE_GAP.toFixed(1)} m` }
  else if (blocked) { verdict = "cannotStop"; reason = `cannot stop behind ${blocked.name} after ${HORIZON} s` }

  const safety = Math.max(0, 1 - clearance / SAFE_GAP) ** 2
  const comfort = gripUsed * gripUsed
  const progress = (v0 - end.vx) / v0
  const lane = c.offset > 0 ? LANE_CHANGE : 0
  return {
    candidate: c, label: describe(c), verdict, reason, gripUsed, clearance, impact, endSpeed: end.vx, path,
    cost: { safety, comfort, progress, lane, total: safety + comfort + progress + lane },
  }
}

export function plan(scene: Scene): Plan {
  const outcomes = candidates(scene.mu).map((c) => evaluate(c, scene))
  const passing = outcomes.filter((o) => o.verdict === "ok")
  if (passing.length) return { outcomes, best: cheapest(passing), mitigation: false }
  const drivable = outcomes.filter((o) => o.verdict !== "grip" && o.verdict !== "midSwerve")
  const slowest = Math.min(...drivable.map((o) => o.impact))
  return { outcomes, best: cheapest(drivable.filter((o) => o.impact <= slowest + 1e-9)), mitigation: true }
}

const cheapest = (os: Outcome[]) => os.reduce((a, b) => (b.cost.total < a.cost.total ? b : a))
