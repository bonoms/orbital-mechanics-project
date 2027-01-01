function STATE = eph2state(EPHEMERIS, mjd2000s, BODY)
%eph2state Evaluate an ephemeris solution as Cartesian state vectors
%
% PROTOTYPE:
%   STATE = eph2state(EPHEMERIS, mjd2000s, BODY)
%
% INPUT:
%   EPHEMERIS[1x1 struct]  Solution struct from propagate (includes .name, .is_kep)
%   mjd2000s[1xN]          Evaluation epochs in MJD2000 [days]
%   BODY[1x1 struct]       Central body parameters (from celestial_body)
%
% OUTPUT:
%   STATE[1x1 struct]      Cartesian state history:
%     .name[1]               Series label [char/string]
%     .x[1xN]                Evaluation epochs [days]
%     .y[6xN]                Cartesian states (rx, ry, rz, vx, vy, vz) [km, km/s]
%
% CONTRIBUTORS:
%   Mikhail Kalashnikov
%
% VERSIONS
%   2027-01-01: Formatted header to match assignment specification
%
    STATE.name = EPHEMERIS.name;
    STATE.x = mjd2000s;
    if EPHEMERIS.is_kep
        STATE.y = cell2mat(arrayfun(@(mjd2000) kep2car(deval(EPHEMERIS, mjd2000), BODY.mu), ...
                           mjd2000s(:)', 'UniformOutput', false));
    else
        STATE.y = deval(EPHEMERIS, mjd2000s);
    end
end