// A typical radar, lidar and camera, and how far each still sees in rain, fog, night and glare,
// for the weather-demo slide. Every number is from docs/lecture-09-real-systems-research.md, Part 3:
// the clear ranges from A1, the factors from A4, the range laws from A2. Free of Vue so
// check-weather.ts can print the numbers the speaker notes quote.

export type SensorId = "radar" | "lidar" | "camera"

export interface Sensor {
  id: SensorId
  label: string
  /** clear-weather reach, m (A1) */
  clear: number
  /** what the clear reach assumes */
  note: string
}

/** 905 and 1550 nm share one lidar: A4 gives both the same factor in every condition. */
export const SENSORS: Sensor[] = [
  { id: "radar", label: "radar", clear: 200, note: "77 GHz, car-sized target" },
  { id: "lidar", label: "lidar", clear: 200, note: "dark target, 10 % reflectivity" },
  { id: "camera", label: "camera", clear: 150, note: "vehicle detection" },
]

export interface Cell {
  /** fraction of the clear reach */
  factor: number
  /** true where A4 marks the factor an estimate rather than a model or a measurement */
  estimate: boolean
}

export interface Condition {
  id: string
  label: string
  /** the slider's tick */
  short: string
  /** A4's basis column, shortened for the slide */
  basis: string
  cells: Record<SensorId, Cell>
}

const c = (factor: number, estimate = false): Cell => ({ factor, estimate })

/** A4's rows, in the order the slider steps through them. */
export const CONDITIONS: Condition[] = [
  {
    id: "clear", short: "clear", label: "clear day", basis: "datasheet ranges",
    cells: { radar: c(1), lidar: c(1), camera: c(1) },
  },
  {
    id: "rain", short: "heavy rain", label: "heavy rain, 10 mm/h", basis: "radar ITU-R P.838, lidar P.1814 models; camera estimate",
    cells: { radar: c(0.9), lidar: c(0.8), camera: c(0.8, true) },
  },
  {
    id: "cloudburst", short: "cloudburst", label: "cloudburst, 50 mm/h", basis: "radar P.838, lidar P.1814 (attenuation only); camera estimate",
    cells: { radar: c(0.7), lidar: c(0.6), camera: c(0.5, true) },
  },
  {
    id: "lightFog", short: "light fog", label: "light fog, 500 m visibility", basis: "radar P.840; lidar fog model; camera estimate",
    cells: { radar: c(1), lidar: c(0.5), camera: c(0.8, true) },
  },
  {
    id: "denseFog", short: "dense fog", label: "dense fog, 50 m visibility", basis: "radar Bijelic 2020, P.840; lidar model, chamber < 25 m; camera ≈ visibility",
    cells: { radar: c(1), lidar: c(0.15), camera: c(0.3, true) },
  },
  {
    id: "night", short: "night", label: "night, low beam", basis: "camera IIHS headlight reach, Euro NCAP 2026; lidar and radar bring their own light",
    cells: { radar: c(1), lidar: c(1), camera: c(0.5) },
  },
  {
    id: "glare", short: "low sun", label: "low sun ahead", basis: "all estimates: no published range factor",
    cells: { radar: c(1, true), lidar: c(0.9, true), camera: c(0.3, true) },
  },
]

export function reach(sensor: Sensor, condition: Condition): number {
  return sensor.clear * condition.cells[sensor.id].factor
}

// The range laws of A2, which the factors round. Each solves for the range at which the received
// power falls back to the clear-weather threshold at range r0, with α the one-way extinction in 1/m:
// lidar on an extended target P ∝ e^(−2αR)/R², radar P ∝ e^(−2αR)/R⁴.

/** dB per unit of natural-log power ratio, 10·log10(e) */
const DB_PER_NEPER = 10 / Math.LN10

/** One-way power extinction, 1/m, from a specific attenuation in dB/km. */
export const extinction = (dbPerKm: number) => dbPerKm / 1000 / DB_PER_NEPER

/** Fog: α = 3/V from the definition of visibility (P.1814 §4.1.2.1). */
export const fogExtinction = (visibility: number) => 3 / visibility

/** Rain in the near IR, wavelength-blind (P.1814 Table 4), dB/km at rate mm/h. */
export const rainNearIr = (rate: number) => 1.2924 * rate ** 0.6436

/** Rain at 77 GHz, horizontal polarization (P.838-3 Table 5), dB/km at rate mm/h. */
export const rain77GHz = (rate: number) => 1.132 * rate ** 0.7177

/** Range where e^(−2αR)/R^n equals 1/r0^n, by bisection. */
export function rangeLaw(r0: number, alpha: number, n: 2 | 4): number {
  let lo = 0, hi = r0
  for (let k = 0; k < 60; k++) {
    const mid = (lo + hi) / 2
    if (2 * alpha * mid + n * Math.log(mid) < n * Math.log(r0)) lo = mid
    else hi = mid
  }
  return lo
}
