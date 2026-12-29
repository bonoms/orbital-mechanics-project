function [a,e,i,OMEGA, omega, theta]=car2kep(r_vect, v_vect, mu)


% Transformation from cartesian coordinates to Keplerian parameters
%
%-------------------------------------------------------------------------------------
%
% Input arguments: 
% r_vect        [3x1]       position vector             [km]
% v_vect        [3x1]       velocity vector             [km/s]
% mu            [1x1]       gravitational parameter     [km^3/s^2]
%
%-------------------------------------------------------------------------------------
%
% Output arguments:
% a             [1x1]       semi-major axis             [km]
% e             [1x1]       eccentricity                [-]
% i             [1x1]       inclination                 [rad]
% OMEGA         [1x1]       RAAN                        [rad]
% omega         [1x1]       pericenter anomaly          [rad]
% theta         [1x1]       true anomaly                [rad]
%
%-------------------------------------------------------------------------------------
%
% we expect to have these gravitational parameter (mu):
%
%mu_Earth=398600 km^3/s^2
%mu_Sun=132712440018 km^3/s^2
%
% Authors:
%   alessandro brigada 
%-------------------------------------------------------------------------------------



r_norm=norm(r_vect);   %norm of position vector  [km]
v_norm=norm(v_vect);   %norm of velocity vector [km/s]


a=((2/r_norm) - ((v_norm)^2)/mu)^-1; 
h_vect=cross(r_vect, v_vect);                        %specific angular momentum [km^2/s] 
h_norm=norm(h_vect);                                 %norm of specific angular momentum
e_vect=cross(v_vect, h_vect)/mu - r_vect/r_norm;     %eccentricity vector
e=norm(e_vect);                                      %norm of eccentricity vector
i=acos(h_vect(3)/h_norm); 
N=cross([0;0;1],h_vect)/norm(cross([0;0;1],h_vect)); %nodes line 

if N(2)>=0
    OMEGA=acos(N(1)); 
else 
    OMEGA=2*pi-acos(N(1));
end

if e_vect(3)>=0
    omega=acos(dot(N,e_vect)/e); 
else 
    omega=2*pi-acos(dot(N,e_vect)/e);
end

vr=dot(v_vect,r_vect)/r_norm; %norm of radial velocity

if vr>=0    %case in which we move away from the pericenter
    theta=acos(dot(r_vect,e_vect)/(r_norm*e));
else        %case in which we approach the pericenter
    theta=2*pi - acos(dot(r_vect,e_vect)/(r_norm*e));
end



end