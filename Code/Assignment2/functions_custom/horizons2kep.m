function KEP = horizons2kep(ephemerisTable, mjd2000s, norad_id)
    KEP.name = string(norad_id);

    idx = (ephemerisTable.mjd2000 >= min(mjd2000s)) & (ephemerisTable.mjd2000 <= max(mjd2000s));

    KEP.x = ephemerisTable.mjd2000(idx);
    KEP.y = [ ...
        ephemerisTable.A(idx).';
        ephemerisTable.EC(idx).';
        ephemerisTable.IN(idx).';
        ephemerisTable.OM(idx).';
        ephemerisTable.W(idx).';
        ephemerisTable.TA(idx).'
    ];
    KEP.y(3:6, :) = deg2rad(KEP.y(3:6, :));
end