%INTERPLANETARYMISSION_GROUP_2602 Asteroid 1534 to Venus via a powered Mars flyby.
% Group 2602. Run this script to search the configured windows and plot
% the best feasible mission. Epochs use MJD2000 days and delta-v uses km/s.


%% 1. Mission constraints

tMin = date2mjd2000([2030 1 1 0 0 0]);
tMax = date2mjd2000([2060 1 1 0 0 0]);

hMin = 250;                 % km

%% 2. Search parameters

nodeWindow = 90;            % days on either side of each node

depStep = 10;               % days
encStep = 10;               % first leg duration step [days]
arrStep = 3;                % second leg duration step [days]

tof1 = [150 1300];          % days
tof2 = [60 1150];           % days

nCandidates = 20;           % maximum nodal windows to refine

%% 3. Search and refine the nodal windows

[missionOptimal, dvOptimal, xOptimal] = missionFinder( ...
    hMin, tMin, tMax, tof1(1), tof1(2), ...
    tof2(1), tof2(2));

fprintf('Departure %.4f | Mars burn %.4f | Arrival %.4f km/s | Flyby altitude %.1f km\n', ...
    missionOptimal.dv1, missionOptimal.flyby.dv, missionOptimal.dv2, missionOptimal.flyby.h);

%% 4. Plot the search result (set animate to 1 for playback)

animate = 0;
plotMission(missionOptimal, animate);

%% Optional benchmark for comparison
% [dvBenchmark, missionBenchmark] = legAssembler(16149.28, 16873.47, 17683.73631288233, hMin);
% plotMission(missionBenchmark, 1);
