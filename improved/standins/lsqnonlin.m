function [x, resnorm, residual, exitflag, output, lambda, jacobian] = lsqnonlin (fun, x0, lb, ub, options)
  % Stand-in for lsqnonlin of MATLAB's Optimization Toolbox (our own code).
  % Minimizes the sum of squares of fun(x) within bounds. Method: Levenberg-Marquardt with projection on the bounds.
  % It is not MATLAB's trust-region-reflective algorithm. It stays sparse from start to end.
  %
  % Each trial step d solves [J; sqrt(mu) I] d = [-r; 0] in the least squares sense by the sparse backslash (never the
  % normal equations). A variable that sits on a bound, with the gradient pushing it outward, is held there for that step.
  % The trial point is x + d put back inside the bounds. It is accepted when the sum of squares falls; mu then goes
  % down, otherwise mu goes up. A trial where fun is not real and finite counts as no fall.
  %
  % Options read, without regard to case: Jacobian/SpecifyObjectiveGradient, TolX/StepTolerance,
  % TolFun/FunctionTolerance, MaxIter/MaxIterations, MaxFunEvals/MaxFunctionEvaluations, Display ('iter' prints).
  % The environment variable STANDIN_TRACE=1 also prints each iteration. Other options have no effect here.
  % One iteration is one trial step, accepted or not.
  %
  % Outputs: x (shape of x0), resnorm (sum of squares), residual, exitflag, output, lambda (lower, upper), jacobian.
  % exitflag: 1 = residual zero or projected gradient below 1e-4 TolFun; 2 = step below TolX (1 + |x|) in every variable;
  %           3 = the sum of squares fell by less than TolFun times itself; 0 = iteration or evaluation limit.
  % The third test is stricter than MATLAB's, which compares with TolFun (1 + sum of squares) (from memory, not
  % checked), so that a problem whose residual is zero is solved to rounding.
  if nargin < 2
    error ("standin:lsqnonlin:call", "lsqnonlin stand-in: at least fun and x0 are needed");
  end
  if nargin < 3, lb = []; end
  if nargin < 4, ub = []; end
  if nargin < 5, options = []; end
  shape = size (x0);
  n = numel (x0);
  lb = full_bound (lb, n, -Inf);
  ub = full_bound (ub, n, Inf);
  if any (lb > ub)
    error ("standin:lsqnonlin:bounds", "lsqnonlin stand-in: a lower bound is above its upper bound");
  end
  given = standin_on (standin_opt (options, {"Jacobian", "SpecifyObjectiveGradient"}, "off"));
  tolx = standin_opt (options, {"TolX", "StepTolerance"}, 1e-6);
  tolf = standin_opt (options, {"TolFun", "FunctionTolerance"}, 1e-6);
  maxiter = standin_opt (options, {"MaxIter", "MaxIterations"}, 400);
  maxeval = standin_opt (options, {"MaxFunEvals", "MaxFunctionEvaluations"}, 100 * n);
  if ischar (maxiter) || ischar (maxeval)
    error ("standin:lsqnonlin:options", "lsqnonlin stand-in: the iteration and evaluation limits must be numbers");
  end
  trace = strncmpi (standin_opt (options, {"Display"}, "off"), "iter", 4) || strcmp (getenv ("STANDIN_TRACE"), "1");
  if ! given && n > 100
    error ("standin:lsqnonlin:large", "lsqnonlin stand-in: more than 100 unknowns need the function's own Jacobian");
  end

  z = min (max (double (x0(:)), lb), ub);
  [r, J] = with_jacobian (fun, z, shape, given, lb, ub);
  if ! (isreal (r) && all (isfinite (r)))
    error ("standin:lsqnonlin:start", "lsqnonlin stand-in: the residual is not real and finite at the start");
  end
  check_jacobian (J, numel (r), n);
  evals = 1;
  iter = 0;
  s = r.' * r;
  path = s;
  scale = max (sum (J .^ 2, 1));
  if scale == 0
    scale = 1;
  end
  mu = 1e-6 * scale;          % starts close to a full Gauss-Newton step
  mumin = 1e-16 * scale;
  exitflag = 0;
  message = "iteration limit";
  if trace
    printf ("lsqnonlin stand-in: %d residuals, %d unknowns, %d nonzeros; start, sum of squares %.6e\n", ...
            numel (r), n, nnz (J), s);
  end

  while true
    g = full (J.' * r);
    pushed = (z <= lb & g > 0) | (z >= ub & g < 0);
    free = ! pushed;
    if s == 0 || max ([abs(g(free)); 0]) <= 1e-4 * tolf
      exitflag = 1;
      message = "zero residual or zero projected gradient";
      break;
    end
    if iter >= maxiter
      break;
    end
    if evals >= maxeval
      message = "evaluation limit";
      break;
    end
    iter++;
    d = zeros (n, 1);
    nf = nnz (free);
    if nf == n
      M = [J; sqrt(mu) * speye(n)];
    else
      M = [J(:, free); sqrt(mu) * speye(nf)];
    end
    d(free) = M \ [-r; zeros(nf, 1)];
    clear M;
    znew = min (max (z + d, lb), ub);
    step = znew - z;
    small = all (abs (step) <= tolx * (1 + abs (z)));
    rnew = fun (reshape (znew, shape));
    evals++;
    usable = isreal (rnew) && all (isfinite (rnew(:)));
    snew = Inf;
    if usable
      rnew = full (double (rnew(:)));
      snew = rnew.' * rnew;
    end
    accepted = snew < s;
    if trace
      printf ("  %3d  mu %.1e  largest step %.3e  sum of squares %.6e  %s\n", iter, mu, max (abs (step)), snew, ...
              ifelse_text (accepted, "accepted", "refused"));
    end
    if accepted
      lin = r + J * step;                     % what the linear model promised for this very step
      promised = s - lin.' * lin;
      ratio = (s - snew) / max (promised, realmin);
      fall = s - snew;
      before = s;
      z = znew;
      [r, J] = with_jacobian (fun, z, shape, given, lb, ub);
      s = r.' * r;
      path(end+1) = s;
      if ratio > 0.5
        mu = max (mu / 10, mumin);
      elseif ratio < 0.1
        mu = mu * 4;
      end
      if small
        exitflag = 2;
        message = "step below TolX";
        break;
      end
      if fall <= tolf * before
        exitflag = 3;
        message = "fall of the sum of squares below TolFun";
        break;
      end
    else
      if small
        exitflag = 2;
        message = "step below TolX, no further fall";
        break;
      end
      mu = mu * 10;
    end
  end

  x = reshape (z, shape);
  resnorm = s;
  residual = r;
  output = struct ("iterations", iter, "funcCount", evals, "message", message, "path", path, "mu", mu, ...
                   "algorithm", "projected Levenberg-Marquardt (stand-in)");
  g = 2 * full (J.' * r);
  lambda = struct ("lower", max (g, 0) .* (z <= lb), "upper", max (-g, 0) .* (z >= ub));
  jacobian = sparse (J);
  if trace
    printf ("lsqnonlin stand-in: exitflag %d, %s, %d iterations, sum of squares %.6e\n", exitflag, message, iter, s);
  end
end

function v = full_bound (v, n, fill)
  if isempty (v)
    v = repmat (fill, n, 1);
  elseif numel (v) != n
    error ("standin:lsqnonlin:bounds", "lsqnonlin stand-in: a bound vector has the wrong length");
  end
  v = full (double (v(:)));
end

function t = ifelse_text (c, a, b)
  t = b;
  if c
    t = a;
  end
end

function check_jacobian (J, m, n)
  if ! isequal (size (J), [m, n])
    error ("standin:lsqnonlin:jacobian", "lsqnonlin stand-in: the Jacobian is %d by %d, expected %d by %d", ...
           rows (J), columns (J), m, n);
  end
  if ! isreal (J) || ! all (isfinite (nonzeros (J)))
    error ("standin:lsqnonlin:jacobian", "lsqnonlin stand-in: the Jacobian is not real and finite");
  end
end

function [r, J] = with_jacobian (fun, z, shape, given, lb, ub)
  if given
    [r, J] = fun (reshape (z, shape));
    r = full (double (r(:)));
    if ! issparse (J)
      J = sparse (J);
    end
    return;
  end
  r = full (double (fun (reshape (z, shape))(:)));
  n = numel (z);
  J = zeros (numel (r), n);
  for i = 1:n
    h = eps ^ (1/3) * max (1, abs (z(i)));
    up = z;  up(i) = min (z(i) + h, ub(i));
    dn = z;  dn(i) = max (z(i) - h, lb(i));
    if up(i) > dn(i)
      J(:, i) = (fun (reshape (up, shape))(:) - fun (reshape (dn, shape))(:)) / (up(i) - dn(i));
    end
  end
  J = sparse (J);
end
