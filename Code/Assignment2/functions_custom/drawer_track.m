function drawer_track(tracks, BODY, OPTIONS)
%drawer_track Plot ground tracks over the central body equirectangular map
%
% PROTOTYPE:
%   drawer_track(tracks, BODY, OPTIONS)
%
% INPUT:
%   tracks[1xN struct]  Array of ground track structs (.name [char/string], .lon_deg [1xM deg], .lat_deg [1xM deg])
%   BODY[1x1 struct]    Central body parameters (from celestial_body)
%   OPTIONS[1x1 struct] Plot options:
%     .draw_end_points[1]  Mark start and finish points (default: true) [logical]
%     .title[1]            Figure title (default: 'Ground Tracks') [char]
%
% OUTPUT:
%   None (creates a 2D MATLAB figure)
%
% CONTRIBUTORS:
%   Mikhail Kalashnikov
%
% VERSIONS
%   2027-01-01: Formatted header to match assignment specification
%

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
