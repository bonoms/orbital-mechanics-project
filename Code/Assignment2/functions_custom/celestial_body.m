function BODY = celestial_body(id)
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