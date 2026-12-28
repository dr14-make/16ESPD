// The car students built over the semester as one block diagram: each lecture's piece once, in its
// place in the sense → decide → act chain, plus the CAN bus every arrow between control units rides.

export type Stage = "sense" | "decide" | "act" | "bus"

export interface Piece {
  id: string
  label: string
  detail: string
  // null for a part the car needs that no lecture built
  lecture: number | null
  stage: Stage
}

export const PIECES: Piece[] = [
  { id: "sense", label: "sensors and tracker", detail: "radar and camera into a tracker", lecture: 7, stage: "sense" },
  { id: "plan", label: "planning, takeover rule", detail: "follow, change lane, stop, or hand back", lecture: 9, stage: "decide" },
  { id: "adas", label: "ACC, AEB, lane keeping", detail: "acceleration and steering requests", lecture: 8, stage: "decide" },
  { id: "cruise", label: "cruise control", detail: "speed loop → torque", lecture: 1, stage: "decide" },
  { id: "hybrid", label: "hybrid", detail: "splits the torque between the two", lecture: 5, stage: "act" },
  { id: "engine", label: "engine", detail: "throttle, fuel, spark", lecture: 2, stage: "act" },
  { id: "edrive", label: "electric drive", detail: "machine, inverter", lecture: 4, stage: "act" },
  { id: "brakes", label: "brakes, ABS and ESP", detail: "pressure on each wheel", lecture: 3, stage: "act" },
  { id: "steering", label: "steering", detail: "the angle lane keeping asks for", lecture: null, stage: "act" },
  { id: "can", label: "CAN bus", detail: "every arrow between control units is a frame on it", lecture: 6, stage: "bus" },
]

export const LECTURES: Record<number, string> = {
  1: "Control systems and PID",
  2: "Engine control systems",
  3: "Brakes and stability control",
  4: "The battery-electric car",
  5: "Hybrids",
  6: "CAN bus",
  7: "Sensors and tracking",
  8: "Driver assistance",
  9: "Autonomy",
}

export const piece = (id: string): Piece => {
  const p = PIECES.find((q) => q.id === id)
  if (!p) throw new Error(`no piece ${id}`)
  return p
}

// The order the course close's speaker notes read the blocks in.
export const byLecture = (): Piece[] => PIECES.filter((p) => p.lecture !== null).sort((a, b) => a.lecture! - b.lecture!)
