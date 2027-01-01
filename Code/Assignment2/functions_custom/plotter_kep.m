function plotter_kep(keps, OPTIONS)
%plotter_kep Plot time histories of the six Keplerian orbital elements
%
% PROTOTYPE:
%   plotter_kep(keps, OPTIONS)
%
% INPUT:
%   keps[1xN struct]    Array of Keplerian structs (.name [char/string], .x [days], .y [6xM km, -, rad])
%   OPTIONS[1x1 struct] Plot options:
%     .time_unit_days[1]  Time axis scaling factor in days (default: 1) [days]
%     .time_unit_name[1]  Label for the time axis unit (default: 'days') [char]
%
% OUTPUT:
%   None (creates a 2x3 tiled MATLAB figure)
%
% CONTRIBUTORS:
%   Mikhail Kalashnikov
%
% VERSIONS
%   2027-01-01: Formatted header to match assignment specification
%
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
