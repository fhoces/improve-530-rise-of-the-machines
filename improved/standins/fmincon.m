function [x, fval, exitflag, output] = fmincon (fun, x0, A, b, Aeq, beq, lb, ub, nonlcon, options)
  % Stand-in for fmincon of MATLAB's Optimization Toolbox (our own code), for small problems with bounds only.
  % Method: core Octave's sqp, started again from its own answer until the objective stops falling (sqp then begins
  % with a fresh Hessian). It is not MATLAB's interior-point algorithm. x keeps the shape of x0.
  %
  % Refused with an error: linear or nonlinear constraints; more than 100 unknowns (standin:fmincon:large).
  % Without 'GradObj','on' the gradient is taken by finite differences that stay inside the bounds.
  % Read: GradObj/SpecifyObjectiveGradient, MaxIter/MaxIterations. The tolerances are not used to stop early:
  % the search always goes on until no further fall is found. Other options have no effect here.
  % exitflag: 1 = no further fall found, 0 = iteration limit, -2 = start not usable.
  if nargin < 2
    error ("standin:fmincon:call", "fmincon stand-in: at least fun and x0 are needed");
  end
  if nargin < 3, A = []; end
  if nargin < 4, b = []; end
  if nargin < 5, Aeq = []; end
  if nargin < 6, beq = []; end
  if nargin < 7, lb = []; end
  if nargin < 8, ub = []; end
  if nargin < 9, nonlcon = []; end
  if nargin < 10, options = []; end
  n = numel (x0);
  if n > 100
    error ("standin:fmincon:large", "fmincon stand-in: %d unknowns, more than the 100 this stand-in accepts", n);
  end
  if ! (isempty (A) && isempty (b) && isempty (Aeq) && isempty (beq) && isempty (nonlcon))
    error ("standin:fmincon:constraints", "fmincon stand-in: bounds only, no other constraints");
  end
  shape = size (x0);
  lb = full_bound (lb, n, -Inf);
  ub = full_bound (ub, n, Inf);
  if any (lb > ub)
    error ("standin:fmincon:bounds", "fmincon stand-in: a lower bound is above its upper bound");
  end
  given = standin_on (standin_opt (options, {"GradObj", "SpecifyObjectiveGradient"}, "off"));
  maxiter = standin_opt (options, {"MaxIter", "MaxIterations"}, 1000);

  inside = @(z) min (max (z(:), lb), ub);
  f = @(z) value (fun, reshape (inside (z), shape));
  if given
    g = @(z) given_gradient (fun, reshape (inside (z), shape));
  else
    g = @(z) difference_gradient (f, inside (z), lb, ub);
  end

  % The finite bounds go to sqp as inequalities of our own. Its own bound inputs fail in Octave 10.3.0 when the number of
  % finite lower bounds differs from the number of finite upper bounds (it compares the two shortened vectors).
  il = isfinite (lb);
  iu = isfinite (ub);
  E = eye (n);
  h = [];
  if any (il) || any (iu)
    G = [E(il, :); -E(iu, :)];
    h = {@(z) [z(il) - lb(il); ub(iu) - z(iu)]; @(z) G};
  end

  z = inside (double (x0));
  best = f (z);
  if ! isfinite (best)
    error ("standin:fmincon:start", "fmincon stand-in: the objective is not a finite real number at the start");
  end
  total = 0;
  rounds = 0;
  exitflag = 1;
  while rounds < 20
    rounds++;
    tol = 1e-8;
    if rounds > 1
      tol = 1e-12;
    end
    [znew, ~, info, iter] = sqp (z, {f; g}, [], h, [], [], max (1, maxiter - total), tol);
    total += iter;
    znew = inside (znew);
    fnew = f (znew);
    fell = isfinite (fnew) && fnew < best;
    if fell
      moved = max (abs (znew - z) ./ max (abs (z), 1e-8));
      gain = best - fnew;
      z = znew;
      was = best;
      best = fnew;
    end
    if total >= maxiter && info == 103
      exitflag = 0;
      break;
    end
    if ! fell || (moved < 1e-13 && gain <= 1e-15 * abs (was))
      break;
    end
  end
  x = reshape (z, shape);
  fval = best;
  output = struct ("iterations", total, "rounds", rounds, "sqp_info", info, "algorithm", "Octave sqp (stand-in)", ...
                   "message", "stand-in for fmincon");
end

function v = full_bound (v, n, fill)
  if isempty (v)
    v = repmat (fill, n, 1);
  elseif numel (v) != n
    error ("standin:fmincon:bounds", "fmincon stand-in: a bound vector has the wrong length");
  end
  v = double (v(:));
end

function v = value (fun, x)
  v = fun (x);
  if ! isreal (v) || ! isfinite (v)
    v = Inf;     % a point where the objective is not a real number is never accepted
  end
end

function d = given_gradient (fun, x)
  [~, d] = fun (x);
  d = full (d(:));
end

function d = difference_gradient (f, z, lb, ub)
  n = numel (z);
  d = zeros (n, 1);
  for i = 1:n
    h = eps ^ (1/3) * max (1, abs (z(i)));
    up = z;  up(i) = min (z(i) + h, ub(i));
    dn = z;  dn(i) = max (z(i) - h, lb(i));
    if up(i) > dn(i)
      d(i) = (f (up) - f (dn)) / (up(i) - dn(i));
    end
  end
end
