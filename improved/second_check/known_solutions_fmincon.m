1;
global nf; nf=0;
function ck(n,ok,s), global nf; if ok, printf('PASS  %s %s\n',n,s); else, printf('FAIL  %s %s\n',n,s); nf++; end, end
function run1(name,f,x0,lb,ub,fs,xs,o)
  [x,v,e]=fmincon(f,x0,[],[],[],[],lb,ub,[],o);
  dx=0; if ~isempty(xs), dx=max(abs(x(:)-xs(:))); end
  ck(name, abs(v-fs)<=1e-7*max(1,abs(fs)) && dx<1e-4 && all(x(:)>=lb(:)) && all(x(:)<=ub(:)) && e>0 && isequal(size(x),size(x0)), sprintf('f gap %.1e, x gap %.1e, flag %d',v-fs,dx,e));
end
function [f,g]=hs38(x), f=100*(x(2)-x(1)^2)^2+(1-x(1))^2+90*(x(4)-x(3)^2)^2+(1-x(3))^2+10.1*((x(2)-1)^2+(x(4)-1)^2)+19.8*(x(2)-1)*(x(4)-1);
 g=[-400*x(1)*(x(2)-x(1)^2)-2*(1-x(1)); 200*(x(2)-x(1)^2)+20.2*(x(2)-1)+19.8*(x(4)-1); -360*x(3)*(x(4)-x(3)^2)-2*(1-x(3)); 180*(x(4)-x(3)^2)+20.2*(x(4)-1)+19.8*(x(2)-1)]; end
ro=@(x)100*(x(2)-x(1)^2)^2+(1-x(1))^2;
n=optimoptions('fmincon','Display','off'); g=optimset('GradObj','on','TolX',1e-30,'TolFun',1e-30);
% Hock and Schittkowski test problems with bounds only; solutions as in their collection or derived by hand
run1('HS1',ro,[-2;1],[-inf;-1.5],[inf;inf],0,[1;1],n);
a=sqrt(598/1200); b=400*a^3; xs2=2*a*cos(acos(1/b)/3);
run1('HS2 local or global',ro,[1.5;2],[-inf;1.5],[inf;inf],ro([xs2;1.5]),[xs2;1.5],n);
run1('HS3',@(x)x(2)+1e-5*(x(2)-x(1))^2,[10;1],[-inf;0],[inf;inf],0,[],n);
run1('HS4',@(x)(x(1)+1)^3/3+x(2),[1.125;0.125],[1;0],[inf;inf],8/3,[1;0],n);
run1('HS5',@(x)sin(x(1)+x(2))+(x(1)-x(2))^2-1.5*x(1)+2.5*x(2)+1,[0;0],[-1.5;-3],[4;3],-sqrt(3)/2-pi/3,[-pi/3+.5;-pi/3-.5],n);
run1('HS38 with gradient',@hs38,[-3;-1;-3;-1],-10*ones(4,1),10*ones(4,1),0,ones(4,1),g);
run1('HS45',@(x)2-prod(x)/120,[.5 .5 .5 .5 .5],zeros(1,5),1:5,1,1:5,n);
run1('HS110',@(x)sum(log(x-2).^2+log(10-x).^2)-prod(x)^.2,9*ones(10,1),2.001*ones(10,1),9.999*ones(10,1),-45.77846971,9.35026583*ones(10,1),n);
printf('failed %d\n',nf);
