function check (name, ok)
  % Prints PASS or FAIL for one test and counts the failures in the global nfail.
  global nfail
  if isempty (nfail), nfail = 0; end
  if ok
    printf ("PASS  %s\n", name);
  else
    printf ("FAIL  %s\n", name);
    nfail++;
  end
end
