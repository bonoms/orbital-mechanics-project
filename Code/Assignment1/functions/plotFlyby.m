function plotFlyby(missionF, hMin)
% plotFlyby.m - Analyses and plots the Mars powered flyby of the selected mission.
%
% PROTOTYPE:
%   plotFlyby(missionF, hMin)
%
% DESCRIPTION:
%   Recomputes the flyby of the selected mission, prints the time spent in
%   Mars' sphere of influence and the flyby velocity change, and draws the
%   two hyperbolic arcs in the flyby plane (2D), with Mars at the origin and
%   the common pericentre on the x axis.
%
% INPUT:
%   missionF[struct]  Selected mission (fields leg1, leg2, epochs)   [-]
%   hMin[1]           Minimum flyby altitude                         [km]
%
% OUTPUT:
%   (none)            Printed flyby data and a figure with the two hyperbolic arcs
%
% FUNCTIONS CALLED:
%   astroConstants, bodyState, flyBy
%
% CONTRIBUTORS:
%   Alessandro Brigada
%
% VERSIONS:
%   2026-12-24: first version

muM  = astroConstants(14);                           % Mars gravitational parameter [km^3/s^2]
RM   = astroConstants(24);                           % Mars radius [km]
rMax = 20*RM;                                        % largest plotted radius [km]

mar = bodyState('mars', missionF.epochs(2));         % Mars state at the flyby
vInfMin  = missionF.leg1.v2(:) - mar.v(:);           % incoming excess velocity [km/s]
vInfPlus = missionF.leg2.v1(:) - mar.v(:);           % outgoing excess velocity [km/s]
fb = flyBy(vInfMin, vInfPlus, muM, RM, hMin);        % rp, eMin, ePlus

%% TIME IN THE SOI
rSOI = 577227;                                       % Mars SOI radius (a_Mars based), as in flyBy [km]

aMin = fb.rp / (1 - fb.eMin);                        % incoming semi-major axis (negative) [km]
FMin = acosh((1 - rSOI/aMin) / fb.eMin);             % hyperbolic anomaly at r = rSOI
tMin = sqrt(-aMin^3/muM) * (fb.eMin*sinh(FMin) - FMin);      % SOI entry -> pericentre [s]

aPlus = fb.rp / (1 - fb.ePlus);                      % outgoing semi-major axis (negative) [km]
FPlus = acosh((1 - rSOI/aPlus) / fb.ePlus);
tPlus = sqrt(-aPlus^3/muM) * (fb.ePlus*sinh(FPlus) - FPlus); % pericentre -> SOI exit [s]

%% VELOCITY CHANGE OF THE FLYBY
dvFb = norm(vInfPlus - vInfMin);                     % [km/s]

fprintf('\nrSOI = %.0f km | rp = %.1f km | e- = %.2f | e+ = %.2f\n', rSOI, fb.rp, fb.eMin, fb.ePlus);
fprintf('time in SOI = %.2f h (in %.2f h + out %.2f h)\n', (tMin+tPlus)/3600, tMin/3600, tPlus/3600);
fprintf('dv_fb = %.4f km/s | dv_ga = %.4f km/s\n', dvFb, fb.dv);

%% PLOT
pMin  = fb.rp*(1 + fb.eMin);                         % semi-latus rectum, incoming [km]
pPlus = fb.rp*(1 + fb.ePlus);                        % semi-latus rectum, outgoing [km]
thMin  = linspace(-acos((pMin/rMax - 1)/fb.eMin), 0, 500);
thPlus = linspace(0, acos((pPlus/rMax - 1)/fb.ePlus), 500);
rMin  = pMin  ./ (1 + fb.eMin*cos(thMin));
rPlus = pPlus ./ (1 + fb.ePlus*cos(thPlus));

figure; hold on; grid on; axis equal
th = linspace(0, 2*pi, 200);
fill(RM*cos(th), RM*sin(th), [0.85 0.4 0.2], 'EdgeColor', 'none', 'DisplayName', 'Mars');
plot((RM+hMin)*cos(th), (RM+hMin)*sin(th), 'k--', 'DisplayName', 'R_M + h_{min}');
plot(rMin.*cos(thMin),   rMin.*sin(thMin),   'b', 'LineWidth', 1.5, 'DisplayName', 'Incoming hyperbola');
plot(rPlus.*cos(thPlus), rPlus.*sin(thPlus), 'r', 'LineWidth', 1.5, 'DisplayName', 'Outgoing hyperbola');
plot(fb.rp, 0, 'ko', 'MarkerFaceColor', 'k', 'DisplayName', 'Pericentre (\Deltav_{ga})');
xlim([-2e4 2e4]);
xlabel('x [km]'); ylabel('y [km]'); title('Powered flyby at Mars (flyby plane)');
legend('Location', 'best')
end