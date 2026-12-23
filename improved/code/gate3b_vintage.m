imp=pwd; P=getenv('REF');
addpath([P '/code/Main Quantitative Exercise']); warning('off','all');
global T dt Hvector Lvector
load([P '/Intermediate/for_calibration_exercise.mat'],'T','dt','Hvector','Lvector');
s=load([P '/Intermediate/sol_sim_use.mat']).sol_sim_use;
g=struct('T',T,'dt',dt,'inguesspath',[],'Hvector',Hvector,'Lvector',Lvector);
W=[s(7*T+1:7*T+25),[ones(18,1);zeros(7,1)]]; [r,J]=Relaxprocest_par(s,W,g);
for c=[20000 140000 140003]
  a=full(J(:,c));
  for h0=[1e-7 1e-6 1e-5 1e-4 1e-3]
    h=h0*max(1,abs(s(c))); u=s; u(c)+=h; d=s; d(c)-=h;
    D=(Relaxprocest_par(u,W,g)-Relaxprocest_par(d,W,g))/(2*h); k=find(abs(a)>1e-8|abs(D)>1e-8);
    [e,i]=max(abs(D(k)-a(k))./abs(a(k))); printf('col %d h %.0e: worst %.2e at an entry of size %.2e (abs diff %.1e)\n',c,h0,e,abs(a(k(i))),abs(D(k(i))-a(k(i))));
  end
end
cut=@(v,m) {v(41:2:41+48),100*v(m+41:2:m+89),v(5*m+41:2:5*m+89)/v(5*m+41)*100,v(4*m+41:2:4*m+89)};
fid=fopen([imp '/out/article/printed_markers.csv']); L=textscan(fid,'%s %s %f %f','Delimiter',',','HeaderLines',1); fclose(fid);
for f=1:2, for k=1:4, q=strcmp(L{1},{'3','A1'}{f})&strcmp(L{2},'ABCD'(k)); y=round(L{3}(q)); v=L{4}(q); [y,o]=sort(y); v=v(o); [y,o]=unique(y); v=v(o); pr{f,k}=v(y>=1963&y<=2011); end, end
function show(n,c,pr)
  printf('%-62s',n); for f=1:2, for k=1:4, printf(' %.4f',max(abs(c{k}(:)./pr{f,k}(:)-1))); end, printf(' |'); end; printf('\n');
end
printf('largest relative gap to the printed line: Figure 3 A B C D | Figure A1 A B C D\n');
files={'Intermediate/sol_sim_use.mat','code/Main Quantitative Exercise/sol_sim_use_30.mat','code/Main Quantitative Exercise/sol_sim_use.mat','code/Main Quantitative Exercise/sol_sim_use.mat.mat','code/Main Quantitative Exercise/inguesspathsaved.mat','Intermediate/inguess.mat','code/closestNG_exercise/sol_sim_use.mat','code/closestNG_exercise_factoraugmenting/sol_sim_use.mat','code/Main Quantitative Exercise/different_starting_points.mat','code/closestNG_exercise/different_starting_points.mat'};
for i=1:numel(files)
  m=load([P '/' files{i}]); n=fieldnames(m){1}; M=m.(n);
  for j=1:columns(M)
    x=M(1:7*T+25,j); v=Relaxprocemp(x,2,104); if any(!isreal(v)), continue; end
    show([files{i} sprintf(' #%d sigma %.3f',j,x(7*T+1))],cut(v,103),pr);
  end
end
v=load([P '/code/Main Quantitative Exercise/emp_path_standard.mat']).valemp_use_orig; show('MQE/emp_path_standard (864, m=108)',cut(v,108),pr);
