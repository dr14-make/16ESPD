// The five cars of the five-cars slide and RoboSense's lidar prices for the lidar-price slide.
// Every count, mount and range is from docs/research_notes/Autonomy/sensor-maps.md; a value that
// note gives no number for is null here, never a guess. Free of Vue so check-sensor-maps.ts can print
// what the slides and their notes quote.

export type Kind = "radar" | "lidar" | "camera" | "ultrasonic" | "other"

export interface Source {
  label: string
  url: string
  /** the number comes from press or a reseller, not the maker */
  secondary?: boolean
}

/** A point on the body: u along the length from the front bumper (0) to the rear (1), v across it
 *  from the left side (−1) to the right (1), beyond ±1 for a part that sticks out (a mirror). */
export type Spot = [u: number, v: number]

/** Where a maker names a mount. A region spreads the group's markers evenly over it. */
export type Mount =
  | { at: Spot[] }
  | { region: "bumpers" | "perimeter" | "dome and perimeter" }
  | { unpublished: true }

export interface Range {
  /** meters */
  m: number
  /** the source says "more than" */
  over?: boolean
  label: string
  source: Source
}

export interface Group {
  kind: Kind
  what: string
  /** null where the count is unpublished */
  count: number | null
  mount: Mount
  optional?: boolean
  range?: Range
  source: Source
}

export interface Car {
  id: string
  name: string
  level: 2 | 3 | 4
  /** body length and width without mirrors, m */
  length: number
  width: number
  size: Source
  groups: Group[]
}

const SKODA_KIT_2019: Source = { label: "Škoda Octavia press kit, Nov 2019", url: "https://cdn.skoda-storyboard.com/2019/11/Press_Kit_SKODA_OCTAVIA.pdf" }
const SKODA_KIT_2020: Source = { label: "Škoda Octavia press kit, Mar 2020", url: "https://www.skoda-storyboard.com/en/press-kits/skoda-octavia-press-kit-2/new-technology-shift-by-wire-full-led-matrix-headlights-as-well-as-numerous-new-safety-assistance-systems/" }
const SKODA_KIT_2024: Source = { label: "Škoda Octavia press kit, May 2024", url: "https://www.skoda-storyboard.com/en/press-kits/skoda-octavia-media-launch-press-kit/safety-new-safety-and-assistance-systems-for-even-more-effective-protection/" }
const SKODA_INFOGRAPHIC: Source = { label: "Škoda hardware infographic, 2023", url: "https://www.skoda-storyboard.com/direct-download/2023/07/02_Active_safety_Hardware_infographic_b6783c76.pdf" }
const TESLA_CAMERAS: Source = { label: "Tesla Model 3 owner's manual, Cameras", url: "https://www.tesla.com/ownersmanual/model3/en_us/GUID-682FF4A7-D083-4C95-925A-5EE3752F4865.html" }
const TESLA_SIZE: Source = { label: "Tesla Model 3 owner's manual, Dimensions", url: "https://www.tesla.com/ownersmanual/model3/en_cn/GUID-56562137-FC31-4110-A13C-9A9FC6657BF0.html" }
const MB_COMPUTERBASE: Source = { label: "ComputerBase, Sep 2020, quoting the Mercedes press kit", url: "https://www.computerbase.de/2020-09/neue-s-klasse-223-vorstellung/", secondary: true }
const MB_DRIVE_PILOT: Source = { label: "Mercedes DRIVE PILOT page", url: "https://group.mercedes-benz.com/innovation/product-innovation/autonomous-driving/drive-pilot.html" }
const MB_VSSA: Source = { label: "Mercedes DRIVE PILOT VSSA, Mar 2023", url: "https://group.mercedes-benz.com/dokumente/innovation/sonstiges/2023-03-06-vssa-mercedes-benz-drive-pilot.pdf" }
const VALEO: Source = { label: "Valeo, 22 Mar 2022", url: "https://www.valeo.com/en/valeos-lidar-technology-the-key-to-conditionally-automated-driving-part-of-the-mercedes-benz-drive-pilot-sae-level-3-system/" }
const MB_SIZE: Source = { label: "Wikipedia, Mercedes-Benz S-Class (W223)", url: "https://en.wikipedia.org/wiki/Mercedes-Benz_S-Class_(W223)", secondary: true }
const WAYMO_2020: Source = { label: "Waymo blog, 4 Mar 2020", url: "https://waymo.com/blog/2020/03/introducing-5th-generation-waymo-driver/" }
const WAYMO_TECH: Source = { label: "waymo.com/tech", url: "https://waymo.com/tech/" }
const WAYMO_RADARS: Source = { label: "9to5Google, Aug 2024", url: "https://9to5google.com/2024/08/19/waymo-6th-generation-hardware/", secondary: true }
const IPACE_SIZE: Source = { label: "CarExpert, Jaguar I-PACE 2020 dimensions", url: "https://www.carexpert.com.au/jaguar/i-pace/2020/dimensions", secondary: true }
const LI_RELEASE: Source = { label: "Li Auto L9 release, 21 Jun 2022", url: "https://www.globenewswire.com/news-release/2022/06/21/2466277/0/en/Li-Auto-Inc-Unveils-Li-L9-Its-Flagship-Smart-SUV.html" }
const HESAI_L9: Source = { label: "Hesai, 6 Apr 2022, and the 2022 Li Auto release", url: "https://www.hesaitech.com/?p=645" }

const FRONT: Spot = [0, 0]
const REAR: Spot = [1, 0]
const WINDSHIELD: Spot = [0.34, 0]
const MIRRORS: Spot[] = [[0.32, -1.18], [0.32, 1.18]]

export const CARS: Car[] = [
  {
    id: "octavia", name: "Škoda Octavia", level: 2, length: 4.689, width: 1.829, size: SKODA_KIT_2019,
    groups: [
      { kind: "radar", what: "front radar", count: 1, mount: { at: [FRONT] }, source: SKODA_INFOGRAPHIC },
      { kind: "camera", what: "windshield camera", count: 1, mount: { at: [WINDSHIELD] }, source: SKODA_KIT_2020 },
      {
        kind: "radar", what: "rear corner radars (Side Assist)", count: null, mount: { at: [[0.97, -0.8], [0.97, 0.8]] },
        range: { m: 70, label: "rear radar, Side Assist", source: SKODA_KIT_2020 }, source: SKODA_KIT_2020,
      },
      { kind: "camera", what: "Area View cameras", count: 4, optional: true, mount: { at: [FRONT, REAR, ...MIRRORS] }, source: SKODA_KIT_2020 },
      { kind: "camera", what: "rear-view camera", count: 1, mount: { at: [REAR] }, source: SKODA_KIT_2024 },
      { kind: "ultrasonic", what: "park distance sensors", count: null, mount: { at: [FRONT, REAR] }, source: SKODA_INFOGRAPHIC },
    ],
  },
  {
    id: "tesla", name: "Tesla Model 3 HW4", level: 2, length: 4.720, width: 1.848, size: TESLA_SIZE,
    groups: [
      { kind: "camera", what: "forward windshield cameras", count: 2, mount: { at: [[0.34, -0.06], [0.34, 0.06]] }, source: TESLA_CAMERAS },
      { kind: "camera", what: "front bumper camera", count: 1, optional: true, mount: { at: [FRONT] }, source: TESLA_CAMERAS },
      { kind: "camera", what: "B-pillar cameras", count: 2, mount: { at: [[0.5, -1], [0.5, 1]] }, source: TESLA_CAMERAS },
      { kind: "camera", what: "fender cameras", count: 2, mount: { at: [[0.2, -1], [0.2, 1]] }, source: TESLA_CAMERAS },
      { kind: "camera", what: "rear camera", count: 1, mount: { at: [REAR] }, source: TESLA_CAMERAS },
    ],
  },
  {
    id: "mercedes", name: "Mercedes S-Class DRIVE PILOT", level: 3, length: 5.179, width: 1.921, size: MB_SIZE,
    groups: [
      { kind: "radar", what: "long-range radar", count: 1, mount: { at: [FRONT] }, source: MB_COMPUTERBASE },
      { kind: "radar", what: "front corner radars", count: 2, mount: { at: [[0.04, -0.8], [0.04, 0.8]] }, source: MB_COMPUTERBASE },
      { kind: "radar", what: "rear corner radars", count: 2, mount: { at: [[0.96, -0.8], [0.96, 0.8]] }, source: MB_COMPUTERBASE },
      { kind: "camera", what: "stereo camera", count: 1, mount: { at: [WINDSHIELD] }, source: MB_COMPUTERBASE },
      { kind: "camera", what: "360° cameras", count: 4, mount: { at: [FRONT, REAR, ...MIRRORS] }, source: MB_COMPUTERBASE },
      { kind: "ultrasonic", what: "ultrasonic sensors", count: 12, mount: { region: "bumpers" }, source: MB_COMPUTERBASE },
      { kind: "lidar", what: "Valeo SCALA 2 lidar", count: 1, mount: { at: [[0.01, 0]] }, source: VALEO },
      { kind: "camera", what: "rear-window camera", count: 1, mount: { at: [[0.8, 0]] }, source: MB_DRIVE_PILOT },
      { kind: "camera", what: "mirror cameras for lane markings", count: null, mount: { at: MIRRORS }, source: MB_DRIVE_PILOT },
      { kind: "other", what: "microphones", count: null, mount: { unpublished: true }, source: MB_VSSA },
      { kind: "other", what: "road-wetness sensor", count: 1, mount: { at: [[0.18, -0.95]] }, source: MB_DRIVE_PILOT },
      { kind: "other", what: "GNSS antenna", count: 1, mount: { at: [[0.6, 0]] }, source: MB_VSSA },
    ],
  },
  {
    id: "waymo", name: "Waymo 5th gen (I-PACE)", level: 4, length: 4.682, width: 1.895, size: IPACE_SIZE,
    groups: [
      {
        kind: "lidar", what: "360° roof lidar", count: 1, mount: { at: [[0.45, 0]] },
        range: { m: 300, over: true, label: "roof lidar, 360°", source: WAYMO_2020 }, source: WAYMO_2020,
      },
      { kind: "lidar", what: "perimeter lidars", count: 4, mount: { region: "perimeter" }, source: WAYMO_2020 },
      {
        kind: "camera", what: "cameras", count: 29, mount: { region: "dome and perimeter" },
        range: { m: 500, over: true, label: "long-range cameras", source: WAYMO_2020 }, source: WAYMO_TECH,
      },
      { kind: "radar", what: "imaging radars", count: 6, mount: { region: "perimeter" }, source: WAYMO_RADARS },
    ],
  },
  {
    id: "li", name: "Li Auto L9", level: 2, length: 5.218, width: 1.998, size: LI_RELEASE,
    groups: [
      {
        kind: "lidar", what: "Hesai AT128 roof lidar", count: 1, mount: { at: [[0.36, 0]] },
        range: { m: 200, label: "roof lidar, 10 % target", source: HESAI_L9 }, source: HESAI_L9,
      },
      { kind: "camera", what: "8 MP cameras", count: 6, mount: { unpublished: true }, source: LI_RELEASE },
      { kind: "camera", what: "2 MP surround cameras", count: 5, mount: { unpublished: true }, source: LI_RELEASE },
      { kind: "radar", what: "front radar", count: 1, mount: { at: [FRONT] }, source: LI_RELEASE },
      { kind: "ultrasonic", what: "ultrasonic sensors", count: 12, mount: { region: "bumpers" }, source: LI_RELEASE },
    ],
  },
]

export interface Tally {
  /** units with a published count, standard fit */
  known: number
  optional: number
  /** some group of this kind has no published count */
  unknown: boolean
  /** some count of this kind is from press, not the maker */
  secondary: boolean
}

export function tally(car: Car, kind: Kind): Tally {
  const t: Tally = { known: 0, optional: 0, unknown: false, secondary: false }
  for (const g of car.groups.filter((g) => g.kind === kind)) {
    if (g.count === null) t.unknown = true
    else if (g.optional) t.optional += g.count
    else t.known += g.count
    if (g.source.secondary && g.count !== null) t.secondary = true
  }
  return t
}

/** "6", "1 + ?", "7 (+1 opt.)", "6*"; null when the car has none of this kind. */
export function tallyText(car: Car, kind: Kind): string | null {
  const t = tally(car, kind)
  if (t.known === 0 && t.optional === 0 && !t.unknown) return null
  let s = t.known === 0 && t.unknown ? "?" : `${t.known}${t.secondary ? "*" : ""}${t.unknown ? " + ?" : ""}`
  if (t.optional > 0) s += ` (+${t.optional} opt.)`
  return s
}

export interface Marker {
  kind: Kind
  what: string
  /** meters: x across from the center line (right positive), y back from the front bumper */
  x: number
  y: number
  optional: boolean
  countUnknown: boolean
  source: Source
}

const DOME_RADIUS = 0.35
/** markers closer than this, m, are pushed apart */
const MIN_GAP = 0.2

/** n points spread evenly along a closed path given as a polyline, starting `phase` of a step in. */
function spread(path: [number, number][], n: number, phase: number): [number, number][] {
  const seg = path.map((p, k) => {
    const q = path[(k + 1) % path.length]
    return Math.hypot(q[0] - p[0], q[1] - p[1])
  })
  const total = seg.reduce((a, b) => a + b, 0)
  const out: [number, number][] = []
  for (let i = 0; i < n; i++) {
    let d = ((i + phase) / n) * total
    let k = 0
    while (d > seg[k]) d -= seg[k++]
    const p = path[k], q = path[(k + 1) % path.length]
    out.push([p[0] + ((q[0] - p[0]) * d) / seg[k], p[1] + ((q[1] - p[1]) * d) / seg[k]])
  }
  return out
}

function outline(car: Car): [number, number][] {
  const hw = car.width / 2, L = car.length
  return [[0, 0], [hw, 0], [hw, L], [-hw, L], [-hw, 0]]
}

function dome(car: Car, n = 24): [number, number][] {
  const cy = 0.45 * car.length
  return Array.from({ length: n }, (_, k) => {
    const a = (2 * Math.PI * k) / n
    return [DOME_RADIUS * Math.sin(a), cy - DOME_RADIUS * Math.cos(a)] as [number, number]
  })
}

/** Phase of each kind along a shared region, so radars and lidars on one perimeter do not stack. */
const PHASE: Record<Kind, number> = { camera: 0.5, radar: 0.25, lidar: 0, ultrasonic: 0.5, other: 0 }

/** Where each placed sensor sits on the car, m. Groups with an unpublished mount are left out. */
export function markers(car: Car): Marker[] {
  const out: Marker[] = []
  for (const g of car.groups) {
    let pts: [number, number][] = []
    const m = g.mount
    if ("at" in m) {
      pts = m.at.map(([u, v]) => [(v * car.width) / 2, u * car.length])
    } else if ("region" in m && g.count !== null) {
      if (m.region === "bumpers") {
        const half = g.count / 2
        const row = (y: number, n: number) => Array.from({ length: n }, (_, k) =>
          [(-0.75 + (1.5 * k) / Math.max(n - 1, 1)) * (car.width / 2), y] as [number, number])
        pts = [...row(0, Math.ceil(half)), ...row(car.length, Math.floor(half))]
      } else if (m.region === "perimeter") {
        pts = spread(outline(car), g.count, PHASE[g.kind])
      } else {
        // split in proportion to the two paths' lengths, so the spacing is even over both
        const ring = 2 * Math.PI * DOME_RADIUS, rim = 2 * (car.length + car.width)
        const onDome = Math.round((g.count * ring) / (ring + rim))
        pts = [...spread(dome(car), onDome, PHASE[g.kind]), ...spread(outline(car), g.count - onDome, PHASE[g.kind])]
      }
    }
    for (const [x, y] of pts) {
      out.push({ kind: g.kind, what: g.what, x, y, optional: !!g.optional, countUnknown: g.count === null, source: g.source })
    }
  }
  return separate(out)
}

/** Markers that share a mount are set side by side, across the car. */
function separate(ms: Marker[]): Marker[] {
  for (let pass = 0; pass < 20; pass++) {
    let moved = false
    for (let i = 0; i < ms.length; i++) {
      for (let j = i + 1; j < ms.length; j++) {
        const dx = ms[j].x - ms[i].x, dy = ms[j].y - ms[i].y
        const d = Math.hypot(dx, dy)
        if (d >= MIN_GAP) continue
        const push = (MIN_GAP - d) / 2 + 1e-3
        const [ux, uy] = d < 1e-6 ? [1, 0] : [dx / d, dy / d]
        ms[i].x -= ux * push; ms[i].y -= uy * push
        ms[j].x += ux * push; ms[j].y += uy * push
        moved = true
      }
    }
    if (!moved) break
  }
  return ms
}

/** Groups the map cannot place because their mounts are unpublished. */
export function unplaced(car: Car): Group[] {
  return car.groups.filter((g) => "unpublished" in g.mount)
}

export const ranges = (car: Car): Range[] => car.groups.flatMap((g) => (g.range ? [g.range] : []))

export interface PricePoint {
  /** decimal year at the middle of the period */
  t: number
  period: string
  /** RMB per unit */
  rmb: number
  quarter?: boolean
  source: Source
}

const ROBOSENSE_2023: Source = { label: "RoboSense 2023 annual report (HKEX)", url: "https://www1.hkexnews.hk/listedco/listconews/sehk/2024/0426/2024042600628.pdf" }
const ROBOSENSE_2025: Source = { label: "RoboSense FY2025 results (HKEX, 25 Mar 2026)", url: "https://www1.hkexnews.hk/listedco/listconews/sehk/2026/0325/2026032501102.pdf" }

/** RoboSense's average unit price for ADAS lidar, from its filings. */
export const PRICES: PricePoint[] = [
  { t: 2022.5, period: "2022", rmb: 4300, source: ROBOSENSE_2023 },
  { t: 2023.5, period: "2023", rmb: 3200, source: ROBOSENSE_2023 },
  { t: 2024.5, period: "2024", rmb: 2600, source: ROBOSENSE_2025 },
  { t: 2025.5, period: "2025", rmb: 1800, source: ROBOSENSE_2025 },
  { t: 2025.875, period: "Q4 2025", rmb: 1500, quarter: true, source: ROBOSENSE_2025 },
]
