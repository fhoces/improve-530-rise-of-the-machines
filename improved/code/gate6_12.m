% Gate 6 (steady state) and action 12 (the solver on the authors' problem, started at the answer; one step from the authors' start).
imp=pwd; P=getenv('REF'); warning('off','Octave:future-time-stamp');
addpath([P '/code/Main Quantitative Exercise']); addpath([imp '/standins']);
global T dt Hvector Lvector
load([P '/Intermediate/for_calibration_exercise.mat'],'T','dt','Hvector','Lvector');
S={load([P '/Intermediate/sol_sim_use.mat']).sol_sim_use, load([P '/code/Main Quantitative Exercise/sol_sim_use_30.mat']).sol_sim_use}; nm={'baseline','30yr'};
for q=1:2
 s=S{q}; pw=s(7*T+1:7*T+18); H=Hvector(end); gamma=pw(6);
 o=optimset('Display','off','TolX',1e-30,'TolFun',1e-30,'GradObj','on','Derivativecheck','off','MaxFunEvals',50000,'Algorithm','interior-point');
 [x,fv]=fmincon(@(z) h_gN_Gss(z,pw(1:15,1)),[0.1*H/gamma 0.5*H 0.7],[],[],[],[],zeros(1,3),[H/gamma 10*H 1],[],o);
 ss=Matrix_function(x,pw(1:15,1)); st=s(7*T+19:7*T+25)';
 printf('GATE6 %s: objective %.2e, relative differences %s\n',nm{q},fv,sprintf(' %.1e',abs(ss(:)'./st-1)));
 g=struct('T',T,'dt',dt,'inguesspath',[],'Hvector',Hvector,'Lvector',Lvector); W=[s(7*T+1:7*T+25),[ones(18,1);zeros(7,1)]];
 lb=[-inf*ones(T,1);0.000001*ones(T,1);0.00000001*ones(5*T,1);0.000001*ones(25,1)]; lb(7*T+7)=0; lb(7*T+16)=-inf; n0=pw(16);
 ub=[(n0+.2+abs(n0))*ones(T,1);1*ones(T,1);inf*ones(5*T,1);inf*ones(25,1)];
 op=optimset('Display','off','DerivativeCheck','off','FinDiffType','central','Jacobian','on','TolX',1e-9,'TolFun',1e-9,'MaxFunEvals',50000,'Algorithm','trust-region-reflective','MaxIter',100);
 F=@(M)Relaxprocest_par(M,W,g);
 tic; [z,fval,~,ef,out]=lsqnonlin(F,s,lb,ub,op); printf('ACTION12 %s from the answer: %d iterations, sum of squares %.3e, exitflag %d, moved %.2e relative, %.1fs\n',nm{q},out.iterations,fval,ef,max(abs(z-s)./max(abs(s),1e-3)),toc);
 if q==1
  ig=load([P '/Intermediate/inguess.mat']).inguesspath_in; op.MaxIter=1; tic; [z,fval,~,ef,out]=lsqnonlin(F,ig,lb,ub,op); printf('ACTION12 one step from inguess: sums of squares %s, %.1fs\n',mat2str(out.path,6),toc);
 end
end
