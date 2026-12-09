"""
Brake or steer: the distance to stop in front of a standing obstacle against the distance to
swerve past it by one lane width, as on the Lecture 8 slides.

    s_brake = v² / (2 a_x)        s_steer = v √(2 w / a_y)

`a_x` is the braking deceleration and `a_y` the lateral acceleration of the swerve, at constant
forward speed. The slides and `crossover_speed(μ)` set both to the full tire grip, `μ g`; the
keyword methods take them separately. Speeds are in m/s, distances in meters. Notebook `06-brake-or-steer.pluto.jl` draws the figure and
`test/lecture08_brake_or_steer.jl` checks the crossover.
"""
module BrakeOrSteer

export G, LANE_WIDTH, MU_DRY, MU_WET, braking_distance, swerve_distance, crossover_speed, kmh

const G = 9.81
"Lateral offset to clear the obstacle: one motorway lane."
const LANE_WIDTH = 3.5
"Tire–road friction assumed for dry asphalt in this example."
const MU_DRY = 0.9
"Tire–road friction assumed for wet asphalt in this example."
const MU_WET = 0.5

"Distance to stop from `v` at a constant deceleration `a_x`."
braking_distance(v; a_x) = v^2 / (2a_x)

"Distance traveled while moving sideways by `w` at a constant lateral acceleration `a_y`."
swerve_distance(v; a_y, w = LANE_WIDTH) = v * sqrt(2w / a_y)

"""
    crossover_speed(; a_x, a_y, w = LANE_WIDTH)
    crossover_speed(μ; w = LANE_WIDTH, g = G)

The speed where braking and swerving need the same distance, `2 a_x √(2 w / a_y)`; with
`a_x = a_y = μ g` it is `2 √(2 w μ g)`.
"""
crossover_speed(; a_x, a_y, w = LANE_WIDTH) = 2a_x * sqrt(2w / a_y)
crossover_speed(μ; w = LANE_WIDTH, g = G) = crossover_speed(; a_x = μ * g, a_y = μ * g, w)

"Speed in m/s to km/h."
kmh(v) = 3.6v

end # module
