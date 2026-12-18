function STATE = eph2state(EPHEMERIS, mjd2000s, BODY)
    STATE.name = EPHEMERIS.name;
    STATE.x = mjd2000s;
    if EPHEMERIS.is_kep
        STATE.y = cell2mat(arrayfun(@(mjd2000) kep2car(deval(EPHEMERIS, mjd2000), BODY.mu), ...
                           mjd2000s', 'UniformOutput', false));
    else
        STATE.y = deval(EPHEMERIS, mjd2000s);
    end
end