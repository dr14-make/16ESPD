<script setup lang="ts">
// A typical radar, lidar and camera on a top-down car, each reach drawn as a fan from the front
// bumper. The slider steps through the research note's conditions; a dashed arc keeps the clear
// reach in view. Reach is to scale; the fan angles and the car are not.
import { computed, onMounted, ref, watch } from "vue"
import { CONDITIONS, SENSORS, type Sensor, type SensorId, reach } from "../lib/weather"

const W = 1180
const H = 480
const X0 = 70
const SX = (W - X0 - 130) / 200
const CY = 228
const COLOR: Record<SensorId, string> = { radar: "#0072B2", lidar: "#009E73", camera: "#E69F00" }
// Drawn half-angles, deg: real ones (lidar ±60°) would not fit the slide.
const HALF: Record<SensorId, number> = { lidar: 11, camera: 7.5, radar: 4 }
const DRAW_ORDER: SensorId[] = ["lidar", "camera", "radar"]
const INK = "#16202c", GRAY = "#555555"

const step = ref(0)
const canvas = ref<HTMLCanvasElement | null>(null)
const condition = computed(() => CONDITIONS[step.value])
const sensor = (id: SensorId) => SENSORS.find((s) => s.id === id)!

function rangeText(s: Sensor): string {
  const cell = condition.value.cells[s.id]
  return `${s.label} ${reach(s, condition.value).toFixed(0)} m${cell.estimate ? "*" : ""}`
}

function wedge(ctx: CanvasRenderingContext2D, r: number, half: number) {
  const a = (half * Math.PI) / 180
  ctx.beginPath()
  ctx.moveTo(X0, CY)
  ctx.arc(X0, CY, r * SX, -a, a)
  ctx.closePath()
}

function label(ctx: CanvasRenderingContext2D, text: string, x: number, y: number, color: string) {
  ctx.lineWidth = 4
  ctx.strokeStyle = "#fff"
  ctx.strokeText(text, x, y)
  ctx.fillStyle = color
  ctx.fillText(text, x, y)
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
  ctx.lineJoin = "round"

  ctx.fillStyle = GRAY
  ctx.font = "14px sans-serif"
  ctx.textAlign = "center"
  const axis = H - 34
  ctx.fillRect(X0, axis, 200 * SX, 1)
  for (let m = 0; m <= 200; m += 50) {
    ctx.fillRect(X0 + m * SX - 0.5, axis - 5, 1, 10)
    ctx.fillText(`${m} m`, X0 + m * SX, axis + 18)
  }

  for (const id of DRAW_ORDER) {
    const s = sensor(id)
    const r = reach(s, condition.value)
    if (r < s.clear) {
      ctx.strokeStyle = COLOR[id]
      ctx.globalAlpha = 0.6
      ctx.lineWidth = 1.5
      ctx.setLineDash([6, 5])
      wedge(ctx, s.clear, HALF[id])
      ctx.stroke()
      ctx.setLineDash([])
      ctx.globalAlpha = 1
    }
    ctx.fillStyle = COLOR[id]
    ctx.globalAlpha = 0.2
    wedge(ctx, r, HALF[id])
    ctx.fill()
    ctx.globalAlpha = 1
    ctx.strokeStyle = COLOR[id]
    ctx.lineWidth = 2.5
    wedge(ctx, r, HALF[id])
    ctx.stroke()
  }

  // lidar above its fan, camera below, radar at its tip: apart in every condition
  ctx.font = "bold 16px sans-serif"
  ctx.textAlign = "left"
  for (const id of DRAW_ORDER) {
    const s = sensor(id)
    const r = reach(s, condition.value) * SX
    const a = (HALF[id] * Math.PI) / 180
    const x = X0 + r * Math.cos(a)
    const y = id === "radar" ? CY : CY + (id === "lidar" ? -1 : 1) * (r * Math.sin(a) + 13)
    label(ctx, rangeText(s), id === "radar" ? X0 + r + 8 : x + 4, y, COLOR[id])
  }

  ctx.fillStyle = "#3b4652"
  ctx.beginPath()
  ctx.roundRect(X0 - 58, CY - 13, 58, 26, 7)
  ctx.fill()
  ctx.fillStyle = "#9fb3c8"
  ctx.fillRect(X0 - 22, CY - 10, 8, 20)

  ctx.fillStyle = INK
  ctx.font = "bold 17px sans-serif"
  ctx.textAlign = "left"
  ctx.fillText(condition.value.label, 6, 18)
  ctx.fillStyle = GRAY
  ctx.font = "13px sans-serif"
  ctx.fillText("reach to scale · fan angles and car not to scale", 6, 40)
}

watch([condition, canvas], draw, { flush: "post" })
onMounted(draw)
</script>

<template>
  <div class="weather">
    <canvas ref="canvas" :style="{ width: `${W}px`, maxWidth: '100%' }" role="img"
      :aria-label="`Top view of a car with a typical radar, lidar and camera, ${condition.label}: ${SENSORS.map(rangeText).join(', ')}`" />
    <div class="weather-basis">{{ condition.basis }}</div>
    <div class="weather-slider">
      <input v-model.number="step" type="range" min="0" :max="CONDITIONS.length - 1" step="1" aria-label="condition" />
      <div class="ticks" :style="{ gridTemplateColumns: `repeat(${CONDITIONS.length}, 1fr)` }">
        <button v-for="(c, k) in CONDITIONS" :key="c.id" :class="{ on: k === step }" @click="step = k">{{ c.short }}</button>
      </div>
    </div>
    <div class="weather-legend">
      <span>typical values, not any brand</span>
      <span><i class="ghost" /> clear-weather reach</span>
      <span>lidar on a dark (10 %) target; 905 and 1550 nm lose the same</span>
      <span>* estimate, no published number</span>
    </div>
  </div>
</template>

<style>
.weather { display: flex; flex-direction: column; align-items: center; gap: 0.35rem; }
.weather canvas { border-radius: 4px; }
.weather-basis { font-size: 1rem; opacity: 0.75; min-height: 1.2rem; }
.weather-slider { width: 56rem; display: flex; flex-direction: column; }
.weather-slider input[type="range"] { width: calc(100% - 8rem); margin: 0 4rem; }
.weather-slider .ticks { display: grid; }
.weather-slider button { font-size: 0.95rem; opacity: 0.6; }
.weather-slider button.on { opacity: 1; font-weight: bold; }
.weather-legend { display: flex; flex-wrap: wrap; gap: 0.2rem 1rem; justify-content: center; font-size: 0.9rem; opacity: 0.85; }
.weather-legend .ghost { display: inline-block; width: 1.4rem; height: 0; vertical-align: middle; margin-right: 0.2rem; border-top: 2px dashed #555; }
</style>
