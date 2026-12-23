D=getenv('OUTX'); w=@(n,x) dlmwrite([D '/' n '.csv'],x,'precision','%.17g');
w('sp',xlsread('Autor_Science_skillpremium.xls')); w('ratio',xlsread('skillratio_AA.xls')); w('bls',xlsread('BLS_corporate_labor_share.xlsx'));
w('eq',xlsread('Equipment_Cummins_Violante.xls')); w('low',xlsread('low_skill_wages_ely.xls','B1:B55')); w('u',xlsread('Fred_data_on_u.xls','FRED graph','D30:D85')); w('gdp',xlsread('Labor_productivity.xls'));
