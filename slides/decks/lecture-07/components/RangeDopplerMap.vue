<script setup lang="ts">
// A range–Doppler map that the room can push around. The scene's noise-free complex spectrum comes
// from notebooks/lecture07/export_radar_theory_figures.jl; the FFTs are linear, so beat noise of
// standard deviation σ per sample adds complex Gaussian noise of σ·noiseGain per cell. The noise
// pattern is seeded once and only scaled, so moving the slider changes the level, not the speckle.
import { computed, onMounted, ref, watch } from "vue"

interface Target { name: string; range: number; speed: number }
interface Scene {
  rangeStep: number; speedStep: number; speedMin: number
  nRange: number; nSpeed: number; noiseGain: number; noise: number
  targets: Target[]; spectrum: string
}

const props = withDefaults(defineProps<{ src?: string }>(), { src: "/radar/rd-scene.json" })

// CA-CFAR half-widths along (range, Doppler), as in the notebook's radar chain.
const GUARD = [2, 2]
const TRAIN = [8, 4]
const DB_SPAN = 60
const W = 720
const H = 330
const M = { left: 56, right: 14, top: 10, bottom: 42 }
const VIRIDIS = ["#440154", "#482878", "#3e4989", "#31688e", "#26828e", "#1f9e89", "#35b779", "#6ece58", "#b5de2b", "#fde725"]

const scene = ref<Scene | null>(null)
const status = ref<"loading" | "ready" | "missing">("loading")
const logNoise = ref(Math.log10(0.2))
const cfarOn = ref(true)
const thresholdDb = ref(11.5)
const canvas = ref<HTMLCanvasElement | null>(null)

let signal: Float32Array = new Float32Array()
let unitNoise: Float32Array = new Float32Array()

const noise = computed(() => 10 ** logNoise.value)

function gaussianNoise(n: number): Float32Array {
  let s = 12345
  const uniform = () => ((s = (s * 1103515245 + 12345) % 2147483648) + 1) / 2147483649
  const out = new Float32Array(n)
  for (let k = 0; k < n; k += 2) {
    const r = Math.sqrt(-Math.log(uniform()))
    const a = 2 * Math.PI * uniform()
    out[k] = r * Math.cos(a)
    out[k + 1] = r * Math.sin(a)
  }
  return out
}

onMounted(async () => {
  const url = props.src.startsWith("/") ? import.meta.env.BASE_URL.replace(/\/$/, "") + props.src : props.src
  try {
    const response = await fetch(url)
    if (!response.ok) throw new Error(String(response.status))
    const data: Scene = await response.json()
    const bytes = Uint8Array.from(atob(data.spectrum), (c) => c.charCodeAt(0))
    signal = new Float32Array(bytes.buffer)
    unitNoise = gaussianNoise(signal.length)
    logNoise.value = Math.log10(data.noise)
    scene.value = data
    status.value = "ready"
  } catch {
    status.value = "missing"
  }
})

const power = computed(() => {
  const s = scene.value
  if (!s) return new Float64Array()
  const g = noise.value * s.noiseGain
  const p = new Float64Array(s.nRange * s.nSpeed)
  for (let k = 0; k < p.length; k++) {
    const re = signal[2 * k] + g * unitNoise[2 * k]
    const im = signal[2 * k + 1] + g * unitNoise[2 * k + 1]
    p[k] = re * re + im * im
  }
  return p
})

// Cell-averaging CFAR with a summed-area table; the Doppler axis wraps, the range axis is cut at
// its ends and uses the training cells that exist.
const detected = computed(() => {
  const s = scene.value
  if (!s || !cfarOn.value) return new Uint8Array()
  const R = s.nRange, D = s.nSpeed, p = power.value
  const Dx = 3 * D
  const sat = new Float64Array((R + 1) * (Dx + 1))
  for (let n = 0; n < R; n++) {
    let row = 0
    for (let m = 0; m < Dx; m++) {
      row += p[n * D + (m % D)]
      sat[(n + 1) * (Dx + 1) + m + 1] = sat[n * (Dx + 1) + m + 1] + row
    }
  }
  const box = (n0: number, n1: number, m0: number, m1: number) => {
    n0 = Math.max(n0, 0); n1 = Math.min(n1, R - 1)
    if (n1 < n0) return [0, 0]
    const sum = sat[(n1 + 1) * (Dx + 1) + m1 + 1] - sat[n0 * (Dx + 1) + m1 + 1]
      - sat[(n1 + 1) * (Dx + 1) + m0] + sat[n0 * (Dx + 1) + m0]
    return [sum, (n1 - n0 + 1) * (m1 - m0 + 1)]
  }
  const alpha = 10 ** (thresholdDb.value / 10)
  const [gr, gd] = GUARD
  const [wr, wd] = [GUARD[0] + TRAIN[0], GUARD[1] + TRAIN[1]]
  const out = new Uint8Array(R * D)
  for (let n = 0; n < R; n++) {
    for (let m = 0; m < D; m++) {
      const c = m + D
      const [outer, no] = box(n - wr, n + wr, c - wd, c + wd)
      const [inner, ni] = box(n - gr, n + gr, c - gd, c + gd)
      out[n * D + m] = p[n * D + m] > (alpha * (outer - inner)) / (no - ni) ? 1 : 0
    }
  }
  return out
})

const found = computed(() => {
  const s = scene.value
  if (!s || !cfarOn.value) return []
  return s.targets.map((t) => {
    const n0 = Math.round(t.range / s.rangeStep)
    const m0 = Math.round((t.speed - s.speedMin) / s.speedStep)
    for (let n = n0 - 1; n <= n0 + 1; n++)
      for (let m = m0 - 1; m <= m0 + 1; m++)
        if (n >= 0 && n < s.nRange && m >= 0 && m < s.nSpeed && detected.value[n * s.nSpeed + m]) return true
    return false
  })
})

const falseAlarms = computed(() => {
  const s = scene.value
  if (!s || !cfarOn.value) return 0
  let count = 0
  for (let n = 0; n < s.nRange; n++)
    for (let m = 0; m < s.nSpeed; m++) {
      if (!detected.value[n * s.nSpeed + m]) continue
      const range = n * s.rangeStep, speed = s.speedMin + m * s.speedStep
      const near = s.targets.some((t) => Math.abs(range - t.range) < 2.5 && Math.abs(speed - t.speed) < 2.5)
        || (Math.abs(speed) < 1.5 && range > 3)
      if (!near) count++
    }
  return count
})

// The color scale is pinned to the noise-free peak, so raising the noise lifts the floor.
const peakDb = computed(() => {
  if (!scene.value) return 0
  let peak = 0
  for (let k = 0; k < signal.length / 2; k++) peak = Math.max(peak, signal[2 * k] ** 2 + signal[2 * k + 1] ** 2)
  return 10 * Math.log10(peak)
})

function color(x: number): string {
  const v = Math.min(Math.max(x, 0), 1) * (VIRIDIS.length - 1)
  return VIRIDIS[Math.round(v)]
}

function draw() {
  const s = scene.value, el = canvas.value
  if (!s || !el) return
  const dpr = window.devicePixelRatio || 1
  el.width = W * dpr; el.height = H * dpr
  const ctx = el.getContext("2d")!
  ctx.setTransform(dpr, 0, 0, dpr, 0, 0)
  ctx.fillStyle = "#fff"; ctx.fillRect(0, 0, W, H)
  const pw = W - M.left - M.right, ph = H - M.top - M.bottom
  const cw = pw / s.nRange, ch = ph / s.nSpeed
  const p = power.value
  const top = peakDb.value
  for (let n = 0; n < s.nRange; n++)
    for (let m = 0; m < s.nSpeed; m++) {
      const dB = 10 * Math.log10(p[n * s.nSpeed + m] + 1e-30)
      ctx.fillStyle = color((dB - (top - DB_SPAN)) / DB_SPAN)
      ctx.fillRect(M.left + n * cw, M.top + (s.nSpeed - 1 - m) * ch, cw + 0.6, ch + 0.6)
    }
  if (cfarOn.value) {
    ctx.fillStyle = "#fff"
    for (let n = 0; n < s.nRange; n++)
      for (let m = 0; m < s.nSpeed; m++)
        if (detected.value[n * s.nSpeed + m]) {
          ctx.beginPath()
          ctx.arc(M.left + (n + 0.5) * cw, M.top + (s.nSpeed - 0.5 - m) * ch, 1.8, 0, 2 * Math.PI)
          ctx.fill()
        }
  }
  ctx.font = "15px sans-serif"
  s.targets.forEach((t, k) => {
    const x = M.left + (t.range / s.rangeStep + 0.5) * cw
    const y = M.top + (s.nSpeed - 0.5 - (t.speed - s.speedMin) / s.speedStep) * ch
    const ok = !cfarOn.value || found.value[k]
    ctx.strokeStyle = "#D55E00"; ctx.lineWidth = 2
    if (t.name !== "guardrail") { ctx.beginPath(); ctx.ellipse(x, y, 11, 9, 0, 0, 2 * Math.PI); ctx.stroke() }
    ctx.fillStyle = ok ? "#fff" : "#ff8a3d"
    ctx.fillText(ok ? t.name : `${t.name}: missed`, x + 14, y - (t.name === "guardrail" ? 8 : 4))
  })
  ctx.fillStyle = "#16202c"; ctx.strokeStyle = "#16202c"; ctx.lineWidth = 1
  ctx.strokeRect(M.left, M.top, pw, ph)
  ctx.font = "14px sans-serif"; ctx.textAlign = "center"
  for (let r = 0; r <= s.nRange * s.rangeStep; r += 20) {
    const x = M.left + (r / s.rangeStep) * cw
    ctx.fillText(String(r), x, M.top + ph + 17)
  }
  ctx.fillText("range [m]", M.left + pw / 2, H - 5)
  ctx.textAlign = "right"
  for (let v = -20; v <= 20; v += 10) {
    const y = M.top + (s.nSpeed - 0.5 - (v - s.speedMin) / s.speedStep) * ch
    ctx.fillText(String(v), M.left - 6, y + 5)
  }
  ctx.save(); ctx.translate(15, M.top + ph / 2); ctx.rotate(-Math.PI / 2); ctx.textAlign = "center"
  ctx.fillText("radial speed [m/s]", 0, 0); ctx.restore()
}

watch([power, detected, canvas], draw, { flush: "post" })
</script>

<template>
  <div class="rdmap">
    <canvas ref="canvas" :style="{ width: `${W}px`, height: `${H}px` }" role="img"
      :aria-label="`Range–Doppler map with noise ${noise.toFixed(2)}`" />
    <div v-if="status === 'missing'" class="rdmap-missing">map data not exported yet: {{ src }}</div>
    <div v-if="status === 'ready'" class="rdmap-controls">
      <label>noise σ <input v-model.number="logNoise" type="range" min="-1.7" max="0.3" step="0.02" />
        <span class="value">{{ noise.toFixed(2) }}</span></label>
      <label><input v-model="cfarOn" type="checkbox" /> CFAR</label>
      <label :class="{ off: !cfarOn }">threshold <input v-model.number="thresholdDb" type="range" min="4" max="20" step="0.5" :disabled="!cfarOn" />
        <span class="value">{{ thresholdDb.toFixed(1) }} dB</span> above the neighbors</label>
      <span v-if="cfarOn" class="value">false alarms: {{ falseAlarms }}</span>
    </div>
  </div>
</template>

<style>
.rdmap { display: flex; flex-direction: column; align-items: center; gap: 0.3rem; }
.rdmap canvas { border-radius: 4px; }
.rdmap-controls { display: flex; flex-wrap: wrap; gap: 0.4rem 1.2rem; align-items: center; font-size: 0.8rem; }
.rdmap-controls label { display: flex; align-items: center; gap: 0.35rem; }
.rdmap-controls input[type="range"] { width: 8rem; }
.rdmap-controls .value { font-variant-numeric: tabular-nums; opacity: 0.8; }
.rdmap-controls .off { opacity: 0.45; }
.rdmap-missing { font-size: 0.8rem; opacity: 0.7; }
</style>
