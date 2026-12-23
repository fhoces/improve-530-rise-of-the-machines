function v = standin_opt (options, names, default)
  % Value of the first option in names (a cell of synonyms, old and new spelling) that is set in options.
  % Names are compared without regard to case. An empty value counts as not set, as with optimset.
  v = default;
  if isempty (options)
    return;
  end
  f = fieldnames (options);
  for n = 1:numel (names)
    for k = find (strcmpi (names{n}, f))(:).'
      if ! isempty (options.(f{k}))
        v = options.(f{k});
        return;
      end
    end
  end
end
