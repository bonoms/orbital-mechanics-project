function [missionF, dvF, xF] = missionFinder(hMin,tStart,tEnd,ToF1min,ToF1max,ToF2min,ToF2max, ...
    halfWin,stepDep,stepToF1,stepToF2,nCandidates,stepNode, ...
    fineWindow,fineDepStep,fineTof1Step,fineTof2Step)
%% MISSION_FINDER Nodal window search for the Asteroid 1534 - Mars (PGA) - Venus mission
%
% The departure windows are centred on the nodal passages of the asteroid 
% through Mars' orbital plane. 
% Around each node (+-halfWin days) a grid on
% departure date, ToF1 and ToF2 is swept: leg 1 (asteroid -> Mars) is solved
% for every (tDep, ToF1), leg 2 (Mars -> Venus) for every resulting flyby
% date and ToF2, and the two legs are patched with a powered flyby above
% the minimum altitude. The cost is dv_tot = dv_dep + dv_ga + dv_arr.
% The nCandidates cheapest windows are refined within +-fineWindow days.
%
% PROTOTYPE:
%   [missionF, dvF, xF] = missionFinder_2(hMin,tStart,tEnd,ToF1min,ToF1max,ToF2min,ToF2max, ...
% halfWin,stepDep,stepToF1,stepToF2,nCandidates,stepNode, ...
 %   fineWindow,fineDepStep,fineTof1Step,fineTof2Step)
% INPUT:
%   hMin[1]       Minimum flyby altitude above Mars             [km]
%   tStart[1]     Earliest departure epoch                      [MJD2000 days]
%   tEnd[1]       Latest arrival epoch                          [MJD2000 days]
%   ToF1min[1]    Minimum time of flight, asteroid -> Mars      [days]
%   ToF1max[1]    Maximum time of flight, asteroid -> Mars      [days]
%   ToF2min[1]    Minimum time of flight, Mars -> Venus         [days]
%   ToF2max[1]    Maximum time of flight, Mars -> Venus         [days]
%   halfWin[1]    Departure window half-width                  [days]
%   stepDep[1]    Coarse departure step                        [days]
%   stepToF1[1]   Coarse first-leg duration step               [days]
%   stepToF2[1]   Coarse second-leg duration step              [days]
%   nCandidates   Number of nodal windows to refine
%   stepNode[1]   Node sampling step                           [days]
%   fineWindow    Refinement half-width on each axis           [days]
%   fineDepStep   Refined departure step                       [days]
%   fineTof1Step  Refined first-leg duration step              [days]
%   fineTof2Step  Refined second-leg duration step             [days]
%
% OUTPUT:
%   missionF[struct]   Optimal mission
%   dvF[1]             Total cost dv_dep + dv_ga + dv_arr        [km/s]
%   xF[1x3]            Departure, flyby, arrival epochs          [MJD2000 days]
%
%
% FUNCTIONS CALLED:
%   bodyState, legSolver, flyBy, legAssembler, astroConstants,
%   mjd20002date,car2kep
% AUTHORS: Alessandro Brigada.
%
% VERSION
% 2026-12-15

%% DATA

muM  = astroConstants(14);          % Mars gravitational parameter [km^3/s^2]
RM   = astroConstants(24);          % Mars radius [km]
muS = astroConstants(4);          % Sun gravitational parameter [km^3/s^2]
AU  = astroConstants(2);          % astronomical unit [km]
%% NODAL PASSAGES of the asteroid w.r.t. Mars' orbital plane
% The asteroid is on the node when its position lies in Mars' plane:

tN = tStart : stepNode : (tEnd - ToF1min - ToF2min); % last useful departure
s  = zeros(size(tN));

for j = 1:length(tN)

    ast  = bodyState('asteroid', tN(j));
    mars = bodyState('mars',     tN(j));
    hM   = cross(mars.r(:), mars.v(:));
    hM   = hM / norm(hM);                   % unit normal to Mars' orbit
    s(j)  = dot(ast.r(:), hM);              % height above Mars' plane [km]
end

iNode = s(1:end-1) .* s(2:end) < 0;   %logical array for the sign change cause it means that the asteroid crossed the node
tNode = tN(iNode);

%% JOINT SWEEP around each node

ToF1v = ToF1min : stepToF1 : ToF1max;        %intervals of the time of flight
ToF2v = ToF2min : stepToF2 : ToF2max;

nW = length(tNode);                         %number of nodes
results = struct([]);      

for n = 1:nW
    results(n).tNode = tNode(n);            % date of the node
    results(n).dv    = NaN;                 % dv tot
    results(n).tDep  = NaN;                 % departure
    results(n).tEnc  = NaN;                 % flyby
    results(n).tArr  = NaN;                 % arrival
    results(n).dv1   = NaN;                 % departure's dv
    results(n).dvGa  = NaN;                 % flyby's dv
    results(n).dv2   = NaN;                 % arrival's dv
    results(n).h     = NaN;                 
end

for n = 1:nW

    tDepV = (tNode(n) - halfWin) : stepDep : (tNode(n) + halfWin); 

    %% computing all legs 1, 2 and then flyby.
    nD = length(tDepV);  
    n1 = length(ToF1v);
    %initializing
    dv1  = NaN(nD, n1);     
    vArr = NaN(3, nD, n1);
    tEncM = NaN(nD, n1);
    %Leg 1: all (tDep, ToF1) -> dv1 and arrival velocity at Mars
    for i = 1:nD
        ast = bodyState('asteroid', tDepV(i));
        for a = 1:n1
            tEnc = tDepV(i) + ToF1v(a);
            mars = bodyState('mars', tEnc);
            leg1 = legSolver(ast.r(:), mars.r(:), ToF1v(a)*86400);    %computing leg 1 given the chosen days and tEnc

            if leg1.error == 0
                dv1(i,a)    = norm(leg1.v1(:) - ast.v(:));            % deltav departure
                vArr(:,i,a) = leg1.v2(:);                             % v arrival
                tEncM(i,a)  = tEnc;                                   % day of arrival
            end
        end
    end

    %Leg 2: computed once for every distinct encounter date

    tEncU = unique(tEncM(~isnan(tEncM)));  %keep only the lambert arcs valid (eliminate the one that gives nan) and eliminates doubles (two different manouvres could arrive to mras the same day).
    n2  = length(ToF2v);
    %initialize for leg2
    dv2  = NaN(length(tEncU), n2);
    vDep = NaN(3, length(tEncU), n2);
    VM   = NaN(3, length(tEncU));

    for e = 1:length(tEncU)
        mars = bodyState('mars', tEncU(e));
        VM(:,e) = mars.v(:);
        for b = 1:n2
            tArr = tEncU(e) + ToF2v(b); % arrival at Venus
            ven  = bodyState('venus', tArr);
            leg2 = legSolver(mars.r(:), ven.r(:), ToF2v(b)*86400);
            if leg2.error == 0
                dv2(e,b)    = norm(leg2.v2(:) - ven.v(:));
                vDep(:,e,b) = leg2.v1(:);
            end
        end
    end

    % Coupling: powered flyby for every (tDep, ToF1, ToF2)
    best = Inf;                                  
    for i = 1:nD
        for a = 1:n1
            if isnan(dv1(i,a)), continue; end                   %% failed Lambert: skip to the next one
            e = find(tEncU == tEncM(i,a), 1);                   %i take only the leg2 that ''leaves'' on the same day of leg1
            vInfMin = vArr(:,i,a) - VM(:,e);
            for b = 1:n2                                        %i try every leg 2 for that date, for every tof2v
                if isnan(dv2(e,b)), continue; end %% failed Lambert: skip to the next one
                if tEncM(i,a) + ToF2v(b) > tEnd, continue; end  % arrival after the latest allowed date
                vInfPlus = vDep(:,e,b) - VM(:,e);               %compute v_inf flyby
                fb = flyBy(vInfMin, vInfPlus, muM, RM, hMin);
                if ~fb.ok, continue; end                       
                dvTot = dv1(i,a) + fb.dv + dv2(e,b);            %compute the total dv
                if dvTot < best
                    best = dvTot;
                    results(n).dv   = dvTot;
                    results(n).tDep = tDepV(i);
                    results(n).tEnc = tEncM(i,a);
                    results(n).tArr = tEncM(i,a) + ToF2v(b);
                    results(n).dv1  = dv1(i,a);
                    results(n).dvGa = fb.dv;
                    results(n).dv2  = dv2(e,b);
                    results(n).h    = fb.h;
                end
            end
        end
    end
    
end

%% REFINEMENT of the best nodal windows

[~, order] = sort([results.dv]);                              %put the nodes in ascending order and NaN at the end (i don't take the value but just the index)
top = order(1:nCandidates);                                             %take the best ones
fine = struct('tNode', {}, 'tDep', {}, 'tEnc', {}, 'tArr', {}, 'dv', {}, 'mission', {});

for k = 1:length(top)
    R = results(top(k));

    % final grid around the coarse solution.

    ToF1c = R.tEnc - R.tDep;   
    ToF2c = R.tArr - R.tEnc;
    best = Inf;
    for tD = R.tDep - fineWindow : fineDepStep : R.tDep + fineWindow
        for T1 = ToF1c - fineWindow : fineTof1Step : ToF1c + fineWindow
            for T2 = ToF2c - fineWindow : fineTof2Step : ToF2c + fineWindow
                tE = tD + T1;
                tA = tD + T1 + T2;
                if tA > tEnd, continue; end                    % arrival after the latest allowed date
                [dv, mission] = legAssembler(tD, tE, tA, hMin);  %re_calculate leg1,flyby and leg2 with legassembler
                if mission.ok && dv < best                                %if the mission is possible and cheaper i save it.
                    best = dv; 
                    x0 = [tD, tE, tA];                     %at the end of every cicle this is the best solution.
                end
            end
        end
    end

    % saving the result
    if isfinite(best)                                                      %if value found is finite we save it, otherwise it is saved as inf
        fine(k).tDep = x0(1);  
        fine(k).tEnc = x0(2);  
        fine(k).tArr = x0(3);
        fine(k).dv   = best;
        fine(k).tNode   = R.tNode;
        [~, fine(k).mission] = legAssembler(x0(1), x0(2), x0(3), hMin);
    else
        fine(k).tDep = NaN;  
        fine(k).tEnc = NaN;  
        fine(k).tArr = NaN;
        fine(k).dv   = Inf;  
        fine(k).tNode = R.tNode;
        fine(k).mission = [];
    end
end

for k = 1:length(fine)
    m = fine(k).mission;
    fprintf('%d) node %s | dep %s | fb %s | arr %s | ToF1 %4.0f | ToF2 %4.0f | dv_dep %.4f | dv_ga %.4f | dv_arr %.4f | h %.1f | dv %.4f\n', k, ...
        datestr(datenum(mjd20002date(fine(k).tNode))), datestr(datenum(mjd20002date(fine(k).tDep))), ...
        datestr(datenum(mjd20002date(fine(k).tEnc))), datestr(datenum(mjd20002date(fine(k).tArr))), ...
        fine(k).tEnc-fine(k).tDep, fine(k).tArr-fine(k).tEnc, ...
        m.dv1, m.flyby.dv, m.dv2, m.flyby.h, fine(k).dv);
end

% finding and then re_calculate the best option
[~, kBest] = min([fine.dv]);
xF = [fine(kBest).tDep, fine(kBest).tEnc, fine(kBest).tArr];
[dvF, missionF] = legAssembler(xF(1), xF(2), xF(3), hMin);



% display of solutions
dateDep = mjd20002date(xF(1));
dateEnc = mjd20002date(xF(2));
dateArr = mjd20002date(xF(3));

fprintf('\nFINAL SOLUTION\n');
fprintf('Departure:  %04d-%02d-%02d %02d:%02d:%05.2f\n', dateDep);
fprintf('Mars flyby: %04d-%02d-%02d %02d:%02d:%05.2f\n', dateEnc);
fprintf('Arrival:    %04d-%02d-%02d %02d:%02d:%05.2f\n', dateArr);
fprintf('ToF1:       %.2f days\n', xF(2)-xF(1));
fprintf('ToF2:       %.2f days\n', xF(3)-xF(2));
fprintf('Total dv:   %.4f km/s\n', dvF);

%% HELIOCENTRIC ARCS

% positions at the three events
ast = bodyState('asteroid', xF(1));
mar = bodyState('mars',     xF(2));

% leg 1: asteroid -> Mars
[a1, e1, i1] = car2kep(ast.r(:), missionF.leg1.v1(:), muS);


% leg 2: Mars -> Venus
[a2, e2, i2] = car2kep(mar.r(:), missionF.leg2.v1(:), muS);

fprintf('\nLeg 1: a = %.4f AU | e = %.4f | i = %.3f deg\n', a1/AU, e1, rad2deg(i1));
fprintf('Leg 2: a = %.4f AU | e = %.4f | i = %.3f deg\n',   a2/AU, e2, rad2deg(i2));

%% velocities of departure and arrival
fprintf('\nv_z asteroid = %.4f km/s | v_z spacecraft = %.4f km/s | dv_z = %.4f km/s\n', ...
    ast.v(3), missionF.leg1.v1(3), missionF.leg1.v1(3) - ast.v(3));

ven = bodyState('venus', xF(3));
fprintf('\n|V_sc| at Venus = %.3f km/s | |V_Venus| = %.3f km/s\n', norm(missionF.leg2.v2), norm(ven.v));

end


