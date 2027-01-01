function v_tnh = car2tnh(v_car, state)
%car2tnh Rotate a vector from inertial Cartesian frame to TNH frame
%
% PROTOTYPE:
%   v_tnh = car2tnh(v_car, state)
%
% INPUT:
%   v_car[3x1]  Vector in inertial Cartesian frame [any]
%   state[6x1]  Cartesian state (rx, ry, rz, vx, vy, vz) [km, km/s]
%
% OUTPUT:
%   v_tnh[3x1]  Vector expressed in tangential-normal-out-of-plane frame [same as v_car]
%
% CONTRIBUTORS:
%   Mikhail Kalashnikov
%
% VERSIONS
%   2027-01-01: Formatted header to match assignment specification
%
    r = state(1:3);
    v = state(4:6);

    h = cross(r, v);
    n = cross(h, v);
    
    t_hat = v / norm(v);
    h_hat = h / norm(h);
    n_hat = n / norm(n);

    R = [t_hat(:)'; n_hat(:)'; h_hat(:)'];
    v_tnh = R * v_car;
end