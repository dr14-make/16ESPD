import ModelingToolkit as MTK

fixed_gap(m) = MTK.substitute_component(m, m.acc => PracticalScore.H08.ReferenceACC(name=:acc, d0=20., h=0.))
function late_brake(m)
    ports = MTK.toggle_namespacing(PracticalScore.H08.ReferenceAEB(name=:aeb), false)
    active = (ports.gap_rate < 0) & (ports.gap < -0.5 * ports.gap_rate)
    # Ramp up inside the threshold to avoid chatter when braking brings TTC back to 0.5 s.
    request = -min(9., 20 * max(0., -0.5 * ports.gap_rate - ports.gap))
    # Substitution preserves observable names so the original analysis remains queryable.
    eqs = [isequal(eq.lhs,ports.warning) ? (ports.warning ~ active) :
           isequal(eq.lhs,ports.a_req) ? (ports.a_req ~ ifelse(active,request,0.)) : eq for eq in MTK.equations(ports)]
    replacement = MTK.System(eqs, MTK.t_nounits, MTK.unknowns(ports), MTK.parameters(ports);
        initialization_eqs=MTK.initialization_equations(ports), initial_conditions=MTK.initial_conditions(ports), bindings=MTK.bindings(ports), name=:aeb)
    MTK.substitute_component(fixed_gap(m), m.aeb => replacement)
end
