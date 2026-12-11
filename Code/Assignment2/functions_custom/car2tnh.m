function v_tnh = car2tnh(v_car, state)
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