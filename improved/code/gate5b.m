imp=pwd; warning('off','all'); addpath([getenv('REF') '/Data']); addpath([imp '/standins']);
global dt; dt=1; o=load([imp '/out/load.mat']); s=load([getenv('REF') '/Intermediate/for_calibration_exercise.mat'],'Hvector');
y=log(o.laborratio_emp(:)); f=@(p) logistic_fct(p,y); p=o.log_par(:);
% the authors' four parameters, recovered from their stored labor path before 1963 (40 values, where it is the logistic curve itself)
H=s.Hvector(1:40); z=log(H./(1-H)); t=(-39:0)'; cur=@(p,t) p(1)./(1+exp((p(2)-t)/p(3)))+p(4);
q=p; for i=1:200, h=1e-6; J=zeros(40,4); r=cur(q,t)-z; for k=1:4, d=zeros(4,1); d(k)=h; J(:,k)=(cur(q+d,t)-cur(q-d,t))/(2*h); end, st=J\-r; q+=st; if max(abs(st))<1e-13, break; end, end
printf('recovered: %s, worst residual %.1e\n',mat2str(q',10),max(abs(cur(q,t)-z)));
printf('ours     : %s\n',mat2str(p',10)); printf('objective ours %.12e, authors %.12e, difference %.2e\n',f(p),f(q),f(p)-f(q));
g=@(x) arrayfun(@(k) (f(x+(1:4==k)'*1e-5)-f(x-(1:4==k)'*1e-5))/2e-5,1:4); printf('gradient ours %.1e, authors %.1e\n',max(abs(g(p))),max(abs(g(q))));
x=fminsearch(f,p,optimset('TolX',1e-12,'TolFun',1e-16,'MaxFunEvals',20000,'MaxIter',20000)); printf('fminsearch from ours: %s objective %.12e\n',mat2str(x(:)',10),f(x));
