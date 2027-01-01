function a_pert = perturbations(mjd2000, state, BODY, PROPERTIES, OPTIONS)
%perturbations Compute perturbing accelerations (J2 and/or SRP)
%
% PROTOTYPE:
%   a_pert = perturbations(mjd2000, state, BODY, PROPERTIES, OPTIONS)
%
% INPUT:
%   mjd2000[1]           Epoch in Modified Julian Date 2000 [days]
%   state[6x1]           Cartesian state (rx, ry, rz, vx, vy, vz) [km, km/s]
%   BODY[1x1 struct]     Central body parameters (from celestial_body)
%   PROPERTIES[1x1 struct] Spacecraft properties (.cR [-], .AM [m^2/kg])
%   OPTIONS[1x1 struct]  Perturbation flags (.use_J2, .use_SRP) [logical]
%
% OUTPUT:
%   a_pert[3x1]          Total perturbing acceleration vector [km/s^2]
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
    r_norm = norm(r);

    a_pert = zeros(3, 1);

    if OPTIONS.use_J2
        j2_fac = 1.5 * BODY.J2 * BODY.mu * BODY.R_eq^2 / r_norm^5;
        j2_term = 5 * (r(3) / r_norm)^2 - 1;
        j2_vec = [r(1) * j2_term 
                  r(2) * j2_term
                  r(3) * (j2_term - 2)];
        
        a_j2 = j2_fac * j2_vec;
        a_pert = a_pert + a_j2;
    end

    if OPTIONS.use_SRP
        c = 299792458;
        R_sun = 695700;

        r_cb_sun = sun_position(mjd2000, BODY);
        r_sun_cb = -r_cb_sun;
        r_sun_sc = r_sun_cb + r;
        r_sun_sc_norm = norm(r_sun_sc);

        % Directions to the centers of the Sun and the central body
        dir_sun = -r_sun_sc / r_sun_sc_norm;
        dir_cb = -r / r_norm;

        sun_size = asin(R_sun / r_sun_sc_norm);
        cb_size = asin(BODY.R_mean / r_norm);
        cb_sun_angle = acos(clip(dot(dir_cb, dir_sun), -1, 1));

        nu = shadow_fraction(cb_size, sun_size, cb_sun_angle);

        a_SRP = nu * BODY.E_solar / c * PROPERTIES.cR * PROPERTIES.AM * (-dir_sun) * 1e-3;
        a_pert = a_pert + a_SRP;
    end
end
