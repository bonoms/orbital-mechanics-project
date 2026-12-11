% PLANERTARYMISSION_GROUP_2602 Entry script for Assignment 2.
% Authors: Lab team (add contributor names before submission).
% Usage: Open om.prj and follow Code/README.md.
% Inputs and outputs: document when the analysis is implemented.

clear;
close all;
clc;
addpath(genpath('Code/Assignment2'))

%% Initial Conditions

mjd2000_initial = date2mjd2000([2038 11 2 17 4 15]);

sma = 30.19115956e4;
ecc = 0.0431;
inc = deg2rad(87);
kep = [sma ecc inc 0 0 0]';

PROPERTIES.cR = 1;
PROPERTIES.AM = 2.5392;

BODY = celestial_body(2);
P_cb_days = 224.701;


%% Propagation

range = P_cb_days * 10;
mjd2000s = [mjd2000_initial mjd2000_initial + range];

OPTIONS_PROPAGATOR.is_state0_kep = true;
OPTIONS_PROPAGATOR.solve_method = 'direct';

EPH_2bp = propagate(kep, mjd2000s, BODY, PROPERTIES, struct, OPTIONS_PROPAGATOR);
EPH_2bp.name = '2BP';

OPTIONS_MODEL.use_J2 = true;
OPTIONS_MODEL.use_SRP = true;

EPH_pert = propagate(kep, mjd2000s, BODY, PROPERTIES, OPTIONS_MODEL, OPTIONS_PROPAGATOR);
EPH_pert.name = 'J2 + SRP';

OPTIONS_PROPAGATOR.solve_method = 'gauss';
EPH_gauss = propagate(kep, mjd2000s, BODY, PROPERTIES, OPTIONS_MODEL, OPTIONS_PROPAGATOR);
EPH_gauss.name = 'Gauss';

OPTIONS_PROPAGATOR.solve_method = 'direct';
t_direct = timeit(@() propagate(kep, mjd2000s, BODY, PROPERTIES, OPTIONS_MODEL, OPTIONS_PROPAGATOR));

OPTIONS_PROPAGATOR.solve_method = 'gauss';
t_gauss = timeit(@() propagate(kep, mjd2000s, BODY, PROPERTIES, OPTIONS_MODEL, OPTIONS_PROPAGATOR));

fprintf('Direct method : %.4f s\n', t_direct);
fprintf('Gauss method  : %.4f s\n', t_gauss);
fprintf('Speedup ratio : %.2fx\n', t_direct / t_gauss);


%% Orbits

step = 0.1;
range = 100;
mjd2000s = mjd2000_initial:step:mjd2000_initial + range;

ORBIT_2bp = eph2state(EPH_2bp, mjd2000s, BODY);
ORBIT_pert = eph2state(EPH_pert, mjd2000s, BODY);
ORBIT_gauss = eph2state(EPH_gauss, mjd2000s, BODY);

OPTIONS_DRAWER_ORBIT.draw_colored = true;
drawer_orbit(ORBIT_pert, BODY, OPTIONS_DRAWER_ORBIT);


%% Ground Tracks

step = 0.1;

P_kep_days = 2 * pi * sqrt(sma^3 / BODY.mu) / 86400;
mjd2000s_1P = mjd2000_initial:step:mjd2000_initial + P_kep_days;

CB_day_days = abs(BODY.P_sidereal) / 86400;
mjd2000s_1D = mjd2000_initial:step:mjd2000_initial + CB_day_days;

TRACK_2bp_1P = eph2track(EPH_2bp, mjd2000s_1P, BODY);
TRACK_2bp_1D = eph2track(EPH_2bp, mjd2000s_1D, BODY);

TRACK_pert_1P = eph2track(EPH_pert, mjd2000s_1P, BODY);
TRACK_pert_1D = eph2track(EPH_pert, mjd2000s_1D, BODY);

tracks_1P = [TRACK_2bp_1P TRACK_pert_1P];
OPTIONS_DRAWER_ORBIT.title = 'Ground Track - 1 orbital period';
drawer_track(tracks_1P, BODY, OPTIONS_DRAWER_ORBIT);

tracks_1D = [TRACK_2bp_1D TRACK_pert_1D];
OPTIONS_DRAWER_ORBIT.title = 'Ground Track - 1 planet revolution';
drawer_track(tracks_1D, BODY, OPTIONS_DRAWER_ORBIT);


%% Keplerian Elements

step = 1;
range = P_cb_days * 4;
mjd2000s = mjd2000_initial:step:mjd2000_initial + range;

KEP_2bp = eph2kep(EPH_2bp, mjd2000s, BODY);
KEP_pert = eph2kep(EPH_pert, mjd2000s, BODY);
KEP_gauss = eph2kep(EPH_gauss, mjd2000s, BODY);

KEP_diff.name = 'Gauss - Direct';
KEP_diff.x = mjd2000s;
KEP_diff.y = KEP_gauss.y - KEP_pert.y;
KEP_diff.y(6, :) = wrapToPi(KEP_diff.y(6, :));

OPTIONS_PLOTTER_KEP.time_unit_days = P_cb_days;
OPTIONS_PLOTTER_KEP.time_unit_name = 'Venus years';
plotter_kep([KEP_2bp KEP_pert], OPTIONS_PLOTTER_KEP);
plotter_kep(KEP_diff, OPTIONS_PLOTTER_KEP);


%% Filtering

step = 1;
range = P_cb_days * 4;
mjd2000s = mjd2000_initial:step:mjd2000_initial + range;

KEP_unfilt = eph2kep(EPH_pert, mjd2000s, BODY);
KEP_unfilt.name = 'Unfiltered';

P_kep_days = 2 * pi * sqrt(sma^3 / BODY.mu) / 86400;
KEP_filt_1.name = sprintf('Filtered - Spacecraft orbital period: %.2f days', P_kep_days);
KEP_filt_1.x = KEP_unfilt.x;
KEP_filt_1.y = movmean(KEP_unfilt.y, P_kep_days / step, 2, 'Endpoints', 'fill');

KEP_filt_2.name = sprintf('Filtered - Venus orbital period: %.2f days', P_cb_days);
KEP_filt_2.x = KEP_unfilt.x;
KEP_filt_2.y = movmean(KEP_unfilt.y, P_cb_days / step, 2, 'Endpoints', 'fill');

OPTIONS_PLOTTER_KEP.time_unit_days = P_cb_days;
OPTIONS_PLOTTER_KEP.time_unit_name = 'Venus years';
plotter_kep([KEP_unfilt KEP_filt_1 KEP_filt_2], OPTIONS_PLOTTER_KEP);


%% Sensitivity Analysis

n_sma = 25; n_inc = 10;
smas = linspace(sma * 0.5, sma * 1.5, n_sma);
incs = linspace(inc * 0.5, inc * 1.5, n_inc);

decc = NaN(n_inc, n_sma);
dinc = NaN(n_inc, n_sma);

range = 365 / 10;
mjd2000s = [mjd2000_initial mjd2000_initial + range];

OPTIONS_DATA.is_state0_kep = true;
OPTIONS_DATA.solve_method = 'direct';
OPTIONS_PROPAGATOR.use_J2 = true;
OPTIONS_PROPAGATOR.use_SRP = true;

for i = 1:n_inc
    for j = 1:n_sma
        kep_var_initial = kep;
        kep_var_initial(1) = smas(j);
        kep_var_initial(3) = incs(i);

        EPH_var = propagate(kep_var_initial, mjd2000s, BODY, PROPERTIES, OPTIONS_PROPAGATOR, OPTIONS_DATA);
        kep_var_final = car2kep(EPH_var.y(:, end), BODY.mu);

        decc(i, j) = kep_var_final(2) - kep_var_initial(2);
        dinc(i, j) = kep_var_final(3) - kep_var_initial(3);
    end
end  

plotter_sens(smas, incs, decc, dinc);
