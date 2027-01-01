%PlanetaryMission_group_2602_b Real satellite data analysis script (Part B).
%
% DESCRIPTION:
%   Loads JPL HORIZONS ephemeris data for a selected Earth satellite,
%   extracts Keplerian elements over the final window, and plots their
%   time evolution.
%
% USAGE:
%   Ensure Code/Assignment2 is on the MATLAB path (including functions_custom/tles)
%   and run:
%       PlanetaryMission_group_2602_b
%
% INPUT:
%   None (NORAD catalog ID and time window are defined in script)
%   norad_id[1]    NORAD catalog ID of the target object [-]
%   range_days[1]  Duration of the plotted window from final epoch [days]
%
% OUTPUT:
%   Figure showing the Keplerian element histories over time.
%
% CONTRIBUTORS:
%   Mikhail Kalashnikov
%   Neha Naidu
%
% VERSIONS
%   2027-01-01: Formatted header to match assignment specification
%

clear;
close all;
clc;
script_dir = fileparts(mfilename('fullpath'));
addpath(genpath(script_dir));

norad_id = 20959;
% norad_id = 27386;
range_days = 60;

ephemerisTable = read_horizons(sprintf("%d_horizons.txt", norad_id));
mjd2000s = [ephemerisTable.mjd2000(end) - range_days, ephemerisTable.mjd2000(end)];
KEP = horizons2kep(ephemerisTable, mjd2000s, norad_id);

plotter_kep(KEP, struct);