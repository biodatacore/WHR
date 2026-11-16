"""Provenance only: how the v13 sample, strata and reviewer workbooks were built from intermediate files of a full
raw run (candidate-rule calls, the per-year feature tables and the verbatim abstracts), which are not shipped;
strata.csv and results/ hold everything needed to rescore. The round was drawn for candidate rules "v11d"
(v11c plus two candidate conditions); only DDX3X syndrome was adopted (v11e). Run from validation_v13/:
   python3 work/prior.py; Rscript work/frame.R; python3 work/build.py  (step 1 writes work/need.csv)
   Rscript work/text.R; python3 work/build.py                          (step 2 writes the workbooks)
One set of 200 project-years (one per core), scored for total WHR, CV and CV-WHR. Seed 20261114."""
import pandas as pd, numpy as np, os, sys
SEED=20261114
X=pd.read_csv('work/frame.csv.gz',dtype={'FULL_PROJECT_NUM':str,'CORE_PROJECT_NUM':str})
prior=set(open('work/prior_core_all.txt').read().split())
X['CORE_PROJECT_NUM']=X.CORE_PROJECT_NUM.fillna(X.FULL_PROJECT_NUM.str.split('-').str[0])  # contracts without a core number: core = contract number
# match on IC + serial (e.g. HL114765), so an R56/R01/R00 etc. of the same project number is also excluded
ser=lambda s: s.str.extract(r'([A-Z]{2}\d{6})$',expand=False).fillna(s)
X['SERIAL']=ser(X.CORE_PROJECT_NUM); pser=set(ser(pd.Series(sorted(prior))))
n0=len(X); X=X[~X.SERIAL.isin(pser)].copy()
print(f'frame project-years {n0:,}; after excluding {len(prior):,} prior cores ({len(pser):,} IC+serial numbers): {len(X):,}')
for c in ['sexdiff','sexd_good']: X[c]=X[c].fillna(False).astype(bool)
X['band']=np.where(X.FY<=2018,'FY2013-2018','FY2019-2025')
X['cvwhr']=X.t3&X.cv
NEW=pd.read_csv('work/new_grants_candidate.csv',dtype={'FULL_PROJECT_NUM':str})
cond=dict(zip(zip(NEW.FY,NEW.FULL_PROJECT_NUM),NEW.condition))
X['new_cond']=[cond.get((a,b),'') for a,b in zip(X.FY,X.FULL_PROJECT_NUM)]
X['wsig']=(X.women>=3)|(X.t_women>0)|X.sexdiff|X.sexd_good|X.anyfp|(X.breast>0)|(X.repro>0)|(X.femprev>0)
ddxnear=(~X.t3)&((X.ddx>0)|X.anyddx); kneenear=(~X.t3)&(X.kneeoa>0)&~ddxnear
# mutually exclusive strata, assigned in priority order
S=np.select([X.new_cond=='DDX3X syndrome', X.new_cond=='knee OA', ddxnear, kneenear,
             X.cvwhr, X.cv&X.wsig, X.cv, X.t3, X.wsig],
            ['A2 v11d-added: DDX3X syndrome','A1 v11d-added: knee OA','B1 not WHR, mentions DDX3X','B2 not WHR, mentions knee OA',
             'C CV yes, CV-WHR yes | '+X.band,'D CV yes, CV-WHR no, women/sex signal','E CV yes, CV-WHR no, no signal',
             'F WHR yes, CV no | '+X.band,'G WHR no, CV no, women/sex signal'],'H WHR no, CV no, no signal | '+X.band)
X['Stratum']=S
TARGET={'A1':30,'A2':2,'B1':5,'B2':7,'C':40,'D':16,'E':14,'F':46,'G':20,'H':20}
X['grp']=X.Stratum.str.split(' ').str[0]
n={}
for g,t in TARGET.items():
    pop=X[X.grp==g].Stratum.value_counts().sort_index()
    a=np.floor(t*pop/pop.sum()).astype(int)
    while a.sum()<t: a[(t*pop/pop.sum()-a).idxmax()]+=1
    n.update(a.to_dict())
assert sum(n.values())==200
rng=np.random.default_rng(SEED); used=set(); out=[]
for k,m in sorted(n.items()):
    g=X[X.Stratum==k]; take=[]
    for i in rng.permutation(len(g)):          # SRS of project-years; one project-year per core across the set
        c=g.SERIAL.iat[i]
        if c in used: continue
        used.add(c); take.append(i)
        if len(take)==m: break
    assert len(take)==m, k
    s=g.iloc[take].copy(); s['N_h']=len(g); s['n_h']=m; s['weight']=len(g)/m; s['N_h_usd']=g.USD.sum(); out.append(s)
D=pd.concat(out)
v11c=pd.read_csv('work/v11c_calls.csv',dtype={'FULL_PROJECT_NUM':str})[['FY','FULL_PROJECT_NUM','t3']].rename(columns={'t3':'t3_v11c'})
D=D.merge(v11c,on=['FY','FULL_PROJECT_NUM'],how='left')
screened=set(open('work/design_screened_core.txt').read().split())
D['design_screened']=D.CORE_PROJECT_NUM.isin(screened)
D.to_csv('work/sample_draw.csv',index=False); D[['FY','FULL_PROJECT_NUM']].to_csv('work/need.csv',index=False)
G=D.groupby('Stratum').agg(N_h=('N_h','first'),n_h=('n_h','first'),weight=('weight','first'),USD_h=('N_h_usd','first')).reset_index()
G['fraction']=G.n_h/G.N_h; G.to_csv('work/strata.csv',index=False)
pd.set_option('display.width',200); print(G.to_string(index=False)); print('total N',G.N_h.sum(),'n',G.n_h.sum(), '| frame after exclusion',len(X))
assert G.N_h.sum()==len(X)
assert not (set(D.CORE_PROJECT_NUM)&prior) and not (set(D.SERIAL)&pser) and D.SERIAL.is_unique
if not os.path.exists('work/text.csv'): sys.exit('run Rscript work/text.R next')
# ---------- workbooks ----------
from openpyxl import Workbook
from openpyxl.styles import Font, Alignment
from openpyxl.worksheet.datavalidation import DataValidation
T=pd.read_csv('work/text.csv',dtype={'FULL_PROJECT_NUM':str},keep_default_na=False)
def abst(r):
    a=str(r.ABSTRACT).strip(); p=str(r.PHR).strip()
    if p and p.lower() not in a.lower(): a=a+'\n\nPublic Health Relevance:\n'+p
    return a
T['Abstract']=T.apply(abst,axis=1)
assert (T.Abstract.str.len()<32000).all()
F=Font(name='Arial',size=11); FB=Font(name='Arial',size=11,bold=True); WR=Alignment(wrap_text=True,vertical='top')
def sheet(ws,cols,rows,widths):
    ws.append(cols)
    for r in rows: ws.append(list(r))
    for row in ws.iter_rows():
        for c in row: c.font=F; c.alignment=WR
    for c in ws[1]: c.font=FB
    ws.freeze_panes='A2'
    for i,w in enumerate(widths): ws.column_dimensions[chr(65+i)].width=w
RULES=open('work/rules.txt').read().strip().split('\n')
CATS=['Female-specific/reproductive','Maternal/pregnancy','Female cancers incl. breast','Female-predominant condition','Sex differences/women focus','Violence/social determinants',"Other women's health",'Not WHR']
d=D.merge(T[['FY','FULL_PROJECT_NUM','PROJECT_TITLE','Abstract']],on=['FY','FULL_PROJECT_NUM'],how='left').sample(frac=1,random_state=SEED%100000).reset_index(drop=True)
assert d.Abstract.notna().all() and (d.Abstract.str.len()>=100).all() and len(d)==200
d['Review_ID']=[f'V{i:03d}' for i in range(1,201)]
NAME='WHR_v13_validation'
wb=Workbook(); ins=wb.active; ins.title='Instructions'
for l in RULES: ins.append([l])
for row in ins.iter_rows():
    for c in row: c.font=F; c.alignment=WR
ins.column_dimensions['A'].width=120
ws=wb.create_sheet('Review')
cols=['Review_ID','Project_Number','Title','Abstract','WHR (yes/no)','CV (yes/no)','CV-WHR (yes/no)','WHR category','Comments']
sheet(ws,cols,d[['Review_ID','FULL_PROJECT_NUM','PROJECT_TITLE','Abstract']].assign(a='',b='',c='',e='',f='').values,[10,20,40,100,12,12,14,30,40])
nr=len(d)+1
dv=DataValidation(type='list',formula1='"yes,no"',allow_blank=True); ws.add_data_validation(dv)
for col in 'EFG': dv.add(f'{col}2:{col}{nr}')
lst=wb.create_sheet('Lists'); [lst.append([c]) for c in CATS]
dv2=DataValidation(type='list',formula1=f'Lists!$A$1:$A${len(CATS)}',allow_blank=True); ws.add_data_validation(dv2); dv2.add(f'H2:H{nr}')
wb.active=1
for p in ('creator','lastModifiedBy','title','subject','description','keywords'): setattr(wb.properties,p,None)
wb.save(f'{NAME}_BLIND.xlsx')
# answer key
k=d.copy()
for c in ['t3','cv','cvwhr','t3_v11c']: k[c]=np.where(k[c].astype(bool),'yes','no')
k['design_screened']=np.where(k.design_screened,'yes','no')
wb=Workbook(); ws=wb.active; ws.title='Key'
sheet(ws,['Review_ID','Project_Number','Core_Project','FY','IC','USD','Stratum','N_h (population)','n_h (sampled)','Weight',
          'v11d WHR','v11d CV','v11d CV-WHR','v11c WHR','v11d added condition','Seen in rule-design screening'],
      k[['Review_ID','FULL_PROJECT_NUM','CORE_PROJECT_NUM','FY','IC','USD','Stratum','N_h','n_h','weight','t3','cv','cvwhr','t3_v11c','new_cond','design_screened']].values,
      [10,20,14,7,7,12,46,12,10,10,9,9,11,9,18,14])
s=wb.create_sheet('Strata')
sheet(s,['Stratum','N_h (project-years)','n_h','Sampling fraction','Weight','Stratum USD'],G[['Stratum','N_h','n_h','fraction','weight','USD_h']].values,[46,16,8,14,10,18])
for p in ('creator','lastModifiedBy','title'): setattr(wb.properties,p,None)
wb.save(f'{NAME}_ANSWER_KEY.xlsx'); print('workbooks written')
