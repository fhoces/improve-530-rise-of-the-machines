1;  % a script, not a function file
function [r, J] = rosenr (x)
  r = [10*(x(2) - x(1)^2); 1 - x(1)];
  J = [-20*x(1), 10; -1, 0];
end
o = optimset ("Jacobian", "on", "TolX", 1e-9, "TolFun", 1e-9, "MaxIter", 100, "MaxFunEvals", 1e6, "Display", "off");
[x, s, r, e, out, lam, J] = lsqnonlin (@rosenr, [-1.2; 1], [], [], o);
check ("Rosenbrock, x = 1, 1, sum of squares below 1e-12", max (abs (x - 1)) < 1e-6 && s < 1e-12 && e > 0);
check ("seven outputs with the documented fields", isfield (out, "iterations") && isfield (out, "funcCount") && ...
       isfield (out, "message") && isfield (lam, "lower") && isfield (lam, "upper") && issparse (J) && isequal (size (J), [2 2]));
check ("second output is the sum of squares of the third", abs (s - sum (r.^2)) <= eps);
[x, s, ~, e, ~, lam] = lsqnonlin (@rosenr, [-1.2; 1], [-Inf; -Inf], [0.5; Inf], o);
check ("upper bound 0.5 on x1: x = 0.5, 0.25, sum of squares 0.25", ...
       max (abs (x - [0.5; 0.25])) < 1e-6 && abs (s - 0.25) < 1e-9 && x(1) <= 0.5 && e > 0);
check ("the multiplier of the active bound is positive, the others zero", lam.upper(1) > 0 && lam.upper(2) == 0 && all (lam.lower == 0));

% The example of MATLAB's lsqnonlin page (written from memory, not checked).
k = 1:10;
f = @(x) 2 + 2*k - exp (k*x(1)) - exp (k*x(2));
[x, s, ~, e] = lsqnonlin (f, [0.3 0.4]);
check ("ten residuals, no Jacobian: x = 0.2578, 0.2578, sum of squares 124.3622", ...
       max (abs (x - 0.2578)) < 1e-4 && abs (s - 124.3622) < 1e-4 && e > 0 && isrow (x));

[~, ~, ~, e, out] = lsqnonlin (@rosenr, [-1.2; 1], [], [], optimset (o, "MaxIter", 1));
check ("MaxIter 1 gives exitflag 0", e == 0 && out.iterations == 1);
[x, s, ~, ~, out] = lsqnonlin (@rosenr, [1; 1], [], [], o);
check ("started at the answer it stays there", isequal (x, [1; 1]) && s == 0 && out.iterations == 0);
[x, ~, ~, e] = lsqnonlin (@rosenr, [-1.2; 1], [], [], struct ("jacobian", "On", "tolx", 1e-9, "TOLFUN", 1e-9));
check ("option names in another case", max (abs (x - 1)) < 1e-6 && e > 0);
x = lsqnonlin (@rosenr, [3; 1], [-Inf; -Inf], [0.5; Inf], o);
check ("a start outside the bounds is moved inside", max (abs (x - [0.5; 0.25])) < 1e-6);

% A residual that is complex on part of the line: the step there must be refused, not accepted.
function [r, J] = rooty (x)
  r = sqrt (x) - 0.1;
  J = 0.5 / sqrt (x);
end
[x, s, ~, e] = lsqnonlin (@rooty, 4, [], [], o);
check ("steps to a complex residual are refused", isreal (x) && abs (x - 0.01) < 1e-8 && e > 0);
check ("many unknowns without a Jacobian refused", ...
       fails_with (@() lsqnonlin (@(x) x, ones (101, 1)), "standin:lsqnonlin:large"));
check ("a Jacobian of the wrong size refused", ...
       fails_with (@() lsqnonlin (@(x) deal (x, speye (3)), ones (2, 1), [], [], o), "standin:lsqnonlin:jacobian"));

% 2,000 unknowns whose full Gauss-Newton steps leave the region where the logarithm exists: the lower bound must stop
% them, and the points held on the bound must come back to a root inside.
function [r, J] = logs (x, xs)
  n = numel (x);
  y = log (x) - log (xs);
  c = [2:n, 1];
  r = y + 0.3 * y(c);
  J = sparse ([1:n, 1:n], [1:n, c], [1 ./ x; 0.3 ./ x(c)], n, n);
end
rand ("twister", 1);
xs = 0.5 + rand (2000, 1);
[x, s, ~, e] = lsqnonlin (@(x) logs (x, xs), 6 * xs, repmat (1e-3, 2000, 1), Inf (2000, 1), o);
check ("steps cut by a bound come back to the root", max (abs (x - xs)) < 1e-7 && s < 1e-12 && e > 0);
