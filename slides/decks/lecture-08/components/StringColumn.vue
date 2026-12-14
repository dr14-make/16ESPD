<script setup lang="ts">
// A column of cars behind a leader that taps the brake: every car's speed and each follower's gap
// error, from the same model as notebooks/lecture08/string_stability.jl. The whole run is
// precomputed when a control changes; play only moves a time cursor through it. The default slot
// is what a PDF export shows instead.
import { useNav, useSlideContext } from "@slidev/client"
import { computed, onMounted, onUnmounted, ref, watch } from "vue"
import { simulateColumn, stringGain } from "../lib/car-following"
import { COLUMN, type Policy } from "../lib/scenes"

const props = withDefaults(defineProps<{ policy?: Policy }>(), { policy: "timeGap" })

const W = 1060
const H = 470
const M = { left: 70, right: 16 }
const STRIP = { top: 6, h: 54 }
const SPEED = { top: 84, h: 150 }
const ERROR = { top: 272, h: 150 }
const WINDOW = 40
const PLAY_S = 10
const INK = "#16202c", LEADER = "#555555", GRID = "#e3e6ea"
const COLORS = ["#0072B2", "#009E73", "#E69F00", "#D55E00", "#CC79A7", "#56B4E9"]
const colorOf = (follower: number) => COLORS[(follower - 1) % COLORS.length]

const policy = ref<Policy>(props.policy)
const p = ref({ ...COLUMN.defaults })
const cursor = ref(WINDOW)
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
const printing = computed(() => printMode.value)
const animatable = computed(() => {
  if (!context) return true
  const where = context.$renderContext?.value
  if (printing.value || (where !== "slide" && where !== "presenter")) return false
  return context.$page.value === context.$nav.value.currentSlideNo
})

const fleet = computed(() => COLUMN.fleet(policy.value, p.value))
const run = computed(() => simulateColumn(fleet.value, COLUMN.options(p.value)))
const gain = computed(() => stringGain(fleet.value.law, fleet.value.tau))

const plotW = W - M.left - M.right
const xOf = (t: number) => M.left + (t / WINDOW) * plotW
const shownSamples = computed(() => Math.min(run.value.trace.samples, Math.round(WINDOW / run.value.trace.sampleDt) + 1))

function niceStep(span: number) {
  const raw = span / 4, mag = 10 ** Math.floor(Math.log10(raw)), f = raw / mag
  return (f < 1.5 ? 1 : f < 3.5 ? 2 : f < 7.5 ? 5 : 10) * mag
}

const errorRange = computed(() => {
  const e = run.value.gapError, nf = fleet.value.n - 1, S = shownSamples.value
  let lo = 0, hi = 0
  for (let k = 0; k < S * nf; k++) { lo = Math.min(lo, e[k]); hi = Math.max(hi, e[k]) }
  const pad = 0.08 * Math.max(hi - lo, 0.5)
  const step = niceStep(hi - lo + 2 * pad)
  return { lo: Math.floor((lo - pad) / step) * step, hi: Math.ceil((hi + pad) / step) * step, step }
})
const speedTop = computed(() => {
  let m = 0
  for (const u of run.value.trace.v) m = Math.max(m, u)
  return Math.max(110, Math.ceil((3.6 * m) / 10) * 10)
})

// The road strip follows the leader; its scale fits the column at its longest.
const stripSpan = computed(() => {
  const tr = run.value.trace, n = tr.n
  let far = 0
  for (let s = 0; s < shownSamples.value; s++) far = Math.max(far, tr.x[s * n] - tr.x[s * n + n - 1])
  return far * 1.06 + 12
})

const peaks = computed(() => run.value.peaks.map((q) => q.value))
const verdict = computed(() => {
  const pk = peaks.value
  if (pk.length < 2) return ""
  const ratio = pk[pk.length - 1] / pk[0]
  return `last / first ${ratio.toFixed(2)}: ${ratio > 1.0 ? "the error grows" : "the error shrinks"}`
})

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
  const r = run.value, tr = r.trace, n = tr.n, nf = n - 1
  const S = shownSamples.value
  const kNow = Math.max(0, Math.min(S - 1, Math.round(cursor.value / tr.sampleDt)))
  ctx.font = "14px sans-serif"
  ctx.textBaseline = "middle"

  // road strip
  const span = stripSpan.value
  const stripX = (rel: number) => M.left + plotW - 8 - ((-rel) / span) * (plotW - 16)
  ctx.fillStyle = "#eef0f2"
  ctx.fillRect(M.left, STRIP.top, plotW, STRIP.h)
  ctx.strokeStyle = "#c7ccd1"
  ctx.setLineDash([14, 12])
  const lead = tr.x[kNow * n]
  const offset = ((lead % 26) + 26) % 26
  ctx.beginPath()
  ctx.moveTo(M.left + plotW - offset * ((plotW - 16) / span), STRIP.top + STRIP.h / 2)
  ctx.lineTo(M.left, STRIP.top + STRIP.h / 2)
  ctx.stroke()
  ctx.setLineDash([])
  const carPx = Math.max(10, (fleet.value.carLength / span) * (plotW - 16))
  ctx.textAlign = "center"
  for (let i = 0; i < n; i++) {
    const front = stripX(tr.x[kNow * n + i] - lead)
    ctx.fillStyle = i === 0 ? LEADER : colorOf(i)
    ctx.fillRect(front - carPx, STRIP.top + STRIP.h / 2 - 9, carPx, 18)
    if (i === 0 && tr.a[kNow * n] < -0.1) {
      ctx.fillStyle = "#e0301e"
      ctx.fillRect(front - carPx - 3, STRIP.top + STRIP.h / 2 - 9, 3, 18)
    }
    ctx.fillStyle = INK
    ctx.font = "12px sans-serif"
    ctx.fillText(i === 0 ? "lead" : String(i + 1), front - carPx / 2, STRIP.top + STRIP.h - 6)
    ctx.font = "14px sans-serif"
  }
  ctx.textAlign = "right"
  ctx.fillText("road", M.left - 8, STRIP.top + STRIP.h / 2)

  const panel = (top: number, h: number, lo: number, hi: number, step: number, label: string, unit: string) => {
    ctx.strokeStyle = GRID
    ctx.lineWidth = 1
    ctx.fillStyle = INK
    ctx.textAlign = "right"
    for (let y = lo; y <= hi + 1e-9; y += step) {
      const py = top + h - ((y - lo) / (hi - lo)) * h
      ctx.beginPath(); ctx.moveTo(M.left, py); ctx.lineTo(M.left + plotW, py); ctx.stroke()
      ctx.fillText(Number(y.toFixed(6)).toString(), M.left - 6, py)
    }
    for (let t = 0; t <= WINDOW; t += 5) {
      ctx.beginPath(); ctx.moveTo(xOf(t), top); ctx.lineTo(xOf(t), top + h); ctx.stroke()
    }
    ctx.strokeStyle = "#9aa3ab"
    ctx.strokeRect(M.left, top, plotW, h)
    ctx.save()
    ctx.translate(16, top + h / 2)
    ctx.rotate(-Math.PI / 2)
    ctx.textAlign = "center"
    ctx.fillText(`${label} [${unit}]`, 0, 0)
    ctx.restore()
  }
  const line = (top: number, h: number, lo: number, hi: number, y: (k: number) => number, color: string, width: number, k1: number, dash: number[] = []) => {
    ctx.strokeStyle = color
    ctx.lineWidth = width
    ctx.setLineDash(dash)
    ctx.beginPath()
    for (let k = 0; k <= k1; k++) {
      const px = xOf(k * tr.sampleDt), py = top + h - ((y(k) - lo) / (hi - lo)) * h
      if (k === 0) ctx.moveTo(px, py)
      else ctx.lineTo(px, py)
    }
    ctx.stroke()
    ctx.setLineDash([])
  }

  const vTop = speedTop.value
  panel(SPEED.top, SPEED.h, 0, vTop, vTop > 110 ? 30 : 20, "speed", "km/h")
  const er = errorRange.value
  panel(ERROR.top, ERROR.h, er.lo, er.hi, er.step, "gap error", "m")
  const zero = ERROR.top + ERROR.h - ((0 - er.lo) / (er.hi - er.lo)) * ERROR.h
  ctx.strokeStyle = "#555"
  ctx.beginPath(); ctx.moveTo(M.left, zero); ctx.lineTo(M.left + plotW, zero); ctx.stroke()

  const done = cursor.value >= WINDOW - 1e-9
  for (const [k1, faded] of done ? [[S - 1, false]] as const : [[S - 1, true], [kNow, false]] as const) {
    ctx.globalAlpha = faded ? 0.18 : 1
    line(SPEED.top, SPEED.h, 0, vTop, (k) => 3.6 * tr.v[k * n], LEADER, 2.5, k1, [7, 5])
    for (let i = 1; i < n; i++) {
      line(SPEED.top, SPEED.h, 0, vTop, (k) => 3.6 * tr.v[k * n + i], colorOf(i), 2.5, k1)
      line(ERROR.top, ERROR.h, er.lo, er.hi, (k) => r.gapError[k * nf + i - 1], colorOf(i), 2.5, k1)
    }
  }
  ctx.globalAlpha = 1

  // peak dots and their values, once the cursor has passed them
  ctx.font = "bold 13px sans-serif"
  ctx.textAlign = "center"
  r.peaks.forEach((q, j) => {
    if (q.t > cursor.value || q.t > WINDOW) return
    const px = xOf(q.t), py = ERROR.top + ERROR.h - ((q.signed - er.lo) / (er.hi - er.lo)) * ERROR.h
    ctx.fillStyle = colorOf(j + 1)
    ctx.beginPath(); ctx.arc(px, py, 5, 0, 2 * Math.PI); ctx.fill()
    ctx.fillText(q.value.toFixed(1), px, py + (q.signed < 0 ? 14 : -12))
  })
  ctx.font = "14px sans-serif"

  // time cursor
  ctx.textAlign = "left"
  if (!done) {
    ctx.strokeStyle = INK
    ctx.lineWidth = 1.2
    const cx = xOf(kNow * tr.sampleDt)
    ctx.beginPath(); ctx.moveTo(cx, SPEED.top); ctx.lineTo(cx, ERROR.top + ERROR.h); ctx.stroke()
  }

  ctx.fillStyle = INK
  ctx.textAlign = "center"
  for (let t = 0; t <= WINDOW; t += 5) ctx.fillText(String(t), xOf(t), ERROR.top + ERROR.h + 14)
  ctx.fillText("time [s]", M.left + plotW / 2, H - 10)
  ctx.textAlign = "left"
  const title = policy.value === "distance"
    ? `Constant distance ${p.value.distance.toFixed(0)} m`
    : `Constant time gap 2 m + ${p.value.h.toFixed(1)} s · v`
  ctx.font = "bold 15px sans-serif"
  ctx.fillText(`${title}: speeds (lead dashed)`, M.left + 6, SPEED.top - 12)
  ctx.fillText(`Gap errors d − d_des, peaks ${peaks.value.map((x) => x.toFixed(1)).join(" → ")} m`, M.left + 6, ERROR.top - 12)
}

let frame = 0
let last = 0
// A frame timestamp can precede the performance.now() taken in play(), so never step backward.
function tick(now: number) {
  const dt = Math.max(0, now - last) / 1000
  last = now
  cursor.value = Math.min(WINDOW, cursor.value + (dt * WINDOW) / PLAY_S)
  if (cursor.value >= WINDOW) { playing.value = false; return }
  frame = requestAnimationFrame(tick)
}
function play() {
  cancelAnimationFrame(frame)
  if (playing.value) { playing.value = false; return }
  const reduced = window.matchMedia?.("(prefers-reduced-motion: reduce)").matches
  if (!animatable.value || reduced) return
  if (cursor.value >= WINDOW) cursor.value = 0
  playing.value = true
  last = performance.now()
  frame = requestAnimationFrame(tick)
}
function reset() {
  cancelAnimationFrame(frame)
  playing.value = false
  policy.value = props.policy
  p.value = { ...COLUMN.defaults }
  cursor.value = WINDOW
}
watch(animatable, (on) => { if (!on) { cancelAnimationFrame(frame); playing.value = false } })

let dragging = false
function pointer(ev: PointerEvent) {
  const el = canvas.value
  if (!el) return
  const rect = el.getBoundingClientRect()
  const x = ((ev.clientX - rect.left) / rect.width) * W
  cancelAnimationFrame(frame)
  playing.value = false
  cursor.value = Math.min(Math.max(((x - M.left) / plotW) * WINDOW, 0), WINDOW)
}
function down(ev: PointerEvent) { dragging = true; canvas.value?.setPointerCapture(ev.pointerId); pointer(ev) }
function move(ev: PointerEvent) { if (dragging) pointer(ev) }
function up() { dragging = false }

watch([run, cursor, canvas], draw, { flush: "post" })
onMounted(draw)
onUnmounted(() => cancelAnimationFrame(frame))
</script>

<template>
  <div v-if="printing" class="scol-print"><slot /></div>
  <div v-else class="scol">
    <canvas ref="canvas" :style="{ width: `${W}px`, maxWidth: '100%', touchAction: 'none' }" role="img"
      :aria-label="`Column of ${p.n} cars, ${policy === 'distance' ? 'constant distance' : 'constant time gap'}: gap error peaks ${peaks.map((x) => x.toFixed(1)).join(', ')} m`"
      @pointerdown="down" @pointermove="move" @pointerup="up" @pointercancel="up" />
    <div class="scol-controls">
      <span class="group">
        <button :class="{ on: policy === 'distance' }" @click="policy = 'distance'">constant distance</button>
        <button :class="{ on: policy === 'timeGap' }" @click="policy = 'timeGap'">time gap</button>
      </span>
      <label :class="{ off: policy !== 'distance' }">distance <input v-model.number="p.distance" type="range" min="10" max="90" step="1" :disabled="policy !== 'distance'" /><span class="value">{{ p.distance }} m</span></label>
      <label :class="{ off: policy !== 'timeGap' }">h <input v-model.number="p.h" type="range" min="0.1" max="3" step="0.1" :disabled="policy !== 'timeGap'" /><span class="value">{{ p.h.toFixed(1) }} s</span></label>
      <label>lag τ <input v-model.number="p.tau" type="range" min="0.05" max="1.5" step="0.05" /><span class="value">{{ p.tau.toFixed(2) }} s</span></label>
      <label>k₁ <input v-model.number="p.k1" type="range" min="0.05" max="0.8" step="0.01" /><span class="value">{{ p.k1.toFixed(2) }}</span></label>
      <label>k₂ <input v-model.number="p.k2" type="range" min="0" max="1.5" step="0.05" /><span class="value">{{ p.k2.toFixed(2) }}</span></label>
    </div>
    <div class="scol-controls">
      <label>cars <input v-model.number="p.n" type="range" min="2" max="10" step="1" /><span class="value">{{ p.n }}</span></label>
      <label>brake <input v-model.number="p.decel" type="range" min="1" max="6" step="0.5" /><span class="value">{{ p.decel.toFixed(1) }} m/s²</span></label>
      <label>for <input v-model.number="p.brakeTime" type="range" min="0.5" max="4" step="0.5" /><span class="value">{{ p.brakeTime.toFixed(1) }} s</span></label>
      <span class="group">
        <button @click="play">{{ playing ? "❚❚ pause" : "▶ play" }}</button>
        <button @click="reset">reset</button>
      </span>
      <span class="readout">{{ verdict }}; max |Γ| = {{ gain.toFixed(2) }}</span>
    </div>
  </div>
</template>

<style>
.scol { display: flex; flex-direction: column; align-items: center; gap: 0.25rem; }
.scol canvas { border-radius: 4px; cursor: ew-resize; }
.scol-controls { display: flex; flex-wrap: wrap; gap: 0.3rem 1rem; align-items: center; justify-content: center; font-size: 0.78rem; }
.scol-controls label { display: flex; align-items: center; gap: 0.3rem; }
.scol-controls input[type="range"] { width: 5.5rem; }
.scol-controls .value { font-variant-numeric: tabular-nums; opacity: 0.8; min-width: 3.4rem; }
.scol-controls .off { opacity: 0.45; }
.scol-controls .group { display: flex; gap: 0.3rem; }
.scol-controls button { padding: 0 0.5rem; border: 1px solid currentColor; border-radius: 4px; opacity: 0.7; }
.scol-controls button.on { opacity: 1; background: rgba(0, 114, 178, 0.25); }
.scol-controls .readout { font-variant-numeric: tabular-nums; opacity: 0.85; }
.scol-print { display: contents; }
</style>
