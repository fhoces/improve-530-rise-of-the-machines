% A made-up sparse problem of the authors' size and shape (140,028 residuals, 140,025 unknowns, 25 dense columns) with a
% known root. It shows that the solver stays sparse and finds a root of this size. It says nothing about the authors' model.
rand ("twister", 1);
T = 20000;  n = 7*T + 25;  m = n + 3;
xs = 0.5 + rand (n, 1);
off = [-T, -1, 1, T, 2*T];
w = [0.2, 0.15, 0.1, 0.2, 0.1];
B = spdiags (repmat (w, 7*T, 1), off, 7*T, 7*T);
D = 0.2 * (rand (7*T, 25) - 0.5);
L = [B, sparse(D); sparse(28, 7*T), [speye(25); sparse(ones (3, 25))]];
function [r, J] = made_up (x, xs, L, T)
  p = 7*T;
  r = L * (x - xs);
  r(1:p) += (x(1:p) - xs(1:p)) + 0.3 * (x(1:p).^2 - xs(1:p).^2);
  if nargout > 1
    [m, n] = size (L);
    J = L + sparse (1:p, 1:p, 1 + 0.6 * x(1:p), m, n);
  end
end
lb = [zeros(7*T, 1); -Inf(25, 1)];
ub = Inf (n, 1);
x0 = xs + 0.8 * (rand (n, 1) - 0.5);
o = optimset ("Jacobian", "on", "TolX", 1e-9, "TolFun", 1e-9, "MaxIter", 100);
setenv ("STANDIN_TRACE", "1");
tic;
[x, s, ~, e, out, ~, J] = lsqnonlin (@(x) made_up (x, xs, L, T), x0, lb, ub, o);
t = toc;
setenv ("STANDIN_TRACE", "");
printf ("size %d by %d, nonzeros %d, %d iterations, %.1f seconds, %.2f seconds an iteration\n", rows (J), columns (J), nnz (J), ...
        out.iterations, t, t / out.iterations);
check ("large sparse problem: root found to 1e-8", max (abs (x - xs)) < 1e-8 && s < 1e-12 && e > 0);
check ("the Jacobian stayed sparse", issparse (J));
check ("under 10 minutes an iteration (stop S4)", t / out.iterations < 600);
