% optimoptions and fmincon.
o = optimoptions ("fmincon", "Display", "off");
check ("optimoptions gives a struct with the option", isstruct (o) && strcmp (o.Display, "off"));
check ("optimoptions refuses another solver", fails_with (@() optimoptions ("fsolve"), "standin:optimoptions:solver"));

% The bounded example of MATLAB's fmincon page (written from memory, not checked).
f = @(x) 1 + x(1)/(1+x(2)) - 3*x(1)*x(2) + x(2)*(1+x(1));
[x, v, e, out] = fmincon (f, [0.5 1], [], [], [], [], [0 0], [1 2], [], o);
check ("bounded example, x = 1, 2, value -2/3", max (abs (x - [1 2])) < 1e-6 && abs (v + 2/3) < 1e-6 && e > 0);
check ("x keeps the row shape of x0", isequal (size (x), [1 2]));

function [f, g] = rosen (x)
  f = 100*(x(2) - x(1)^2)^2 + (1 - x(1))^2;
  g = [-400*x(1)*(x(2) - x(1)^2) - 2*(1 - x(1)); 200*(x(2) - x(1)^2)];
end
og = optimset ("GradObj", "on", "TolX", 1e-30, "TolFun", 1e-30, "MaxIter", 1000);
x = fmincon (@rosen, [-1.2; 1], [], [], [], [], [-Inf; -Inf], [Inf; Inf], [], og);
check ("Rosenbrock with gradient, infinite bounds, 1e-8", max (abs (x - 1)) < 1e-8);
x = fmincon (@rosen, [-1.2; 1], [], [], [], [], [-Inf; -Inf], [Inf; Inf]);
check ("Rosenbrock without gradient or options, 1e-6", max (abs (x - 1)) < 1e-6);
% Bound of 0.5 on x2 active: x1 solves 400 x^3 - 198 x - 2 = 0 (derivative in x1 set to zero by hand).
c = max (real (roots ([400 0 -198 -2])));
[x, ~, e] = fmincon (@rosen, [0.2; 0.2], [], [], [], [], [-Inf; -Inf], [Inf; 0.5], [], og);
check ("Rosenbrock with an active upper bound", max (abs (x - [c; 0.5])) < 1e-7 && x(2) <= 0.5 && e > 0);
o2 = struct ("gradobj", "ON", "maxiter", 1000);
x = fmincon (@rosen, [-1.2; 1], [], [], [], [], [], [], [], o2);
check ("option names in another case", max (abs (x - 1)) < 1e-8);
x = fmincon (@rosen, [-1.2; 1], [], [], [], [], [], [], [], optimoptions ("fmincon", "SpecifyObjectiveGradient", true));
check ("options from optimoptions, new spelling", max (abs (x - 1)) < 1e-8);

% Same shape as the authors' first call: 4 unknowns, no gradient, some infinite bounds, a logistic curve. Made-up data.
t = (1963:2007)';  p = [-2.5; 3; 0.08; 1985];
curve = @(q, t) q(1) + q(2) ./ (1 + exp (-q(3) * (t - q(4))));
y = curve (p, t);
q = fmincon (@(q) sum ((y - curve (q, t)).^2), [-2; 2; 0.05; 1980], [], [], [], [], [-Inf; 0; 0; 1900], [Inf; Inf; 1; 2100], [], o);
check ("logistic fit recovers the curve to 1e-6", max (abs (curve (q, t) - y)) < 1e-6);

% Same shape as the authors' second call: 3 unknowns of unlike size, x0 a row, gradient given, tolerances 1e-30.
function [f, g] = steady (x)
  r = [x(1)*x(3) - 0.0126*0.915; x(2) + 5*x(1) - (0.2164 + 5*0.0126); x(3)^2 + x(2) - (0.915^2 + 0.2164)];
  J = [x(3) 0 x(1); 5 1 0; 0 1 2*x(3)];
  f = r' * r;
  g = 2 * J' * r;
end
o3 = optimset ("GradObj", "on", "TolX", 1e-30, "TolFun", 1e-30, "TolCon", 1e-30, "Display", "off");
[x, v] = fmincon (@steady, [0.02 0.3 0.8], [], [], [], [], [0 0 0], [1 1 1], [], o3);
check ("three equations, row start, 1e-6 relative", max (abs (x ./ [0.0126 0.2164 0.915] - 1)) < 1e-6 && isrow (x));

check ("more than 100 unknowns refused", ...
       fails_with (@() fmincon (@(x) sum (x.^2), ones (101, 1), [], [], [], [], [], []), "standin:fmincon:large"));
check ("a linear constraint is refused", ...
       fails_with (@() fmincon (@(x) x^2, 1, 1, 1), "standin:fmincon:constraints"));
