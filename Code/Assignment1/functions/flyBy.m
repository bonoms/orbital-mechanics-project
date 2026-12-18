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

f = @(rP) delta(rP) - deltaVal;      % zero at the required pericentre
rpMin = Rplanet + minAlt;            % lowest allowed pericentre
rpMax = 1e9;                         % "very far" pass [km]

if f(rpMin) < 0
    % even at the minimum altitude the planet cannot turn v_inf enough
    flyBy.ok = false;  
    flyBy.dv = Inf;  
    flyBy.h = NaN;
    return
elseif f(rpMax) > 0
    rPval = rpMax;                   % delta ~ 0: almost no deflection needed
else
    rPval = fzero(f, [rpMin, rpMax]);   % root is inside the bracket
end
flyBy.ok = true;

flyBy.dv = abs(sqrt(norm(vInfPlus)^2 + 2*mu/rPval) - ...
    sqrt(norm(vInfMin)^2 + 2*mu/rPval));

flyBy.h = rPval - Rplanet;

end
