function kep_dot = ode_gauss(mjd2000, kep, BODY, PROPERTIES, OPTIONS)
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