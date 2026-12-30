%INTERPLANETARYMISSION_GROUP_2602 Asteroid 1534 to Venus via a powered Mars flyby.
% Group 2602. Run this script to search the configured windows and plot
% the best feasible mission. Epochs use MJD2000 days and delta-v uses km/s.


%% 1. Mission constrains

tMin = date2mjd2000([2030 1 1 0 0 0]);
tMax = date2mjd2000([2060 1 1 0 0 0]);

hMin = 250;  % km

%% 2. Search parameters

nodeStep = 1;               % Node detection [days]
nodeWindow = 140;           % Half-width of departure windows [days]
depStep = 12;             % Coarse departure step [days]

tof1Min = 283;              % Asteroid to Mars [days]
tof1Max = 1100;
tof1Step = 6;

tof2Min = 108;              % Mars to Venus [days]
tof2Max = 1100;
tof2Step = 3;

nCandidates = 4;            % Nodal windows to refine
fineWindow = 16;            % Refinement half-width [days]
fineDepStep = 1;
fineTof1Step = 1;
fineTof2Step = 1;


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
% exportgraphics(fig, 'heliocentric_plot.png', 'Resolution', 300);

%%
plotFlyby(missionOptimal, hMin);      

%% 5. Failed Flyby

[r0, V0, fail,tf,Yf,tn,Yn] = failedFlyby(missionOptimal.epochs, hMin);