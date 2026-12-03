function [flyBy] = flyBy(vInfMin, vInfPlus, mu, Rplanet, minAlt)
% vInfIn, vInfOut: planet-relative velocity vectors [km/s]
% mu: planet gravitational parameter [km^3/s^2]
% rpMin: minimum radius measured from the planet's center [km]

% parameters not dependant 

deltaVal = atan2(norm(cross(vInfMin,vInfPlus)), dot(vInfMin,vInfPlus));

% minus parameters

eMin = @(rP) 1 + rP*norm(vInfMin)^2/mu;
deltaMin = @(rP) 2*asin(1/eMin(rP));

% plus parameters

ePlus = @(rP) 1 + rP*norm(vInfPlus)^2/mu;
deltaPlus = @(rP) 2*asin(1/ePlus(rP));

% sum 
delta = @(rP) deltaMin(rP)/2 + deltaPlus(rP)/2;

rPval0 = Rplanet;

rPval = fsolve(@(rP) delta(rP) - deltaVal, rPval0);

if (Rplanet > rPval + minAlt)
    flyBy.ok = true;
else
    flyBy.ok = false;
end

flyBy.dv = abs(sqrt(norm(vInfPlus)^2 + 2*mu/rPval) - ...
    sqrt(norm(vInfMin)^2 + 2*mu/rPval));


end
