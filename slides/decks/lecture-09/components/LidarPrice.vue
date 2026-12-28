<script setup lang="ts">
// RoboSense's average ADAS lidar price per unit: the yearly averages as a line, the last quarter
// as an open point, so the quarter does not read as a fifth year.
import { PRICES } from "../lib/sensor-maps"

const W = 620
const H = 380
const M = { left: 64, right: 24, top: 34, bottom: 40 }
const T0 = 2022, T1 = 2026, Y_MAX = 5000
const LIDAR = "#009E73", INK = "#16202c", GRAY = "#555555", GRID = "#e3e7eb"

const x = (t: number) => M.left + ((t - T0) / (T1 - T0)) * (W - M.left - M.right)
const y = (rmb: number) => H - M.bottom - (rmb / Y_MAX) * (H - M.top - M.bottom)
const fmt = (n: number) => n.toLocaleString("en-US")

const years = PRICES.filter((p) => !p.quarter)
const quarter = PRICES.find((p) => p.quarter)!
const line = years.map((p, k) => `${k ? "L" : "M"}${x(p.t)},${y(p.rmb)}`).join("")
const ariaLabel = `RoboSense average ADAS lidar price, RMB per unit: ${PRICES.map((p) => `${p.period} ${fmt(p.rmb)}`).join(", ")}`
</script>

<template>
  <svg :viewBox="`0 0 ${W} ${H}`" class="lidar-price" role="img" :aria-label="ariaLabel">
    <rect :width="W" :height="H" rx="4" fill="#fff" />
    <text style="font-size: 13px" :x="M.left - 8" :y="M.top - 16" :fill="GRAY">RMB per unit</text>
    <g style="font-size: 13px" :fill="GRAY" text-anchor="end">
      <template v-for="v in [0, 1000, 2000, 3000, 4000, 5000]" :key="v">
        <line :x1="M.left" :x2="W - M.right" :y1="y(v)" :y2="y(v)" :stroke="v ? GRID : GRAY" />
        <text :x="M.left - 8" :y="y(v) + 4">{{ fmt(v) }}</text>
      </template>
    </g>
    <g style="font-size: 14px" :fill="GRAY" text-anchor="middle">
      <text v-for="t in [2022, 2023, 2024, 2025]" :key="t" :x="x(t + 0.5)" :y="H - M.bottom + 22">{{ t }}</text>
    </g>

    <path :d="line" fill="none" :stroke="LIDAR" stroke-width="2" />
    <line :x1="x(years[years.length - 1].t)" :y1="y(years[years.length - 1].rmb)" :x2="x(quarter.t)" :y2="y(quarter.rmb)"
      :stroke="LIDAR" stroke-width="1.5" stroke-dasharray="4 3" />
    <g v-for="p in years" :key="p.period">
      <circle :cx="x(p.t)" :cy="y(p.rmb)" r="5" :fill="LIDAR" stroke="#fff" stroke-width="2">
        <title>{{ p.period }}: about {{ fmt(p.rmb) }} RMB · {{ p.source.label }}</title>
      </circle>
      <text style="font-size: 14px" :x="x(p.t)" :y="y(p.rmb) - 12" text-anchor="middle" :fill="INK">{{ fmt(p.rmb) }}</text>
    </g>
    <circle :cx="x(quarter.t)" :cy="y(quarter.rmb)" r="5" fill="#fff" :stroke="LIDAR" stroke-width="2">
      <title>{{ quarter.period }}: about {{ fmt(quarter.rmb) }} RMB · {{ quarter.source.label }}</title>
    </circle>
    <text style="font-size: 14px" :x="x(quarter.t) + 6" :y="y(quarter.rmb) + 24" text-anchor="end" :fill="INK">{{ quarter.period }}: {{ fmt(quarter.rmb) }}</text>
  </svg>
</template>

<style>
.lidar-price { width: 100%; max-width: 620px; }
</style>
