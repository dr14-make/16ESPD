# Lecture 7 (sensors and tracking): Dyad feasibility

Toolchain checked: Dyad CLI 3.5.0 (VS Code extension `juliacomputing.dyad-studio-3.5.1`),
Julia `+dyad-3.5.0`, ModelingToolkit 11.45.3, ModelingToolkitBase 1.77.3, DyadInterface 7.5.1,
DiscreteComponents 0.6.2, BlockComponents 5.0.0 (`Manifest.toml`).

**Bottom line: everything works in pure Dyad.** A throwaway model was compiled and simulated. It
had a radar at 20 Hz and a pinhole camera at 30 Hz, both with seeded Gaussian noise, and a 2-state
Kalman filter at 100 Hz with gated updates and a camera dropout window (see "Proof" below). No Julia
helper function and no notebook-side filter are needed.

## 1. How the repo already does sampled behavior

Two styles are in use, and both compile to MTK clocked partitions.

- **Block style.** A `DiscreteComponents.PeriodicClock(dt = …)` feeds a `Sampler`, then a clocked
  block, then a `ZeroOrderHold` back to continuous time. The clock is attached by naming
  `clock.y` in the sampler's `connect`. Examples:
  - `dyad/Lecture1/SampledCruiseLoop.dyad:14-18,45` (discrete PID)
  - `dyad/Driver.dyad:14-25` (`ClockedDriver`)
  - `dyad/Vehicle/Planar/CanTx.dyad:56-76` (`CanLink`: PeriodicClock, Sampler, CanPack,
    UnitDelay, ZeroOrderHold)
  - `dyad/Vehicle/Electric/SoCEstimator.dyad:31-113` (UnitDelay-based state machine)
- **Equation style.** The component is declared as `component X@[input clk extends Discrete]`.
  Its ports are `RealInput@[clk]()` and its equations use `x@clk` and `x@(clk-1)`, with
  `initial x@(clk-1) = …` for history. This is the template for the Kalman filter. Examples:
  - `dyad/Vehicle/ABSController.dyad:101-159` (`ABSModulatorDiscrete`, a full state machine)
  - `dyad/Vehicle/ABSController.dyad:178-203` (wheel-only reference-speed estimator)
  - `dyad/Vehicle/Planar/CanTx.dyad:44-54` (`CanPack`)
  - `dyad/HumanDriver.dyad:2-15`, which calls a Julia function on the clock
- **Multirate already ships.** `dyad/HandsOn06/WiringNodes.dyad:10,334,2062-2064` mixes
  `dashboard_period = 0.1` with `chassis_period = 0.01` in one model. Each rate crosses through
  ZeroOrderHold to continuous time.
- **Gotcha seen in the repo and in the probe.** A clock source's `y` is an ordinary signal
  connector. Connecting one `clock.y` to two sampler paths merges them, and the compiler then
  fails with "two inner output connectors in the same connection set". The repo works around this
  in two ways:
  - `ClockPropagator`, in `dyad/ScriptedDriver.dyad:6-9,36-40`
  - one clock per path, in `dyad/Vehicle/Planar/BrakeWheelEstimator.dyad:18-21`
- **No `ShiftIndex` or `when` is needed.** Dyad's `@(clk-1)` lowers to MTK `Shift(t, -1)`. Clocked
  models must be run through a Dyad `analysis … extends TransientAnalysis` (DyadInterface). A
  plain `mtkcompile` + `ODEProblem` throws `HybridSystemNotSupportedException` (verified).

**Verdict: works.**

## 2. Discrete-time Kalman filter in Dyad

**Most plausible form:** a pure Dyad clocked component with scalar states. It holds `gap` and
`rate`, plus the covariance as three scalars `p11, p12, p22` (P is symmetric). The predict step is
written as scalar equations. The update is done as **sequential scalar measurement updates**
(radar range, then camera range; radar range rate the same way). Each innovation variance S is
then a scalar, so no matrix inverse is needed. This is the same pattern as the alpha-beta filter
in DiscreteComponents, which is a steady-state 2-state Kalman filter (`filters.dyad:298-330` in
the installed package; listed in `agent_resources/stdlib_reference/DiscreteComponents.md`).

Core equations, compiled and run (probe file `dyad/probe.dyad` in the scratchpad):

```
component KF2@[input clk extends Discrete]
  ...
  structural parameter Ts::Real = SampleTime()
relations
  initial gap@(clk-1) = d0
  initial p11@(clk-1) = 100.0
  ...
  xp1@clk  = gap@(clk-1) + Ts * rate@(clk-1)
  pp11@clk = p11@(clk-1) + 2*Ts*p12@(clk-1) + Ts^2*p22@(clk-1) + q*Ts^3/3
  pp12@clk = p12@(clk-1) + Ts*p22@(clk-1) + q*Ts^2/2
  pp22@clk = p22@(clk-1) + q*Ts
  k1@clk   = vr@clk * pp11@clk / (pp11@clk + sigma_r^2)      # vr = 0 skips the update
  xa1@clk  = xp1@clk + k1@clk * (zr@clk - xp1@clk)
  pa11@clk = (1 - k1@clk) * pp11@clk
  ...
  rc@clk   = (sigma_px * xa1@clk^2 / (f*h))^2                 # camera variance ~ d^4
  l1@clk   = vc@clk * pa11@clk / (pa11@clk + rc@clk)
  gap@clk  = xa1@clk + l1@clk * (zc@clk - xa1@clk)
  p11@clk  = (1 - l1@clk) * pa11@clk
  ...
end
```

### Alternatives considered

- **Matrix form.** Array clocked variables and `x@clk = A * x@(clk-1) + …` are supported, per
  https://help.juliahub.com/dyad/dev/tutorials/discrete-arrays.html and
  `DiscreteStateSpace` in DiscreteComponents' `discrete_primitives.dyad:382-412`. The same page
  lists these limits:
  - "a clock cannot be attached to an array connection"
  - "an element equation cannot read another element of the same array at the same tick"

  Transpose and inverse are not documented. The scalar form avoids all of this and reads better
  on a slide. **Use the scalar form.**
- **A Julia function called from Dyad.** This works: `@register_symbolic` is used in
  `dyad/definitions.jl:18-19` and called in `dyad/HumanDriver.dyad:12-14`. But Dyad has no tuple
  destructuring, and a registered function returning an array is evaluated once per element in
  code compiled with `stkcompile` (https://help.juliahub.com/dyad/dev/tutorials/discrete-external-functions.html).
  It would also hide the very equations students are meant to write. Not needed.
- **Continuous Kalman–Bucy filter.** It could be built from `der()` equations, but it is not
  needed. It would also lose the "update only when a sample arrives" story that L9 relies on.

**Multirate.** Each sensor runs on its own `PeriodicClock`. The filter runs on a faster base
clock (100 Hz). `DiscreteComponents.Latest` carries each sensor value onto the filter clock
without the extra one-tick delay of ZeroOrderHold→Sampler (`discrete_primitives.dyad:195-220`;
https://help.juliahub.com/dyad/dev/manual/language/discrete-time.html).

To know whether a measurement is fresh, each sensor also emits its **sampled timestamp**. The
timestamp comes from `ContinuousClock` and a `Sampler` on the sensor's clock, and passes through
`Latest` like the measurement. The filter then sets the gate as
`v@clk = ifelse(n@clk > n@(clk-1), 1, 0)`.

A tick counter inside the sensor does **not** work. An equation such as `n@clk = n@(clk-1) + 1`
reads no clocked input, so it forms its own partition with no clock. MTK then rejects it: "Found
a clock partition that must be discrete … but does not have any associated clock" (verified).

The compiler prints an `invalid-clock-usage` warning from inside `Latest` itself. The warning is
harmless.

A simpler alternative is a single 100 Hz clock with decimation flags, for example
`valid = mod(tick, 5) == 0`. It avoids `Latest` but is less faithful.

**Verdict: works.**

## 3. Reproducible measurement noise

DiscreteComponents ships `NormalNoise` and `UniformNoise`. Both are clocked and seeded, with
parameters `seed`, `sigma`/`mu` and `l`/`u`. The draw is `StableRNG` keyed on `(seed, t)`, so it
is a pure function of seed and sample time:
- installed package `dyad/noise.dyad`
- installed package `src/utils.jl:49-60`
- `agent_resources/stdlib_reference/DiscreteComponents.md`

`SampleWithADEffects` bundles sampler, noise and quantizer in one block.

In the probe, the radar noise was bit-identical across two runs. The filter output differed by at
most 3e-14, which is floating-point rounding.

What the repo has today:
- `dyad/Lecture1/MeasurementNoise.dyad:1-40`: deterministic **sum of sines**, deliberately not
  random, so executed notebooks stay stable. Used in `dyad/Lecture1/NoisyCruiseLoop.dyad:49`.
- `docs/lecture-02-sensors-research.md`: only a timing-jitter figure (line 167); no random-noise
  machinery.
- Nothing random in the CAN blocks.

`NormalNoise` is the first truly random source the course would use. It keeps the same
reproducibility guarantee, as long as each sensor gets a fixed `seed` (and a distinct one per
sensor).

**Verdict: works.**

## 4. Dropouts and intermittent measurements (L9)

The gain is multiplied by a 0/1 validity flag: `K = v * P H' / S`. When `v = 0` the update is
skipped: state and covariance pass through the predict step only, and P grows.

The flag can be any combination of three things:
- the freshness flag from §2
- a dropout schedule, either from sampled time or from a sampled `BlockComponents.Sources.Pulse`
- a scenario parameter (`camera_on`, `radar_on`)

Measured in the probe over 12 s:
- 240 radar updates (20 Hz)
- 270 camera updates (360 minus 90 removed by a 6–9 s dropout window), and 0 inside the window
- the mean of `p11` rose during the dropout (0.052 vs 0.045 before and 0.034 after) while the
  radar kept the estimate bounded

For "camera-only" in L9, set `radar_on = 0`.

**Verdict: works.**

## 5. Pinhole projection

Under the flat-ground assumption, the bottom edge of the lead car lands at pixel row
`v = f·h/d + noise`, measured from the horizon. Inverting gives `d = f·h/max(v, v_min)`.

Both are plain clocked algebra (probe `CameraCore`). The only care needed is to guard the
division near the horizon (`max(v, 1)`).

First-order error propagation gives `σ_d ≈ d²·σ_v/(f·h)`. The filter uses this as a
state-dependent R: `rc = (σ_px·d²/(f·h))²`, evaluated at the predicted gap.

**Verdict: works.**

## 6. Recommended split

Everything simulated stays in Dyad, in a new `dyad/Lecture7/` (with a `HandsOn07/` scaffold).

| Block | Form |
|---|---|
| `LeadCarScenario` | continuous; ego plus lead car on a straight road, lead brakes and accelerates (reuse longitudinal car or a point mass) |
| `RadarSensor` | wrapper: own `PeriodicClock`, `Sampler` (range and range rate), `NormalNoise` ×2, `ClockPropagator`, timestamp sampler; clocked core adds noise; parameters `period`, `sigma_r`, `sigma_rr`, `seed`, `on` |
| `CameraSensor` | same wrapper; clocked core does pinhole forward model, pixel noise, optional row quantization (`floor`), inversion |
| `LidarSensor` (optional) | same wrapper at 10 Hz, small sigma, no rate output |
| `KalmanFilter2` | `@[input clk extends Discrete]`, scalar form above, sequential gated updates; students write predict plus one update in the hands-on |
| `Latest` ×(2 per sensor) | carry measurement and timestamp onto the filter clock |
| L8 ACC | consumes `ZeroOrderHold(kf.gap)` / `kf.rate`, or stays on the filter clock |

For a Pluto/notebook card, use it only for what is not simulation:
- the pinhole geometry picture and the `σ_d ∝ d²` plot
- NIS/NEES consistency plots
- a Q/R tuning slider that reruns the Dyad analysis and plots error bands

Plots read signals via `symbolic_container(r)`, as in `test/lecture06_plausibility.jl:8-20`.

Pitfalls to brief the hands-on with:
1. One clock source per sampled path. Fan out with `ClockPropagator`.
2. Every clocked equation must read a clocked input. Self-contained counters lose their clock.
3. Run through a `TransientAnalysis`, not raw `mtkcompile`.
4. Give `initial x@(clk-1)` for every state and for each input read at `@(clk-1)`.

## Proof

The throwaway package lives in
`/tmp/claude-1000/-home-dr14-CVUT-VehicleSystemsComponents/78c0c428-c2ba-45b7-8344-1e08a8401732/scratchpad/KFProbe`.
It holds `dyad/probe.dyad` and `../run_probe.jl`, and uses the repo's Manifest.

It was compiled with `node ~/.vscode/extensions/juliacomputing.dyad-studio-3.5.1/out/dyad-cli.js compile .`
and run with `julia +dyad-3.5.0 --project=.`.

Results:
- `retcode = Success`
- gap error vs truth (30 ± 10 m sine) within ±0.45 m over 12 s, including the camera dropout
- precompile plus simulation took under a minute on the warm depot
