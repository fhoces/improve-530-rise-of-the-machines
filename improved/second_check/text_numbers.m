R=getenv('REF'); warning('off','all'); addpath([R '/code/Main Quantitative Exercise']);
global T dt Hvector Lvector
F=load([R '/Intermediate/for_calibration_exercise.mat']); T=double(F.T); dt=double(F.dt); Hvector=F.Hvector; Lvector=F.Lvector; e=F.emp_value;
printf('data: labor share %.2f in 1963, %.2f in 2012, fall %.2f; to 2011 %.2f\n',100*e(51),100*e(100),100*(e(51)-e(100)),100*(e(51)-e(99)));
D={}; function o=fl(d), o={}; q=dir(d); for i=1:numel(q), n=q(i).name; if n(1)=='.', continue; end, p=[d '/' n]; if q(i).isdir, o=[o fl(p)]; elseif regexp(n,'\.mat$'), o{end+1}=p; end, end, end
fs=fl(R);
for i=1:numel(fs)
 try, m=load(fs{i}); catch, continue; end
 for nn=fieldnames(m)', x=m.(nn{1}); if ~isnumeric(x)||rows(x)<140025||rows(x)>140026, continue; end
  for j=1:columns(x), z=x(1:140025,j); if z(140001)<1, continue; end
   v=Relaxprocemp(z,2,104); if any(~isreal(v))||numel(v)~=824, continue; end
   ls=100*v(104:206); sp=v(1:103); g=[NaN;100*(sp(2:end)./sp(1:end-1)-1)]; yy=(1923:2025)'; r='';
   for off=0:4, w=arrayfun(@(y) mean(g(y-1922-off:y-1922-off+4)),(1968:2010)'); [a,b]=max(w); r=[r sprintf(' [%d back: peak %d %.2f, 2005 %.2f]',off,1967+b,a,w(2005-1967))]; end
   printf('%s | %s #%d | sigma %.3f | fall 63-12 %.2f, 63-11 %.2f | G %.3f %.3f %.3f ss %.3f |%s\n',strrep(fs{i},R,''),nn{1},j,z(140001),ls(41)-ls(90),ls(41)-ls(89),z(T+41),z(T+64),z(T+90),z(140021),r);
  end
 end
end
