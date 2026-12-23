% Gates 1 to 3 of the plan: the authors' functions at the authors' stored solutions. No stand-in on the path.
imp=pwd; P=getenv('REF');
addpath([P '/code/Main Quantitative Exercise']);
global T dt Hvector Lvector
load([P '/Intermediate/for_calibration_exercise.mat'],'T','dt','Hvector','Lvector');
T=double(T); dt=double(dt); printf('T %d dt %g\n',T,dt);
S=load([P '/Intermediate/sol_sim_use.mat']).sol_sim_use; S30=load([P '/code/Main Quantitative Exercise/sol_sim_use_30.mat']).sol_sim_use;
cut=@(v) {v(41:2:103),100*v(144:2:206),v(556:2:618)/v(556)*100,v(453:2:515)};
rd=@(f) dlmread([imp '/out/shipped/' f],',',1,0);
F=rd('fig3_wo_NG.csv'); A=rd('figA1.csv'); V30=dlmread([imp '/out/shipped/valemp_30yr.csv']);
v=Relaxprocemp(S,2,104); v30=Relaxprocemp(S30,2,104);
cb=cut(v); c30=cut(v30); cs=cut(V30); md=@(a,b) max(abs(a(:)./b(:)-1));
for k=1:4
  fb=F(F(:,2)==2*(k-1),4); fa=A(A(:,2)==2*(k-1),4);
  printf('GATE1 panel %s: baseline sol vs Fig3_wo_NG %.2e | 30yr sol vs FigA1 %.2e | crossed %.2e | FigA1 vs cut of emp_path %.2e\n','ABCD'(k),md(cb{k},fb),md(c30{k},fa),md(cb{k},fa),max(abs(fa-cs{k})));
end
printf('GATE1 30yr sol vs 824 stored values: %.2e (finite %d)\n',max(abs(v30-V30)./max(abs(V30),1e-12)),sum(isfinite(V30)));
g=struct('T',T,'dt',dt,'inguesspath',[],'Hvector',Hvector,'Lvector',Lvector);
for q=1:2
  if q==1, s=S; n='baseline'; else, s=S30; n='30yr'; end
  W=[s(7*T+1:7*T+25),[ones(18,1);zeros(7,1)]];
  tic; r=Relaxprocest_par(s,W,g); printf('GATE2 %s: length %d, sum of squares %.3e, max %.2e, %.2fs\n',n,numel(r),r'*r,max(abs(r)),toc);
end
s=S; W=[s(7*T+1:7*T+25),[ones(18,1);zeros(7,1)]];
tic; [r,J]=Relaxprocest_par(s,W,g); i=whos('J'); printf('GATE3 size %d by %d sparse %d nnz %d bytes %d, %.2fs\n',rows(J),columns(J),issparse(J),nnz(J),i.bytes,toc);
cols=[]; for b=0:6, cols=[cols, b*T+[1 40 95 1000 T]]; end
cols=[cols 7*T+[1 3 9 19 25]]; w=0; lost=0; worst=0;
for c=cols
  h=1e-6*max(1,abs(s(c))); u=s; u(c)+=h; d=s; d(c)-=h;
  D=(Relaxprocest_par(u,W,g)-Relaxprocest_par(d,W,g))/(2*h); a=full(J(:,c));
  k=abs(a)>1e-8|abs(D)>1e-8; e=max(abs(D(k)-a(k))./max(abs(a(k)),1e-12)); e2=max(abs(D-a))/max(abs(a));
  if e>1e-5, w++; printf('  col %d (block %d): entrywise %.2e, of the column max %.2e\n',c,floor((c-1)/T)+1,e,e2); end
  worst=max(worst,e2);
end
printf('GATE3 columns %d, over 1e-5 entrywise %d, worst difference over the column max %.2e\n',numel(cols),w,worst);
