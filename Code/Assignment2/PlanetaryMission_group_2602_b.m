clear;
close all;
clc;

norad_id = 20959;
% norad_id = 27386;
range_days = 60;

ephemerisTable = read_horizons(sprintf("%d_horizons.txt", norad_id));
mjd2000s = [ephemerisTable.mjd2000(end) - range_days, ephemerisTable.mjd2000(end)];
KEP = horizons2kep(ephemerisTable, mjd2000s, norad_id);

plotter_kep(KEP, struct);