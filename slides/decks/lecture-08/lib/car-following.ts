// Cars that each follow the car in front with the deck's gap law (slide `gap-law`), for the
// spring, ring-road and string-stability demos. Free of Vue so a node script can check it against
// the numbers the speaker notes quote (check-car-following.ts).
//
// Every car asks for
//   a_req = min(k_v (v_set − v), k1 (d − d0 − h v) + k2 ḋ),
// clamped to [aMin, aMax], and its drive delivers it through a first-order lag τ ȧ = a_req − a
// (τ = 0 delivers it at once). The column is open: car 0 is a scripted leader. The ring is closed:
// car 0 follows the last car.

export interface GapLaw {
  k1: number
  k2: number
  /** time gap, s; 0 is a constant distance d0 */
  h: number
  d0: number
}

export interface Fleet {
  n: number
  law: GapLaw
  /** drive lag, s */
  tau: number
  carLength: number
  aMin: number
  aMax: number
  /** the ACC's speed mode; without it the gap law is always in charge */
  speedMode?: { kv: number; vSet: number }
}

/** A run sampled every `sampleDt`: row k of `x`, `v`, `a` holds all n cars at time k·sampleDt. */
export interface Trace {
  n: number
  sampleDt: number
  samples: number
  x: Float64Array
  v: Float64Array
  a: Float64Array
}

export const desiredGap = (law: GapLaw, v: number) => law.d0 + law.h * v

export function request(f: Fleet, gap: number, gapRate: number, v: number): number {
  let r = f.law.k1 * (gap - desiredGap(f.law, v)) + f.law.k2 * gapRate
  if (f.speedMode) r = Math.min(r, f.speedMode.kv * (f.speedMode.vSet - v))
  return Math.min(Math.max(r, f.aMin), f.aMax)
}

// A gap below this means the cars touch: the follower may not be faster than the car in front.
// Without it the unstable presets drive cars through each other and the ring's gap wraps around.
const TOUCH = 0.3

function newTrace(n: number, samples: number, sampleDt: number): Trace {
  return { n, sampleDt, samples, x: new Float64Array(n * samples), v: new Float64Array(n * samples), a: new Float64Array(n * samples) }
}

function record(tr: Trace, k: number, x: Float64Array, v: Float64Array, a: Float64Array) {
  tr.x.set(x, k * tr.n)
  tr.v.set(v, k * tr.n)
  tr.a.set(a, k * tr.n)
}

// ---------------------------------------------------------------------------------------------
// The open column

export interface ColumnRun {
  fleet: Fleet
  v0: number
  trace: Trace
  /** each follower's gap error d − d_des at every sample, follower j (car j + 1) in column j */
  gapError: Float64Array
  /** per follower, at the integration step: largest |gap error|, its signed value and time */
  peaks: { value: number; signed: number; t: number }[]
  /** per car, at the integration step: lowest speed, and the highest speed after it, m/s */
  vMin: number[]
  vMaxAfterMin: number[]
}

export interface ColumnOptions {
  /** the leader's acceleration against time, m/s² */
  leader: (t: number) => number
  v0: number
  duration?: number
  dt?: number
  sampleDt?: number
}

/** A brake tap: `decel` m/s² for `duration` s from `start`, then on at the lower speed. */
export const brakeTap = (start: number, duration: number, decel: number) => (t: number) =>
  t >= start && t < start + duration ? -decel : 0

/** A lead whose speed ramps by `dv` over `duration` from `start`, and by `recovery` from
 * `tRecover`: the ScriptedLead of the practical's scenarios. */
export const speedRamps = (dv: number, start: number, duration: number, recovery: number, tRecover: number) =>
  (t: number) => (t >= start && t < start + duration ? dv / duration : 0)
    + (t >= tRecover && t < tRecover + duration ? recovery / duration : 0)

/**
 * Classic fourth-order Runge–Kutta at the fixed step `dt`, the leader's acceleration held at its
 * value at the start of each step: the integrator of notebooks/lecture08/string_stability.jl, so a
 * script whose switching times lie on multiples of `dt` gives the same numbers as the deck's
 * figures.
 */
export function simulateColumn(f: Fleet, o: ColumnOptions): ColumnRun {
  const n = f.n, dt = o.dt ?? 0.01, duration = o.duration ?? 60
  const steps = Math.round(duration / dt)
  const every = Math.max(1, Math.round((o.sampleDt ?? 0.05) / dt))
  const trace = newTrace(n, Math.floor(steps / every) + 1, every * dt)
  const spacing = desiredGap(f.law, o.v0) + f.carLength

  let x = new Float64Array(n), v = new Float64Array(n), a = new Float64Array(n)
  for (let i = 0; i < n; i++) x[i] = -i * spacing
  v.fill(o.v0)
  a[0] = o.leader(0)

  const lagged = f.tau > 0
  const deriv = (aLead: number, x: Float64Array, v: Float64Array, a: Float64Array) => {
    const dx = new Float64Array(n), dv = new Float64Array(n), da = new Float64Array(n)
    dv[0] = aLead
    dx[0] = v[0]
    for (let i = 1; i < n; i++) {
      dx[i] = v[i]
      const r = request(f, x[i - 1] - x[i] - f.carLength, v[i - 1] - v[i], v[i])
      if (lagged) { dv[i] = a[i]; da[i] = (r - a[i]) / f.tau } else dv[i] = r
    }
    return [dx, dv, da]
  }
  const axpy = (y: Float64Array, s: number, d: Float64Array) => {
    const out = new Float64Array(n)
    for (let i = 0; i < n; i++) out[i] = y[i] + s * d[i]
    return out
  }

  const peaks = Array.from({ length: n - 1 }, () => ({ value: 0, signed: 0, t: 0 }))
  const vMin = Array.from({ length: n }, () => o.v0), vMaxAfterMin = vMin.slice()
  const track = (k: number) => {
    const t = k * dt
    for (let i = 0; i < n; i++) {
      if (v[i] < vMin[i]) vMin[i] = vMaxAfterMin[i] = v[i]
      else vMaxAfterMin[i] = Math.max(vMaxAfterMin[i], v[i])
    }
    for (let i = 1; i < n; i++) {
      const e = x[i - 1] - x[i] - f.carLength - desiredGap(f.law, v[i])
      if (Math.abs(e) > peaks[i - 1].value) peaks[i - 1] = { value: Math.abs(e), signed: e, t }
    }
  }
  if (!lagged) for (let i = 1; i < n; i++) a[i] = request(f, x[i - 1] - x[i] - f.carLength, v[i - 1] - v[i], v[i])
  record(trace, 0, x, v, a)
  track(0)

  for (let k = 0; k < steps; k++) {
    const aLead = o.leader(k * dt)
    const [k1x, k1v, k1a] = deriv(aLead, x, v, a)
    const [k2x, k2v, k2a] = deriv(aLead, axpy(x, dt / 2, k1x), axpy(v, dt / 2, k1v), axpy(a, dt / 2, k1a))
    const [k3x, k3v, k3a] = deriv(aLead, axpy(x, dt / 2, k2x), axpy(v, dt / 2, k2v), axpy(a, dt / 2, k2a))
    const [k4x, k4v, k4a] = deriv(aLead, axpy(x, dt, k3x), axpy(v, dt, k3v), axpy(a, dt, k3a))
    const nx = new Float64Array(n), nv = new Float64Array(n), na = new Float64Array(n)
    for (let i = 0; i < n; i++) {
      nx[i] = x[i] + (dt / 6) * (k1x[i] + 2 * k2x[i] + 2 * k3x[i] + k4x[i])
      nv[i] = v[i] + (dt / 6) * (k1v[i] + 2 * k2v[i] + 2 * k3v[i] + k4v[i])
      na[i] = a[i] + (dt / 6) * (k1a[i] + 2 * k2a[i] + 2 * k3a[i] + k4a[i])
    }
    x = nx; v = nv; a = na
    // The leader's acceleration is its script, not a lagged state.
    a[0] = o.leader((k + 1) * dt)
    for (let i = 0; i < n; i++) {
      if (v[i] < 0) v[i] = 0
      if (i > 0 && x[i - 1] - x[i] - f.carLength < TOUCH) v[i] = Math.min(v[i], v[i - 1])
    }
    if (!lagged) for (let i = 1; i < n; i++) a[i] = request(f, x[i - 1] - x[i] - f.carLength, v[i - 1] - v[i], v[i])
    track(k + 1)
    if ((k + 1) % every === 0) record(trace, (k + 1) / every, x, v, a)
  }

  const gapError = new Float64Array((n - 1) * trace.samples)
  for (let s = 0; s < trace.samples; s++)
    for (let i = 1; i < n; i++) {
      const r = s * n
      gapError[s * (n - 1) + i - 1] = trace.x[r + i - 1] - trace.x[r + i] - f.carLength - desiredGap(f.law, trace.v[r + i])
    }
  return { fleet: f, v0: o.v0, trace, gapError, peaks, vMin, vMaxAfterMin }
}

/**
 * The largest magnitude over frequency of Γ(s) = (k2 s + k1) / (τ s³ + s² + (k2 + k1 h) s + k1),
 * the transfer from one follower's gap error to the next one's: at most 1 is string stable.
 */
export function stringGain(law: GapLaw, tau: number): number {
  let best = 0
  for (let k = 0; k < 2000; k++) {
    const w = 10 ** (-3 + (4.5 * k) / 1999)
    const nr = law.k1, ni = law.k2 * w
    const dr = law.k1 - w * w, di = (law.k2 + law.k1 * law.h) * w - tau * w * w * w
    best = Math.max(best, Math.hypot(nr, ni) / Math.hypot(dr, di))
  }
  return best
}

// ---------------------------------------------------------------------------------------------
// The closed ring

export interface RingOptions {
  /** circumference, m */
  length: number
  duration?: number
  dt?: number
  sampleDt?: number
  seed?: number
  /** standard deviation of the random start offsets, m */
  jitter?: number
  /** brief hard brakes of single cars, on top of the law */
  taps?: { car: number; start: number; duration: number; decel: number }[]
}

export interface RingRun {
  fleet: Fleet
  length: number
  /** the speed at which equally spaced cars sit at their desired gap, capped by the set speed */
  vEq: number
  trace: Trace
}

/** The equilibrium speed of n cars on a ring: every gap equal and at its desired value. */
export function ringEquilibrium(f: Fleet, length: number): number {
  const gap = length / f.n - f.carLength
  const vSet = f.speedMode?.vSet ?? Infinity
  if (f.law.h <= 0) return Number.isFinite(vSet) ? vSet : 0
  return Math.min(vSet, Math.max(0, (gap - f.law.d0) / f.law.h))
}

function gaussian(seed: number) {
  let s = seed >>> 0 || 1
  const uniform = () => {
    s = (Math.imul(s, 1664525) + 1013904223) >>> 0
    return (s + 1) / 4294967297
  }
  return () => Math.sqrt(-2 * Math.log(uniform())) * Math.cos(2 * Math.PI * uniform())
}

/**
 * Semi-implicit Euler at `dt`, the scheme of the review's reference script ringsim.py: the request
 * from the current state, then the lagged acceleration, the speed (never below 0, and never above
 * the car in front's while touching it), then the position with the new speed. Car i follows car
 * i − 1 and car 0 follows car n − 1; positions are kept in [0, length).
 */
export function simulateRing(f: Fleet, o: RingOptions): RingRun {
  const n = f.n, L = o.length, dt = o.dt ?? 0.02, duration = o.duration ?? 300
  const steps = Math.round(duration / dt)
  const every = Math.max(1, Math.round((o.sampleDt ?? 0.1) / dt))
  const trace = newTrace(n, Math.floor(steps / every) + 1, every * dt)
  const vEq = ringEquilibrium(f, L)
  const noise = gaussian(o.seed ?? 1)
  const jitter = o.jitter ?? 0.1

  const x = new Float64Array(n), v = new Float64Array(n), a = new Float64Array(n)
  for (let i = 0; i < n; i++) x[i] = ((((n - i) % n) * L) / n + jitter * noise() + L) % L
  v.fill(vEq)
  const taps = o.taps ?? []
  const r = new Float64Array(n), vFront = new Float64Array(n), gap = new Float64Array(n)
  record(trace, 0, x, v, a)

  for (let k = 0; k < steps; k++) {
    const t = k * dt
    for (let i = 0; i < n; i++) {
      const j = (i + n - 1) % n
      gap[i] = (((x[j] - x[i]) % L) + L) % L - f.carLength
      vFront[i] = v[j]
      r[i] = request(f, gap[i], v[j] - v[i], v[i])
    }
    for (const tap of taps)
      if (t >= tap.start && t < tap.start + tap.duration && tap.car < n) r[tap.car] = Math.max(f.aMin, -tap.decel)
    for (let i = 0; i < n; i++) {
      a[i] = f.tau > 0 ? a[i] + (dt * (r[i] - a[i])) / f.tau : r[i]
      v[i] = Math.max(0, v[i] + a[i] * dt)
      if (gap[i] < TOUCH) v[i] = Math.min(v[i], vFront[i])
    }
    for (let i = 0; i < n; i++) x[i] = (x[i] + v[i] * dt) % L
    if ((k + 1) % every === 0) record(trace, (k + 1) / every, x, v, a)
  }
  return { fleet: f, length: L, vEq, trace }
}

/** Lowest and highest speed of any car over the samples in [t0, t1], m/s. */
export function speedRange(tr: Trace, t0: number, t1: number): [number, number] {
  let lo = Infinity, hi = -Infinity
  const s0 = Math.max(0, Math.round(t0 / tr.sampleDt)), s1 = Math.min(tr.samples - 1, Math.round(t1 / tr.sampleDt))
  for (let s = s0; s <= s1; s++)
    for (let i = 0; i < tr.n; i++) {
      const u = tr.v[s * tr.n + i]
      if (u < lo) lo = u
      if (u > hi) hi = u
    }
  return [lo, hi]
}
