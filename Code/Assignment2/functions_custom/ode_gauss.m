function kep_dot = ode_gauss(mjd2000, kep, BODY, PROPERTIES, OPTIONS)
%ode_gauss ODE system for Gauss's planetary equations in the TNH frame
%
% PROTOTYPE:
%   kep_dot = ode_gauss(mjd2000, kep, BODY, PROPERTIES, OPTIONS)
%
% INPUT:
%   mjd2000[1]           Epoch in Modified Julian Date 2000 [days]
%   kep[6x1]             Keplerian elements (a, e, i, RAAN, omega, theta) [km, -, rad]
%   BODY[1x1 struct]     Central body parameters (from celestial_body)
%   PROPERTIES[1x1 struct] Spacecraft properties (.cR [-], .AM [m^2/kg])
%   OPTIONS[1x1 struct]  Perturbation flags (.use_J2, .use_SRP) [logical]
%
% OUTPUT:
%   kep_dot[6x1]         Time derivative of Keplerian elements [km/s, 1/s, rad/s]
%
% CONTRIBUTORS:
%   Mikhail Kalashnikov
%
% VERSIONS
%   2027-01-01: Formatted header to match assignment specification
%
    sma = kep(1); ecc = kep(2); inc = kep(3);
    aop = kep(5); ta = kep(6);
    aol = ta + aop;

    c_inc = cos(inc); s_inc = sin(inc);
    c_ta = cos(ta); s_ta = sin(ta);
    c_aol = cos(aol); s_aol = sin(aol);

    state = kep2car(kep, BODY.mu);
    a_pert = perturbations(mjd2000, state, BODY, PROPERTIES, OPTIONS);
    a_tnh = car2tnh(a_pert, state);

    p = sma * (1 - ecc^2);
    h = sqrt(BODY.mu * p);
    r = p / (1 + ecc * c_ta);
    v = sqrt(BODY.mu * (2 / r - 1 / sma));

    sma_dot = 2 * sma^2 * v / BODY.mu * a_tnh(1);
    ecc_dot = 1 / v * (2 * (ecc + c_ta) * a_tnh(1) - ...
                       r / sma * s_ta * a_tnh(2));
    inc_dot = r * c_aol / h * a_tnh(3);
    raan_dot = r * s_aol / (h* s_inc) * a_tnh(3);
    term = 1 / (ecc * v) * (2 * s_ta * a_tnh(1) + ...
                            (2 * ecc + r / sma * c_ta) * a_tnh(2));
    aop_dot = term - r * s_aol * c_inc / (h * s_inc) * a_tnh(3);
    ta_dot = h / r^2 - term;

    kep_dot = [sma_dot ecc_dot inc_dot raan_dot aop_dot ta_dot]';
end