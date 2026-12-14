isdefined(Main, :VehicleSystemsComponents) || @eval using VehicleSystemsComponents
isdefined(@__MODULE__, :VehicleSystemsComponents) || @eval import Main.VehicleSystemsComponents
using DyadInterface: symbolic_container
using ModelingToolkit: substitute_component

const Lane08 = VehicleSystemsComponents.HandsOn08
const lane_previews = (short = 4.0, reference = 12.0, long = 30.0)

"""
    lane_run(L = 12.0; controller = nothing)

Run the curved road with look-ahead `L`. `controller = MyCar.StarterLaneKeeper` steers with a
student's own block in the starter scene; without it, `ReferenceLaneKeeper` steers.
"""
function lane_run(L = lane_previews.reference; controller = nothing)
    isnothing(controller) &&
        return Lane08.ReferenceLaneTransient(model = Lane08.ReferenceLaneScene(name = :scene, L = L))
    scene = Lane08.StarterLaneScene(name = :scene, L = L)
    Lane08.StarterLaneTransient(model = substitute_component(scene, scene.keeper => controller(name = :keeper)))
end

function lane_trace(result)
    sol, m = result.sol, symbolic_container(result)
    string(sol.retcode) == "Success" || error(string(sol.retcode))
    s = sol[m.lane.station]
    last(s) >= 1400 || error("Did not reach the end of the road")
    i = findall(<=(1400), s)
    surface = VehicleSystemsComponents.road_grip(joinpath(@__DIR__, "..", "assets", "roads", "curve_mu.crg"))
    e = first.(VehicleSystemsComponents.lane_errors.(Ref(surface), sol[m.lane.x][i], sol[m.lane.y][i], sol[m.lane.psi][i]))
    return (; s = s[i], t = sol.t[i], e, w = rad2deg.(sol[m.ego.motion.delta_sw][i]),
            ay = sol[m.ego.motion.ay][i], v = sol[m.ego.motion.vx][i], gap = sol[m.lead.gap][i])
end

# One signed peak per excursion across the centerline. A dead band suppresses
# numerical zero crossings; flat tops and repeated samples count only once.
function lane_peaks(errors; deadband = 0.05)
    peaks = Float64[]
    for e in errors
        abs(e) <= deadband && continue
        if isempty(peaks) || signbit(e) != signbit(last(peaks))
            push!(peaks, e)
        elseif abs(e) > abs(last(peaks))
            peaks[end] = e
        end
    end
    return peaks
end

function lane_score(z)
    direction, extreme, reversals = 0, first(z.w), 0
    for angle in z.w
        travel = angle - extreme
        if direction == 0
            abs(travel) < 0.5 && continue
            direction = sign(travel)
        elseif direction * travel <= -0.5
            reversals += 1
            direction = -direction
        elseif direction * travel <= 0
            continue
        end
        extreme = angle
    end
    dt = diff(z.t)
    rate = diff(z.w)[dt .> 0] ./ dt[dt .> 0]
    # Mean signed jerk over a full window is its acceleration change divided by elapsed time.
# With linear interpolation, extrema occur when either window endpoint is a saved time.
function acceleration(t)
    k = searchsortedlast(z.t, t)
    (k == length(z.t) || z.t[k] == t) && return z.ay[k]
    return z.ay[k] + (z.ay[k+1] - z.ay[k]) * (t - z.t[k]) / (z.t[k+1] - z.t[k])
end
window = 0.5
starts = Iterators.flatten((z.t, (t - window for t in z.t)))
jerk = maximum(abs(acceleration(t + window) - acceleration(t)) / window
               for t in starts if first(z.t) <= t <= last(z.t) - window)
    # Curvature reaches zero at the end of the 930–980 m exit ramp.
    exit_peaks = lane_peaks(z.e[z.s .>= 980])
    return (; offset = maximum(abs, z.e), reversals, rate = maximum(abs, rate), ay = maximum(abs, z.ay), jerk, exit_peaks)
end

score_lane(result) = lane_score(lane_trace(result))

if abspath(PROGRAM_FILE) == @__FILE__
    score = score_lane(Lane08.StarterLaneTransient())
    @show score.offset score.reversals score.rate score.ay score.jerk
    score.offset <= 0.5 && score.reversals <= 12 && score.rate <= 90 && score.ay <= 3 && score.jerk <= 5 || error("Student lane keeper exceeds a scoring limit")
end
