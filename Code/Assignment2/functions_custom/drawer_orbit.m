function drawer_orbit(orbits, BODY, OPTIONS)

    if ~isfield(OPTIONS, 'cb_scale')
        OPTIONS.cb_scale = 1;
    end

    if ~isfield(OPTIONS, 'draw_sun_direction')
        OPTIONS.draw_sun_direction = false;
    end

    [X_BODY, Y_BODY, Z_BODY] = ellipsoid(0, 0, 0, BODY.R_eq, BODY.R_eq, BODY.R_p);
    texture = flipud(imread(BODY.texture_name));

    figure;
    title('Trajectories');

    hold on;

    surf(X_BODY * OPTIONS.cb_scale, Y_BODY * OPTIONS.cb_scale, Z_BODY * OPTIONS.cb_scale, ...
        'FaceColor', 'texturemap', 'CData', texture, 'EdgeColor', 'none', 'FaceAlpha', 1, ...
        'HandleVisibility', 'off');


    n = size(orbits, 2);

    for k = 1:n
        ORBIT = orbits(k);
        plot3(ORBIT.y(1, :), ORBIT.y(2, :), ORBIT.y(3, :), ...
            'LineWidth', 2.5, 'DisplayName', ORBIT.name);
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

    legend();
    view(3);

end