using VehicleSystemsComponents
using DyadInterface: symbolic_container

const Lane08 = VehicleSystemsComponents.HandsOn08
const lane_previews = (short = 9.5, reference = 12.0, long = 30.0)

function lane_run(L)
    Lane08.ReferenceLaneTransient(model = Lane08.ReferenceLaneScene(name = :scene, L = L))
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
            v = sol[m.ego.motion.vx][i], gap = sol[m.lead.gap][i])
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
    return (; offset = maximum(abs, z.e), reversals, rate = maximum(abs, rate))
end
