imp=pwd; R=getenv('REF'); warning('off','all'); addpath([getenv('REF') '/code/Main Quantitative Exercise']);
global T dt Hvector Lvector
load([R '/Intermediate/for_calibration_exercise.mat'],'T','dt','Hvector','Lvector');
v=Relaxprocemp(load([R '/Intermediate/sol_sim_use.mat']).sol_sim_use,2,104); f=fopen([imp '/out/baseline_stored_valemp.csv'],'w'); fprintf(f,'%.17g\n',v); fclose(f);
% The same series at the authors' starting path, before any solve: compare.py uses it to show what the 4 percent rule alone can tell.
v=Relaxprocemp(load([R '/Intermediate/inguess.mat']).inguesspath_in,2,104); f=fopen([imp '/out/start_valemp.csv'],'w'); fprintf(f,'%.17g\n',v); fclose(f);
