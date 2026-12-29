%INTERPLANETARYMISSION_GROUP_2602 Asteroid 1534 to Venus via a powered Mars flyby.
% Group 2602. Run this script to search the configured windows and plot
% the best feasible mission. Epochs use MJD2000 days and delta-v uses km/s.


%% 1. Mission constrains

tMin = date2mjd2000([2030 1 1 0 0 0]);
tMax = date2mjd2000([2060 1 1 0 0 0]);

hMin = 250;  % km

%% 2. Search parameters

nodeStep = 1;               % days between orbital plane checks
nodeWindow = 50;            % days on either side of each node
depStep = 5;                % coarse departure step [days]

tof1Min = 150;              % asteroid to Mars [days]
tof1Max = 1100;
tof1Step = 10;

tof2Min = 60;               % Mars to Venus [days]
tof2Max = 900;
tof2Step = 10;               % coarse second flight time step [days]

nCandidates = 3;            % number of nodal windows to refine
fineWindow = 20;            % days on either side of each coarse value
fineDepStep = 1;            % refined departure step [days]
fineTof1Step = 1;           % refined first flight time step [days]
fineTof2Step = 1;           % refined second flight time step [days]

%% 3. Search and refine the nodal windows

[missionOptimal, dvOptimal, xOptimal] = missionFinder( ...
    hMin, tMin, tMax, tof1Min, tof1Max, tof2Min, tof2Max, ...
    nodeWindow, depStep, tof1Step, tof2Step, nCandidates, ...
    nodeStep, fineWindow, fineDepStep, fineTof1Step, fineTof2Step);

fprintf('Departure %.4f | Mars burn %.4f | Arrival %.4f km/s | Flyby altitude %.1f km\n', ...
    missionOptimal.dv1, missionOptimal.flyby.dv, missionOptimal.dv2, missionOptimal.flyby.h);


%% 4. Plot the search result (set animate to 1 for playback)

animate = 1;
plotMission(missionOptimal, animate);

animate = 0;
fig = plotMission(missionOptimal, animate);
ax = findobj(fig, 'Type', 'axes');     % both axes of the figure
set(ax, 'View', [0 90]);               % top view (same as view(2))
exportgraphics(fig, 'heliocentric_plot.png', 'Resolution', 300);

%%
plotFlyby(missionOptimal, hMin);      
