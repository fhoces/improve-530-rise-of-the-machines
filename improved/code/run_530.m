% Our driver. It repeats sections 1 to 3 of the authors' Main_file_for_publication.m (lines 6 to 10, 42 to 45, 116, 123 to 126, 134 to 137)
% with forward slashes. No file of the authors is edited.
% Usage: octave-cli run_530.m <0|1|load> <output file>      0 = baseline pass, 1 = pass that matches only the first 30 years
drv_args = argv (); drv_mode = drv_args{1}; drv_out = drv_args{2};
drv_imp = fileparts (fileparts (mfilename ("fullpathext")));
addpath ([drv_imp '/standins']);
setenv ("STANDIN_SHEETS", [drv_imp '/out/sheets']);
setenv ("STANDIN_TRACE", "1");
save_default_options ("-mat-binary");
graphics_toolkit ("gnuplot");
setenv ("GNUTERM", "dumb");
page_screen_output (false); warning ("off", "Octave:future-time-stamp");
printf ("driver: mode %s, Octave %s, start %s\n", drv_mode, version (), datestr (now ()));
if ! isfolder (getenv ("STANDIN_SHEETS")), error ("driver: no converted sheets"); end
if isempty (getenv ("DRV_PACKAGE")), drv_pkg = [drv_imp '/package']; else, drv_pkg = getenv ("DRV_PACKAGE"); end
cd (drv_pkg);

global dt T_before T Hvector Lvector inguesspath            % main file, line 8
rng (1)                                                      % line 9
main_folder = pwd;                                           % line 10
T = 20000; T_before = 40; dt = 1;                            % lines 42 to 45

run ("Data/load_data.m")                                     % line 116
cd (main_folder);
disp ('External data loaded')
if strcmp (drv_mode, "load")
  save ("-mat-binary", drv_out, "Hvector", "Lvector", "emp_value", "u", "low_skill_wage_emp", "log_par", "laborratio_emp");
  exit (0);
end
outer_runs = 1; inguess_help = 1; only_match_30 = str2double (drv_mode);   % lines 123 to 125, 134 to 136
drv_err = "";
drv_t = time ();
try
  run ("code/Main Quantitative Exercise/main_file.m")        % line 126, line 137
catch e
  drv_err = [e.message sprintf(' | %s line %d', e.stack(1).name, e.stack(1).line)];
  for i = 1:numel (e.stack), printf ("ERROR AT %s line %d\n", e.stack(i).name, e.stack(i).line); end
  printf ("ERROR TEXT %s\n", e.message);
end
printf ("driver: seconds in main_file %.1f\n", time () - drv_t);
drv_names = {"valemp_use","sol_sim","sol_sim_use","Hvector","Lvector","emp_value","u","low_skill_wage_emp","log_par","drv_err"};
drv_keep = false (size (drv_names));
for drv_i = 1:numel (drv_names), drv_keep(drv_i) = exist (drv_names{drv_i}, "var") == 1; end
drv_names = drv_names(drv_keep);
save ("-mat-binary", drv_out, drv_names{:});
printf ("driver: end %s, saved %s\n", datestr (now ()), strjoin (drv_names, " "));
