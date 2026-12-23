1;
global nf; nf=0;
function ck(n,ok,s), global nf; if ok, printf('PASS  %s %s\n',n,s); else, printf('FAIL  %s %s\n',n,s); nf++; end, end
function run1(name,f,x0,lb,ub,ss,tol,o)
  [x,s,r,e,out]=lsqnonlin(f,x0,lb,ub,o);
  ck(name, abs(s-ss)<=tol*max(1e-3,ss) && e>0 && abs(s-r'*r)<=1e-12*max(1,s), sprintf('sum of squares %.8g (known %.8g), flag %d, %d it, x %s',s,ss,e,out.iterations,mat2str(x(1:min(4,end))',6)));
end
o=optimset('TolX',1e-9,'TolFun',1e-9,'MaxIter',400);
% More, Garbow and Hillstrom test functions, minimum values as in their paper
run1('Freudenstein and Roth',@(x)[-13+x(1)+((5-x(2))*x(2)-2)*x(2);-29+x(1)+((x(2)+1)*x(2)-14)*x(2)],[.5;-2],[],[],48.98425368,1e-6,o);
y=[.14 .18 .22 .25 .29 .32 .35 .39 .37 .58 .73 .96 1.34 2.10 4.39]'; u=(1:15)'; v=16-u; w=min(u,v);
run1('Bard',@(x)y-(x(1)+u./(v*x(2)+w*x(3))),[1;1;1],[],[],8.21487730657e-3,1e-6,o);
yk=[.1957 .1947 .1735 .1600 .0844 .0627 .0456 .0342 .0323 .0235 .0246]'; uk=[4 2 1 .5 .25 .167 .125 .1 .0833 .0714 .0625]';
run1('Kowalik and Osborne',@(x)yk-x(1)*(uk.^2+uk*x(2))./(uk.^2+uk*x(3)+x(4)),[.25;.39;.415;.39],[],[],3.07505603849e-4,1e-6,o);
t=(1:20)'/5; run1('Brown and Dennis',@(x)(x(1)+t*x(2)-exp(t)).^2+(x(3)+x(4)*sin(t)-cos(t)).^2,[25;5;-5;-1],[],[],85822.20162636,1e-7,o);
run1('Powell singular (singular Jacobian at the root)',@(x)[x(1)+10*x(2);sqrt(5)*(x(3)-x(4));(x(2)-2*x(3))^2;sqrt(10)*(x(1)-x(4))^2],[3;-1;0;1],[],[],0,1e-6,o);
% large sparse: Broyden tridiagonal, 140,025 unknowns; and a bounded problem with a solution built by hand
function [r,J]=broy(x), n=numel(x); r=(3-2*x).*x+1; r(2:n)-=x(1:n-1); r(1:n-1)-=2*x(2:n); J=spdiags([-ones(n,1) 3-4*x -2*ones(n,1)],[-1 0 1],n,n); end
function [r,J]=linr(x,A,b), r=A*x-b; J=A; end
N=140025; oj=optimset(o,'Jacobian','on'); [x,s,~,e]=lsqnonlin(@broy,-ones(N,1),[],[],oj); ck('Broyden tridiagonal, 140,025 unknowns',s<1e-18&&e>0,sprintf('sum of squares %.1e, centre value %.8f (repeating root solves -2x^2+1=0: %.8f)',s,x(round(N/2)),-sqrt(.5)));
% bounded: min |A x - b|, x>=0, third of the solution on the bound with positive multiplier: b = A x* + z, A'z = -lam
rand('twister',7); n=3000; A=[speye(n)*2+spdiags(rand(n,2),[-1 1],n,n);sprand(500,n,.01)]; xs=rand(n,1)+.1; ac=(1:3:n)'; xs(ac)=0; lam=zeros(n,1); lam(ac)=1+rand(numel(ac),1);
z=-A*((A'*A)\lam)*-1; z=-z; b=A*xs+z;  % A'(A xs - b) = -A'z = lam >= 0 on the bound
g0=A'*(A*xs-b); printf('check of the construction: gradient off the bound %.1e, smallest on it %.2f\n',max(abs(g0(xs>0))),min(g0(xs==0)));
[x,s,~,e,~,l]=lsqnonlin(@(x)linr(x,A,b),ones(n,1),zeros(n,1),[],oj); ck('bounded least squares, 3,000 unknowns, 1,000 on the bound',max(abs(x-xs))<1e-6&&sum(x==0)==numel(ac)&&max(abs(l.lower-2*lam))<1e-5,sprintf('x gap %.1e, on the bound %d, multiplier gap %.1e',max(abs(x-xs)),sum(x==0),max(abs(l.lower-2*lam))));
% nonlinear with a bound that is active, minimum by brute force: r = [10(x2-x1^2); 1-x1], x2<=0.5, x1>=0.8
k=@(x)[10*(x(2)-x(1)^2);1-x(1)]; q=linspace(.8,1,2000001); [m,i]=min((10*(.5-q.^2)).^2+(1-q).^2);
[x,s,~,e]=lsqnonlin(k,[1.5;0],[.8;-inf],[inf;.5],o); ck('two active bounds, Rosenbrock',abs(s-m)<1e-9,sprintf('x %s, brute force %.4f %.10g',mat2str(x',6),q(i),m));
printf('failed %d\n',nf);
