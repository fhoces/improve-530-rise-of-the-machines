function options = optimoptions (solver, varargin)
  % Stand-in for optimoptions of MATLAB's Optimization Toolbox (our own code).
  % Returns a plain struct with the options as given; the fmincon and lsqnonlin stand-ins read the names without
  % regard to case. Only the form optimoptions('solver', name, value, ...) is accepted.
  if nargin < 1 || ! ischar (solver)
    error ("standin:optimoptions:call", "optimoptions stand-in: the first input must be a solver name");
  end
  if ! any (strcmpi (solver, {"fmincon", "lsqnonlin"}))
    error ("standin:optimoptions:solver", "optimoptions stand-in: no stand-in for the solver %s", solver);
  end
  if mod (numel (varargin), 2) != 0 || ! iscellstr (varargin(1:2:end))
    error ("standin:optimoptions:call", "optimoptions stand-in: options must be pairs of a name and a value");
  end
  options = struct ();
  for i = 1:2:numel (varargin)
    options.(varargin{i}) = varargin{i+1};
  end
end
