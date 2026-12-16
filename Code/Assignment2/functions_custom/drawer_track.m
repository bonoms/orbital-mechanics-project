function drawer_track(tracks, BODY, OPTIONS)

    if ~isfield(OPTIONS, 'draw_end_points')
        OPTIONS.draw_end_points = true;
    end

    if ~isfield(OPTIONS, 'title')
        OPTIONS.title = 'Ground Tracks';
    end

    figure;
    title(OPTIONS.title);

    hold on;

    image([-180 180], [-90 90], flipud(imread(BODY.texture_name)));

    n = size(tracks, 2);
    colors = lines(n);
    
    for k = 1:n
        TRACK = tracks(k);
        c = colors(k, :);

        plot(TRACK.lon_deg, TRACK.lat_deg, '-', 'Color', c, 'LineWidth', 2, 'DisplayName', TRACK.name);

        if OPTIONS.draw_end_points
            plot(TRACK.lon_deg(1), TRACK.lat_deg(1), 'o', 'MarkerSize', 7, ...
                'MarkerFaceColor', c, 'MarkerEdgeColor', 'k', ...
                'DisplayName', TRACK.name + " (Start)");
            plot(TRACK.lon_deg(end), TRACK.lat_deg(end), 's', 'MarkerSize', 7, ...
                'MarkerFaceColor', c, 'MarkerEdgeColor', 'w', ...
                'DisplayName', TRACK.name + " (Finish)");
        end
    end

    hold off;
    set(gca, 'Layer', 'top');

    axis equal;
    grid on;

    xlim([-180 180]);
    ylim([-90 90]);

    xlabel('Longitude [deg]');
    ylabel('Latitude [deg]');

    legend();

end
