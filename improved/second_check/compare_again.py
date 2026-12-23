# Second comparison, own readers. Usage: python3 -I compare_again.py <package folder Data> <folder with out/>
import sys,os,numpy as np,scipy.io as io
P,W=sys.argv[1:3]; L=lambda f:io.loadmat(f,squeeze_me=True,struct_as_record=False); Y=np.arange(1963,2012,2)
def fig(f):
    out=[]
    for ax in np.atleast_1d(L(f)['hgS_070000'].children):
        if ax.type!='axes': continue
        for l in np.atleast_1d(ax.children):
            if l.type=='graph2d.lineseries' and np.size(l.properties.YData)==32:
                x=np.atleast_1d(l.properties.XData); y=np.atleast_1d(l.properties.YData); t=str(np.ravel([ax.properties.Tag if hasattr(ax.properties,'Tag') else ''])); out.append(np.array([y[list(x).index(k)] for k in Y]))
    assert len(out)==4; return dict(zip('ABCD',out))
def cut(v):
    v=np.asarray(v,float); assert v.size==824; b=v.reshape(8,103); i=Y-1923
    return dict(A=b[0][i],B=100*b[1][i],C=100*b[5][i]/b[5][40],D=b[4][i])
def rule(n,o,t):
    s=[]; 
    for a in 'ABCD': g=np.abs(o[a]/t[a]-1); s.append((np.mean(g<=.04),g.max(),np.sign(o[a][-1]-o[a][0])==np.sign(t[a][-1]-t[a][0])))
    ok=all(x[0]>=.9 and x[2] for x in s[:3]); print(f'{n:58s}',' '.join('%.2f/%.1e%s'%(x[0],x[1],'' if x[2] else '(dir)') for x in s),'PASS' if ok else 'MISS')
base=fig(P+'/output/Figure3_paper_wo_NG_ex.fig'); a1=fig(P+'/output/FiguresPaper/FigureA1.fig'); th=cut(L(P+'/Intermediate/emp_path_standard.mat')['valemp_use_orig'])
print('panels: share within 4% / largest relative gap'); 
p1=L(W+'/out/pass1.mat'); o1=cut(p1['valemp_use']); rule('pass 1 vs baseline .fig',o1,base)
st=cut(np.loadtxt(W+'/out/start_valemp.csv')); rule('authors starting path, NOT solved, vs baseline',st,base); rule('authors starting path, NOT solved, vs 30-year',st,th)
rule('30-year stored vs baseline',th,base)
rule('flat at 1963 vs baseline',{k:np.full(25,base[k][0]) for k in base},base); rule('flat at 1963 vs 30-year',{k:np.full(25,th[k][0]) for k in th},th)
def bestflat(t): return max(np.mean(abs(c/t-1)<=.04) for c in np.linspace(t.min(),t.max(),4001))
print('best possible flat line, share within 4%: baseline',[round(bestflat(base[k]),2) for k in 'ABC'],'30-year',[round(bestflat(th[k]),2) for k in 'ABC'])
E=L(P+'/Intermediate/for_calibration_exercise.mat')['emp_value']; i=Y-1963; rule('the US data themselves vs baseline (D to 1999 only)',dict(A=E[i],B=100*E[50+i],C=E[150+i],D=E[100+i]),base)
rule('straight line between the end points vs baseline',{k:np.linspace(base[k][0],base[k][-1],25) for k in base},base)
if os.path.exists(W+'/out/pass2.mat'):
    p2=L(W+'/out/pass2.mat'); o2=cut(p2['valemp_use']); rule('pass 2 vs 30-year .mat',o2,th); rule('pass 2 vs FigureA1.fig',o2,a1)
    print('all 824 values, pass 2: %.2e'%abs(p2['valemp_use']/L(P+'/Intermediate/emp_path_standard.mat')['valemp_use_orig']-1).max())
b824=np.loadtxt(W+'/out/baseline_stored_valemp.csv'); g=abs(p1['valemp_use']/b824-1); k=g.argmax(); print('all 824 values, pass 1: %.2e at block %d year %d; from 1963 on %.2e'%(g.max(),k//103,1923+k%103,g.reshape(8,103)[:,40:].max()))
# bounds
T=20000
for n,p in (('pass 1',p1),)+((('pass 2',p2),) if os.path.exists(W+'/out/pass2.mat') else ()):
    z=p['sol_sim']; n0=z[7*T+15]; lb=np.r_[np.full(T,-np.inf),np.full(T,1e-6),np.full(5*T,1e-8),np.full(25,1e-6)]; lb[7*T+6]=0; lb[7*T+15]=-np.inf; ub=np.r_[np.full(T,n0+.2+abs(n0)),np.ones(T),np.full(5*T+25,np.inf)]
    print(n,'entries on a bound:',int(((z<=lb)|(z>=ub)).sum()),'smallest room to a lower bound %.1e, to an upper %.1e'%(np.min((z-lb)[np.isfinite(lb)]),np.min((ub-z)[np.isfinite(ub)])),'parameters read back',np.round(z[7*T:7*T+3],5))
# Table 1: printed against stored, and N1963, G1963 from OUR solution
m=L(W+'/out/pass1/Table1.mat')['parameters']; v={str(a):float(b) for a,b in zip(m[0],m[1])}; pr=dict([('sigma','5.86'),('epsilon','4.28'),('beta1','0.58'),('gamma','0.44'),('exx / kappa_tilde','0.55'),('teta','1'),('etaL','0.40'),('kappa','0.68'),('rho','0.033'),('beta2','0.18'),('bigdelta','0.011'),('beta4','0.73'),('pfi_tilde','1.57'),('N1963','10.3'),('G1963','0.02')])
for k,s in pr.items():
    d=len(s.split('.')[1]) if '.' in s else 0; r='%.*f'%(d,v[k]); print('  %-18s printed %-6s run %.5f %s'%(k,s,v[k],'' if float(r)==float(s) else '<- differs'))
