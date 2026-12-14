// The scenes the three demos start from. The check script reads the same values, so the numbers
// it prints are the numbers the slides show at their defaults.
import { type Fleet, type ColumnOptions, brakeTap, speedRamps } from "./car-following.ts"

export type Policy = "distance" | "timeGap"
const CAR = 4.5
const D0 = 2

/** notebooks/lecture08/string_stability.jl at its defaults: no clamps, as the deck's figures. */
export const COLUMN = {
  v0: 25,
  defaults: { n: 5, h: 1.8, distance: D0 + 1.8 * 25, tau: 0.5, k1: 0.2, k2: 0.5, decel: 3, brakeTime: 2 },
  fleet(policy: Policy, p: ColumnParams): Fleet {
    return {
      n: p.n, tau: p.tau, carLength: CAR, aMin: -Infinity, aMax: Infinity,
      law: { k1: p.k1, k2: p.k2, h: policy === "distance" ? 0 : p.h, d0: policy === "distance" ? p.distance : D0 },
    }
  },
  options(p: ColumnParams): ColumnOptions {
    return { v0: COLUMN.v0, leader: brakeTap(2, p.brakeTime, p.decel), duration: 60, dt: 0.01, sampleDt: 0.05 }
  },
}
export type ColumnParams = typeof COLUMN.defaults

export interface RingPreset { label: string; n: number; length: number; h: number; tau: number }

/** Sugiyama et al. 2008: 22 cars on a 230 m circuit. The set speed only caps the free flow. */
export const RING = {
  presets: [
    { label: "short gap", n: 22, length: 230, h: 0.5, tau: 0 },
    { label: "short gap + lag", n: 22, length: 230, h: 0.5, tau: 0.5 },
    { label: "h = 1.8 s + lag", n: 10, length: 230, h: 1.8, tau: 0.5 },
  ] as RingPreset[],
  fleet(p: { n: number; h: number; tau: number; k1?: number; k2?: number }): Fleet {
    return {
      n: p.n, tau: p.tau, carLength: CAR, aMin: -5, aMax: 2, speedMode: { kv: 0.5, vSet: 15 },
      law: { k1: p.k1 ?? 0.2, k2: p.k2 ?? 0.5, h: p.h, d0: D0 },
    }
  },
}

export interface SpringPreset { label: string; policy: Policy; k1: number; k2: number; h: number }

/** The lead of the gap-mode figure on `acc-modes`: 20 m/s, down to 16 over 6 s from 16 s, back from 34 s. */
export const SPRING = {
  v0: 20,
  duration: 62,
  /** constant distance: the time-gap rule's gap at 20 m/s */
  distance: D0 + 1.8 * 20,
  presets: [
    { label: "no damper", policy: "distance", k1: 0.2, k2: 0, h: 1.8 },
    { label: "under-damped", policy: "distance", k1: 0.2, k2: 0.15, h: 1.8 },
    { label: "well damped", policy: "timeGap", k1: 0.2, k2: 0.5, h: 1.8 },
  ] as SpringPreset[],
  fleet(p: { policy: Policy; k1: number; k2: number; h: number }): Fleet {
    return {
      n: 2, tau: 0, carLength: CAR, aMin: -3.5, aMax: 2,
      law: { k1: p.k1, k2: p.k2, h: p.policy === "distance" ? 0 : p.h, d0: p.policy === "distance" ? SPRING.distance : D0 },
    }
  },
  options(): ColumnOptions {
    return { v0: SPRING.v0, leader: speedRamps(-4, 16, 6, 4, 34), duration: SPRING.duration, dt: 0.01, sampleDt: 0.05 }
  },
}
