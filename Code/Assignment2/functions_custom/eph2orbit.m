function ORBIT = eph2orbit(EPHEMERIS, mjd2000s)
    ORBIT.name = EPHEMERIS.name;
    ORBIT.x = mjd2000s;
    states = deval(EPHEMERIS, mjd2000s);
    ORBIT.y = states(1:3, :);
end