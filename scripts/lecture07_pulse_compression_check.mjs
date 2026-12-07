// Checks the wasm module against the native scenes, in Node 24:
//   node scripts/lecture07_pulse_compression_check.mjs <module.wasm> <scenes.json> <DyadWasm>/ts/src/loader-wcg.mjs
import { readFileSync } from "node:fs"
import { pathToFileURL } from "node:url"
const [wasm, ref, loader] = process.argv.slice(2)
const { hostImports, readManifest } = await import(pathToFileURL(loader).href)
const native = JSON.parse(readFileSync(ref, "utf8"))
const t0 = performance.now()
const mod = await WebAssembly.compile(readFileSync(wasm))
const m = readManifest(mod)
const { exports: x } = await WebAssembly.instantiate(mod, hostImports())
console.log(`compile + instantiate ${(performance.now() - t0).toFixed(0)} ms`)
// disc_u traps on the partition's second buffer (the tap arrays), so read the scalars only.
const SCALARS = 33
function run(params) {
  for (const p of m.params) x.set_param(p.index, params[p.name] ?? p.default)
  x.solve_to(4.005)
  const len = x.disc_len(1)
  return Array.from({ length: len }, (_, i) => Array.from({ length: SCALARS }, (_, j) => x.disc_u(1, i + 1, j + 1)))
}
const ticks = (rows) => rows  // tick i holds what the native run holds over ((i-1)·10 ms, i·10 ms)
const maxErr = (rows, j, ref) => Math.max(...ref.map((v, k) => Math.abs(ticks(rows)[k][j] - v)))
const rows0 = run(native[0].params)
const best = (key) => [...Array(SCALARS).keys()].map((j) => [j, maxErr(rows0, j, native[0][key])]).sort((a, b) => a[1] - b[1])[0]
const [jm, em] = best("out_mag"), [jr, er] = best("range_axis")
console.log(`out_mag = value ${jm + 1} (err ${em.toExponential(2)}), range_axis = value ${jr + 1} (err ${er.toExponential(2)})`)
let wall = 0
for (const [i, r] of native.entries()) {
  const s = performance.now(); const rows = run(r.params); wall += performance.now() - s
  const peak = Math.max(...r.out_mag)
  console.log(`scene ${i + 1}: retcode ${m.retcodes[x.retcode()]}, ${rows.length} ticks, max |Δout_mag|/peak ${(maxErr(rows, jm, r.out_mag) / peak).toExponential(2)}, max |Δrange| ${maxErr(rows, jr, r.range_axis).toExponential(2)} m`)
}
console.log(`real-time factor ${(native.length * 4 / (wall / 1000)).toFixed(1)}× (${native.length * 4} s simulated in ${wall.toFixed(0)} ms)`)
