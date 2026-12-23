import sys,numpy as np,scipy.io as io
from scipy.optimize import least_squares
P=sys.argv[1]; L=lambda f:io.loadmat(f,squeeze_me=True); F=L(P+'/Intermediate/for_calibration_exercise.mat'); T=20000
for n,fn in (('baseline',P+'/Intermediate/sol_sim_use.mat'),('30-year',P+'/code/Main Quantitative Exercise/sol_sim_use_30.mat')):
    z=L(fn)['sol_sim_use']; p=z[7*T:7*T+15].copy(); st=z[7*T+18:7*T+21]
    for H,m in ((p[3],'parameter 4'),(F['Hvector'][-1],'end of the labor path')):
        si,b1,ga,ex,te,et,ka,rh,b2,b4=p[0],p[2],p[5],p[6],p[7],p[8],p[9],p[10],p[12],p[14]; ps=1/((b2+b1*b4)*(si-1))
        def eq(v):
            g_,h,G=v; A=rh+(te*ps-ps+1)*g_; HP=H-(g_/ga+(1-G)*h); d=A/(et*G**ex)*h**(1-ka)+(1-ka)*h
            return [G+G**(1-ex)*g_/(et*h**ka)-1, ka*A/(ga*(1-ka)*h)-1, ka*ps*HP/G/d-1]
        roots=set(); rng=np.random.default_rng(1)
        for k in range(60):
            x0=rng.uniform([1e-4,.01,.05],[H/ga,1,.999]); w=least_squares(eq,x0,bounds=([1e-9,1e-6,1e-6],[H/ga,10*H,1]),xtol=1e-15,ftol=1e-15,gtol=1e-15)
            if w.cost<1e-20: roots.add(tuple(np.round(w.x,8))); b=w.x
        print(n,m,'%.4f'%H,'roots found from 60 random starts:',roots,'largest gap to stored %.1e'%abs(b/st-1).max())
