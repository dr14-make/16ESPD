<script setup lang="ts">
// The five cars top-down at one scale, front up, with every placed sensor at its mount; below each,
// the ranges its maker publishes on one 0–500 m scale shared by all five.
import { CARS, type Car, type Group, type Kind, type Marker, markers, tallyText, unplaced } from "../lib/sensor-maps"

const W = 1180
const GUTTER = 28
const COL = (W - GUTTER) / CARS.length
/** px per meter on the cars */
const S = 54
const CAR_TOP = 60
/** below the longest car, the Li L9 at 5.218 m */
const CAR_BOTTOM = CAR_TOP + 5.25 * S
const LINES = [CAR_BOTTOM + 22, CAR_BOTTOM + 39, CAR_BOTTOM + 56]
const ROW = [CAR_BOTTOM + 82, CAR_BOTTOM + 108]
const AXIS = CAR_BOTTOM + 134
const H = AXIS + 22
const PAD = 14
const R_MAX = 550
const RX = (COL - 2 * PAD) / R_MAX

const COLOR: Record<Kind, string> = {
  radar: "#0072B2", lidar: "#009E73", camera: "#E69F00", ultrasonic: "#7b8794", other: "#3b4652",
}
const INK = "#16202c", GRAY = "#555555"
const BODY = "#e9edf1", GLASS = "#cfd8e0", EDGE = "#9aa6b2"

const left = (k: number) => GUTTER + k * COL
const center = (k: number) => left(k) + COL / 2

function body(car: Car, k: number) {
  const w = car.width * S, h = car.length * S, x = center(k) - w / 2
  const mirror = 0.13 * S
  return {
    shell: { x, y: CAR_TOP, width: w, height: h, rx: 0.35 * S },
    glass: { x: x + 0.1 * w, y: CAR_TOP + 0.3 * h, width: 0.8 * w, height: 0.52 * h, rx: 0.15 * S },
    mirrors: [x - mirror, x + w].map((mx) => ({ x: mx, y: CAR_TOP + 0.3 * h, width: mirror, height: 0.05 * h, rx: 2 })),
  }
}

function shape(m: Marker, x: number, y: number): string {
  switch (m.kind) {
    case "radar": return `M${x - 4.5},${y - 4.5}h9v9h-9z`
    case "lidar": return `M${x},${y - 6.5}l6.5,6.5l-6.5,6.5l-6.5,-6.5z`
    case "other": return `M${x},${y - 5.5}l5.5,9.5h-11z`
    default: {
      const r = m.kind === "ultrasonic" ? 3.2 : 5
      return `M${x - r},${y}a${r},${r} 0 1,0 ${2 * r},0a${r},${r} 0 1,0 ${-2 * r},0`
    }
  }
}

const tallyLine = (car: Car, kinds: Kind[]) =>
  kinds.flatMap((kind) => { const t = tallyText(car, kind); return t ? [`${kind} ${t}`] : [] }).join(" · ")

function unplacedLine(car: Car): string {
  const gs = unplaced(car)
  if (gs.length === 0) return ""
  const cams = gs.filter((g) => g.kind === "camera").reduce((n, g) => n + (g.count ?? 0), 0)
  const parts = [...(cams > 0 ? [`${cams} cameras`] : []), ...gs.filter((g) => g.kind !== "camera").map((g) => g.what)]
  return `${parts.join(", ")}: mounts unpublished`
}

const ranged = (car: Car) => car.groups.filter((g): g is Group & { range: NonNullable<Group["range"]> } => !!g.range)
const rangeText = (g: Group) => `${g.range!.label} ${g.range!.over ? "> " : ""}${g.range!.m} m`

const maps = CARS.map((car, k) => ({
  car, k,
  body: body(car, k),
  markers: markers(car).map((m) => ({ m, x: center(k) + m.x * S, y: CAR_TOP + m.y * S })),
  lines: [tallyLine(car, ["radar", "lidar"]) || "no radar, no lidar", tallyLine(car, ["camera", "ultrasonic"])],
  unplaced: unplacedLine(car),
  ranges: ranged(car),
}))

const rangeSources = [...new Set(CARS.flatMap((c) => ranged(c).map((g) => g.range.source.label)))]
const sizeSecondary = CARS.filter((c) => c.size.secondary).map((c) => c.name.split(" ")[0])

const ariaLabel = `Top views of five cars at one scale. ${CARS.map((car) =>
  `${car.name}, Level ${car.level}: ${["radar", "lidar", "camera", "ultrasonic"].map((k) => `${k} ${tallyText(car, k as Kind) ?? "0"}`).join(", ")}; ${
    ranged(car).map(rangeText).join(", ") || "no published range"}.`).join(" ")}`
</script>

<template>
  <div class="sensor-maps">
    <svg :viewBox="`0 0 ${W} ${H}`" :style="{ width: `${W}px`, maxWidth: '100%' }" role="img" :aria-label="ariaLabel">
      <rect :width="W" :height="H" rx="4" fill="#fff" />
      <g style="font-size: 12px" :stroke="GRAY" :fill="GRAY" text-anchor="middle">
        <line :x1="12" :x2="12" :y1="CAR_TOP" :y2="CAR_TOP + 5 * S" stroke-width="1.5" />
        <line v-for="i in 6" :key="i" :x1="8" :x2="16" :y1="CAR_TOP + (i - 1) * S" :y2="CAR_TOP + (i - 1) * S" />
        <text :x="12" :y="CAR_TOP + 5 * S + 16" stroke="none">5 m</text>
      </g>

      <g v-for="map in maps" :key="map.car.id">
        <text style="font-size: 15px; font-weight: bold" :x="center(map.k)" y="18" text-anchor="middle" :fill="INK">{{ map.car.name }}</text>
        <text style="font-size: 13px" :x="center(map.k)" y="36" text-anchor="middle" :fill="GRAY">SAE Level {{ map.car.level }}</text>

        <rect v-for="(r, i) in map.body.mirrors" :key="i" v-bind="r" :fill="BODY" :stroke="EDGE" />
        <rect v-bind="map.body.shell" :fill="BODY" :stroke="EDGE" stroke-width="1.5" />
        <rect v-bind="map.body.glass" :fill="GLASS" />

        <g v-for="(p, i) in map.markers" :key="i">
          <path :d="shape(p.m, p.x, p.y)" :fill="p.m.optional ? '#fff' : COLOR[p.m.kind]"
            :stroke="p.m.optional ? COLOR[p.m.kind] : '#fff'" :stroke-width="p.m.optional ? 2 : 1.5">
            <title>{{ p.m.what }}{{ p.m.optional ? " (option)" : "" }}{{ p.m.countUnknown ? ", count unpublished" : "" }} · {{ p.m.source.label }}</title>
          </path>
          <text style="font-size: 12px; font-weight: bold" v-if="p.m.countUnknown" :x="p.x" :y="p.y - 9" text-anchor="middle" :fill="INK">?</text>
        </g>

        <text style="font-size: 13px" :x="center(map.k)" :y="LINES[0]" text-anchor="middle" :fill="INK">{{ map.lines[0] }}</text>
        <text style="font-size: 13px" :x="center(map.k)" :y="LINES[1]" text-anchor="middle" :fill="INK">{{ map.lines[1] }}</text>
        <text style="font-size: 12px" :x="center(map.k)" :y="LINES[2]" text-anchor="middle" :fill="GRAY">{{ map.unplaced }}</text>

        <template v-for="(g, i) in map.ranges" :key="i">
          <text style="font-size: 12px" :x="left(map.k) + PAD" :y="ROW[i]" :fill="INK">{{ rangeText(g) }}</text>
          <rect :x="left(map.k) + PAD" :y="ROW[i] + 9" :width="g.range.m * RX" height="7" rx="2" :fill="COLOR[g.kind]" />
          <path v-if="g.range.over" :d="`M${left(map.k) + PAD + g.range.m * RX},${ROW[i] + 6}l9,6.5l-9,6.5z`" :fill="COLOR[g.kind]" />
        </template>
        <text style="font-size: 12px; font-style: italic" v-if="map.ranges.length === 0" :x="left(map.k) + PAD" :y="ROW[0]" :fill="GRAY">no range published</text>

        <g style="font-size: 11px" :stroke="GRAY" :fill="GRAY" text-anchor="middle">
          <line :x1="left(map.k) + PAD" :x2="left(map.k) + PAD + R_MAX * RX" :y1="AXIS" :y2="AXIS" />
          <template v-for="m in [0, 250, 500]" :key="m">
            <line :x1="left(map.k) + PAD + m * RX" :x2="left(map.k) + PAD + m * RX" :y1="AXIS - 3" :y2="AXIS + 3" />
            <text :x="left(map.k) + PAD + m * RX" :y="AXIS + 16" stroke="none">{{ m === 500 ? "500 m" : m }}</text>
          </template>
        </g>
      </g>
    </svg>

    <div class="sensor-legend">
      <span><svg viewBox="0 0 14 14"><path d="M2.5,2.5h9v9h-9z" :fill="COLOR.radar" /></svg>radar</span>
      <span><svg viewBox="0 0 14 14"><path d="M7,0.5l6.5,6.5l-6.5,6.5l-6.5,-6.5z" :fill="COLOR.lidar" /></svg>lidar</span>
      <span><svg viewBox="0 0 14 14"><circle cx="7" cy="7" r="5" :fill="COLOR.camera" /></svg>camera</span>
      <span><svg viewBox="0 0 14 14"><circle cx="7" cy="7" r="3.2" :fill="COLOR.ultrasonic" /></svg>ultrasonic</span>
      <span><svg viewBox="0 0 14 14"><path d="M7,1.5l5.5,9.5h-11z" :fill="COLOR.other" /></svg>wetness sensor, GNSS</span>
      <span><svg viewBox="0 0 14 14"><circle cx="7" cy="7" r="4.5" fill="#fff" :stroke="INK" stroke-width="2" /></svg>option</span>
      <span><b>?</b> count unpublished</span>
      <span><b>*</b> count from press, not the maker</span>
      <span>bars: published range, 0–500 m for all five</span>
    </div>
    <div class="caption">
      Bodies to scale<template v-if="sizeSecondary.length"> ({{ sizeSecondary.join(", ") }} sizes from secondary listings)</template>.
      Each marker sits at the mount its maker names, spread evenly where only a region is named.
      Ranges: {{ rangeSources.join(" · ") }}.
    </div>
  </div>
</template>

<style>
.sensor-maps { display: flex; flex-direction: column; align-items: center; gap: 0.3rem; }
.sensor-legend { display: flex; flex-wrap: wrap; gap: 0.2rem 1rem; justify-content: center; font-size: 0.85rem; }
.sensor-legend span { display: inline-flex; align-items: center; gap: 0.25rem; }
.sensor-legend svg { width: 0.9rem; height: 0.9rem; }
.sensor-maps .caption { max-width: 72rem; }
</style>
