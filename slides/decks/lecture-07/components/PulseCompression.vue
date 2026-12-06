<script setup lang="ts">
// Matched filtering of one radar pulse: a plain pulse against a chirp, with noise, two targets and
// target speed. Delays and bandwidths are scaled to what a slide can draw: pulses of tens of
// nanoseconds and a carrier drawn at a few hundred MHz instead of 77 GHz. The Doppler shift is
// computed at 77 GHz and can be multiplied up until it shows; the readouts give the true values.
import { useSlideContext } from "@slidev/client"
import { computed, onMounted, onUnmounted, ref, watch } from "vue"
import {
  type Echo, type Grid, type Waveform, couplingOffset, delayOf, dopplerOf, matchedFilter, pulse,
  rangeOf, received, rectLossDb, resolution, unitNoise,
} from "../lib/pulse-compression"

const GRID: Grid = { dt: 0.25e-9, n: 1200 }
const SPAN_M = rangeOf(GRID.n * GRID.dt)
const W = 720
const H = 380
const M = { left: 92, right: 14, top: 12, bottom: 34, gap: 10 }
const ROWS = [0.3, 0.27, 0.43]
const SWEEP_S = 3
const INK = "#16202c", BLUE = "#0072B2", VERMILLION = "#D55E00", GREEN = "#009E73", GRAY = "#8a939c"

const kind = ref<"rect" | "lfm">("rect")
const tauNs = ref(40)
const bandwidthMhz = ref(300)
const sigma = ref(1)
const twoTargets = ref(true)
const range1 = ref(18)
const separation = ref(4)
const speed = ref(0)
const exaggeration = ref(0)
const templateDelay = ref(delayOf(18))
const revealed = ref<number | null>(null)
const canvas = ref<HTMLCanvasElement | null>(null)

const noise = unitNoise(GRID.n)

let context: ReturnType<typeof useSlideContext> | null = null
try {
  context = useSlideContext()
} catch {
  context = null
}
const animatable = computed(() => {
  if (!context) return true
  const where = context.$renderContext?.value
  if (context.$nav.value.isPrintMode || (where !== "slide" && where !== "presenter")) return false
  return context.$page.value === context.$nav.value.currentSlideNo
})

const waveform = computed<Waveform>(() => ({ kind: kind.value, tau: tauNs.value * 1e-9, bandwidth: bandwidthMhz.value * 1e6 }))
const echoes = computed<Echo[]>(() => {
  const list = [{ range: range1.value, amplitude: 1 }]
  if (twoTargets.value) list.push({ range: range1.value + separation.value, amplitude: 1 })
  return list
})
const trueDoppler = computed(() => dopplerOf(speed.value))
const factor = computed(() => 10 ** exaggeration.value)
const shownDoppler = computed(() => trueDoppler.value * factor.value)
const samples = computed(() => pulse(waveform.value, GRID.dt).length / 2)

const rx = computed(() => received(waveform.value, echoes.value, shownDoppler.value, GRID, sigma.value, noise))
const clean = computed(() => received(waveform.value, echoes.value, shownDoppler.value, GRID, 0, noise))
// Normalized so a noise-free echo peaks at 1: narrowing the pulse then shows as noise rising.
const output = computed(() => matchedFilter(rx.value, waveform.value, GRID, samples.value))

const snrDb = computed(() => (sigma.value === 0 ? Infinity : 10 * Math.log10(samples.value / sigma.value ** 2)))
const displayCarrier = computed(() => (kind.value === "lfm" ? 120e6 + bandwidthMhz.value * 0.5e6 : 200e6))

function fmtHz(f: number) {
  const a = Math.abs(f)
  if (a >= 1e6) return `${(f / 1e6).toFixed(1)} MHz`
  if (a >= 1e3) return `${(f / 1e3).toFixed(1)} kHz`
  return `${f.toFixed(0)} Hz`
}
function fmtM(x: number) {
  const a = Math.abs(x)
  if (a >= 0.1) return `${x.toFixed(2)} m`
  if (a >= 1e-3) return `${(x * 1e3).toFixed(1)} mm`
  return `${(x * 1e6).toFixed(1)} µm`
}

const readouts = computed(() => {
  const w = waveform.value
  const lines = [
    w.kind === "lfm"
      ? `range resolution c/(2B) = ${fmtM(resolution(w))}, compression B·τ = ${(w.bandwidth * w.tau).toFixed(0)}`
      : `range resolution c·τ/2 = ${fmtM(resolution(w))}`,
    sigma.value === 0 ? "no noise" : `SNR after the filter ${snrDb.value.toFixed(1)} dB`,
    `f_d = ${fmtHz(trueDoppler.value)} at 77 GHz`,
  ]
  if (speed.value !== 0) {
    const shown = factor.value > 1 ? `; on screen ${w.kind === "lfm" ? fmtM(couplingOffset(w, shownDoppler.value)) : `${rectLossDb(w, shownDoppler.value).toFixed(1)} dB`}` : ""
    lines.push(w.kind === "lfm"
      ? `peak shifted by ${fmtM(couplingOffset(w, trueDoppler.value))}${shown}`
      : `peak loss ${rectLossDb(w, trueDoppler.value).toFixed(3)} dB${shown}`)
  }
  return lines
})

const plotW = W - M.left - M.right
const plotH = H - M.top - M.bottom - 2 * M.gap
const rowTop = (i: number) => M.top + ROWS.slice(0, i).reduce((a, b) => a + b, 0) * plotH + i * M.gap
const rowH = (i: number) => ROWS[i] * plotH
const xOfDelay = (t: number) => M.left + (t / (GRID.n * GRID.dt)) * plotW
const delayOfX = (x: number) => Math.min(Math.max((x - M.left) / plotW, 0), 1) * GRID.n * GRID.dt

function carrierRe(x: Float64Array, k: number, t: number) {
  const a = 2 * Math.PI * displayCarrier.value * t
  return x[2 * k] * Math.cos(a) - x[2 * k + 1] * Math.sin(a)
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
  ctx.font = "15px sans-serif"
  ctx.textBaseline = "middle"

  const trace = (row: number, ys: (k: number) => number | null, scale: number, color: string, width: number, k0 = 0, k1 = GRID.n) => {
    const top = rowTop(row), h = rowH(row)
    const mid = row === 2 ? top + h : top + h / 2
    const amp = row === 2 ? h / scale : h / 2 / scale
    ctx.strokeStyle = color
    ctx.lineWidth = width
    ctx.beginPath()
    let pen = false
    for (let k = k0; k < k1; k++) {
      const y = ys(k)
      if (y === null) { pen = false; continue }
      const px = xOfDelay(k * GRID.dt), py = mid - Math.max(Math.min(y, scale), -scale) * amp
      if (pen) ctx.lineTo(px, py)
      else { ctx.moveTo(px, py); pen = true }
    }
    ctx.stroke()
  }

  for (let i = 0; i < 3; i++) {
    ctx.strokeStyle = "#d5d9de"
    ctx.lineWidth = 1
    ctx.strokeRect(M.left, rowTop(i), plotW, rowH(i))
  }
  ctx.fillStyle = INK
  ctx.textAlign = "right"
  ;["received", "template", "matched"].forEach((label, i) => ctx.fillText(label, M.left - 8, rowTop(i) + rowH(i) / 2 - (i === 2 ? 9 : 0)))
  ctx.fillText("filter", M.left - 8, rowTop(2) + rowH(2) / 2 + 9)

  for (const e of echoes.value) {
    const x = xOfDelay(delayOf(e.range))
    ctx.strokeStyle = VERMILLION
    ctx.setLineDash([3, 4])
    ctx.lineWidth = 1.5
    ctx.beginPath()
    ctx.moveTo(x, M.top)
    ctx.lineTo(x, rowTop(2) + rowH(2))
    ctx.stroke()
    ctx.setLineDash([])
  }

  const rxScale = Math.max(1.3, 1 + 2.2 * sigma.value)
  const r = rx.value
  trace(0, (k) => carrierRe(r, k, k * GRID.dt), rxScale, "#555", 1)
  if (sigma.value > 0) {
    const c = clean.value
    trace(0, (k) => (Math.hypot(c[2 * k], c[2 * k + 1]) > 0 ? carrierRe(c, k, k * GRID.dt) : null), rxScale, VERMILLION, 1.2)
  }

  const s = pulse(waveform.value, GRID.dt)
  const half = (s.length / 2 - 1) / 2
  const center = Math.round(templateDelay.value / GRID.dt)
  trace(1, (k) => {
    const m = k - center
    if (m < -half || m > half) return 0
    const t = m * GRID.dt
    const a = 2 * Math.PI * displayCarrier.value * t
    return s[2 * (m + half)] * Math.cos(a) - s[2 * (m + half) + 1] * Math.sin(a)
  }, 1.3, BLUE, 1.6)

  const y = output.value
  const shown = revealed.value === null ? GRID.n : Math.round(revealed.value / GRID.dt)
  trace(2, (k) => y[k], 1.3, "#dfe3e7", 1.5)
  trace(2, (k) => y[k], 1.3, GREEN, 2.5, 0, Math.min(shown + 1, GRID.n))

  const tx = xOfDelay(templateDelay.value)
  ctx.strokeStyle = BLUE
  ctx.lineWidth = 1.5
  ctx.beginPath()
  ctx.moveTo(tx, M.top)
  ctx.lineTo(tx, rowTop(2) + rowH(2))
  ctx.stroke()
  const kNow = Math.min(Math.max(center, 0), GRID.n - 1)
  if (kNow <= shown) {
    ctx.fillStyle = GREEN
    ctx.beginPath()
    ctx.arc(tx, rowTop(2) + rowH(2) - (Math.min(y[kNow], 1.3) / 1.3) * rowH(2), 5, 0, 2 * Math.PI)
    ctx.fill()
  }

  ctx.fillStyle = INK
  ctx.textAlign = "center"
  ctx.font = "14px sans-serif"
  const bottom = rowTop(2) + rowH(2)
  for (let m = 0; m <= SPAN_M; m += 5) ctx.fillText(String(m), xOfDelay(delayOf(m)), bottom + 13)
  ctx.fillText("range = c·Δ/2 [m]", M.left + plotW / 2, H - 7)

  if (factor.value > 1 && speed.value !== 0) {
    const label = `Doppler ×${factor.value >= 1000 ? `10^${exaggeration.value.toFixed(1)}` : factor.value.toFixed(0)} on screen`
    ctx.font = "bold 14px sans-serif"
    const w = ctx.measureText(label).width + 14
    ctx.fillStyle = VERMILLION
    ctx.fillRect(M.left + plotW - w - 4, M.top + 4, w, 22)
    ctx.fillStyle = "#fff"
    ctx.textAlign = "left"
    ctx.fillText(label, M.left + plotW - w + 3, M.top + 15)
  }
}

let frame = 0
let start = 0
function sweep() {
  cancelAnimationFrame(frame)
  const reduced = window.matchMedia?.("(prefers-reduced-motion: reduce)").matches
  if (!animatable.value || reduced) { revealed.value = null; return }
  start = performance.now()
  const step = (now: number) => {
    const f = Math.min((now - start) / (SWEEP_S * 1000), 1)
    templateDelay.value = f * GRID.n * GRID.dt
    revealed.value = templateDelay.value
    if (f < 1) frame = requestAnimationFrame(step)
    else revealed.value = null
  }
  frame = requestAnimationFrame(step)
}
watch(animatable, (on) => { if (!on) { cancelAnimationFrame(frame); revealed.value = null } })

let dragging = false
function pointer(ev: PointerEvent) {
  const el = canvas.value
  if (!el) return
  const rect = el.getBoundingClientRect()
  cancelAnimationFrame(frame)
  revealed.value = null
  templateDelay.value = delayOfX(((ev.clientX - rect.left) / rect.width) * W)
}
function down(ev: PointerEvent) { dragging = true; canvas.value?.setPointerCapture(ev.pointerId); pointer(ev) }
function move(ev: PointerEvent) { if (dragging) pointer(ev) }
function up() { dragging = false }

watch([output, templateDelay, revealed, canvas], draw, { flush: "post" })
onMounted(draw)
onUnmounted(() => cancelAnimationFrame(frame))
</script>

<template>
  <div class="pulsec">
    <canvas ref="canvas" :style="{ width: `${W}px`, maxWidth: '100%', touchAction: 'none' }" role="img"
      :aria-label="`Matched filter of a ${kind === 'lfm' ? 'chirp' : 'plain pulse'}, ${tauNs} ns long`"
      @pointerdown="down" @pointermove="move" @pointerup="up" @pointercancel="up" />
    <div class="pulsec-controls">
      <span class="group">
        <button :class="{ on: kind === 'rect' }" @click="kind = 'rect'">pulse</button>
        <button :class="{ on: kind === 'lfm' }" @click="kind = 'lfm'">chirp</button>
        <button @click="sweep">▶ sweep</button>
      </span>
      <label>τ <input v-model.number="tauNs" type="range" min="5" max="100" step="1" /><span class="value">{{ tauNs }} ns</span></label>
      <label :class="{ off: kind !== 'lfm' }">B <input v-model.number="bandwidthMhz" type="range" min="20" max="500" step="10" :disabled="kind !== 'lfm'" /><span class="value">{{ bandwidthMhz }} MHz</span></label>
      <label>noise <input v-model.number="sigma" type="range" min="0" max="4" step="0.1" /><span class="value">{{ sigma.toFixed(1) }}</span></label>
      <label><input v-model="twoTargets" type="checkbox" /> 2 targets</label>
      <label :class="{ off: !twoTargets }">gap <input v-model.number="separation" type="range" min="0.2" max="12" step="0.1" :disabled="!twoTargets" /><span class="value">{{ separation.toFixed(1) }} m</span></label>
      <label>speed <input v-model.number="speed" type="range" min="-40" max="40" step="1" /><span class="value">{{ speed }} m/s</span></label>
      <label :class="{ off: speed === 0 }">Doppler × <input v-model.number="exaggeration" type="range" min="0" max="4" step="0.5" /><span class="value">{{ factor >= 1000 ? `10^${exaggeration}` : factor.toFixed(0) }}</span></label>
    </div>
    <div class="pulsec-readouts">
      <span v-for="line in readouts" :key="line">{{ line }}</span>
    </div>
  </div>
</template>

<style>
.pulsec { display: flex; flex-direction: column; align-items: center; gap: 0.3rem; }
.pulsec canvas { border-radius: 4px; cursor: ew-resize; }
.pulsec-controls { display: flex; flex-wrap: wrap; gap: 0.3rem 1rem; align-items: center; justify-content: center; font-size: 0.78rem; }
.pulsec-controls label { display: flex; align-items: center; gap: 0.3rem; }
.pulsec-controls input[type="range"] { width: 5.5rem; }
.pulsec-controls .value { font-variant-numeric: tabular-nums; opacity: 0.8; min-width: 3.6rem; }
.pulsec-controls .off { opacity: 0.45; }
.pulsec-controls .group { display: flex; gap: 0.3rem; }
.pulsec-controls button { padding: 0 0.5rem; border: 1px solid currentColor; border-radius: 4px; opacity: 0.7; }
.pulsec-controls button.on { opacity: 1; background: rgba(0, 114, 178, 0.25); }
.pulsec-readouts { display: flex; flex-wrap: wrap; gap: 0.1rem 1.2rem; justify-content: center; font-size: 0.78rem; font-variant-numeric: tabular-nums; opacity: 0.85; }
</style>
