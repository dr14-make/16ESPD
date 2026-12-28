// Prints the numbers the weather-demo notes quote, from the same table the demo draws, and checks
// the range laws against the research note's model tables (Part 3, A4):
//   node decks/lecture-09/lib/check-weather.ts      (from slides/; Node ≥ 22.18 strips types)
// The notes quote: clear radar 200 m, lidar 200 m, camera 150 m; heavy rain costs everyone 10–20 %;
// dense fog leaves radar untouched, the camera about V = 50 m, the lidar about 30 m; night halves the
// camera only; low sun blinds the camera only.
import {
  CONDITIONS, SENSORS, extinction, fogExtinction, rain77GHz, rainNearIr, rangeLaw, reach,
} from "./weather.ts"

const pad = (s: string, n: number) => s.padEnd(n)

console.log("Reach per condition, m (% of clear); * marks an estimate")
console.log(`  ${pad("", 30)}${SENSORS.map((s) => pad(s.label, 16)).join("")}`)
for (const condition of CONDITIONS) {
  const cells = SENSORS.map((s) => {
    const cell = condition.cells[s.id]
    return pad(`${reach(s, condition).toFixed(0)} m (${(100 * cell.factor).toFixed(0)} %)${cell.estimate ? "*" : ""}`, 16)
  })
  console.log(`  ${pad(condition.label, 30)}${cells.join("")}`)
}

const failures: string[] = []
function expect(what: string, got: number, want: number) {
  const ok = Math.abs(got - want) <= 1
  if (!ok) failures.push(`${what}: ${got.toFixed(1)} m, research note ${want} m`)
  return `${got.toFixed(0)} m${ok ? "" : ` (note: ${want} m)`}`
}

console.log("\nRange laws from A2 against A4's model tables, 200 m clear")
const fog: [number, number][] = [[1000, 134], [500, 106], [200, 70], [100, 48], [50, 31], [30, 22]]
console.log(`  lidar in fog: ${fog.map(([v, want]) => `V ${v} m → ${expect(`lidar, V ${v} m`, rangeLaw(200, fogExtinction(v), 2), want)}`).join(", ")}`)
const radarRain: [number, number][] = [[4, 187], [10, 177], [25, 162], [50, 146], [100, 127]]
console.log(`  radar in rain: ${radarRain.map(([r, want]) => `${r} mm/h → ${expect(`radar, ${r} mm/h`, rangeLaw(200, extinction(rain77GHz(r)), 4), want)}`).join(", ")}`)
const lidarRain: [number, number][] = [[4, 176], [10, 162], [25, 143], [50, 126]]
console.log(`  lidar in rain: ${lidarRain.map(([r, want]) => `${r} mm/h → ${expect(`lidar, ${r} mm/h`, rangeLaw(200, extinction(rainNearIr(r)), 2), want)}`).join(", ")}`)

if (failures.length > 0) {
  console.error(`\n${failures.join("\n")}`)
  process.exit(1)
}
