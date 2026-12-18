function r_sun = sun_position(mjd2000, BODY)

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