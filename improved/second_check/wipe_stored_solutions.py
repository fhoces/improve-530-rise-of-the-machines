# scratch copy only: keep the 18 parameters of the stored solutions, replace everything else in them by 0.77; remove the stored results
import sys,os,numpy as np,scipy.io as io
p=sys.argv[1]; T=20000
for f in ('Intermediate/sol_sim_use.mat','code/Main Quantitative Exercise/sol_sim_use_30.mat'):
    z=io.loadmat(p+'/'+f)['sol_sim_use']; assert z.shape==(140025,1); z[:7*T]=.77; z[7*T+18:]=.77; io.savemat(p+'/'+f,{'sol_sim_use':z})
for f in ('Intermediate/for_calibration_exercise.mat','Intermediate/emp_path_standard.mat','output/Figure3_paper_wo_NG_ex.fig','output/FiguresPaper/FigureA1.fig','output/FiguresPaper/Figure3.fig','output/TablesPaper/Table1.mat','output/TablesPaper/TableA1.mat','code/Main Quantitative Exercise/emp_path_standard.mat','code/Main Quantitative Exercise/Iterations_standard.mat','code/Main Quantitative Exercise/sol_sim_use.mat','code/Main Quantitative Exercise/sol_sim_use.mat.mat'): os.remove(p+'/'+f)
