function EPHEMERIS = propagate(state0, mjd2000s, BODY, PROPERTIES, OPTIONS_MODEL, OPTIONS) 
    if ~isfield(OPTIONS, 'is_state0_kep')
        OPTIONS.is_state0_kep = false;
    end

    if ~isfield(OPTIONS, 'solve_method')
        OPTIONS.solve_method = 'direct';
    end

    options_solver = odeset('RelTol', 1e-13, 'AbsTol', 1e-14);

    switch OPTIONS.solve_method
        case 'direct'
            if OPTIONS.is_state0_kep
                state0 = kep2car(state0, BODY.mu);
            end

            EPHEMERIS = ode113(@(t, y) ode_orbit(t, y, BODY, PROPERTIES, OPTIONS_MODEL) * 86400, ...
                               mjd2000s, state0, options_solver);
            EPHEMERIS.is_kep = false;

        case 'gauss'
            if ~OPTIONS.is_state0_kep
                state0 = car2kep(state0, BODY.mu);
            end

            EPHEMERIS = ode113(@(t, y) ode_gauss(t, y, BODY, PROPERTIES, OPTIONS_MODEL) * 86400, ...
                               mjd2000s, state0, options_solver);
            EPHEMERIS.is_kep = true;

        otherwise
            error('Unknown solve_method: %s', OPTIONS.solve_method);
    end
end
