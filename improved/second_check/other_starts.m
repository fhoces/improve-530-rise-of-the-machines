% Own check: does the authors' problem have one answer the stand-in finds from other starts? Stored labor path, package code.
B=getenv('BLD'); R=getenv('REF'); warning('off','all'); addpath([R '/code/Main Quantitative Exercise']); addpath([B '/standins']);
global T dt Hvector Lvector
load([R '/Intermediate/for_calibration_exercise.mat'],'T','dt','Hvector','Lvector'); s=load([R '/Intermediate/sol_sim_use.mat']).sol_sim_use; T=double(T); dt=double(dt);
ig=load([R '/Intermediate/inguess.mat']).inguesspath_in; printf('start against stored answer: largest gap on paths %.3f, largest relative %.3f, sigma %.4f against %.4f\n',max(abs(ig(1:7*T)-s(1:7*T))),max(abs(ig(1:7*T)./s(1:7*T)-1)),ig(7*T+1),s(7*T+1));
v0=Relaxprocemp(ig,2,104); vb=Relaxprocemp(s,2,104); i=41:2:89; m=103; c=@(v){v(i),100*v(m+i),v(5*m+i)/v(5*m+41)*100,v(4*m+i)}; a=c(v0); b=c(vb);
for k=1:4, printf('  the start itself, panel %s: share within 4%% %.2f, largest %.3f\n','ABCD'(k),mean(abs(a{k}./b{k}-1)<=.04),max(abs(a{k}./b{k}-1))); end
half=0.5*ones(7*T+25,1); rand('twister',5); far=ig; far(1:7*T)=far(1:7*T).*(1+0.1*(rand(7*T,1)-.5));
s30=load([R '/code/Main Quantitative Exercise/sol_sim_use_30.mat']).sol_sim_use;
st={half,'the authors'' generic start (0.5 flag: steady state everywhere)';far,'inguess with 5 percent noise';s30,'the 30-year solution'};
for q=1:3
 g=struct('T',T,'dt',dt,'inguesspath',st{q,1},'Hvector',Hvector,'Lvector',Lvector); tic;
 try
  [z,f]=Simulationprecision_brute_par(s(7*T+1:7*T+18),1,g); v=Relaxprocemp(z,2,104);
  printf('START %s: sum of squares %.2e, series gap %.2e, %.0f s\n',st{q,2},f,max(abs(v./vb-1)),toc);
 catch e, printf('START %s: stopped, %s, %.0f s\n',st{q,2},e.message(1:min(120,end)),toc); end
end
