R=getenv('REF'); warning('off','all'); addpath([R '/code/Main Quantitative Exercise']); global T dt Hvector Lvector
load([R '/Intermediate/for_calibration_exercise.mat'],'T','dt','Hvector','Lvector'); T=double(T); dt=double(dt); s=load([R '/Intermediate/sol_sim_use.mat']).sol_sim_use;
g=struct('T',T,'dt',dt,'inguesspath',[],'Hvector',Hvector,'Lvector',Lvector); W=[s(7*T+1:7*T+25),[ones(18,1);zeros(7,1)]]; [r,J]=Relaxprocest_par(s,W,g); f=@(x)Relaxprocest_par(x,W,g);
bad=0; rand('twister',11); cols=[reshape((0:6)'*T+randi(T,7,3),1,[]), 7*T+(1:25), 20000 140000];
for c=cols
  a=full(J(:,c)); be=Inf;
  for h0=[1e-6 1e-5 1e-4 1e-3], h=h0*max(1,abs(s(c))); p=@(k) setfield(s,{c},s(c)+k*h);
    D=(8*(f(p(1))-f(p(-1)))-(f(p(2))-f(p(-2))))/(12*h); k=abs(a)>1e-8|abs(D)>1e-8; e=max(abs(D(k)-a(k))./max(abs(a(k)),1e-12)); if isempty(e), e=max(abs(D-a)); end, be=min(be,e); end
  if be>1e-5, bad++; printf('  col %d (7T%+d): best %.2e\n',c,c-7*T,be); end
end
printf('fourth-order differences: %d columns, %d above 1e-5 at every step\n',numel(cols),bad);
