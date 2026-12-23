% Small sheets made by hand, written by this test in a temporary folder. No file of the authors.
d = tempname (); mkdir (d);
function putfile (d, name, text)
  fid = fopen (fullfile (d, name), "w"); fputs (fid, text); fclose (fid);
end
putfile (d, "plain.xls__index.csv", "\"Sheet1\",worksheet\n\"Sheet2\",worksheet\n");
putfile (d, "plain.xls__Sheet1.csv", "1963,1.5\n1964,1.25\n1965,\n1966,1.0000000000000002\n");
putfile (d, "plain.xls__Sheet2.csv", "9\n");
putfile (d, "chart.xlsx__index.csv", "\"Chart1\",chart\n\"FRED Graph\",worksheet\n");
putfile (d, "chart.xlsx__FRED Graph.csv", ...
         "\"FRED, \"\"Graph\"\" data\",,\n,,\n\"date\",\"a\",\"b\"\n#D23012,10,100\n#D23377,\"n/a\",200\n#D23742,30,300\n");
putfile (d, "text.xlsx__index.csv", "\"Empty\",worksheet\n\"Data\",worksheet\n");
putfile (d, "text.xlsx__Empty.csv", "");
putfile (d, "text.xlsx__Data.csv", "\"Q1 1963\",64.5,1,\"note\"\r\n\"Q2 1963\",65.25,2,\r\n\"Q3 1963\",66,3,\r\n");
setenv ("STANDIN_SHEETS", d);
setenv ("STANDIN_DATES", "");

a = xlsread ("plain.xls");
check ("file alone, empty cell inside is NaN", isequaln (a, [1963 1.5; 1964 1.25; 1965 NaN; 1966 1.0000000000000002]));
check ("17 digits survive", a(4, 2) == 1 + eps);
check ("file and range", isequal (xlsread ("plain.xls", "B1:B2"), [1.5; 1.25]));
check ("range past the end of the sheet", isequal (xlsread ("plain.xls", "A3:A60"), [1965; 1966]));
check ("file, sheet and range", isequal (xlsread ("chart.xlsx", "FRED Graph", "C4:C6"), [100; 200; 300]));
check ("sheet name in another case", isequal (xlsread ("chart.xlsx", "FRED graph", "C4:C6"), [100; 200; 300]));
check ("chart sheet first is passed over, dates and header rows dropped, inner text is NaN", ...
       isequaln (xlsread ("chart.xlsx"), [10 100; NaN 200; 30 300]));
setenv ("STANDIN_DATES", "number");
check ("dates kept as day numbers when asked", ...
       isequaln (xlsread ("chart.xlsx"), [23012 10 100; 23377 NaN 200; 23742 30 300]));
setenv ("STANDIN_DATES", "");
b = xlsread ("text.xlsx");
check ("leading and trailing text columns dropped, an empty first sheet passed over", isequal (b, [64.5 1; 65.25 2; 66 3]));
check ("a path before the file name, with either slash", ...
       isequal (xlsread ("some/folder/plain.xls", "B1:B2"), [1.5; 1.25]) && ...
       isequal (xlsread ('data\plain.xls', "B1:B2"), [1.5; 1.25]));
check ("file name in another case", isequal (xlsread ("PLAIN.xls", "B1:B2"), [1.5; 1.25]));
check ("two letter columns are read", isempty (xlsread ("plain.xls", "AA1:AB2")));
check ("unknown file stops", fails_with (@() xlsread ("other.xls"), "standin:xlsread:file"));
check ("unknown sheet stops", fails_with (@() xlsread ("plain.xls", "Sheet9", "A1:A2"), "standin:xlsread:sheet"));
check ("chart sheet by name stops", fails_with (@() xlsread ("chart.xlsx", "Chart1", "A1:A2"), "standin:xlsread:sheet"));
check ("a sheet name in place of a range stops", fails_with (@() xlsread ("plain.xls", "Sheet1"), "standin:xlsread:range"));
check ("a sheet number stops", fails_with (@() xlsread ("plain.xls", 1), "standin:xlsread:call"));
setenv ("STANDIN_SHEETS", "/no/such/folder");
check ("no folder stops", fails_with (@() xlsread ("plain.xls"), "standin:xlsread:folder"));
confirm_recursive_rmdir (false);
rmdir (d, "s");
