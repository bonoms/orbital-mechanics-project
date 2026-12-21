function [r0, V0, fail,tf,Yf,tn,Yn] = failedFlyby(xF, hMin)
muM = astroConstants(14);   
RM = astroConstants(24); 
muS = astroConstants(4);
tDep = xF(1);  tEnc = xF(2);  tArr = xF(3);
AU   = astroConstants(2); 

%% 1. v_inf at Mars from the two Lambert arcs
ast  = bodyState('asteroid', tDep);
mars = bodyState('mars',     tEnc);
ven  = bodyState('venus',    tArr);
leg1 = legSolver(ast.r(:),  mars.r(:), (tEnc - tDep)*86400);
leg2 = legSolver(mars.r(:), ven.r(:),  (tArr - tEnc)*86400);

vInfMin  = leg1.v2(:) - mars.v(:);      % incoming, relative to Mars [km/s]
vInfPlus = leg2.v1(:) - mars.v(:);      % nominal outgoing, relative to Mars [km/s]
vm = norm(vInfMin);   
vp = norm(vInfPlus);
fb = flyBy_tent(vInfMin, vInfPlus, muM, RM, hMin);    % ok, dv, h
if ~fb.ok
    error('plotFlyby: the flyby of these dates is not feasible.');
end

rp_nom  = RM + fb.h;                          % nominal pericentre radius
vpMin   = sqrt(vm^2 + 2*muM/rp_nom);          % nominal, before the burn
vpPlus  = sqrt(vp^2 + 2*muM/rp_nom);          % nominal, after the burn
dvp     = vpPlus - vpMin;                     % signed tangential impulse
%% computing new flyby characteristics
h_new = fb.h * 1.3;
rp_new = RM + h_new;

vpMin_new = sqrt(vm^2 + 2*muM/rp_new);
vpPlus_new = vpMin_new + dvp;       % same impulse at the new pericentre

vInfPlus_new = sqrt(vpPlus_new^2 - 2*muM/rp_new);

%final parameters
eMin_new   = 1 + rp_new*vm^2/muM;
deltaMin_new = 2*asin(1/eMin_new);

ePlus_new = 1 + rp_new*vInfPlus_new^2/muM;
deltaPlus_new = 2*asin(1/ePlus_new);
delta_new = deltaMin_new/2 + deltaPlus_new/2;   

%%
u = cross(vInfMin, vInfPlus);
u = u / norm(u);          % unit normal to the flyby plane
%%
dir_new = rodrigues(vInfMin/vm, u, delta_new);   % unit direction of v_inf+'
vInfPlus_new_vec = vInfPlus_new * dir_new;       % v_inf+' vector [km/s]
%%test
delta_nom = atan2(norm(cross(vInfMin, vInfPlus)), dot(vInfMin, vInfPlus));
err = norm(rodrigues(vInfMin/vm, u, delta_nom) - vInfPlus/vp);         % ~1e-12

%%save in struct
fail.h        = h_new;              % [km]
fail.rp       = rp_new;             % [km]
fail.eMin     = eMin_new;           % [-]
fail.ePlus    = ePlus_new;          % [-]
fail.delta    = delta_new;          % [rad]
fail.vpMin    = vpMin_new;          % [km/s]
fail.vpPlus   = vpPlus_new;         % [km/s]
fail.vInfPlus = vInfPlus_new_vec;   % [3x1, km/s]
fail.dvp      = dvp;                % signed impulse [km/s]

%%heliocentric state right after the failed flyby
r0 = mars.r(:);                          % s/c position = Mars position at tEnc [km]
V0 = mars.v(:) + vInfPlus_new_vec;       % heliocentric velocity [km/s]

%% propagation of failed leg and comparison with nominal 
opts = odeset('RelTol', 1e-12, 'AbsTol', 1e-12);
ToF2 = (xF(3) - xF(2))*86400;                                    % [s]

[tf, Yf] = ode113(@(t,y) ode_2bp(t, y, muS), [0 ToF2], [r0; V0], opts);    % failed
[tn, Yn] = ode113(@(t,y) ode_2bp(t, y, muS), [0 ToF2], [mars.r(:); leg2.v1(:)], opts);  % nominal
%% distance from Venus at the nominal arrival epoch
ven = bodyState('venus', xF(3)); 
dFail = norm(Yf(end,1:3).' - ven.r(:));          % failed arc [km]

fprintf('Distance from Venus at t_arr: failed = %.0f km (%.4f AU)', ...
    dFail, dFail/AU);

end