% Expected values: the examples of MATLAB's page for vec2mat (written from memory, not checked).
check ("five values, 3 columns", isequal (vec2mat ([1 2 3 4 5], 3), [1 2 3; 4 5 0]));
check ("five values, 4 columns", isequal (vec2mat ([1 2 3 4 5], 4), [1 2 3 4; 5 0 0 0]));
check ("a column gives the same", isequal (vec2mat ([1 2 3 4 5]', 4), [1 2 3 4; 5 0 0 0]));
[m, p] = vec2mat (1:6, 3);
check ("a full last row has no padding", isequal (m, [1 2 3; 4 5 6]) && p == 0);
[m, p] = vec2mat ((1:215)', 4);
check ("the size of the authors' call: 215 values, 4 columns, one padded zero", ...
       isequal (size (m), [54 4]) && p == 1 && m(54, 4) == 0 && m(54, 3) == 215 && m(2, 1) == 5);
check ("a wrong column count is refused", fails_with (@() vec2mat (1:5, 0), "standin:vec2mat:call"));
