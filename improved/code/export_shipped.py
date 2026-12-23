# Exports the authors' stored comparison values to CSV.
import scipy.io, numpy as np, sys, csv, os
P,O=sys.argv[1:3]
def lines(f):
    m=scipy.io.loadmat(f,squeeze_me=True,struct_as_record=False); out=[]
    def walk(h,ax):
        for c in np.atleast_1d(h.children) if hasattr(h,'children') else []:
            if not hasattr(c,'type'): continue
            if c.type=='axes': ax=ax+1; cur=ax
            if c.type=='graph2d.lineseries': out.append((ax,np.atleast_1d(c.properties.XData) if hasattr(c.properties,'XData') else None,np.atleast_1d(c.properties.YData)))
            walk(c,ax)
    h=m['hgS_070000']
    n=0
    for c in np.atleast_1d(h.children):
        if getattr(c,'type','')!='axes': continue
        n+=1
        for l in np.atleast_1d(c.children):
            if getattr(l,'type','')=='graph2d.lineseries':
                out.append((n,np.atleast_1d(l.properties.XData),np.atleast_1d(l.properties.YData)))
    return out
for name,f in (('fig3_wo_NG','output/Figure3_paper_wo_NG_ex.fig'),('figA1','output/FiguresPaper/FigureA1.fig'),('fig3_paper','output/FiguresPaper/Figure3.fig')):
    L=lines(os.path.join(P,f))
    w=csv.writer(open(os.path.join(O,name+'.csv'),'w')); w.writerow(['axes','line','x','y'])
    for i,(a,x,y) in enumerate(L):
        print(name,a,i,len(y),[repr(float(y[j])) for j in (0,min(12,len(y)-1),min(24,len(y)-1))])
        for u,v in zip(x,y): w.writerow([a,i,repr(float(u)),repr(float(v))])
v=scipy.io.loadmat(os.path.join(P,'Intermediate/emp_path_standard.mat'),squeeze_me=True)['valemp_use_orig']
np.savetxt(os.path.join(O,'valemp_30yr.csv'),v,fmt='%.17g'); print('valemp',v.shape)
for t in ('Table1','TableA1'):
    m=scipy.io.loadmat(os.path.join(P,'output/TablesPaper',t+'.mat'),squeeze_me=True)['parameters']
    print(t); w=csv.writer(open(os.path.join(O,t+'.csv'),'w'))
    for a,b in zip(m[0],m[1]): print('  ',a,repr(float(b))); w.writerow([a,repr(float(b))])
for f in ('Intermediate/sol_sim_use.mat','code/Main Quantitative Exercise/sol_sim_use_30.mat','output/Figure3_paper_wo_NG_ex.fig','Intermediate/emp_path_standard.mat','output/FiguresPaper/FigureA1.fig'):
    print(f, open(os.path.join(P,f),'rb').read(116).decode('latin1').strip())
