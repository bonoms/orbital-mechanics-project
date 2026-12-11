function KEP = eph2kep(EPHEMERIS, mjd2000s, BODY)
    KEP.name = EPHEMERIS.name;
    KEP.x = mjd2000s;
    KEP.y = cell2mat(arrayfun(@(mjd2000) car2kep(deval(EPHEMERIS, mjd2000), BODY.mu), ...
                     mjd2000s(:), "UniformOutput", false));
end