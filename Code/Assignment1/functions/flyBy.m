function [fb] = flyBy(vInfMin, vInfPlus, mu, Rplanet, minAlt)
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

f = @(rP) delta(rP) - deltaVal;      % zero at the required pericentre
rpMin = Rplanet + minAlt;            % lowest allowed pericentre
rpMax = 577227;                      % mars sphere of influence [km]

if f(rpMin) < 0 || f(rpMax) > 0 % check if defletion is too big or small compared to required
    fb.ok = false;
    fb.dv = Inf;
    fb.h = NaN;
    return
end

rPval = fzero(f, [rpMin, rpMax]);

fb.ok = true;
fb.dv = abs(sqrt(norm(vInfPlus)^2 + 2*mu/rPval) - ...
    sqrt(norm(vInfMin)^2 + 2*mu/rPval));
fb.h = rPval - Rplanet;
fb.rp = rPval;                    % pericentre radius [km]
fb.eMin = eMin(rPval);            % incoming hyperbola eccentricity
fb.ePlus = ePlus(rPval);          % outgoing hyperbola eccentricity

end
