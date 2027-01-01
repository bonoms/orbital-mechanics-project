function BODY = celestial_body(id)
%celestial_body Build struct of physical constants for a celestial body
%
% PROTOTYPE:
%   BODY = celestial_body(id)
%
% INPUT:
%   id[1]  Body identifier (0 = Sun, 1..9 = planets, per astroConstants) [-]
%
% OUTPUT:
%   BODY[1x1 struct]  Body properties:
%     .id[1]            Body identifier [-]
%     .mu[1]            Gravitational parameter [km^3/s^2]
%     .R_mean[1]        Mean radius [km]
%     .R_eq[1]          Equatorial radius [km]
%     .R_p[1]           Polar radius [km]
%     .J2[1]            J2 harmonic coefficient (id ~= 0) [-]
%     .f[1]             Oblateness/flattening (id ~= 0) [-]
%     .P_sidereal[1]    Sidereal rotation period (id ~= 0) [s]
%     .tilt[1]          Axial tilt (id ~= 0) [rad]
%     .E_solar[1]       Solar irradiance (id ~= 0) [W/m^2]
%     .omega[1]         Angular rotation rate (id ~= 0) [rad/s]
%     .texture_name[1]  Texture image filename [string]
%
% CONTRIBUTORS:
%   Mikhail Kalashnikov
%
% VERSIONS
%   2027-01-01: Formatted header to match assignment specification
%
    BODY.id = id;

    if BODY.id == 0
        BODY.mu = astroConstants(4);
        BODY.R_mean = 695700;

        BODY.R_eq = BODY.R_mean;
        BODY.R_p = BODY.R_mean;
    else
        BODY.mu = astroConstants(10 + id);
        BODY.R_mean = astroConstants(20 + id);
        BODY.J2 = astroConstants(30 + id);
        BODY.f = astroConstants(40 + id);
        BODY.P_sidereal = astroConstants(50 + id) * 3600.0;
        BODY.tilt = deg2rad(astroConstants(60 + id));
        BODY.E_solar = astroConstants(70 + id);

        BODY.R_eq = BODY.R_mean / (1 - BODY.f)^(1 / 3);
        BODY.R_p = BODY.R_mean * (1 - BODY.f)^(2 / 3);
        BODY.omega = 2 * pi / BODY.P_sidereal;
    end

    textures = ["SunTexture.jpg", "", "VenusTexture.jpg", "EarthTexture.jpg"];
    BODY.texture_name = textures(id + 1);

end