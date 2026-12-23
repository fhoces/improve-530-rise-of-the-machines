function tf = standin_on (v)
  % True for 'on', true or 1, the ways MATLAB writes a switched-on option.
  tf = (ischar (v) && strcmpi (v, "on")) || (! ischar (v) && ! isempty (v) && v(1) != 0);
end
