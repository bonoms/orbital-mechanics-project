function KEP = eph2kep(EPHEMERIS, mjd2000s, BODY)
    KEP.name = EPHEMERIS.name;
    KEP.x = mjd2000s;

    if EPHEMERIS.is_kep
        KEP.y = deval(EPHEMERIS, mjd2000s);
        KEP.y(6, :) = wrapTo2Pi(KEP.y(6, :));
    else 
        KEP.y = cell2mat(arrayfun(@(mjd2000) car2kep(deval(EPHEMERIS, mjd2000), BODY.mu), ...
                         mjd2000s, 'UniformOutput', false));
    end
end