// Matched filtering of one radar pulse, in complex baseband, for the PulseCompression demo.
// Kept free of Vue so a node script can check it against the textbook results.

export const C = 299_792_458
export const F0 = 77e9

export interface Waveform { kind: "rect" | "lfm"; tau: number; bandwidth: number }
export interface Echo { range: number; amplitude: number }
export interface Grid { dt: number; n: number }

export const delayOf = (range: number) => (2 * range) / C
export const rangeOf = (delay: number) => (C * delay) / 2
export const dopplerOf = (speed: number) => (2 * speed * F0) / C

/** Unit-amplitude pulse samples centered on t = 0, as interleaved (re, im). Constant peak
 * power: a longer pulse carries more energy, as with a real transmitter. */
export function pulse(w: Waveform, dt: number): Float64Array {
  const half = Math.floor(w.tau / dt / 2)
  const out = new Float64Array(2 * (2 * half + 1))
  const k = w.kind === "lfm" ? w.bandwidth / w.tau : 0
  for (let m = -half; m <= half; m++) {
    const t = m * dt
    const phase = Math.PI * k * t * t
    out[2 * (m + half)] = Math.cos(phase)
    out[2 * (m + half) + 1] = Math.sin(phase)
  }
  return out
}

/** Received samples: each echo is the pulse delayed to its range and turned by the Doppler
 * shift `fd`, plus `sigma` times the given unit complex noise. */
export function received(w: Waveform, echoes: Echo[], fd: number, grid: Grid, sigma: number,
  unitNoise: Float64Array): Float64Array {
  const s = pulse(w, grid.dt)
  const half = (s.length / 2 - 1) / 2
  const r = new Float64Array(2 * grid.n)
  for (let k = 0; k < grid.n; k++) {
    r[2 * k] = sigma * unitNoise[2 * k]
    r[2 * k + 1] = sigma * unitNoise[2 * k + 1]
  }
  for (const e of echoes) {
    const center = Math.round(delayOf(e.range) / grid.dt)
    for (let m = -half; m <= half; m++) {
      const k = center + m
      if (k < 0 || k >= grid.n) continue
      const re = s[2 * (m + half)], im = s[2 * (m + half) + 1]
      const turn = 2 * Math.PI * fd * k * grid.dt
      const c = Math.cos(turn), sn = Math.sin(turn)
      r[2 * k] += e.amplitude * (re * c - im * sn)
      r[2 * k + 1] += e.amplitude * (re * sn + im * c)
    }
  }
  return r
}

/** |y(Δ)| = |Σ r(t) s*(t − Δ)| for the template centered at every grid sample, divided by
 * `norm`. */
export function matchedFilter(r: Float64Array, w: Waveform, grid: Grid, norm: number): Float64Array {
  const s = pulse(w, grid.dt)
  const half = (s.length / 2 - 1) / 2
  const y = new Float64Array(grid.n)
  for (let k = 0; k < grid.n; k++) {
    let re = 0, im = 0
    const m0 = Math.max(-half, -k), m1 = Math.min(half, grid.n - 1 - k)
    for (let m = m0; m <= m1; m++) {
      const a = r[2 * (k + m)], b = r[2 * (k + m) + 1]
      const c = s[2 * (m + half)], d = -s[2 * (m + half) + 1]
      re += a * c - b * d
      im += a * d + b * c
    }
    y[k] = Math.hypot(re, im) / norm
  }
  return y
}

/** Seeded unit complex Gaussian noise, E|n|² = 1, so the pattern holds while its level moves. */
export function unitNoise(n: number, seed = 12345): Float64Array {
  let s = seed
  const uniform = () => ((s = (s * 1103515245 + 12345) % 2147483648) + 1) / 2147483649
  const out = new Float64Array(2 * n)
  for (let k = 0; k < n; k++) {
    const radius = Math.sqrt(-Math.log(uniform()))
    const angle = 2 * Math.PI * uniform()
    out[2 * k] = radius * Math.cos(angle)
    out[2 * k + 1] = radius * Math.sin(angle)
  }
  return out
}

/** Range resolution: c·τ/2 for a plain pulse, c/(2B) once compressed. */
export const resolution = (w: Waveform) => (w.kind === "lfm" ? C / (2 * w.bandwidth) : (C * w.tau) / 2)

/** The LFM peak's range offset for Doppler shift `fd`: an up-chirp's echo shifted up in
 * frequency matches the template earlier, so an approaching target reads closer. */
export const couplingOffset = (w: Waveform, fd: number) => -(C / 2) * fd * w.tau / w.bandwidth

/** A plain pulse's peak loss in dB for Doppler shift `fd`: |sinc(fd·τ)|. */
export function rectLossDb(w: Waveform, fd: number) {
  const x = fd * w.tau
  const sinc = x === 0 ? 1 : Math.abs(Math.sin(Math.PI * x) / (Math.PI * x))
  return 20 * Math.log10(Math.max(sinc, 1e-6))
}
