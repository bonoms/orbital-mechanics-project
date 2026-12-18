function [dv, mission] = legAssembler(tDep, tEnc, tArr, hMin)
%LEGASSEMBLER Computes the total delta-v for a two-leg transfer sequence
%
% PROTOTYPE:
% [dv, mission] = legAssembler(tDep, tEnc, tArr, hMin)
%
% INPUT:
% tDep [1x1] Departure epoch [T]
% tEnc [1x1] Encounter epoch [T]
% tArr [1x1] Arrival epoch [T]
%
% hMin [1x1] Minimum Mars flyby altitude [km], default 250
%
% OUTPUT:
% dv [1x1] Total delta-v required for the transfer [L/T]
% mission [1x1 struct] Lambert legs, event epochs, and bodyState keys.
%
% AUTHOR:
% Lorenzo Bonomi
%
% DESCRIPTION:
% Computes the total delta-v for a two-leg interplanetary transfer by
% solving two Lambert legs and a tangential powered flyby at Mars.

if nargin < 4
    hMin = 250;
end

bodies = {'asteroid', 'mars', 'venus'};

% Leg 1

tOf1 = 86400*(tEnc-tDep);

asteroid = bodyState(bodies{1}, tDep);
mars = bodyState(bodies{2}, tEnc);

[leg1] = legSolver(asteroid.r, mars.r, tOf1);

dv1 = norm(leg1.v1 - asteroid.v); % deltaV given at asteroid to be on trajectory 1

% Leg 2

tOf2 = 86400*(tArr-tEnc);

venus = bodyState(bodies{3}, tArr);

[leg2] = legSolver(mars.r, venus.r, tOf2);

dv2 = norm(leg2.v2 - venus.v); % deltaV given at asteroid to be on trajectory 1

% Fly-by

vInfMin = leg1.v2 - mars.v;
vInfPlus = leg2.v1 - mars.v;
RMars = astroConstants(24);

muMars = astroConstants(14);

flyByLeg = flyBy(vInfMin, vInfPlus, muMars, RMars, hMin);



% Total dv

dv = dv1 + dv2 + flyByLeg.dv;

% Tission parameters

mission.ok = ((leg1.error == 0) & (leg2.error == 0) & flyByLeg.ok == 1);

if ~mission.ok
    dv = inf;
end

mission.tOf1 = tOf1;
mission.tOf2 = tOf2;

mission.leg1 = leg1;
mission.leg2 = leg2;

mission.dv1 = dv1;
mission.dv2 = dv2;

mission.epochs = [tDep, tEnc, tArr];
mission.bodies = bodies;

mission.flyby = flyByLeg;
mission.dv = dv;

end