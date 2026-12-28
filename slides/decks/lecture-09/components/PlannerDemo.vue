<script setup lang="ts">
// The brake-or-swerve planner on a top-down two-lane road: every candidate path drawn thin, the
// ones that hit a car or need more grip than the tires have in red, the plan bold. The car in the
// next lane is dragged along its lane; hovering a path shows its cost terms.
import { computed, onMounted, ref, watch } from "vue"
import { CAR_LENGTH, CAR_WIDTH, DEMO, HORIZON, LANE, type Outcome, motion, plan } from "../lib/planner"

const W = 1180
const H = 320
const X0 = -10, X1 = 120
const SX = W / (X1 - X0)
// Sideways the road is drawn 2.5 times its true width, so the lane changes read.
const SY = 2.5 * SX
const ROAD_TOP = 58
const INK = "#16202c", BLUE = "#0072B2", VERMILLION = "#D55E00", GRAY = "#555555", GREEN = "#009E73", ORANGE = "#E69F00"
const PATH_OK = "#8d96a0"

const speedKmh = ref(DEMO.speedKmh.value)
const gap = ref(DEMO.gap.value)
const mu = ref(DEMO.mu.dry)
const otherX = ref(DEMO.other.x)
const otherKmh = ref(DEMO.other.speedKmh)
const hovered = ref<Outcome | null>(null)
const canvas = ref<HTMLCanvasElement | null>(null)

const result = computed(() => plan({
  speed: speedKmh.value / 3.6, gap: gap.value, mu: mu.value, other: { x: otherX.value, speed: otherKmh.value / 3.6 },
}))
const shown = computed(() => hovered.value ?? result.value.best)

const px = (x: number) => (x - X0) * SX
const py = (y: number) => ROAD_TOP + (1.5 * LANE - y) * SY
const stoppedX = computed(() => CAR_LENGTH + gap.value)

function headline(o: Outcome, mitigation: boolean): string {
  if (!mitigation) return o.label
  return `mitigation: ${o.label}${o.reason ? `, ${o.reason}` : ""}`
}

function costLine(o: Outcome): string {
  if (o.verdict !== "ok" && o !== result.value.best) return o.reason
  const c = o.cost
  return `cost ${c.total.toFixed(2)} = safety ${c.safety.toFixed(2)} + comfort ${c.comfort.toFixed(2)}`
    + ` + progress ${c.progress.toFixed(2)} + lane change ${c.lane.toFixed(0)}`
}

function box(ctx: CanvasRenderingContext2D, x: number, y: number) {
  ctx.beginPath()
  ctx.roundRect(px(x - CAR_LENGTH / 2), py(y + CAR_WIDTH / 2), CAR_LENGTH * SX, CAR_WIDTH * SY, 4)
}

function car(ctx: CanvasRenderingContext2D, x: number, y: number, color: string, label: string) {
  ctx.fillStyle = color
  box(ctx, x, y)
  ctx.fill()
  ctx.fillStyle = INK
  ctx.font = "bold 13px sans-serif"
  ctx.textAlign = "center"
  ctx.fillText(label, px(x), py(y - CAR_WIDTH / 2) + 10)
}

function trace(ctx: CanvasRenderingContext2D, o: Outcome, color: string, width: number, dash: number[] = []) {
  ctx.strokeStyle = color
  ctx.lineWidth = width
  ctx.setLineDash(dash)
  ctx.beginPath()
  o.path.x.forEach((x, k) => (k ? ctx.lineTo(px(x), py(o.path.y[k])) : ctx.moveTo(px(x), py(o.path.y[k]))))
  ctx.stroke()
  ctx.setLineDash([])
  // a braking path in the own lane ends where the car stops: mark it, as every one lies on one line
  if (o.candidate.offset === 0 && o.path.x.length) {
    const x = px(o.path.x[o.path.x.length - 1])
    ctx.beginPath(); ctx.moveTo(x, py(0) - 9); ctx.lineTo(x, py(0) + 9); ctx.stroke()
  }
}

function draw() {
  const el = canvas.value
  if (!el) return
  const dpr = window.devicePixelRatio || 1
  el.width = W * dpr
  el.height = H * dpr
  const ctx = el.getContext("2d")!
  ctx.setTransform(dpr, 0, 0, dpr, 0, 0)
  ctx.fillStyle = "#fff"
  ctx.fillRect(0, 0, W, H)
  ctx.textBaseline = "middle"

  ctx.fillStyle = "#eef0f2"
  ctx.fillRect(0, py(1.5 * LANE), W, 2 * LANE * SY)
  ctx.strokeStyle = "#9aa3ab"
  ctx.lineWidth = 2
  for (const y of [1.5 * LANE, -0.5 * LANE]) { ctx.beginPath(); ctx.moveTo(0, py(y)); ctx.lineTo(W, py(y)); ctx.stroke() }
  ctx.setLineDash([20, 16])
  ctx.beginPath(); ctx.moveTo(0, py(LANE / 2)); ctx.lineTo(W, py(LANE / 2)); ctx.stroke()
  ctx.setLineDash([])

  ctx.fillStyle = GRAY
  ctx.font = "14px sans-serif"
  ctx.textAlign = "center"
  for (let x = 0; x < X1 - 5; x += 20) {
    ctx.fillRect(px(x) - 0.5, py(-0.5 * LANE), 1, 6)
    ctx.fillText(`${x} m`, px(x), py(-0.5 * LANE) + 34)
  }
  ctx.textAlign = "right"
  ctx.fillText(`sideways drawn ×2.5 · horizon ${HORIZON} s`, W - 6, 16)

  const { outcomes, best, mitigation } = result.value
  for (const o of outcomes) {
    if (o === best) continue
    if (o.verdict === "ok") trace(ctx, o, PATH_OK, 1.5)
    else trace(ctx, o, VERMILLION, 1.2, o.verdict === "grip" ? [5, 4] : [])
  }
  if (hovered.value && hovered.value !== best) trace(ctx, hovered.value, INK, 2.5, hovered.value.verdict === "grip" ? [5, 4] : [])
  trace(ctx, best, mitigation ? VERMILLION : BLUE, 4.5)

  // where the ego and the other car will be at each second, the planner's prediction of the other
  ctx.font = "13px sans-serif"
  ctx.textAlign = "center"
  const v0 = speedKmh.value / 3.6
  const moving = Math.abs(otherKmh.value) > 0
  let last = 0
  for (let t = 1; t <= HORIZON; t++) {
    const e = motion(best.candidate, v0, t)
    // once the ego has stopped, later seconds would draw on top of each other
    if (e.x - last > 1) {
      ctx.strokeStyle = mitigation ? VERMILLION : BLUE
      ctx.lineWidth = 1.2
      box(ctx, e.x, e.y)
      ctx.stroke()
      ctx.fillStyle = INK
      ctx.fillText(`${t} s`, px(e.x), py(e.y) + (e.y > LANE / 2 ? CAR_WIDTH * SY * 0.5 + 10 : -CAR_WIDTH * SY * 0.5 - 10))
    }
    last = e.x
    const ox = otherX.value + (otherKmh.value / 3.6) * t
    if (!moving || ox < X0 || ox > X1) continue
    ctx.strokeStyle = ORANGE
    ctx.setLineDash([4, 3])
    box(ctx, ox, LANE)
    ctx.stroke()
    ctx.setLineDash([])
    ctx.fillStyle = ORANGE
    ctx.fillText(`${t} s`, px(ox), py(1.5 * LANE) - 10)
  }

  car(ctx, 0, 0, GREEN, "ego")
  car(ctx, stoppedX.value, 0, GRAY, "stopped")
  car(ctx, otherX.value, LANE, ORANGE, "drag")

  ctx.fillStyle = INK
  ctx.font = "bold 17px sans-serif"
  ctx.textAlign = "left"
  ctx.fillText(headline(best, mitigation), 6, 16)
}

let dragging = false
let grabOffset = 0

function toWorld(e: PointerEvent) {
  const r = canvas.value!.getBoundingClientRect()
  return { x: ((e.clientX - r.left) * W) / r.width, y: ((e.clientY - r.top) * H) / r.height }
}

function onOtherCar(p: { x: number; y: number }) {
  const slack = 6
  return Math.abs(p.x - px(otherX.value)) <= (CAR_LENGTH * SX) / 2 + slack
    && Math.abs(p.y - py(LANE)) <= (CAR_WIDTH * SY) / 2 + slack
}

function down(e: PointerEvent) {
  const p = toWorld(e)
  if (!onOtherCar(p)) return
  dragging = true
  grabOffset = p.x / SX + X0 - otherX.value
  canvas.value!.setPointerCapture(e.pointerId)
}

function move(e: PointerEvent) {
  const p = toWorld(e)
  if (dragging) {
    otherX.value = Math.round(Math.min(X1 - 3, Math.max(X0 + 3, p.x / SX + X0 - grabOffset)))
    return
  }
  canvas.value!.style.cursor = onOtherCar(p) ? "grab" : "default"
  hovered.value = nearest(p)
}

function up(e: PointerEvent) {
  dragging = false
  if (canvas.value?.hasPointerCapture(e.pointerId)) canvas.value.releasePointerCapture(e.pointerId)
}

/** The path within a few pixels of the pointer; braking paths share one line, so among those near
 * it the one whose end lies closest wins. */
function nearest(p: { x: number; y: number }): Outcome | null {
  let pick: Outcome | null = null, pickEnd = Infinity
  for (const o of result.value.outcomes) {
    let d = Infinity
    for (let k = 0; k < o.path.x.length; k++) d = Math.min(d, Math.hypot(px(o.path.x[k]) - p.x, py(o.path.y[k]) - p.y))
    if (d > 7) continue
    const n = o.path.x.length - 1
    const end = Math.hypot(px(o.path.x[n]) - p.x, py(o.path.y[n]) - p.y)
    if (end < pickEnd) { pick = o; pickEnd = end }
  }
  return pick
}

watch([result, hovered, canvas], draw, { flush: "post" })
watch(result, () => { hovered.value = null })
onMounted(draw)
</script>

<template>
  <div class="planner">
    <canvas ref="canvas" :style="{ width: `${W}px`, maxWidth: '100%', touchAction: 'none' }" role="img"
      :aria-label="`Top view of a two-lane road, a stopped car ${gap} m ahead, ego at ${speedKmh} km/h. The planner picks: ${headline(result.best, result.mitigation)}`"
      @pointerdown="down" @pointermove="move" @pointerup="up" @pointercancel="up" @pointerleave="hovered = null" />
    <div class="planner-readout">
      <span class="which">{{ hovered ? "hover" : "plan" }}:</span>
      <span>{{ hovered ? `${shown.label}: ` : "" }}{{ costLine(shown) }}</span>
    </div>
    <div class="planner-controls">
      <label>ego <input v-model.number="speedKmh" type="range" :min="DEMO.speedKmh.min" :max="DEMO.speedKmh.max" step="1" /><span class="value">{{ speedKmh }} km/h</span></label>
      <label>stopped car at <input v-model.number="gap" type="range" :min="DEMO.gap.min" :max="DEMO.gap.max" step="1" /><span class="value">{{ gap }} m</span></label>
      <span class="group">
        <button :class="{ on: mu === DEMO.mu.dry }" @click="mu = DEMO.mu.dry">dry μ {{ DEMO.mu.dry }}</button>
        <button :class="{ on: mu === DEMO.mu.wet }" @click="mu = DEMO.mu.wet">wet μ {{ DEMO.mu.wet }}</button>
      </span>
      <label>other car <input v-model.number="otherKmh" type="range" :min="DEMO.other.min" :max="DEMO.other.max" step="5" /><span class="value">{{ otherKmh }} km/h</span></label>
    </div>
    <div class="planner-legend">
      <span><i class="line ok" /> passes</span>
      <span><i class="line out" /> hits a car or comes too close</span>
      <span><i class="line grip" /> needs more grip than the tires have</span>
      <span><i class="line best" /> the plan, the cheapest that passes</span>
      <span>other car: 0 parked, below 0 oncoming; drag it along its lane</span>
    </div>
  </div>
</template>

<style>
.planner { display: flex; flex-direction: column; align-items: center; gap: 0.35rem; }
.planner canvas { border-radius: 4px; }
.planner-readout { font-size: 1rem; font-variant-numeric: tabular-nums; min-height: 1.3rem; }
.planner-readout .which { opacity: 0.6; margin-right: 0.4rem; }
.planner-controls { display: flex; flex-wrap: wrap; gap: 0.3rem 1.1rem; align-items: center; justify-content: center; font-size: 0.95rem; }
.planner-controls label { display: flex; align-items: center; gap: 0.3rem; }
.planner-controls input[type="range"] { width: 8rem; }
.planner-controls .value { font-variant-numeric: tabular-nums; opacity: 0.8; min-width: 4.2rem; }
.planner-controls .group { display: flex; gap: 0.3rem; }
.planner-controls button { padding: 0 0.5rem; border: 1px solid currentColor; border-radius: 4px; opacity: 0.7; }
.planner-controls button.on { opacity: 1; background: rgba(0, 114, 178, 0.25); }
.planner-legend { display: flex; flex-wrap: wrap; gap: 0.2rem 1rem; justify-content: center; font-size: 0.82rem; opacity: 0.85; }
.planner-legend .line { display: inline-block; width: 1.4rem; height: 0; vertical-align: middle; margin-right: 0.2rem; border-top: 2px solid; }
.planner-legend .ok { border-color: #8d96a0; }
.planner-legend .out { border-color: #D55E00; }
.planner-legend .grip { border-color: #D55E00; border-top-style: dashed; }
.planner-legend .best { border-color: #0072B2; border-top-width: 4px; }
</style>
