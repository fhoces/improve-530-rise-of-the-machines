# Sheets and curve fit against what MATLAB stored and against SciPy. Usage: python3 -I sheets_and_curve.py <Data> <folder of sheets.m output> <folder with out/>
import sys,os,numpy as np,openpyxl,scipy.io as io
from scipy.optimize import least_squares
P,X,W=sys.argv[1:4]
L=lambda f:io.loadmat(f,squeeze_me=True)
b=openpyxl.load_workbook(P+'/Data/BLS_corporate_labor_share.xlsx',data_only=True); s=b.worksheets[0]
r=[row for row in s.iter_rows(values_only=True)]; print('BLS first rows',r[:2]); a=np.array([v[1] for v in r],float); c=np.genfromtxt(X+'/bls.csv',delimiter=',')
print('BLS sheet, own reader against stand-in: column 1 max diff',abs(a-c[:,0]).max(),len(a))
F=L(P+'/Intermediate/for_calibration_exercise.mat'); e=F['emp_value']; g=lambda n:np.genfromtxt(X+'/'+n+'.csv',delimiter=',')
q=np.append(a,0).reshape(-1,4).mean(1)[:50]/100
print('against what MATLAB stored: skill premium',abs((g('sp')[:,1]+100)/100-e[:50]).max(),'labor share',abs(q-e[50:100]).max(),'equipment',abs(g('eq')[:,1]-e[100:138]).max(),'GDP',abs(g('gdp')[:,1]-e[150:200]).max(),'u',abs(g('u')-F['u'][1:]).max(),'low',abs(g('low')-F['low_skill_wage_emp']).max(), 'skill ratio through H',abs(g('ratio')[:,1]/(1+g('ratio')[:,1])-F['Hvector'][40:85]).max(),'(years',g('ratio')[0,0],g('ratio')[-1,0],')')
# logistic fit by SciPy, several starts, against the stand-in's parameters
y=np.log(g('ratio')[:,1]); t=np.arange(1,46); f=lambda p:p[0]/(1+np.exp((p[1]-t)/p[2]))+p[3]-y
best=min((least_squares(f,x0,bounds=([.01,.01,.01,-np.inf],np.inf),xtol=1e-15,ftol=1e-15,gtol=1e-15,x_scale='jac') for x0 in ([2,1,2,2],[2,10,10,-2],[1,5,5,-1],[4,20,20,-3])),key=lambda z:z.cost)
o=L(W+'/out/load.mat'); print('logistic: SciPy',best.x,'sum sq %.12e'%(2*best.cost),'\n  stand-in',o['log_par'],'sum sq %.12e'%(f(o['log_par'])@f(o['log_par'])))
