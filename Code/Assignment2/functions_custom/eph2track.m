function TRACK = eph2track(EPHEMERIS, mjd2000s, BODY)
%eph2track Compute ground track longitude and latitude from an ephemeris
%
% PROTOTYPE:
%   TRACK = eph2track(EPHEMERIS, mjd2000s, BODY)
%
% INPUT:
%   EPHEMERIS[1x1 struct]  Solution struct from propagate (includes .name, .is_kep)
%   mjd2000s[1xN]          Evaluation epochs in MJD2000 [days]
%   BODY[1x1 struct]       Central body parameters (from celestial_body)
%
% OUTPUT:
%   TRACK[1x1 struct]      Ground track coordinates (with NaNs at +/-180 deg wraps):
%     .name[1]               Series label [char/string]
%     .lon_deg[1xM]          Sub-spacecraft longitude [deg]
%     .lat_deg[1xM]          Sub-spacecraft latitude [deg]
%
% CONTRIBUTORS:
%   Mikhail Kalashnikov
%
% VERSIONS
%   2027-01-01: Formatted header to match assignment specification
%
    states = eph2state(EPHEMERIS, mjd2000s, BODY).y;
    r = states(1:3, :);

    alpha = atan2(r(2, :), r(1, :));
    delta = pi / 2 - acos(r(3, :) ./ vecnorm(r, 2, 1));
    lon = alpha - (BODY.omega * mjd2000s * 86400);
    lat = delta;

    lon_deg = wrapTo180(rad2deg(lon));
    lat_deg = rad2deg(lat);

    wrap_idx = find(abs(diff(lon_deg)) > 180);
    for i = length(wrap_idx):-1:1
        idx = wrap_idx(i);
        lon_deg = [lon_deg(1:idx) NaN lon_deg(idx + 1:end)];
        lat_deg = [lat_deg(1:idx) NaN lat_deg(idx + 1:end)];
    end

    TRACK.name = EPHEMERIS.name;
    TRACK.lon_deg = lon_deg;
    TRACK.lat_deg = lat_deg;

end