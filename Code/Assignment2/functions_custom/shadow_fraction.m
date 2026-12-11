function nu = shadow_fraction(a, b, c)
    if c >= a + b
        nu = 1;
    elseif c <= a - b
        nu = 0;
    elseif c <= b - a
        nu = 1 - (a / b)^2;
    else
        x = (c^2 + a^2 - b^2) / (2 * c);
        y = sqrt(max(a^2 - x^2, 0));
        A = a^2 * acos(clip(x / a, -1, 1)) ...
            + b^2 * acos(clip((c - x) / b, -1, 1)) - c * y;
        nu = 1 - A / (pi * b^2);
    end
end