% Diagnostic only, not part of the run: the same solve with the authors' stored labor path instead of ours.
imp=pwd; R=getenv('REF'); warning('off','all'); addpath([R '/code/Main Quantitative Exercise']); addpath([imp '/standins']);
global T dt Hvector Lvector
load([R '/Intermediate/for_calibration_exercise.mat'],'T','dt','Hvector','Lvector'); s=load([R '/Intermediate/sol_sim_use.mat']).sol_sim_use;
g=struct('T',T,'dt',dt,'inguesspath',load([R '/Intermediate/inguess.mat']).inguesspath_in,'Hvector',Hvector,'Lvector',Lvector);
[z,f]=Simulationprecision_brute_par(s(7*T+1:7*T+18),1,g); v=Relaxprocemp(z,2,104); b=Relaxprocemp(s,2,104);
printf('DIAG sum of squares %.2e; largest relative difference: series %.2e, paths %.2e\n',f,max(abs(v./b-1)),max(abs(z(1:7*T)./s(1:7*T)-1)));
