function BODY = celestial_body(BODY_id)
    BODY.id = BODY_id;

    if BODY.id == 0
        BODY.mu = astroConstants(4);
        BODY.R_mean = 695700;

        BODY.R_eq = BODY.R_mean;
        BODY.R_p = BODY.R_mean;
    else
        BODY.mu = astroConstants(10 + BODY_id);
        BODY.R_mean = astroConstants(20 + BODY_id);
        BODY.J2 = astroConstants(30 + BODY_id);
        BODY.f = astroConstants(40 + BODY_id);
        BODY.P_sidereal = astroConstants(50 + BODY_id) * 3600.0;
        BODY.tilt = deg2rad(astroConstants(60 + BODY_id));
        BODY.E_solar = astroConstants(70 + BODY_id);

        BODY.R_eq = BODY.R_mean / (1 - BODY.f)^(1 / 3);
        BODY.R_p = BODY.R_mean * (1 - BODY.f)^(2 / 3);
        BODY.omega = 2 * pi / BODY.P_sidereal;
    end

    textures = ["SunTexture.jpg", "", "VenusTexture.jpg", "EarthTexture.jpg"];
    BODY.texture_name = textures(BODY_id + 1);

end