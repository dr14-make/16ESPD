<script setup lang="ts">
// The car in one picture: the modular stack students built, each block tagged with its lecture.
// endToEnd adds the one-network stack underneath, on the same sense → decide → act columns.
import { computed } from "vue"
import { byLecture, LECTURES, piece } from "../lib/car-picture"

const props = withDefaults(defineProps<{ endToEnd?: boolean }>(), { endToEnd: false })

const W = 1200
const INK = "#16202c", GRAY = "#555555", RULE = "#c9d0d7", GROUND = "#f1f4f7"

const COL = {
  sense: { x: 16, w: 260 },
  decide: { x: 372, w: 360 },
  act: { x: 824, w: 360 },
}
const BUS_Y = 372
const E2E_Y = 470
const H = computed(() => (props.endToEnd ? 548 : 412))

interface Box { id: string; x: number; y: number; w: number; h: number }
const at = (id: string, col: keyof typeof COL, y: number, h: number): Box => ({ id, x: COL[col].x, y, w: COL[col].w, h })

const sense = at("sense", "sense", 48, 148)
const plan = at("plan", "decide", 48, 64)
const adas = at("adas", "decide", 132, 64)
const cruise = at("cruise", "decide", 244, 64)
const steering = at("steering", "act", 48, 64)
const brakes = at("brakes", "act", 132, 64)
const hybrid = at("hybrid", "act", 216, 128)
const engine: Box = { id: "engine", x: hybrid.x + 12, y: hybrid.y + 36, w: 162, h: 80 }
const edrive: Box = { id: "edrive", x: hybrid.x + hybrid.w - 174, y: hybrid.y + 36, w: 162, h: 80 }
const blocks = [sense, plan, adas, cruise, steering, brakes, engine, edrive]

const right = (b: Box) => b.x + b.w
const bottom = (b: Box) => b.y + b.h

interface Arrow { d: string; head: string; label?: string; lx?: number; ly?: number }
// Draws a polyline through pts with a filled head pointing along its last segment.
const arrow = (pts: [number, number][], label?: string, at?: [number, number]): Arrow => {
  const [x1, y1] = pts[pts.length - 2], [x2, y2] = pts[pts.length - 1]
  const a = Math.atan2(y2 - y1, x2 - x1), L = 9, S = 4.5
  const bx = x2 - L * Math.cos(a), by = y2 - L * Math.sin(a)
  const head = `${x2},${y2} ${bx - S * Math.sin(a)},${by + S * Math.cos(a)} ${bx + S * Math.sin(a)},${by - S * Math.cos(a)}`
  const body = [...pts.slice(0, -1), [bx, by]]
  return { d: body.map(([x, y], k) => `${k ? "L" : "M"}${x},${y}`).join(""), head, label, lx: at?.[0] ?? (x1 + x2) / 2, ly: at?.[1] ?? y2 - 7 }
}

const arrows: Arrow[] = [
  arrow([[right(sense), plan.y + 32], [plan.x, plan.y + 32]], "variance"),
  arrow([[right(sense), adas.y + 32], [adas.x, adas.y + 32]], "gap, speed"),
  arrow([[plan.x + plan.w / 2, bottom(plan)], [adas.x + adas.w / 2, adas.y]]),
  arrow([[adas.x + adas.w / 2, bottom(adas)], [cruise.x + cruise.w / 2, cruise.y]]),
  arrow([[right(adas), adas.y + 20], [right(adas) + 46, adas.y + 20], [right(adas) + 46, steering.y + 32], [steering.x, steering.y + 32]],
    "angle", [right(adas) + 69, steering.y + 25]),
  arrow([[right(adas), adas.y + 44], [brakes.x, brakes.y + 44]], "braking"),
  arrow([[right(cruise), cruise.y + 32], [hybrid.x, cruise.y + 32]], "torque"),
]

const e2e = [
  { x: COL.sense.x, w: COL.sense.w, label: "cameras", detail: "images, nothing else", dark: false },
  { x: COL.decide.x, w: COL.decide.w, label: "one network", detail: "learned from millions of human drives", dark: true },
  { x: COL.act.x, w: COL.act.w, label: "steering and pedals", detail: "the same actuators", dark: false },
]
const e2eArrows = [
  arrow([[COL.sense.x + COL.sense.w, E2E_Y + 32], [COL.decide.x, E2E_Y + 32]]),
  arrow([[COL.decide.x + COL.decide.w, E2E_Y + 32], [COL.act.x, E2E_Y + 32]]),
]

const tagged = byLecture()
const ariaLabel = computed(() =>
  `The car in one picture, sense to decide to act: ${tagged.map((p) => `${p.label}, Lecture ${p.lecture}`).join("; ")}` +
  (props.endToEnd ? ". Below it, the end-to-end stack: cameras, one network, steering and pedals." : ""))
const tip = (id: string) => {
  const p = piece(id)
  return p.lecture === null ? `${p.label}: ${p.detail}` : `Lecture ${p.lecture}, ${LECTURES[p.lecture]}: ${p.label}`
}
const busStubs = [sense.x + sense.w / 2, cruise.x + cruise.w / 2, hybrid.x + hybrid.w / 2]
const busFrom = [bottom(sense), bottom(cruise), bottom(hybrid)]
</script>

<template>
  <svg :viewBox="`0 0 ${W} ${H}`" class="car-picture" role="img" :aria-label="ariaLabel">
    <rect :width="W" :height="H" rx="4" fill="#fff" />

    <g style="font-size: 14px; letter-spacing: 0.08em; font-weight: 600" :fill="GRAY" text-anchor="middle">
      <text :x="COL.sense.x + COL.sense.w / 2" y="28">SENSE</text>
      <text :x="COL.decide.x + COL.decide.w / 2" y="28">DECIDE</text>
      <text :x="COL.act.x + COL.act.w / 2" y="28">ACT</text>
    </g>

    <!-- CAN bus under the control units -->
    <g :stroke="GRAY">
      <line v-for="(x, k) in busStubs" :key="x" :x1="x" :x2="x" :y1="busFrom[k]" :y2="BUS_Y" stroke-width="1.5" />
      <line :x1="COL.sense.x" :x2="W - 16" :y1="BUS_Y" :y2="BUS_Y" stroke-width="5" stroke-linecap="round" />
    </g>
    <g>
      <title>{{ tip("can") }}</title>
      <text :x="COL.sense.x" :y="BUS_Y + 26" style="font-size: 17px; font-weight: 600" :fill="INK">{{ piece("can").label }}</text>
      <rect :x="COL.sense.x + 84" :y="BUS_Y + 11" width="32" height="20" rx="10" :fill="INK" />
      <text :x="COL.sense.x + 100" :y="BUS_Y + 25" text-anchor="middle" style="font-size: 12px; font-weight: 700" fill="#fff">L{{ piece("can").lecture }}</text>
      <text :x="COL.sense.x + 128" :y="BUS_Y + 26" style="font-size: 13px" :fill="GRAY">{{ piece("can").detail }}</text>
    </g>

    <!-- the hybrid holds the engine and the electric drive -->
    <g>
      <title>{{ tip("hybrid") }}</title>
      <rect :x="hybrid.x" :y="hybrid.y" :width="hybrid.w" :height="hybrid.h" rx="8" :fill="GROUND" :stroke="RULE" stroke-width="1.5" />
      <text :x="hybrid.x + 12" :y="hybrid.y + 24" style="font-size: 17px; font-weight: 600" :fill="INK">{{ piece("hybrid").label }}</text>
      <text :x="hybrid.x + 80" :y="hybrid.y + 24" style="font-size: 13px" :fill="GRAY">{{ piece("hybrid").detail }}</text>
      <rect :x="right(hybrid) - 40" :y="hybrid.y + 8" width="32" height="20" rx="10" :fill="INK" />
      <text :x="right(hybrid) - 24" :y="hybrid.y + 22" text-anchor="middle" style="font-size: 12px; font-weight: 700" fill="#fff">L{{ piece("hybrid").lecture }}</text>
    </g>

    <g v-for="b in blocks" :key="b.id">
      <title>{{ tip(b.id) }}</title>
      <rect :x="b.x" :y="b.y" :width="b.w" :height="b.h" rx="6" fill="#fff" :stroke="INK" stroke-width="1.5" />
      <text :x="b.x + 12" :y="b.y + 26" style="font-size: 17px; font-weight: 600" :fill="INK">{{ piece(b.id).label }}</text>
      <text :x="b.x + 12" :y="b.y + 47" style="font-size: 13px" :fill="GRAY">{{ piece(b.id).detail }}</text>
      <template v-if="piece(b.id).lecture !== null">
        <rect :x="right(b) - 40" :y="b.y + 8" width="32" height="20" rx="10" :fill="INK" />
        <text :x="right(b) - 24" :y="b.y + 22" text-anchor="middle" style="font-size: 12px; font-weight: 700" fill="#fff">L{{ piece(b.id).lecture }}</text>
      </template>
    </g>

    <g v-for="(a, k) in arrows" :key="k">
      <path :d="a.d" fill="none" :stroke="GRAY" stroke-width="2" />
      <polygon :points="a.head" :fill="GRAY" />
      <text v-if="a.label" :x="a.lx" :y="a.ly" text-anchor="middle" style="font-size: 12px" :fill="GRAY">{{ a.label }}</text>
    </g>

    <template v-if="endToEnd">
      <line :x1="COL.sense.x" :x2="W - 16" :y1="E2E_Y - 44" :y2="E2E_Y - 44" :stroke="RULE" stroke-dasharray="6 4" />
      <text :x="COL.sense.x" :y="E2E_Y - 16" style="font-size: 14px; letter-spacing: 0.08em; font-weight: 600" :fill="GRAY">END TO END</text>
      <g v-for="b in e2e" :key="b.label">
        <rect :x="b.x" :y="E2E_Y" :width="b.w" height="64" rx="6" :fill="b.dark ? INK : '#fff'" :stroke="INK" stroke-width="1.5" />
        <text :x="b.x + 12" :y="E2E_Y + 26" style="font-size: 17px; font-weight: 600" :fill="b.dark ? '#fff' : INK">{{ b.label }}</text>
        <text :x="b.x + 12" :y="E2E_Y + 47" style="font-size: 13px" :fill="b.dark ? '#dfe4e9' : GRAY">{{ b.detail }}</text>
      </g>
      <g v-for="(a, k) in e2eArrows" :key="`e${k}`">
        <path :d="a.d" fill="none" :stroke="GRAY" stroke-width="2" />
        <polygon :points="a.head" :fill="GRAY" />
      </g>
    </template>
  </svg>
</template>

<style>
.car-picture { width: 100%; max-width: 1200px; }
</style>
