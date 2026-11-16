"""Score the v13 validation round from the de-identified item file.
Usage: python3 score_v13_validation.py --items ../results/v13_validation_items.csv [--test v11d|v11c]
           [--reps 2000] [--seed 20261114] [--out scores.csv]
Same method as validation_v12/code/score_v12_validation.py. The reviewer's answer is the reference standard;
the pipeline call is the test (v11d, the candidate rules the round was drawn for, by default; --test v11c gives
the v11c WHR call). The current (v11e) calls are scored in validation_pooled/.
Reports sensitivity, specificity, PPV, NPV, agreement, prevalence and Cohen's kappa (total WHR; with --test v11d
also CV-WHR and CV), three ways: unweighted (raw counts); weighted (project-years) = N_h/n_h; weighted (dollars)
= N_h/n_h x USD. 95% CIs: stratified bootstrap (resample within each sampling stratum), percentile method.
A sensitivity analysis drops the rows whose project was seen while candidate rules were designed
(weights re-scaled within stratum). Rows with a blank reviewer answer are dropped for that measure."""
import argparse, pandas as pd, numpy as np
ap=argparse.ArgumentParser(); ap.add_argument('--items',default='../results/v13_validation_items.csv')
ap.add_argument('--reps',type=int,default=2000); ap.add_argument('--seed',type=int,default=20261114)
ap.add_argument('--test',default='v11d',choices=['v11d','v11c']); ap.add_argument('--out')
a=ap.parse_args()
D=pd.read_csv(a.items,dtype={'Project_Number':str}).rename(columns={'Review WHR':'WHR (yes/no)','Review CV':'CV (yes/no)','Review CV-WHR':'CV-WHR (yes/no)'})
T=a.test
measures=[('WHR','WHR (yes/no)',f'{T} WHR')]
if T=='v11d': measures+=[('CV-WHR','CV-WHR (yes/no)','v11d CV-WHR'),('CV','CV (yes/no)','v11d CV')]
def yn(s): return s.astype(str).str.strip().str.lower().map({'yes':1,'y':1,'no':0,'n':0})
def stats(p,t,w):
    tp=(w*(p&t)).sum(); fp=(w*(p&~t)).sum(); fn=(w*(~p&t)).sum(); tn=(w*(~p&~t)).sum(); n=tp+fp+fn+tn
    po=(tp+tn)/n; pe=((tp+fp)*(tp+fn)+(fn+tn)*(fp+tn))/n**2
    f=lambda x,y: x/y if y>0 else np.nan
    return dict(sensitivity=f(tp,tp+fn),specificity=f(tn,tn+fp),PPV=f(tp,tp+fp),NPV=f(tn,tn+fn),agreement=po,
                kappa=(po-pe)/(1-pe) if pe<1 else np.nan,prevalence=f(tp+fn,n))
def score(D,label,rng):
    rows=[]
    for name,rc,kc in measures:
        t=yn(D[rc]); p=yn(D[kc]); m=t.notna()&p.notna(); d=D[m].copy(); d['t']=t[m].astype(bool); d['p']=p[m].astype(bool)
        d['w_cnt']=d['N_h (population)']/d.groupby('Stratum').Review_ID.transform('size')   # = Weight when nothing is dropped
        d['w_usd']=d['w_cnt']*d['USD'].clip(lower=0); d['w_raw']=1.0
        groups=[g.index.values for _,g in d.groupby('Stratum')]
        boots={k:[] for k in ('w_raw','w_cnt','w_usd')}
        for _ in range(a.reps):
            idx=np.concatenate([rng.choice(g,len(g),replace=True) for g in groups]); b=d.loc[idx]
            for k in boots: boots[k].append(stats(b.p.values,b.t.values,b[k].values))
        for k,lab in (('w_raw','unweighted'),('w_cnt','weighted (project-years)'),('w_usd','weighted (dollars)')):
            est=stats(d.p.values,d.t.values,d[k].values); B=pd.DataFrame(boots[k])
            for s,v in est.items():
                lo,hi=np.nanpercentile(B[s],[2.5,97.5]) if B[s].notna().any() else (np.nan,np.nan)
                rows.append(dict(analysis=label,measure=name,weighting=lab,n=len(d),statistic=s,estimate=v,ci_low=lo,ci_high=hi))
        tab=pd.crosstab(d.p.map({True:f'{T} yes',False:f'{T} no'}),d.t.map({True:'review yes',False:'review no'}))
        print(f'\n[{label}] {name}: raw counts (n={len(d)}, dropped blanks={int((~m).sum())})\n{tab}')
    return pd.DataFrame(rows)
def show(O):
    P=O.assign(cell=lambda x:x.apply(lambda r:'NA' if pd.isna(r.estimate) else (f'{r.estimate*100:.1f} ({r.ci_low*100:.1f}-{r.ci_high*100:.1f})' if r.statistic!='kappa' else f'{r.estimate:.2f} ({r.ci_low:.2f}-{r.ci_high:.2f})'),axis=1))
    print('\n'+P.pivot_table(index=['analysis','measure','weighting'],columns='statistic',values='cell',aggfunc='first')[['sensitivity','specificity','PPV','NPV','kappa','agreement','prevalence']].to_string())
rng=np.random.default_rng(a.seed)
O=score(D,'main (all rows)',rng)
scr=D['Seen in rule-design screening'].astype(str).str.lower().eq('yes')
O2=score(D[~scr].reset_index(drop=True),f'sensitivity: drop {int(scr.sum())} rule-design-screened rows',rng) if scr.any() else pd.DataFrame()
O=pd.concat([O,O2]); show(O)
print('\nPercentages except kappa; 95% CIs from stratified bootstrap,',a.reps,'reps. Test =',T,'calls; reference = reviewer.')
D['group']=D.Stratum.str.split(' ').str[0]; bs=[]
for name,rc,kc in measures:
    t=yn(D[rc]); p=yn(D[kc])
    for (g,s),d in D.assign(t=t,p=p).dropna(subset=['t','p']).groupby(['group','Stratum']):
        bs.append(dict(measure=name,stratum=s,n=len(d),test_yes=int(d.p.sum()),review_yes=int(d.t.sum()),
                       agree=int((d.p==d.t).sum()),FP=int(((d.p==1)&(d.t==0)).sum()),FN=int(((d.p==0)&(d.t==1)).sum())))
BS=pd.DataFrame(bs); print('\nBy stratum (raw counts):\n'+BS[BS.measure=='WHR'].to_string(index=False))
if a.out: O.to_csv(a.out,index=False)
