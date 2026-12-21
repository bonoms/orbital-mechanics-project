function state = kep2car(kep, mu)

    sma = kep(1); ecc = kep(2); inc = kep(3);
    raan = kep(4); aop = kep(5); ta = kep(6);

    c_inc = cos(inc); s_inc = sin(inc);
    c_raan = cos(raan); s_raan = sin(raan);
    c_aop = cos(aop); s_aop = sin(aop);
    c_ta = cos(ta); s_ta = sin(ta);

    p = sma * (1 - ecc^2);
    r_norm = p / (1 + ecc * c_ta);
    rp = r_norm * [c_ta; s_ta; 0];
    vp = sqrt(mu / p) * [-s_ta; ecc + c_ta; 0];

    R_raan = [c_raan, -s_raan, 0;
              s_raan,  c_raan, 0;
              0,       0,      1];
    R_inc  = [1,  0,      0;
              0,  c_inc, -s_inc;
              0,  s_inc,  c_inc];
    R_aop  = [c_aop, -s_aop, 0;
              s_aop,  c_aop, 0;
              0,      0,     1];

    P = R_raan * R_inc * R_aop;
    r = P * rp;
    v = P * vp;

    state = [r; v];
    
end