function drawer_orbit(orbits, BODY, OPTIONS)
%drawer_orbit Plot 3D orbital trajectories around a textured central body
%
% PROTOTYPE:
%   drawer_orbit(orbits, BODY, OPTIONS)
%
% INPUT:
%   orbits[1xN struct]  Array of orbit structs (.name [char/string], .x [1xM days], .y [6xM km, km/s])
%   BODY[1x1 struct]    Central body parameters (from celestial_body)
%   OPTIONS[1x1 struct] Plot options:
%     .draw_colored[1]        Color trajectory by orbital periods (default: false) [logical]
%     .cb_scale[1]            Scale factor for central body ellipsoid (default: 1) [-]
%     .draw_sun_direction[1]  Plot Sun direction arrow (default: false) [logical]
%     .title[1]               Figure title (default: 'Orbital Trajectories') [char]
%
% OUTPUT:
%   None (creates a 3D MATLAB figure)
%
% CONTRIBUTORS:
%   Mikhail Kalashnikov
%
% VERSIONS
%   2027-01-01: Formatted header to match assignment specification
%

    if ~isfield(OPTIONS, 'draw_colored')
        OPTIONS.draw_colored = false;
    end

    if ~isfield(OPTIONS, 'cb_scale')
        OPTIONS.cb_scale = 1;
    end

    if ~isfield(OPTIONS, 'draw_sun_direction')
        OPTIONS.draw_sun_direction = false;
    end

    if ~isfield(OPTIONS, 'title')
        OPTIONS.title = 'Orbital Trajectories';
    end

    [X_BODY, Y_BODY, Z_BODY] = ellipsoid(0, 0, 0, BODY.R_eq, BODY.R_eq, BODY.R_p);
    texture = flipud(imread(BODY.texture_name));

    figure;
    title(OPTIONS.title);

    hold on;

    surf(X_BODY * OPTIONS.cb_scale, Y_BODY * OPTIONS.cb_scale, Z_BODY * OPTIONS.cb_scale, ...
         'FaceColor', 'texturemap', 'CData', texture, ...
         'EdgeColor', 'none', 'FaceAlpha', 1, 'HandleVisibility', 'off');

    n = size(orbits, 2);
    c_max = 0;

    for k = 1:n
        ORBIT = orbits(k);

        if OPTIONS.draw_colored
            kep = car2kep(ORBIT.y(:, 1), BODY.mu);
            P_kep_days = 2 * pi * sqrt(kep(1)^3 / BODY.mu) / 86400;

            cs = (ORBIT.x - ORBIT.x(1)) / P_kep_days;
            c_max = max(c_max, max(cs));

            x = [ORBIT.y(1, :) NaN];
            y = [ORBIT.y(2, :) NaN];
            z = [ORBIT.y(3, :) NaN];
            c = [cs NaN];

            patch(x, y, z, c, ...
                  'FaceColor', 'none', ...
                  'EdgeColor', 'interp', ...
                  'LineWidth', 2.5, ...
                  'HandleVisibility', 'off');
        else
            plot3(ORBIT.y(1, :), ORBIT.y(2, :), ORBIT.y(3, :), ...
                  'LineWidth', 2.5, ...
                  'DisplayName', ORBIT.name);
        end
    end

    if OPTIONS.draw_colored
        colormap(parula);
        clim([0 c_max]);
        cb = colorbar;
        cb.Label.String = 'Periods';
    end

    if OPTIONS.draw_sun_direction
        r_sun = sun_position(orbits(1).x(1), BODY);
        dir_sun = r_sun / norm(r_sun);

        scale = BODY.R_mean * 25;
        dir_sun = dir_sun * scale;
        
        quiver3(0, 0, 0, ...
            dir_sun(1), dir_sun(2), dir_sun(3), ...
            0, 'Color', [1 0.8 0], 'LineWidth', 2, 'MaxHeadSize', 1, ...
            'DisplayName', 'Sun Direction');
    end

    hold off;
    set(gca, 'FontSize', 14);

    axis equal;
    grid on;

    max_val = max(arrayfun(@(s) max(abs(s.y), [], 'all'), orbits)) * 1.1;
    xlim([-max_val max_val]);
    ylim([-max_val max_val]);
    zlim([-max_val max_val]);

    xlabel('X [km]'); ylabel('Y [km]'); zlabel('Z [km]');

    if ~OPTIONS.draw_colored
        legend;
    end
    view(3);

end