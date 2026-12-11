function ephemeris = propagate(state0, mjd2000s, BODY, PROPERTIES, OPTIONS_PROPAGATOR, OPTIONS_DATA)

    if ~isfield(OPTIONS_DATA, 'is_input_kep')
        OPTIONS_DATA.is_input_kep = false;
    end

    if OPTIONS_DATA.is_input_kep
        state0 = kep2car(state0, BODY.mu);
    end

    integrator_options = odeset('RelTol', 1e-13, 'AbsTol', 1e-14);
    ephemeris = ode113(@(t, y) rhs(t, y, BODY, PROPERTIES, OPTIONS_PROPAGATOR), mjd2000s, state0, integrator_options);

end

function state_dot = rhs(mjd2000, state, BODY, PROPERTIES, OPTIONS)

    if ~isfield(OPTIONS, 'use_J2')
        OPTIONS.use_J2 = false;
    end

    if ~isfield(OPTIONS, 'use_SRP')
        OPTIONS.use_SRP = false;
    end

    % State is defined in BODY-centered equatorial inertial frame
    % x-axis along Earth-Sun gamma-line
    % z-axis perpendicular to BODY's equatorial plane
    r = state(1:3);
    v = state(4:6);
    r_norm = norm(r);

    a_total = zeros(3, 1);

    a_kepler = -BODY.mu / r_norm^3 * r;
    a_total = a_total + a_kepler;

    if OPTIONS.use_J2
        j2_fac = 1.5 * BODY.J2 * BODY.mu * BODY.R_eq^2 / r_norm^5;
        j2_term = 5 * (r(3) / r_norm)^2 - 1;
        j2_vec = [r(1) * j2_term 
                  r(2) * j2_term
                  r(3) * (j2_term - 2)];
        
        a_j2 = j2_fac * j2_vec;
        a_total = a_total + a_j2;
    end

    if OPTIONS.use_SRP
        c = 299792458;
        R_sun = 695700;

        r_BODY_sun = sun_position(mjd2000, BODY);
        r_sun_BODY = -r_BODY_sun;
        r_sun_sc = r_sun_BODY + r;
        r_sun_sc_norm = norm(r_sun_sc);

        % Directions to the center of Sun and BODY
        dir_sun = -r_sun_sc / r_sun_sc_norm;
        dir_BODY = -r / r_norm;

        sun_size = asin(R_sun / r_sun_sc_norm);
        BODY_size = asin(BODY.R_mean / r_norm);
        BODY_sun_angle = acos(clip(dot(dir_BODY, dir_sun), -1, 1));

        nu = shadow_fraction(BODY_size, sun_size, BODY_sun_angle);

        a_SRP = nu * BODY.E_solar / c * PROPERTIES.cR * PROPERTIES.AM * (-dir_sun) * 1e-3;
        a_total = a_total + a_SRP;
    end
    
    state_dot = [v; a_total];

    % Converting derivatives dx/dmjd2000 -> dx/ds
    state_dot = state_dot * 86400;
end

function nu = shadow_fraction(a, b, c)
    if c >= a + b
        nu = 1;
    elseif c <= a - b
        nu = 0;
    elseif c <= b - a
        nu = 1 - (a / b)^2;
    else
        x = (c^2 + a^2 - b^2) / (2 * c);
        y = sqrt(max(a^2 - x^2, 0));
        A = a^2 * acos(clip(x / a, -1, 1)) ...
            + b^2 * acos(clip((c - x) / b, -1, 1)) - c * y;
        nu = 1 - A / (pi * b^2);
    end
end