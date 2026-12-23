# Comparison of the two passes: shipped twins (the project lead's rule), the printed figures, the numbers in the article's text, the stored solutions.
import numpy as np, scipy.io, csv, sys
L=lambda f:scipy.io.loadmat(f,squeeze_me=True)
P='package_ref'; import os
REF=sys.argv[1]; p1f=sys.argv[2] if len(sys.argv)>2 else 'out/pass1.mat'
yrs=np.arange(1963,2012,2); i=yrs-1923
def cut(v,ii=i):
    v=np.asarray(v,float); m=103
    return dict(A=v[ii],B=100*v[m+ii],C=v[5*m+ii]/v[5*m+40]*100,D=v[4*m+ii])
def shipped(n):
    r=list(csv.DictReader(open(f'out/shipped/{n}.csv'))); o={}
    for k,a in enumerate('ABCD'):
        d={int(float(q['x'])):float(q['y']) for q in r if int(q['axes'])==k+1 and int(q['line'])==2*k}; o[a]=np.array([d[y] for y in yrs])
    return o
def printed(fig):
    o={}
    if not os.path.exists('out/article/printed_markers.csv'): return {a:np.full(25,np.nan) for a in 'ABCD'}   # no article given
    for a in 'ABCD':
        d={int(round(float(q['year_read']))):float(q['value_read']) for q in csv.DictReader(open('out/article/printed_markers.csv')) if q['figure']==fig and q['panel']==a}
        o[a]=np.array([d.get(int(y),np.nan) for y in yrs])
    return o
def rule(name,o,t):
    ok=True
    if all(np.isnan(t[a]).all() for a in 'ABCD'): print(f'  {name}: not compared, no article given'); return
    for a in 'ABCD':
        r=o[a]/t[a]; r=r[np.isfinite(r)]; s=np.mean(abs(r-1)<=.04); same=np.sign(o[a][-1]-o[a][0])==np.sign(t[a][-1]-t[a][0])
        good=s>=.9 and same
        if a!='D': ok&=good
        print(f'  {name} panel {a}{" (also checked)" if a=="D" else ""}: n {len(r)}, share within 4% {s:.2f}, largest relative difference {abs(r-1).max():.2e}, same direction {bool(same)} -> {"pass" if good else "MISS"}')
    print(f'  {name}: {"PASSED" if ok else "MISSED"} (panels A, B, C)')
b,t3,f3,fA=shipped('fig3_wo_NG'),shipped('figA1'),printed('3'),printed('A1')
p1=L(p1f); o1=cut(p1['valemp_use'])
rule('pass 1 against shipped baseline',o1,b); rule('pass 1 against printed Figure 3',o1,f3); rule('pass 1 against the 30-year file (first pairing)',o1,t3)
rule('flat line at 1963 against shipped baseline',{k:np.full(25,b[k][0]) for k in b},b)
if os.path.exists('out/start_valemp.csv'): rule('starting path of the authors, NOT solved, against shipped baseline',cut(np.loadtxt('out/start_valemp.csv')),b)   # how much the rule alone shows
rows=[(1,int(y),a,o1[a][j],b[a][j],o1[a][j]/b[a][j],f3[a][j]) for a in 'ABCD' for j,y in enumerate(yrs)]
if os.path.exists('out/pass2.mat'):
    p2=L('out/pass2.mat'); o2=cut(p2['valemp_use']); v30=np.loadtxt('out/shipped/valemp_30yr.csv')
    rule('pass 2 against shipped 30-year',o2,cut(v30)); rule('pass 2 against printed Figure A1',o2,fA)
    print('  pass 2, all 824 values: largest relative difference %.2e'%np.max(abs(np.asarray(p2['valemp_use'])/v30-1)))
    rows+=[(2,int(y),a,o2[a][j],cut(v30)[a][j],o2[a][j]/cut(v30)[a][j],fA[a][j]) for a in 'ABCD' for j,y in enumerate(yrs)]
w=csv.writer(open('out/figure3_panels.csv','w')); w.writerow('pass year panel ours authors ratio printed'.split()); w.writerows(rows)
T=20000
def sol(n,o,s):
    d=abs(o[:7*T]-s[:7*T])/np.maximum(abs(s[:7*T]),1e-12); k=[d[j*T:(j+1)*T].max() for j in range(7)]; e=[d[j*T:j*T+200].max() for j in range(7)]
    print(f'  {n}: paths n G h v K c w, largest relative difference', ' '.join('%.1e'%x for x in k),'| first 200 years',' '.join('%.1e'%x for x in e),'| last 25 entries %.1e'%np.max(abs(o[7*T:]/s[7*T:]-1)))
s1=L(REF+'/Intermediate/sol_sim_use.mat')['sol_sim_use']; sol('pass 1 solution',p1['sol_sim'],s1)
if os.path.exists('out/pass2.mat'): sol('pass 2 solution',p2['sol_sim'],L(REF+'/code/Main Quantitative Exercise/sol_sim_use_30.mat')['sol_sim_use'])
print('  Hvector the pass used: last',repr(float(p1['Hvector'][-1])))
def text(n,v,s):
    v=np.asarray(v,float); y=np.arange(1923,2026); sp=v[:103]; ls=100*v[103:206]; g=np.full(103,np.nan); g[1:]=100*(sp[1:]/sp[:-1]-1)
    Y=lambda a:a-1923
    print(' ',n,'labor share fall 1963-2011 %.2f, 1963-2012 %.2f, from its highest value since 1923 to 2012 %.2f'%(ls[Y(1963)]-ls[Y(2011)],ls[Y(1963)]-ls[Y(2012)],ls[1:].max()-ls[Y(2012)]))
    for m,off in (('centred',2),('trailing',4),('leading',0)):
        q={yy:g[Y(yy)-off:Y(yy)-off+5].mean() for yy in range(1968,2011)}; k=max(q,key=q.get)
        print('     5-year window, %s: peak %d at %.2f percent; 2005 %.2f percent'%(m,k,q[k],q[2005]))
    G=s[T:2*T]; print('     G: 1963 %.4f, 1986 %.3f, 2012 %.3f, steady state %.3f'%(G[40],G[63],G[89],s[7*T+20]))
import csv as c
text('TEXT pass 1',p1['valemp_use'],p1['sol_sim'])
if os.path.exists('out/baseline_stored_valemp.csv'): text('TEXT stored baseline solution',np.loadtxt('out/baseline_stored_valemp.csv'),s1)
print('  article text: fall 8.7 p.p.; peak 1984 at 1.31 percent; 0.52 percent in 2005; G 2.5 percent in 1963, 20 by 1986, 64 by 2012, steady state 92')
m=L(p1f)
