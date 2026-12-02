function fig = plotMission(mission, animate)
%PLOTMISSION Display the heliocentric orbits and Lambert transfer arcs.
%   FIG = PLOTMISSION(MISSION, 0) shows the static mission overview with
%   full body orbits, transfer arcs, and all event dates.
%   FIG = PLOTMISSION(MISSION, 1) plays the mission in 10 seconds and adds
%   each event to its own legend when it happens. The default is 1.
%   MISSION is the scalar struct from LEGASSEMBLER or MISSIONOPTIMIZER.
%   MISSION.epochs contains event dates in MJD2000 days. MISSION.bodies
%   contains the corresponding bodyState keys. MISSION.leg1, MISSION.leg2,
%   etc. contain Lambert departure velocities v1 in km/s.
%   Older Assignment 1 missions use asteroid, Mars, and Venus.
%   Authors: Group 2602.

if nargin < 2
    animate = 1;
end
validateattributes(animate, {'numeric', 'logical'}, {'scalar', 'binary'});
assert(mission.ok, 'All Lambert legs must be valid before plotting.');
epochs = mission.epochs(:).';
assert(numel(epochs) >= 2 && all(isfinite(epochs)) && all(diff(epochs) > 0), ...
    'Mission epochs must be finite and strictly increasing.');

if isfield(mission, 'bodies')
    eventBodies = lower(string(mission.bodies));
else
    eventBodies = ["asteroid", "mars", "venus"];
end
eventBodies = eventBodies(:).';
assert(numel(eventBodies) == numel(epochs), 'Each event must have one body key.');

[bodyKeys, referenceEvents, eventBodyIndex] = unique(eventBodies, 'stable');
bodyNames = upper(extractBefore(bodyKeys, 2)) + extractAfter(bodyKeys, 1);
bodyNames(bodyKeys == "asteroid") = "Asteroid 1534";
eventBodyNames = bodyNames(eventBodyIndex);
eventNames = "Encounter at " + eventBodyNames;
eventNames(1) = "Departure from " + eventBodyNames(1);
eventNames(end) = "Arrival at " + eventBodyNames(end);
legNames = eventBodyNames(1:end-1) + " to " + eventBodyNames(2:end);

duration = 10;
framesPerSecond = 20;
secondsPerDay = 86400;
muSun = astroConstants(4);
auKm = astroConstants(2);
legDays = diff(epochs);
elapsedDays = epochs - epochs(1);

eventStates = cell(1, numel(epochs));
for i = 1:numel(epochs)
    eventStates{i} = bodyState(char(eventBodies(i)), epochs(i));
end

if animate
    stepsPerLeg = max(1, round(duration * framesPerSecond * legDays / elapsedDays(end)));
else
    stepsPerLeg = repmat(299, size(legDays));
end
eventFrames = [1, 1 + cumsum(stepsPerLeg)];
nFrames = eventFrames(end);
frameDays = zeros(nFrames, 1);
shipPositions = zeros(nFrames, 3);

dynamics = @(~, y) [y(4:6); -muSun * y(1:3) / norm(y(1:3))^3];
options = odeset('RelTol', 1e-11, 'AbsTol', 1e-12);
for i = 1:numel(legDays)
    frames = eventFrames(i):eventFrames(i+1);
    frameDays(frames) = linspace(elapsedDays(i), elapsedDays(i+1), numel(frames));
    departure = eventStates{i};
    leg = mission.(sprintf('leg%d', i));
    flightTime = legDays(i) * secondsPerDay;
    solution = ode113(dynamics, [0, flightTime], [departure.r(:); leg.v1(:)], options);
    states = deval(solution, linspace(0, flightTime, numel(frames)));

    % Keep the arriving leg's state at shared encounter frames.
    first = 1 + (i > 1);
    shipPositions(frames(first:end), :) = states(1:3, first:end).' / auKm;
end

frameEpochs = epochs(1) + frameDays;
frameEpochs(eventFrames) = epochs;
% MJD2000 begins at noon in this project's date conversion functions.
frameDates = datetime(2000, 1, 1, 12, 0, 0) + days(frameEpochs);
frameDates.Format = 'MMM yyyy';

fig = figure('Name', char(strjoin(eventBodyNames, ' to ')), 'NumberTitle', 'off');
fig.Position(3:4) = max(fig.Position(3:4), [900 500]);
layout = tiledlayout(fig, 2, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
ax = nexttile(layout, 1, [2 2]);
eventAx = nexttile(layout, 6);
axis(eventAx, 'off');
hold(ax, 'on');
hold(eventAx, 'on');
colors = lines(numel(bodyKeys));
bodyMarkers = gobjects(1, numel(bodyKeys));
bodyPositions = zeros(nFrames, 3, numel(bodyKeys));

plot3(ax, 0, 0, 0, 'o', 'MarkerSize', 10, 'MarkerFaceColor', [1 0.75 0.15], ...
    'MarkerEdgeColor', [0.55 0.35 0], 'DisplayName', 'Sun');
for b = 1:numel(bodyKeys)
    key = char(bodyKeys(b));
    if animate
        bodyPositions(:, :, b) = samplePositions(key, frameEpochs, auKm);
    end

    if ~animate || bodyKeys(b) == "asteroid"
        i = referenceEvents(b);
        reference = eventStates{i};
        semiMajorAxis = 1 / (2/norm(reference.r) - dot(reference.v, reference.v)/muSun);
        periodDays = 2*pi*sqrt(semiMajorAxis^3/muSun) / secondsPerDay;
        orbitEpochs = epochs(i) + linspace(-0.5, 0.5, 361)*periodDays;
        guide = samplePositions(key, orbitEpochs, auKm);
    else
        guide = bodyPositions(:, :, b);
    end

    curve = plot3(ax, guide(:, 1), guide(:, 2), guide(:, 3), '--', ...
        'Color', colors(b, :), 'DisplayName', char(bodyNames(b)));
    if animate
        curve.HandleVisibility = 'off';
        bodyMarkers(b) = plot3(ax, NaN, NaN, NaN, 'o', 'MarkerSize', 9, ...
            'MarkerFaceColor', colors(b, :), 'MarkerEdgeColor', [0.15 0.15 0.15], ...
            'DisplayName', char(bodyNames(b)));
    end
end

if animate
    trail = plot3(ax, NaN, NaN, NaN, 'Color', [0.2 0.2 0.2], ...
        'LineWidth', 1.8, 'HandleVisibility', 'off');
    ship = plot3(ax, NaN, NaN, NaN, 'd', 'MarkerSize', 7, 'MarkerFaceColor', 'w', ...
        'MarkerEdgeColor', 'k', 'LineWidth', 1.3, 'DisplayName', 'Spacecraft');
else
    transferColors = lines(numel(bodyKeys) + numel(legDays));
    for i = 1:numel(legDays)
        arc = shipPositions(eventFrames(i):eventFrames(i+1), :);
        plot3(ax, arc(:, 1), arc(:, 2), arc(:, 3), 'LineWidth', 2, ...
            'Color', transferColors(numel(bodyKeys) + i, :), 'DisplayName', char(legNames(i)));
    end
end

axis(ax, 'equal');
axis(ax, 'padded');
if animate
    % Leave room for the entire transfer while drawing only the flown trail.
    orbitLimits = [xlim(ax); ylim(ax); zlim(ax)];
    pathMin = min(shipPositions, [], 1).';
    pathMax = max(shipPositions, [], 1).';
    padding = 0.05 * (pathMax - pathMin);
    limits = [min(orbitLimits(:, 1), pathMin - padding), ...
        max(orbitLimits(:, 2), pathMax + padding)];
    axis(ax, reshape(limits.', 1, []));
end
axis(ax, 'manual');
grid(ax, 'on');
view(ax, 3);
xlabel(ax, 'x [AU]');
ylabel(ax, 'y [AU]');
zlabel(ax, 'z [AU]');
plotLegend = legend(ax, 'AutoUpdate', 'off');
plotLegend.Layout.Tile = 3;

if ~animate
    for i = 1:numel(epochs)
        addEvent(i);
    end
    return
end

caption = title(ax, {'', ''});
playbackTimes = duration * (frameDays / elapsedDays(end));
event = 1;
updateFrame(1);
addEvent(event);
drawnow
playbackClock = tic;
for k = 2:nFrames
    delay = playbackTimes(k) - toc(playbackClock);
    if delay > 0
        pause(delay);
    end
    if ~isgraphics(fig)
        return
    end
    if k == eventFrames(event + 1)
        event = event + 1;
        updateFrame(k);
        addEvent(event);
        drawnow
    else
        updateFrame(k);
        drawnow limitrate
    end
end

    function updateFrame(k)
        for body = 1:numel(bodyMarkers)
            xyz = bodyPositions(k, :, body);
            set(bodyMarkers(body), 'XData', xyz(1), 'YData', xyz(2), 'ZData', xyz(3));
        end
        xyz = shipPositions(k, :);
        set(ship, 'XData', xyz(1), 'YData', xyz(2), 'ZData', xyz(3));
        set(trail, 'XData', shipPositions(1:k, 1), 'YData', shipPositions(1:k, 2), ...
            'ZData', shipPositions(1:k, 3));
        if playbackTimes(k) - playbackTimes(eventFrames(event)) < 0.6
            label = eventNames(event);
        else
            label = legNames(event);
        end
        caption.String = {char(label), char(frameDates(k))};
    end

    function addEvent(index)
        state = eventStates{index};
        waypoint = state.r(:) / auKm;
        color = colors(eventBodyIndex(index), :);
        plot3(ax, waypoint(1), waypoint(2), waypoint(3), 'o', ...
            'MarkerSize', 14, 'LineWidth', 1.5, 'MarkerEdgeColor', color, ...
            'HandleVisibility', 'off');
        label = eventNames(index) + " (" + string(frameDates(eventFrames(index))) + ")";
        plot3(eventAx, NaN, NaN, NaN, 'o', 'MarkerEdgeColor', color, ...
            'LineWidth', 1.5, 'DisplayName', char(label));
        if index == 1
            eventLegend = legend(eventAx, 'Location', 'north', 'AutoUpdate', 'on');
            eventLegend.Title.String = 'Mission events';
        end
    end
end

function positions = samplePositions(key, epochs, auKm)
% Sample the heliocentric body ephemeris in AU.
positions = zeros(numel(epochs), 3);
for k = 1:numel(epochs)
    state = bodyState(key, epochs(k));
    positions(k, :) = state.r(:).' / auKm;
end
end
