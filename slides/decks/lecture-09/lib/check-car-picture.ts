// Prints the car-in-one-picture blocks by lecture, and fails unless every lecture from 1 to 9 has
// exactly one block:
//   node decks/lecture-09/lib/check-car-picture.ts      (from slides/; Node ≥ 22.18 strips types)
import { byLecture, PIECES } from "./car-picture.ts"

const failures: string[] = []

for (const p of byLecture()) console.log(`  L${p.lecture}  ${p.stage.padEnd(6)}  ${p.label}: ${p.detail}`)

for (let n = 1; n <= 9; n++) {
  const hits = PIECES.filter((p) => p.lecture === n).length
  if (hits !== 1) failures.push(`Lecture ${n}: ${hits} blocks, expected 1`)
}
const ids = new Set(PIECES.map((p) => p.id))
if (ids.size !== PIECES.length) failures.push("duplicate block ids")

if (failures.length > 0) {
  console.error(`\n${failures.join("\n")}`)
  process.exit(1)
}
