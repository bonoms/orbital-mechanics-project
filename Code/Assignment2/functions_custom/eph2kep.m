function KEP = eph2kep(EPHEMERIS, mjd2000s, BODY)
%eph2kep Evaluate an ephemeris solution as Keplerian orbital elements
%
% PROTOTYPE:
%   KEP = eph2kep(EPHEMERIS, mjd2000s, BODY)
%
% INPUT:
%   EPHEMERIS[1x1 struct]  Solution struct from propagate (includes .name, .is_kep)
%   mjd2000s[1xN]          Evaluation epochs in MJD2000 [days]
%   BODY[1x1 struct]       Central body parameters (from celestial_body)
%
% OUTPUT:
%   KEP[1x1 struct]        Keplerian element history:
%     .name[1]               Series label [char/string]
%     .x[1xN]                Evaluation epochs [days]
%     .y[6xN]                Keplerian elements (a, e, i, RAAN, omega, theta) [km, -, rad]
%
% CONTRIBUTORS:
%   Mikhail Kalashnikov
%
% VERSIONS
%   2027-01-01: Formatted header to match assignment specification
%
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