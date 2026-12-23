% Gate 6 as it can be tested: the steady state at the labor supply the full solve uses (last value of Hvector), against the stored entries 7T+19..25.
imp=pwd; P=getenv('REF'); warning('off','all');
addpath([P '/code/Main Quantitative Exercise']); addpath([imp '/standins']);
global T dt Hvector Lvector
load([P '/Intermediate/for_calibration_exercise.mat'],'T','dt','Hvector','Lvector');
fs={'/Intermediate/sol_sim_use.mat','/code/Main Quantitative Exercise/sol_sim_use_30.mat'}; H=Hvector(end);
for q=1:2
s=load([P fs{q}]).sol_sim_use; pw=s(7*T+1:7*T+15); gamma=pw(6); printf('%s: parameters 4 and 5 = %.6f %.6f; Hvector(end) %.6f\n',fs{q},pw(4),pw(5),H);
for v=1:2
 if v==2, pw(4)=H; pw(5)=1-H; end
 [x,fv]=fmincon(@(z)h_gN_Gss(z,pw),[0.1*H/gamma 0.5*H 0.7],[],[],[],[],zeros(1,3),[H/gamma 10*H 1],[],struct('GradObj','on'));
 printf('  %s: objective %.1e, relative differences to the stored entries %s\n',{'as the authors call it','with Hvector(end)'}{v},fv,sprintf(' %.1e',abs(Matrix_function(x,pw)(:)'./s(7*T+19:7*T+25)'-1)));
end
end
