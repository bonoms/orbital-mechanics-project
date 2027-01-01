function EPHEMERIS = propagate(state0, mjd2000s, BODY, PROPERTIES, OPTIONS_MODEL, OPTIONS) 
%propagate Propagate an orbit using Cartesian or Gauss formulation with ode113
%
% PROTOTYPE:
%   EPHEMERIS = propagate(state0, mjd2000s, BODY, PROPERTIES, OPTIONS_MODEL, OPTIONS)
%
% INPUT:
%   state0[6x1]            Initial state (Cartesian [km, km/s] or Keplerian [km, -, rad])
%   mjd2000s[1xN]          Time span or output epochs in MJD2000 [days]
%   BODY[1x1 struct]       Central body parameters (from celestial_body)
%   PROPERTIES[1x1 struct] Spacecraft properties (.cR [-], .AM [m^2/kg])
%   OPTIONS_MODEL[1x1 struct] Perturbation flags (.use_J2, .use_SRP) [logical]
%   OPTIONS[1x1 struct]    Propagator options:
%     .is_state0_kep[1]      True if state0 is Keplerian (default: false) [logical]
%     .solve_method[1]       'direct' or 'gauss' (default: 'direct') [char]
%
% OUTPUT:
%   EPHEMERIS[1x1 struct]  ode113 solution structure with added field:
%     .is_kep[1]             True if state history .y is Keplerian [logical]
%
% CONTRIBUTORS:
%   Mikhail Kalashnikov
%
% VERSIONS
%   2027-01-01: Formatted header to match assignment specification
%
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
