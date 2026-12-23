function tf = fails_with (f, id)
  % True when calling f raises an error with this identifier.
  tf = false;
  try
    f ();
  catch err
    tf = strcmp (err.identifier, id);
  end
end
