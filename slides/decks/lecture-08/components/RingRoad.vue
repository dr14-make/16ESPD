<script setup lang="ts">
// Cars on a ring road, each following the car in front with the deck's gap law: Sugiyama's
// experiment with ACCs instead of drivers. The whole run is precomputed when a control changes or
// a car taps the brake; play moves a time cursor through it. Left the ring seen from above, right
// the space-time plot, both colored by speed.
import { useNav, useSlideContext } from "@slidev/client"
import { computed, onMounted, onUnmounted, ref, shallowRef, watch } from "vue"
import { type RingRun, simulateRing } from "../lib/car-following"
import { RING, type RingPreset } from "../lib/scenes"

const W = 1060
const H = 400
const RING_BOX = { cx: 195, cy: 196, r: 150 }
const ST = { left: 450, top: 26, w: 590, h: 330 }
const WINDOW_S = 150
const DURATION = 600
const V_TOP = 40 / 3.6
const TAP = { duration: 1, decel: 5 }
const INK = "#16202c"
const STOPS: [number, [number, number, number]][] = [
  [0, [213, 94, 0]], [0.35, [230, 159, 0]], [0.65, [168, 186, 40]], [1, [0, 158, 115]],
]
const LEVELS = 24
const PALETTE = Array.from({ length: LEVELS }, (_, k) => {
  const f = k / (LEVELS - 1)
  let j = 0
  while (j < STOPS.length - 2 && f > STOPS[j + 1][0]) j++
  const [f0, c0] = STOPS[j], [f1, c1] = STOPS[j + 1]
  const u = (f - f0) / (f1 - f0)
  return `rgb(${c0.map((c, i) => Math.round(c + u * (c1[i] - c))).join(",")})`
})
const level = (v: number) => Math.min(LEVELS - 1, Math.max(0, Math.round((v / V_TOP) * (LEVELS - 1))))

const preset = ref<RingPreset>(RING.presets[0])
const n = ref(preset.value.n)
const h = ref(preset.value.h)
const tau = ref(preset.value.tau)
const taps = ref<number[]>([])
const cursor = ref(0)
const playing = ref(false)
const speed = ref(4)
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
const printing = computed(() => printMode.value)
const animatable = computed(() => {
  if (!context) return true
  const where = context.$renderContext?.value
  if (printing.value || (where !== "slide" && where !== "presenter")) return false
  return context.$page.value === context.$nav.value.currentSlideNo
})

const fleet = computed(() => RING.fleet({ n: n.value, h: h.value, tau: tau.value }))
const run = shallowRef<RingRun>(simulate())
function simulate() {
  return simulateRing(fleet.value, {
    length: preset.value.length, duration: DURATION,
    taps: taps.value.map((t) => ({ car: 0, start: t, ...TAP })),
  })
}

// The space-time plot of the whole run, drawn once per run and copied per frame.
let sheet: HTMLCanvasElement | null = null
const pxPerS = ST.w / WINDOW_S
function paintSheet() {
  const r = run.value, tr = r.trace, dpr = window.devicePixelRatio || 1
  sheet = document.createElement("canvas")
  sheet.width = Math.ceil(DURATION * pxPerS * dpr)
  sheet.height = Math.ceil(ST.h * dpr)
  const ctx = sheet.getContext("2d")!
  ctx.scale(dpr, dpr)
  const paths = PALETTE.map(() => new Path2D())
  const stride = Math.max(1, Math.round(0.2 / tr.sampleDt))
  for (let s = 0; s < tr.samples; s += stride) {
    const x = s * tr.sampleDt * pxPerS
    for (let i = 0; i < tr.n; i++) {
      const y = ST.h - (tr.x[s * tr.n + i] / r.length) * ST.h
      paths[level(tr.v[s * tr.n + i])].rect(x - 0.9, y - 0.9, 1.8, 1.8)
    }
  }
  paths.forEach((p, k) => { ctx.fillStyle = PALETTE[k]; ctx.fill(p) })
}

function rerun() {
  run.value = simulate()
  paintSheet()
  draw()
}
watch([n, h, tau], () => { taps.value = []; cursor.value = 0; rerun() })

function apply(p: RingPreset) {
  preset.value = p
  taps.value = []
  cursor.value = 0
  n.value = p.n; h.value = p.h; tau.value = p.tau
  rerun()
}
function tapBrake() {
  taps.value = [...taps.value, Math.round(cursor.value * 10) / 10]
  rerun()
}
function reset() {
  stop()
  apply(RING.presets[0])
  speed.value = 4
}

const isPreset = (p: RingPreset) => preset.value.label === p.label && n.value === p.n && h.value === p.h && tau.value === p.tau
const vEqKmh = computed(() => 3.6 * run.value.vEq)

function draw() {
  const el = canvas.value
  if (!el) return
  const dpr = window.devicePixelRatio || 1
  if (el.width !== W * dpr) { el.width = W * dpr; el.height = H * dpr }
  const ctx = el.getContext("2d")!
  ctx.setTransform(dpr, 0, 0, dpr, 0, 0)
  ctx.fillStyle = "#fff"
  ctx.fillRect(0, 0, W, H)
  const r = run.value, tr = r.trace
  const k = Math.max(0, Math.min(tr.samples - 1, Math.round(cursor.value / tr.sampleDt)))
  ctx.textBaseline = "middle"

  // the ring, seen from above; cars drive counterclockwise
  const { cx, cy, r: R } = RING_BOX
  ctx.strokeStyle = "#dfe3e7"
  ctx.lineWidth = 22
  ctx.beginPath(); ctx.arc(cx, cy, R, 0, 2 * Math.PI); ctx.stroke()
  const carLen = (fleet.value.carLength / r.length) * 2 * Math.PI * R
  for (let i = 0; i < tr.n; i++) {
    const a = -Math.PI / 2 - (2 * Math.PI * tr.x[k * tr.n + i]) / r.length
    ctx.save()
    ctx.translate(cx + R * Math.cos(a), cy + R * Math.sin(a))
    ctx.rotate(a - Math.PI / 2)
    ctx.fillStyle = PALETTE[level(tr.v[k * tr.n + i])]
    ctx.fillRect(-carLen, -6, carLen, 12)
    if (i === 0) { ctx.strokeStyle = INK; ctx.lineWidth = 2; ctx.strokeRect(-carLen, -6, carLen, 12) }
    ctx.restore()
  }
  let lo = Infinity, hi = 0
  for (let i = 0; i < tr.n; i++) { const v = tr.v[k * tr.n + i]; lo = Math.min(lo, v); hi = Math.max(hi, v) }
  ctx.fillStyle = INK
  ctx.textAlign = "center"
  ctx.font = "bold 22px sans-serif"
  ctx.fillText(`${cursor.value.toFixed(0)} s`, cx, cy - 34)
  ctx.font = "15px sans-serif"
  ctx.fillText(`${tr.n} cars, ${r.length} m`, cx, cy - 6)
  ctx.fillText(`speeds ${(3.6 * lo).toFixed(0)}–${(3.6 * hi).toFixed(0)} km/h`, cx, cy + 16)
  ctx.fillText("outlined: car 1", cx, cy + 38)
  ctx.font = "13px sans-serif"
  ctx.fillText("driving direction ↺", cx, cy + R + 28)

  // space-time plot: the window scrolls once the cursor passes its right edge
  const t0 = Math.max(0, cursor.value - WINDOW_S)
  ctx.strokeStyle = "#9aa3ab"
  ctx.lineWidth = 1
  ctx.strokeRect(ST.left, ST.top, ST.w, ST.h)
  if (sheet) {
    const sx = t0 * pxPerS * dpr, sw = (cursor.value - t0) * pxPerS * dpr
    if (sw > 0) ctx.drawImage(sheet, sx, 0, sw, sheet.height, ST.left, ST.top, sw / dpr, ST.h)
  }
  ctx.fillStyle = INK
  ctx.font = "14px sans-serif"
  ctx.textAlign = "center"
  for (let t = Math.ceil(t0 / 30) * 30; t <= t0 + WINDOW_S; t += 30) {
    const x = ST.left + (t - t0) * pxPerS
    ctx.fillText(String(t), x, ST.top + ST.h + 13)
  }
  ctx.fillText("time [s]", ST.left + ST.w / 2, H - 14)
  ctx.textAlign = "right"
  for (let m = 0; m <= r.length; m += 50) ctx.fillText(String(m), ST.left - 6, ST.top + ST.h - (m / r.length) * ST.h)
  ctx.save(); ctx.translate(ST.left - 40, ST.top + ST.h / 2); ctx.rotate(-Math.PI / 2); ctx.textAlign = "center"
  ctx.fillText("position on the ring [m]", 0, 0); ctx.restore()
  ctx.textAlign = "left"
  ctx.font = "bold 15px sans-serif"
  ctx.fillText("Space-time: a jam is a band sloping down", ST.left, ST.top - 14)

  // speed color key
  const kx = ST.left + ST.w - 200, ky = ST.top - 14
  PALETTE.forEach((c, i) => { ctx.fillStyle = c; ctx.fillRect(kx + i * (150 / LEVELS), ky - 6, 150 / LEVELS + 0.5, 12) })
  ctx.fillStyle = INK
  ctx.font = "13px sans-serif"
  ctx.textAlign = "right"
  ctx.fillText("0", kx - 4, ky)
  ctx.textAlign = "left"
  ctx.fillText("40 km/h", kx + 154, ky)
}

let frame = 0
let last = 0
// A frame timestamp can precede the performance.now() taken in play(), so never step backward.
function tick(now: number) {
  cursor.value = Math.min(DURATION, cursor.value + (Math.max(0, now - last) / 1000) * speed.value)
  last = now
  if (cursor.value >= DURATION) { playing.value = false; return }
  frame = requestAnimationFrame(tick)
}
function stop() { cancelAnimationFrame(frame); playing.value = false }
function play() {
  if (playing.value) { stop(); return }
  const reduced = window.matchMedia?.("(prefers-reduced-motion: reduce)").matches
  if (!animatable.value || reduced) return
  if (cursor.value >= DURATION) cursor.value = 0
  playing.value = true
  last = performance.now()
  frame = requestAnimationFrame(tick)
}
watch(animatable, (on) => { if (!on) stop() })
watch([cursor, canvas], draw, { flush: "post" })
onMounted(() => {
  if (printing.value) cursor.value = 200
  paintSheet()
  draw()
})
onUnmounted(() => cancelAnimationFrame(frame))
</script>

<template>
  <div class="ringroad">
    <canvas ref="canvas" :style="{ width: `${W}px`, maxWidth: '100%' }" role="img"
      :aria-label="`${n} cars on a ${preset.length} m ring with time gap ${h} s, at ${cursor.toFixed(0)} s`" />
    <div class="ringroad-controls">
      <span class="group">
        <button v-for="p in RING.presets" :key="p.label" :class="{ on: isPreset(p) }" @click="apply(p)">{{ p.label }}</button>
      </span>
      <span class="group">
        <button @click="play">{{ playing ? "❚❚ pause" : "▶ play" }}</button>
        <button v-for="s in [1, 4, 10]" :key="s" :class="{ on: speed === s }" @click="speed = s">×{{ s }}</button>
        <button @click="tapBrake">tap the brake</button>
        <button @click="reset">reset</button>
      </span>
    </div>
    <div class="ringroad-controls">
      <label>h <input v-model.number="h" type="range" min="0.3" max="2.5" step="0.1" /><span class="value">{{ h.toFixed(1) }} s</span></label>
      <label>lag τ <input v-model.number="tau" type="range" min="0" max="1" step="0.05" /><span class="value">{{ tau.toFixed(2) }} s</span></label>
      <label>cars <input v-model.number="n" type="range" min="6" max="30" step="1" /><span class="value">{{ n }}</span></label>
      <span class="readout">fits at {{ vEqKmh.toFixed(0) }} km/h: (L/N − car − d₀)/h; set speed 54 km/h; k₁ 0.2, k₂ 0.5</span>
    </div>
  </div>
</template>

<style>
.ringroad { display: flex; flex-direction: column; align-items: center; gap: 0.25rem; }
.ringroad canvas { border-radius: 4px; }
.ringroad-controls { display: flex; flex-wrap: wrap; gap: 0.3rem 1rem; align-items: center; justify-content: center; font-size: 0.78rem; }
.ringroad-controls label { display: flex; align-items: center; gap: 0.3rem; }
.ringroad-controls input[type="range"] { width: 6rem; }
.ringroad-controls .value { font-variant-numeric: tabular-nums; opacity: 0.8; min-width: 2.8rem; }
.ringroad-controls .group { display: flex; gap: 0.3rem; }
.ringroad-controls button { padding: 0 0.5rem; border: 1px solid currentColor; border-radius: 4px; opacity: 0.7; }
.ringroad-controls button.on { opacity: 1; background: rgba(0, 114, 178, 0.25); }
.ringroad-controls .readout { font-variant-numeric: tabular-nums; opacity: 0.85; }
</style>
