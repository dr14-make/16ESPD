# Lecture 7 (radar pulse compression): a Dyad model for a wasm slide

Toolchain checked: Dyad CLI 3.5.0 (`juliacomputing.dyad-studio-3.5.1`), Julia `+dyad-3.5.0`,
DyadInterface and DiscreteComponents 0.6.x from the repo's `Manifest.toml`. The wasm build itself
was not run (that is the `/dyad-wasm` skill's job); everything below stops at the native reference
the skill compares against.

**Bottom line: feasible, as a clocked matched filter.** `Lecture7.PulseCompressionBench` is the
slide's pulse-compression demo as one Dyad model: one received complex sample per 10 ms tick, a
100-tap FIR matched filter, rectangular pulse or LFM chirp, one or two targets, Doppler with the
slide's exaggeration, and noise. It compiles, simulates, and reproduces an independent
re-implementation to 5e-12. Stepped the way a page steps it (10 ms, nine inputs set before every
step) it runs 20 s of demo in 0.42 s natively, about 47× real time. The FMCW dechirp chain also
works in continuous time and is kept as a second, smaller model, but it costs 60 000 solver steps
per simulated second and would be a clock-free unit, which blockers #9 says has not built yet.

## 1. Which formulation

The tension: the slide's matched filter is a correlation over a window, and the physics is
nanosecond delays on GHz/MHz signals. Both are solved by the same two moves.

- **The echo is computed, not delayed.** For a point target the received signal is the
  transmitted waveform at the retarded time `t - 2R/c`. Every candidate evaluates the waveform
  there in closed form, so no delay line, no DDE, no stiff propagation. For an LFM chirp this is
  exact even in continuous time: the phase is quadratic, so
  `φ(t - τ) = φ(t) - 2π f(t) τ + π S τ²` (`dyad/Lecture7/PulseCompression.dyad:214`).
- **Time is a playback speed.** One sample, or one chirp, of radar time maps onto a stretch of
  simulation time chosen so a page sees it at a 10 ms communication step.

| | (a) FMCW dechirp, continuous | (b) clocked FIR matched filter | (c) closed-form correlation |
|---|---|---|---|
| Model | chirp, echo, mixer `tx·rx`, 2nd-order low-pass, beat tone | tick = sample; echo + noise per tick; FIR with the time-reversed conjugate pulse as taps | the correlation written as a formula of lag |
| Compiles, simulates in Dyad 3.5 | yes (`FmcwDechirp`, :179) | yes (`PulseCompressionBench`, :126) | not tried: no model left to step |
| Teaches the slide | the third bullet and `radar-theory` (beat = range); not rect vs chirp | the slide itself: rect c·τ/2 vs chirp c/(2B), noise, range–Doppler coupling, and the sweep | the curves, but nothing a page steps |
| Real time at 10 ms | 9× native margin with `rodas5p` | 47× native margin, solver idle | — |
| Wasm path | clock-free unit (blockers #9) | clocked unit, like the BEV that built | — |

**(b) is the one to build.** Its output at a tick *is* the correlation at the current lag, so
stepping it live is the demo's "sweep" button: the bottom trace grows sample by sample, and a
slider moved mid-sweep changes the rest of the trace, as it would on a radar.

## 2. The prototype

`dyad/Lecture7/PulseCompression.dyad`:

- `PulseCompressor@[input clk extends Discrete]` (:15). Complex baseband at 1 ns per sample
  (`dt`), 400 samples per pulse repetition (`pri`, a 45 m window), `n = 100` taps (pulses up to
  100 ns, the demo's slider range). The local sample index comes from the sampled simulation time,
  `kg = floor(time/Ts + 0.5)` (:82), because a self-contained tick counter loses its clock
  (`lecture-07-dyad-feasibility.md` §2). The echo of each target is the pulse at `t - 2R/c`, turned
  by `exp(j 2π f_d t)` (:84-99); the FIR is the `FIRFilter` pattern from DiscreteComponents,
  `rx@(clk-(i-1))` times a tap, materialized as an array and `sum`med (:100-110). `out_mag` is
  normalized so a noise-free echo peaks at 1, as in the slide; `range_axis` (:114) subtracts the
  filter latency `n - 1`, so plotting `out_mag` against `range_axis` reads range.
- Noise is a sine hash and Box–Muller in plain float math (:94-97), not `NormalNoise`:
  `seeded_randn` goes through StableRNG's tables and a UInt64 hash, both untested in WasmCodegen,
  and the hash is a pure function of the tick index, so a native and a wasm run draw the same
  numbers if `sin` is bit-identical (Julia's `sin` is Julia code, so it should be).
- `PulseCompressionBench` (:126): `PeriodicClock(dt = 0.01)`, `ContinuousClock` → `Sampler` →
  core (:152), every output through a `ZeroOrderHold` to a top-level `RealOutput`.
- `analysis PulseCompressionTransient` (:164): 12 s, three repetitions, `Tsit5`.

`FmcwDechirp` (:179) and `FmcwDechirpTransient` (:226): a 25.6 µs, 256 MHz chirp played 10⁵ times
slower (2.56 s per chirp), target at 30 m. The beat measured from zero crossings is
**20.01 Hz** against `2SR/c = 2 MHz → 20 Hz`, amplitude 0.96.

### Inputs and outputs for `/dyad-wasm`

The module is built from the analysis, not from these ports: see "The wasm build" below.

| Inputs (tunable parameters of the bench) | default | slide control |
|---|---|---|
| `lfm` | 0 | waveform switch, 0 plain pulse, 1 chirp |
| `tau` | 40e-9 s | τ, 5–100 ns |
| `bandwidth` | 300e6 Hz | B, 20–500 MHz |
| `range1` | 18 m | first target |
| `separation` | 4 m | gap to the second target |
| `two_targets` | 1 | second target on/off |
| `speed` | 0 m/s | radial speed, **positive receding** (the repo's `range_rate` convention; the slide's component uses positive closing, so the page negates) |
| `exaggeration` | 0 | Doppler × 10^x |
| `sigma` | 1 | noise, 1 = unit power per sample |

Outputs: `rx_re`, `rx_im` (received sample), `out_mag` (filter output), `range_axis` (m). The page
draws the received trace and the filter trace against `range_axis` and restarts both when
`range_axis` wraps.

## 3. Native reference

`scripts/lecture07_pulse_compression_reference.jl` builds the analysis's problem
(`DyadInterface.setup_analysis`), then steps it like a page: `step!` 10 ms, inputs set with `setp`
before every step, outputs read with `getsym`. The scripted input is one 4 s repetition per scene:

| t (s) | scene | strongest peaks, `range_axis` ≥ 0 |
|---|---|---|
| 0–4 | plain pulse, 40 ns, targets 18 and 22 m | one hump 15.1–24.0 m above half height: merged, c·τ/2 = 6 m |
| 4–8 | chirp, 300 MHz | 17.99 m and 22.03 m: resolved, c/(2B) = 0.5 m |
| 8–12 | chirp, σ = 3 | noise peaks as high as the targets (6.5 dB after the filter) |
| 12–16 | chirp, σ = 0, closing 30 m/s, Doppler × 10^3.5 | 17.09 m and 20.99 m: both read 0.97 m closer, the slide's `couplingOffset`; peak 0.82 of 1 |
| 16–20 | plain pulse, 10 ns | c·τ/2 = 1.5 m, but 10 dB after the filter against 16 dB at 40 ns: the 22 m peak stands out, the 18 m one is lost in noise |

Result: `retcode Success`, 2000 rows, written to
`docs/research_notes/data/lecture07_pulse_compression_reference.csv` (time, the nine inputs as
set for that step, the four outputs). A Python re-implementation of the same sampled model, noise
included, matches every row: max error 5.0e-12 in `out_mag`, 1.4e-10 in `rx`.

Timing (warm, this machine):

| | wall | simulated |
|---|---|---|
| package load + `setup_analysis` (mtkcompile) | 23 s | — |
| first stepped run (JIT) | 8 s | 20 s |
| warm stepped run, 2000 steps × 9 `setp` | **0.42 s** | 20 s |
| `solve`, Tsit5 / Rodas5P | 0.30 / 0.32 s | 12 s |
| `FmcwDechirp` `solve`, Tsit5 / Rodas5P | 0.26 / 0.56 s (210k / 322k steps) | 5.12 s |

### Gotchas found on the way

1. **A variable named `t` breaks the generated code**:
   `UndefVarError: t not defined in local scope … PulseCompressor_definition.jl:168`; MTK's
   independent variable is `t`. Named `tr` instead.
2. **`round` is not symbolic**: `round(x::BasicSymbolicImpl…; kws…) @ Base ./rounding.jl:481`.
   `floor(x + 0.5)` works, and `-floor(-x)` stands in for `ceil`.
3. **The clock ticks only inside the problem's tspan.** Stepping past `stop` returns
   `Success` with every output frozen at its last value. The reference builds the spec with
   `stop = STOP + STEP` (`scripts/lecture07_pulse_compression_reference.jl:34`).
4. **Summed steps miss ticks.** `step!(integ, 0.01, true)` 1200 times lands at 11.99999999999979,
   short of the tick at 12.0, so outputs lag a step and the last tick is lost. Stepping to
   `(i + 1) * STEP` exactly (:51) fixes it. A page that accumulates `t += dt` has the same problem;
   reading the sample index from `range_axis` instead of from time makes it harmless.

## 4. What I expect to break in wasm (per `blockers.md`)

- **No continuous state (new, untested).** The bench has zero unknowns: `prob.u0 === nothing`.
  Native Tsit5 and Rodas5P both accept it; whether `build_component` with `solver = "rodas5p"`
  does is unknown. If it does not, add one inert state to the bench
  (`variable z::Real`, `initial z = 0`, `der(z) = 0`).
- **#5 `MTKParameters` convert**: this is a clocked unit, so the `patches.jl` convert applies.
- **#6 tunables**: 113 scalar tunables including `Initial(…)`, far below the BEV's 3815, and
  `KEEP_TUNABLE` cuts them to the nine inputs. The 198 history samples (`rx@(clk-i)`) live in
  SynchToolkit's clock buffers; per #6 that buffer must stay full-size, which `KEEP_TUNABLE`
  respects.
- **#9 in-module initialization**: avoided, the unit is clocked and starts from the baked
  initialization. `FmcwDechirp` is clock-free and would hit it, though its initialization is two
  states with explicit values and no algebraic loop, the easiest case there is.
- **#11 observed outputs**: all four outputs are observed (`hold(…)`), so the `invokelatest`
  patch is needed; none is NaN at t = 0 (all start at 0).
- **Bound parameters**: the page sets the bench's `lfm` etc., which bind the core's copies.
  Natively `setp` on the bench parameter reaches the clocked equations (the scene changes above
  are in the CSV); the wasm unit must go through the same observed-parameter path.
- **Code size**: the 100-tap complex FIR unrolls to about 400 multiply-adds and 200 cos/sin per
  tick; at 100 ticks/s that is nothing for wasm, but `n` is structural and drives compile time.
  Lower it to 64 (τ ≤ 64 ns) if the build runs long.
- **Rodas5P on `FmcwDechirp`**: `build_unit.jl` fixes `solver = "rodas5p"`, which needs 63 000
  steps per simulated second on the dechirp chain because it must resolve the 2.5–5 kHz chirp
  and the mixer's sum tone. 9× native margin; wasm overhead could eat most of it. A smaller
  `slowdown` or a lower `f_start` (on screen) trades that back.

## The wasm build (2026-12-07)

**Built and verified.** `PulseCompressionTransient` exported with DyadWasm 0.10.1 (f030079) on dyad-lang's export
environment v4.5 (`pg/dyad-export-first-take` 17e0624b7), plain Julia 1.13.2: a 14.4 MB module in
684 s at 2.9 GB peak. Run in Node 24 for the five scenes above, each from t = 0, it matches Dyad
3.5's native run to 5.4e-16 of the peak in `out_mag` and exactly in `range_axis`, at 37× real time
(one 4 s sweep in about 27 ms). In Chrome a sweep takes 90–160 ms, with no console errors.

What changed from the plan above:

- DyadWasm 0.9.0 removed `build_component` and the co-simulation units. The module is the whole
  analysis: the page sets the nine scenario parameters and calls `solve_to(4.005)` for one sweep,
  instead of stepping and setting inputs between steps. Every slider move reruns the sweep.
- Outputs come from the clock partition, not named outputs: `disc_u(1, i, 6)` is `out_mag` and
  `disc_u(1, i, 7)` is `range_axis` for tick `i` (1–401). These indices are this build's; a model
  change can move them.
- `disc_u` traps on the partition's second buffer, the filter's tap arrays (values 34–37), so the
  loader's `run` throws. A page reads the scalar buffer with the raw exports instead.
- The library's exact compat pins (`BlockComponents = "=5.0.0"`, `=3.0.0` for the component
  libraries) do not resolve in the v4.5 environment; the build used a copy with them relaxed.
- Zero continuous states was not a problem; no inert state was needed.

Reproducing it: `scripts/lecture07_pulse_compression_wasm.jl` exports the module (in the export
environment), `scripts/lecture07_pulse_compression_scenes.jl` writes the per-scene native reference
`docs/research_notes/data/lecture07_pulse_compression_scenes.json` (Dyad 3.5), and
`scripts/lecture07_pulse_compression_check.mjs` compares the two in Node 24. The module itself is
not committed: 14.4 MB, rebuilt in about 11 minutes.
