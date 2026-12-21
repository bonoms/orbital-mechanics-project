function [v_inf_plus] = rodrigues(v_inf_I,u,delta)

%u = u/norm(u);   
v_inf_plus = v_inf_I*cos(delta) + cross(u,v_inf_I)*sin(delta) + u*dot(u,v_inf_I)*(1-cos(delta));
end

