function plotter_kep(keps, OPTIONS)
    if ~isfield(OPTIONS, 'time_unit_days')
        OPTIONS.time_unit_days = 1;
    end

    if ~isfield(OPTIONS, 'time_unit_name')
        OPTIONS.time_unit_name = 'days';
    end

    n = size(keps, 2);
    colors = lines(n);

    labels = {'Semi-Major Axis [km]', 'Eccentricity', 'Inclination [deg]', ...
              'RAAN [deg]', 'Argument of Periapsis [deg]', 'True Anomaly [deg]'};

    figure;
    tl = tiledlayout(2, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
    title(tl, 'Keplerian Elements');

    ax = gobjects(1, 6);
    for idx = 1:6
        ax(idx) = nexttile(tl);
        hold(ax(idx), 'on');
        grid(ax(idx), 'on');
        ylabel(ax(idx), labels{idx});
        xlabel(ax(idx), sprintf('Time since initial date [%s]', OPTIONS.time_unit_name));
    end

    for k = 1:n
        KEP = keps(k);
        ts = (KEP.x - KEP.x(1)) / OPTIONS.time_unit_days;
        KEP.y(3:6, :) = rad2deg(KEP.y(3:6, :));

        for i = 1:6
            plot(ax(i), ts, KEP.y(i, :), 'Color', colors(k, :), ...
                 'DisplayName', KEP.name, 'LineWidth', 1.2);
        end
    end

    lgd = legend(ax(1));
    lgd.Layout.Tile = 'north';

end
