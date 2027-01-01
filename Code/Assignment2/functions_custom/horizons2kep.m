function KEP = horizons2kep(ephemerisTable, mjd2000s, norad_id)
%horizons2kep Extract Keplerian element history from a HORIZONS table
%
% PROTOTYPE:
%   KEP = horizons2kep(ephemerisTable, mjd2000s, norad_id)
%
% INPUT:
%   ephemerisTable[table]  Table returned by read_horizons
%   mjd2000s[1x2]          Start and end epochs bounding the interval [days]
%   norad_id[1]            NORAD catalog ID used as series label [-]
%
% OUTPUT:
%   KEP[1x1 struct]        Keplerian element history:
%     .name[1]               NORAD ID label [string]
%     .x[Nx1]                Sample epochs in MJD2000 [days]
%     .y[6xN]                Keplerian elements (a, e, i, RAAN, omega, theta) [km, -, rad]
%
% CONTRIBUTORS:
%   Mikhail Kalashnikov
%
% VERSIONS
%   2027-01-01: Formatted header to match assignment specification
%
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