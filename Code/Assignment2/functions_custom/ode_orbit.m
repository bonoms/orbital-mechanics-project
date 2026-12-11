function state_dot = ode_orbit(mjd2000, state, BODY, PROPERTIES, OPTIONS)

    if ~isfield(OPTIONS, 'use_J2')
        OPTIONS.use_J2 = false;
    end

    if ~isfield(OPTIONS, 'use_SRP')
        OPTIONS.use_SRP = false;
    end

    r = state(1:3);
    v = state(4:6);
    r_norm = norm(r);

    a_kepler = -BODY.mu / r_norm^3 * r;
    a_pert = perturbations(mjd2000, state, BODY, PROPERTIES, OPTIONS);
    a = a_kepler + a_pert;
    
    state_dot = [v; a];
end
