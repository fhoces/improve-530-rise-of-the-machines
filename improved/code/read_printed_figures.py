# Reads the vector markers of the printed Figure 3 (PDF p. 22) and Figure A1 (PDF p. 41) of the article.
# Scale: from the axis lines and the axis limits on the page. Check: the red empirical markers against the package's own data series.
import fitz,sys,csv,numpy as np
pdf,ship,out=sys.argv[1:4]
d=fitz.open(pdf)
rd=lambda n:[(int(r['axes']),int(r['line']),float(r['x']),float(r['y'])) for r in csv.DictReader(open(f'{ship}/{n}.csv'))]
def ser(n,a,l): return np.array([(x,y) for A,L,x,y in rd(n) if A==a and L==l])
lim=[(1,2.2,0),(50,80,0),(50,400,1),(.1,3,1)]
base=[ser('fig3_wo_NG',a+1,2*a) for a in range(4)]; thirty=[ser('figA1',a+1,2*a) for a in range(4)]
emp=[ser('figA1',a+1,2*a+1) for a in range(4)]
rows=[]
def page(no,name,x0,x1):
    pg=d[no-1]; G=pg.get_drawings()
    blk=lambda c:c and max(c)<.2; blue=lambda c:c and c[2]>.5 and c[0]<.4; red=lambda c:c and c[0]>.8
    H=[g['rect'] for g in G if blk(g['color']) and g['rect'].width>100 and g['rect'].height<1]
    V=[g['rect'] for g in G if blk(g['color']) and g['rect'].height>40 and g['rect'].width<1]
    if name=='A1' and not H: print('no axis lines'); return
    H=sorted(H,key=lambda r:(round(r.y0/60),r.x0)); 
    ax=[]
    for h in H:
        v=min(V,key=lambda r:abs(r.x0-h.x0)+abs(r.y1-h.y0)); ax.append((h.x0,h.x1,v.y0,v.y1))
    ax=ax[:4]
    print(name,'axes',[tuple(round(z,2) for z in a) for a in ax])
    for k,(l,r,t,b) in enumerate(ax):
        lo,hi,lg=lim[k]
        def conv(px,py):
            f=(b-py)/(b-t); X=x0+(px-l)/(r-l)*(x1-x0)
            return X,(lo*(hi/lo)**f if lg else lo+f*(hi-lo))
        ins=lambda g:l-3<(g['rect'].x0+g['rect'].x1)/2<r+3 and t-3<(g['rect'].y0+g['rect'].y1)/2<b+3
        cen=lambda g:conv((g['rect'].x0+g['rect'].x1)/2,(g['rect'].y0+g['rect'].y1)/2)
        B=sorted(cen(g) for g in G if blue(g['color']) and ins(g) and ''.join(i[0] for i in g['items'])=='cccc')
        B=[(x,y) for x,y in B if abs(x-round(x))<.05 and round(x)%2==1]   # drops the legend marker
        R={}
        for g in G:
            if red(g['color']) and ins(g) and g['rect'].width<2.2:
                X,Y=cen(g); R.setdefault(round(X),[]).append(Y)
        E=dict((int(x),y) for x,y in emp[k])
        dev=[abs(np.median(R[y])/E[y]-1) for y in R if y in E and E[y]==E[y]]
        print(f'{name} panel {"ABCD"[k]}: blue {len(B)}, x fit max {max([abs(x-round(x)) for x,_ in B]or[9]):.2f}; empirical check n={len(dev)} max {max(dev or [9]):.4f} median {np.median(dev or [9]):.4f}')
        for s,nm in ((base[k],'baseline'),(thirty[k],'30-year')):
            S=dict((int(x),y) for x,y in s)
            q=[(round(x),y,S.get(round(x))) for x,y in B if round(x)%2==1]
            dv=[abs(y/z-1) for x,y,z in q if z]
            print(f'    against {nm}: n={len(dv)} max {max(dv or [9]):.4f} median {np.median(dv or [9]):.4f}')
        for x,y in B: rows.append((name,'ABCD'[k],round(x,2),round(y,4)))
page(22,'3',1963,2012)
page(41,'A1',1960,2030)
w=csv.writer(open(out,'w')); w.writerow(['figure','panel','year_read','value_read']); w.writerows(rows)
