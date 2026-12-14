<script setup lang="ts">
// The gap law as a spring and a damper between two cars: the follower is pulled toward the rest
// length d_des by k1 (the spring) and toward the lead's speed by k2 (the damper). The lead drives
// the acc-modes gap-mode figure's profile; the run is precomputed when a control changes and play moves
// a time cursor through it.
import { useNav, useSlideContext } from "@slidev/client"
import { computed, onMounted, onUnmounted, ref, watch } from "vue"
import { desiredGap, simulateColumn } from "../lib/car-following"
import { type Policy, SPRING, type SpringPreset } from "../lib/scenes"

const W = 720
const H = 360
const M = { left: 62, right: 14 }
const SCENE = { top: 4, h: 118 }
const PLOT = { top: 156, h: 160 }
const PX_PER_M = 10.5
const FOLLOWER_FRONT = 120
const PLAY_S = 16
const INK = "#16202c", BLUE = "#0072B2", VERMILLION = "#D55E00", GRAY = "#555555", GREEN = "#009E73"

const start = SPRING.presets[2]
const policy = ref<Policy>(start.policy)
const k1 = ref(start.k1)
const k2 = ref(start.k2)
const h = ref(start.h)
const cursor = ref(SPRING.duration)
const playing = ref(false)
const canvas = ref<HTMLCanvasElement | null>(null)

let context: ReturnType<typeof useSlideContext> | null = null
let printMode: { value: boolean } = { value: false }
try {
  context = useSlideContext()
  // An exported slide gets a fixed navigation whose isPrintMode is always false; the global one
  // reads the export's ?print query.
  printMode = useNav().isPrintMode
} catch {
  context = null
}
const animatable = computed(() => {
  if (!context) return true
  const where = context.$renderContext?.value
  if (printMode.value || (where !== "slide" && where !== "presenter")) return false
  return context.$page.value === context.$nav.value.currentSlideNo
})

const fleet = computed(() => SPRING.fleet({ policy: policy.value, k1: k1.value, k2: k2.value, h: h.value }))
const run = computed(() => simulateColumn(fleet.value, SPRING.options()))
const zeta = computed(() => (fleet.value.law.k2 + fleet.value.law.h * fleet.value.law.k1) / (2 * Math.sqrt(fleet.value.law.k1)))
const active = computed(() => SPRING.presets.find((p) => p.policy === policy.value && p.k1 === k1.value && p.k2 === k2.value && (p.policy === "distance" || p.h === h.value)))

function apply(p: SpringPreset) {
  policy.value = p.policy; k1.value = p.k1; k2.value = p.k2; h.value = p.h
  cursor.value = SPRING.duration
  playing.value = false
  cancelAnimationFrame(frame)
}

const series = computed(() => {
  const tr = run.value.trace, n = tr.n, law = fleet.value.law
  const gap = new Float64Array(tr.samples), want = new Float64Array(tr.samples)
  for (let s = 0; s < tr.samples; s++) {
    gap[s] = tr.x[s * n] - tr.x[s * n + 1] - fleet.value.carLength
    want[s] = desiredGap(law, tr.v[s * n + 1])
  }
  let lo = Infinity, hi = -Infinity
  for (let s = 0; s < tr.samples; s++) { lo = Math.min(lo, gap[s], want[s]); hi = Math.max(hi, gap[s], want[s]) }
  lo = Math.floor((lo - 1) / 5) * 5
  hi = Math.ceil((hi + 1) / 5) * 5
  return { gap, want, lo, hi }
})

const plotW = W - M.left - M.right
const xOf = (t: number) => M.left + (t / SPRING.duration) * plotW

function spring(ctx: CanvasRenderingContext2D, x0: number, x1: number, y: number) {
  const coils = 12, amp = 7, lead = 10
  ctx.beginPath()
  ctx.moveTo(x0, y)
  ctx.lineTo(x0 + lead, y)
  const span = x1 - x0 - 2 * lead
  for (let c = 0; c < 2 * coils; c++) ctx.lineTo(x0 + lead + ((c + 0.5) / (2 * coils)) * span, y + (c % 2 ? amp : -amp))
  ctx.lineTo(x1 - lead, y)
  ctx.lineTo(x1, y)
  ctx.stroke()
}

function damper(ctx: CanvasRenderingContext2D, x0: number, x1: number, y: number) {
  const cyl = 70, mid = x0 + (x1 - x0) * 0.45
  ctx.beginPath()
  ctx.moveTo(x0, y); ctx.lineTo(mid - cyl / 2, y)
  ctx.moveTo(mid - cyl / 2, y - 8); ctx.lineTo(mid + cyl / 2, y - 8)
  ctx.moveTo(mid - cyl / 2, y + 8); ctx.lineTo(mid + cyl / 2, y + 8)
  ctx.moveTo(mid - cyl / 2, y - 8); ctx.lineTo(mid - cyl / 2, y + 8)
  ctx.stroke()
  const piston = Math.min(Math.max(x1 - (x1 - x0) * 0.55, mid - cyl / 2 + 6), mid + cyl / 2 - 4)
  ctx.beginPath()
  ctx.moveTo(piston, y - 6); ctx.lineTo(piston, y + 6)
  ctx.moveTo(piston, y); ctx.lineTo(x1, y)
  ctx.stroke()
}

function car(ctx: CanvasRenderingContext2D, front: number, y: number, color: string, label: string, braking: boolean) {
  const len = fleet.value.carLength * PX_PER_M
  ctx.fillStyle = color
  ctx.beginPath()
  ctx.roundRect(front - len, y - 13, len, 26, 5)
  ctx.fill()
  if (braking) { ctx.fillStyle = "#e0301e"; ctx.fillRect(front - len - 3, y - 11, 3, 22) }
  ctx.fillStyle = "#fff"
  ctx.font = "bold 13px sans-serif"
  ctx.textAlign = "center"
  ctx.fillText(label, front - len / 2, y + 1)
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
  const tr = run.value.trace, n = tr.n, sr = series.value
  const k = Math.max(0, Math.min(tr.samples - 1, Math.round(cursor.value / tr.sampleDt)))
  const gap = sr.gap[k], want = sr.want[k]

  // road, seen from the follower: the lane marks move past at its speed
  const roadY = SCENE.top + 62
  ctx.fillStyle = "#eef0f2"
  ctx.fillRect(0, SCENE.top + 14, W, 96)
  ctx.strokeStyle = "#c7ccd1"
  ctx.lineWidth = 2
  ctx.setLineDash([24, 18])
  ctx.lineDashOffset = (tr.x[k * n + 1] * PX_PER_M) % 42
  ctx.beginPath(); ctx.moveTo(0, SCENE.top + 106); ctx.lineTo(W, SCENE.top + 106); ctx.stroke()
  ctx.setLineDash([])
  ctx.lineDashOffset = 0

  const x0 = FOLLOWER_FRONT, x1 = FOLLOWER_FRONT + gap * PX_PER_M
  ctx.strokeStyle = VERMILLION
  ctx.lineWidth = 2.5
  spring(ctx, x0, x1, roadY - 14)
  ctx.strokeStyle = BLUE
  damper(ctx, x0, x1, roadY + 14)

  const rest = FOLLOWER_FRONT + want * PX_PER_M
  ctx.strokeStyle = INK
  ctx.lineWidth = 1.5
  ctx.setLineDash([4, 4])
  ctx.beginPath(); ctx.moveTo(rest, SCENE.top + 16); ctx.lineTo(rest, SCENE.top + 108); ctx.stroke()
  ctx.setLineDash([])
  ctx.fillStyle = INK
  ctx.font = "14px sans-serif"
  ctx.textAlign = "center"
  ctx.fillText(`rest length d_des = ${want.toFixed(1)} m`, rest, SCENE.top + 6)

  car(ctx, x0, roadY, GREEN, "ego", tr.a[k * n + 1] < -0.05)
  car(ctx, x1 + fleet.value.carLength * PX_PER_M, roadY, GRAY, "lead", tr.a[k * n] < -0.05)

  ctx.font = "14px sans-serif"
  ctx.textAlign = "left"
  ctx.fillStyle = VERMILLION
  ctx.fillText(`spring k₁ = ${k1.value.toFixed(2)}`, 8, SCENE.top + 26)
  ctx.fillStyle = BLUE
  ctx.fillText(`damper k₂ = ${k2.value.toFixed(2)}`, 8, SCENE.top + 98)
  ctx.fillStyle = INK
  ctx.textAlign = "right"
  ctx.fillText(`gap ${gap.toFixed(1)} m · lead ${(3.6 * tr.v[k * n]).toFixed(0)} km/h · ego ${(3.6 * tr.v[k * n + 1]).toFixed(0)} km/h`, W - 8, SCENE.top + 128)

  // gap and desired gap against time
  const yOf = (d: number) => PLOT.top + PLOT.h - ((d - sr.lo) / (sr.hi - sr.lo)) * PLOT.h
  ctx.strokeStyle = "#e3e6ea"
  ctx.lineWidth = 1
  ctx.fillStyle = INK
  ctx.textAlign = "right"
  const step = sr.hi - sr.lo > 30 ? 10 : 5
  for (let d = sr.lo; d <= sr.hi; d += step) {
    ctx.beginPath(); ctx.moveTo(M.left, yOf(d)); ctx.lineTo(M.left + plotW, yOf(d)); ctx.stroke()
    ctx.fillText(String(d), M.left - 6, yOf(d))
  }
  ctx.textAlign = "center"
  for (let t = 0; t <= SPRING.duration; t += 10) ctx.fillText(String(t), xOf(t), PLOT.top + PLOT.h + 13)
  ctx.fillText("time [s]", M.left + plotW / 2, H - 9)
  ctx.save(); ctx.translate(15, PLOT.top + PLOT.h / 2); ctx.rotate(-Math.PI / 2); ctx.fillText("gap [m]", 0, 0); ctx.restore()
  ctx.strokeStyle = "#9aa3ab"
  ctx.strokeRect(M.left, PLOT.top, plotW, PLOT.h)
  const trace = (ys: Float64Array, color: string, width: number, dash: number[]) => {
    ctx.strokeStyle = color; ctx.lineWidth = width; ctx.setLineDash(dash)
    ctx.beginPath()
    for (let s = 0; s <= k; s++) s ? ctx.lineTo(xOf(s * tr.sampleDt), yOf(ys[s])) : ctx.moveTo(xOf(0), yOf(ys[0]))
    ctx.stroke(); ctx.setLineDash([])
  }
  trace(sr.want, GRAY, 2, [6, 4])
  trace(sr.gap, GREEN, 2.5, [])
  ctx.font = "bold 14px sans-serif"
  ctx.textAlign = "left"
  ctx.fillStyle = GREEN
  ctx.fillText("gap d", M.left + 8, PLOT.top + 12)
  ctx.fillStyle = GRAY
  ctx.fillText("rest length d_des (dashed)", M.left + 70, PLOT.top + 12)
  if (k < tr.samples - 1) {
    ctx.strokeStyle = INK; ctx.lineWidth = 1.2
    ctx.beginPath(); ctx.moveTo(xOf(k * tr.sampleDt), PLOT.top); ctx.lineTo(xOf(k * tr.sampleDt), PLOT.top + PLOT.h); ctx.stroke()
  }
}

let frame = 0
let last = 0
// A frame timestamp can precede the performance.now() taken in play(), so never step backward.
function tick(now: number) {
  cursor.value = Math.min(SPRING.duration, cursor.value + (Math.max(0, now - last) / 1000) * (SPRING.duration / PLAY_S))
  last = now
  if (cursor.value >= SPRING.duration) { playing.value = false; return }
  frame = requestAnimationFrame(tick)
}
function play() {
  cancelAnimationFrame(frame)
  if (playing.value) { playing.value = false; return }
  const reduced = window.matchMedia?.("(prefers-reduced-motion: reduce)").matches
  if (!animatable.value || reduced) return
  if (cursor.value >= SPRING.duration) cursor.value = 0
  playing.value = true
  last = performance.now()
  frame = requestAnimationFrame(tick)
}
watch(animatable, (on) => { if (!on) { cancelAnimationFrame(frame); playing.value = false } })

watch([run, cursor, canvas], draw, { flush: "post" })
onMounted(draw)
onUnmounted(() => cancelAnimationFrame(frame))
</script>

<template>
  <div class="gspring">
    <canvas ref="canvas" :style="{ width: `${W}px`, maxWidth: '100%' }" role="img"
      :aria-label="`Two cars joined by a spring k1 ${k1} and a damper k2 ${k2}, damping ratio ${zeta.toFixed(2)}`" />
    <div class="gspring-controls">
      <span class="group">
        <button v-for="p in SPRING.presets" :key="p.label" :class="{ on: active === p }" @click="apply(p)">{{ p.label }}</button>
      </span>
      <span class="group">
        <button @click="play">{{ playing ? "❚❚ pause" : "▶ play" }}</button>
      </span>
    </div>
    <div class="gspring-controls">
      <span class="group">
        <button :class="{ on: policy === 'distance' }" @click="policy = 'distance'">distance {{ SPRING.distance }} m</button>
        <button :class="{ on: policy === 'timeGap' }" @click="policy = 'timeGap'">time gap</button>
      </span>
      <label>k₁ <input v-model.number="k1" type="range" min="0.05" max="0.6" step="0.01" /><span class="value">{{ k1.toFixed(2) }}</span></label>
      <label>k₂ <input v-model.number="k2" type="range" min="0" max="1.2" step="0.05" /><span class="value">{{ k2.toFixed(2) }}</span></label>
      <label :class="{ off: policy !== 'timeGap' }">h <input v-model.number="h" type="range" min="0.5" max="3" step="0.1" :disabled="policy !== 'timeGap'" /><span class="value">{{ h.toFixed(1) }} s</span></label>
      <span class="readout">ζ = {{ zeta.toFixed(2) }}</span>
    </div>
  </div>
</template>

<style>
.gspring { display: flex; flex-direction: column; align-items: center; gap: 0.25rem; }
.gspring canvas { border-radius: 4px; }
.gspring-controls { display: flex; flex-wrap: wrap; gap: 0.3rem 0.9rem; align-items: center; justify-content: center; font-size: 0.78rem; }
.gspring-controls label { display: flex; align-items: center; gap: 0.3rem; }
.gspring-controls input[type="range"] { width: 5rem; }
.gspring-controls .value { font-variant-numeric: tabular-nums; opacity: 0.8; min-width: 2.4rem; }
.gspring-controls .off { opacity: 0.45; }
.gspring-controls .group { display: flex; gap: 0.3rem; }
.gspring-controls button { padding: 0 0.5rem; border: 1px solid currentColor; border-radius: 4px; opacity: 0.7; }
.gspring-controls button.on { opacity: 1; background: rgba(0, 114, 178, 0.25); }
.gspring-controls .readout { font-variant-numeric: tabular-nums; opacity: 0.85; }
</style>
