function r_sun = sun_position(mjd2000, BODY)
%sun_position Compute Sun position vector in body-centered equatorial frame
%
% PROTOTYPE:
%   r_sun = sun_position(mjd2000, BODY)
%
% INPUT:
%   mjd2000[1]        Epoch in Modified Julian Date 2000 [days]
%   BODY[1x1 struct]  Central body parameters (from celestial_body)
%
% OUTPUT:
%   r_sun[3x1]        Position of the Sun relative to central body [km]
%
% CONTRIBUTORS:
%   Mikhail Kalashnikov
%
% VERSIONS
%   2027-01-01: Formatted header to match assignment specification
%

    % Retrieving body position in Sun-centred ecliptic inertial frame 
    [kep_body, mu_Sun] = uplanet(mjd2000, BODY.id);
    state_body = kep2car(kep_body, mu_Sun);
    r_sun_body_ecl = state_body(1:3);

    % Rotation matrix to body-centered equatorial inertial frame
    R_ecl2eq = [1  0                 0
                0  cos(BODY.tilt) -sin(BODY.tilt)
                0  sin(BODY.tilt)  cos(BODY.tilt)];

    % Position of Sun in body-centered equatorial inertial frame
    r_sun_body = R_ecl2eq * r_sun_body_ecl;

    % Negation to get direction from the center of body to Sun
    r_sun = -r_sun_body;
    
end