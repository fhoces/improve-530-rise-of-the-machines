import scipy.io,numpy as np,sys
L=lambda f:scipy.io.loadmat(f,squeeze_me=True)
o=L(sys.argv[1]); s=L(sys.argv[2])
for k in ('emp_value','u','low_skill_wage_emp'):
    a,b=o[k],s[k]; print('GATE4',k,a.shape,b.shape, 'max diff', np.nanmax(abs(a-b)) if a.shape==b.shape else 'SHAPE', 'first/last',repr(a[0]),repr(a[-1]), 'NaN',np.isnan(a).sum(),np.isnan(b).sum())
a,b=o['Hvector'],s['Hvector']; d=abs(a/b-1)
print('GATE5 data years 41-85 %.2e, before %.2e, after %.2e, last %r'%(d[40:85].max(),d[:40].max(),d[85:].max(),a[-1])); print('Lvector %.2e'%abs(o['Lvector']/s['Lvector']-1).max(),'logistic parameters',o['log_par'])
