function state_dot = ode_orbit(mjd2000, state, BODY, PROPERTIES, OPTIONS)
%ode_orbit ODE system for perturbed two-body motion in Cartesian coordinates
%
% PROTOTYPE:
%   state_dot = ode_orbit(mjd2000, state, BODY, PROPERTIES, OPTIONS)
%
% INPUT:
%   mjd2000[1]           Epoch in Modified Julian Date 2000 [days]
%   state[6x1]           Cartesian state (rx, ry, rz, vx, vy, vz) [km, km/s]
%   BODY[1x1 struct]     Central body parameters (from celestial_body)
%   PROPERTIES[1x1 struct] Spacecraft properties (.cR [-], .AM [m^2/kg])
%   OPTIONS[1x1 struct]  Perturbation flags (.use_J2, .use_SRP) [logical]
%
% OUTPUT:
%   state_dot[6x1]       Time derivative of Cartesian state [km/s, km/s^2]
%
% CONTRIBUTORS:
%   Mikhail Kalashnikov
%
% VERSIONS
%   2027-01-01: Formatted header to match assignment specification
%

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
