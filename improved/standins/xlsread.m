function num = xlsread (file, varargin)
  % Stand-in for xlsread of MATLAB (our own code). It opens no workbook: it reads the CSV files that our converter
  % made from the workbooks, one CSV per worksheet, in the folder named by the environment variable STANDIN_SHEETS.
  %
  % Accepted: xlsread(file), xlsread(file, range), xlsread(file, sheet, range). One output, the numbers.
  % Anything else stops with an error. A single text input after the file is a range when it reads like 'B1:B55'.
  %
  % Files, for a workbook called book.xls:
  %   book.xls__index.csv      one line per sheet, in the order of the workbook: "sheet name",worksheet  or  "name",chart
  %   book.xls__<sheet>.csv    the cells from A1. A number is bare; a text is in double quotes (a quote inside is doubled);
  %                            a date cell is #D and Excel's day number (#D36526); an empty cell is empty.
  % Rules, as MATLAB describes its numeric output (from memory, not checked):
  %   - with no sheet name, the first worksheet that has cells is read; chart sheets are passed over;
  %   - the sheet name is matched without regard to case;
  %   - outer rows and columns with no number are dropped; a text or an empty cell inside the block becomes NaN;
  %   - a date cell counts as text, which is what MATLAB returns on Windows with Excel. STANDIN_DATES=number keeps
  %     the day number instead. The package's own stored series decide which one is right (gate 4 of the plan).
  if nargout > 1
    error ("standin:xlsread:call", "xlsread stand-in: only the first output exists");
  end
  if nargin < 1 || nargin > 3 || ! ischar (file) || ! all (cellfun (@ischar, varargin))
    error ("standin:xlsread:call", "xlsread stand-in: use xlsread(file), (file, range) or (file, sheet, range)");
  end
  folder = getenv ("STANDIN_SHEETS");
  if isempty (folder) || ! isfolder (folder)
    error ("standin:xlsread:folder", "xlsread stand-in: STANDIN_SHEETS does not name a folder");
  end
  sheet = "";
  range = "";
  if nargin == 2
    range = varargin{1};
  elseif nargin == 3
    [sheet, range] = varargin{:};
  end
  box = [1, Inf, 1, Inf];
  if ! isempty (range)
    box = read_range (range);
  end

  [~, base, ext] = fileparts (strrep (file, "\\", "/"));
  book = [base, ext];
  have = dir (folder);
  names = {have.name};
  k = find (strcmpi (names, [book, "__index.csv"]));
  if numel (k) != 1
    error ("standin:xlsread:file", "xlsread stand-in: no converted sheets for %s", book);
  end
  book = names{k}(1:end - numel ("__index.csv"));
  index = read_cells (fullfile (folder, names{k}));
  if ! isempty (sheet)
    k = find (strcmpi (index(:, 1), sheet));
    if numel (k) != 1 || ! strcmp (index{k, 2}, "worksheet")
      error ("standin:xlsread:sheet", "xlsread stand-in: no worksheet %s in %s", sheet, book);
    end
    cells = read_cells (fullfile (folder, [book, "__", index{k, 1}, ".csv"]));
  else
    cells = {};
    for k = 1:rows (index)
      if strcmp (index{k, 2}, "worksheet")
        cells = read_cells (fullfile (folder, [book, "__", index{k, 1}, ".csv"]));
        if ! isempty (cells) && ! all (cellfun (@isempty, cells)(:))
          break;
        end
      end
    end
  end

  block = cells(box(1):min (box(2), rows (cells)), box(3):min (box(4), columns (cells)));
  num = NaN (size (block));
  is = cellfun (@isnumeric, block) & ! cellfun (@isempty, block);
  num(is) = [block{is}];
  r = find (any (is, 2));
  c = find (any (is, 1));
  if isempty (r)
    num = [];
  else
    num = num(r(1):r(end), c(1):c(end));
  end
end

function box = read_range (range)
  t = regexp (upper (strtrim (range)), '^\$?([A-Z]+)\$?(\d+):\$?([A-Z]+)\$?(\d+)$', "tokens");
  if isempty (t)
    error ("standin:xlsread:range", "xlsread stand-in: cannot read the range '%s' (only the form B1:B55)", range);
  end
  t = t{1};
  col = @(s) polyval (double (s) - 64, 26);
  a = [str2double(t{2}), str2double(t{4})];
  b = [col(t{1}), col(t{3})];
  box = [min(a), max(a), min(b), max(b)];
end

function cells = read_cells (name)
  % Numbers become numbers, quoted text becomes text, #D cells follow STANDIN_DATES, empty cells become [].
  if ! isfile (name)
    error ("standin:xlsread:file", "xlsread stand-in: missing file %s", name);
  end
  s = strrep (fileread (name), "\r\n", "\n");
  cells = {};
  row = 1;
  col = 1;
  i = 1;
  n = numel (s);
  dates = strcmp (getenv ("STANDIN_DATES"), "number");
  while i <= n
    if s(i) == '"'
      j = i + 1;
      while true
        while j <= n && s(j) != '"'
          j++;
        end
        if j > n
          error ("standin:xlsread:csv", "xlsread stand-in: a text is not closed in %s", name);
        end
        if j < n && s(j+1) == '"'
          j += 2;
        else
          break;
        end
      end
      cells{row, col} = strrep (s(i+1:j-1), '""', '"');
      if isempty (cells{row, col})
        cells{row, col} = " ";        % an empty text is still a text
      end
      i = j + 1;
    else
      j = i;
      while j <= n && s(j) != "," && s(j) != "\n"
        j++;
      end
      w = strtrim (s(i:j-1));
      if isempty (w)
        cells{row, col} = [];
      elseif strncmp (w, "#D", 2)
        v = str2double (w(3:end));
        if dates
          cells{row, col} = v;
        else
          cells{row, col} = w;
        end
      else
        v = str2double (w);
        if isnan (v) && ! any (strcmp (w, {"worksheet", "chart"}))
          error ("standin:xlsread:csv", "xlsread stand-in: bare text '%s' in %s", w, name);
        elseif isnan (v)
          cells{row, col} = w;
        else
          cells{row, col} = v;
        end
      end
      i = j;
    end
    if i > n
      break;
    end
    if s(i) == ","
      col++;
      if i == n || s(i+1) == "\n"
        cells{row, col} = [];
      end
      i++;
    elseif s(i) == "\n"
      row++;
      col = 1;
      i++;
    else
      error ("standin:xlsread:csv", "xlsread stand-in: unexpected character after a text in %s", name);
    end
  end
end
