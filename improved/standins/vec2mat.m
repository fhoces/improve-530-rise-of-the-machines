function [mat, padded] = vec2mat (vec, ncol, padding)
  % Stand-in for vec2mat of MATLAB's Communications Toolbox (our own code).
  % Fills a matrix with ncol columns row by row; the last row is completed with zeros (or with padding, a scalar).
  if nargin < 2 || nargin > 3
    error ("standin:vec2mat:call", "vec2mat stand-in: two or three inputs only");
  end
  if nargin < 3
    padding = 0;
  end
  if ! isscalar (padding)
    error ("standin:vec2mat:call", "vec2mat stand-in: the padding must be one number");
  end
  if ! isscalar (ncol) || ncol < 1 || ncol != fix (ncol)
    error ("standin:vec2mat:call", "vec2mat stand-in: the number of columns must be a positive integer");
  end
  if isempty (vec)
    mat = [];
    padded = 0;
    return;
  end
  vec = vec(:);
  nrow = ceil (numel (vec) / ncol);
  padded = nrow * ncol - numel (vec);
  mat = reshape ([vec; repmat(padding, padded, 1)], ncol, nrow).';
end
