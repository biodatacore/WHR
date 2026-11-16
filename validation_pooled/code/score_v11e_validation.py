"""Total-WHR validation of the v11e calls: v13 round, v12 round (W201-W400) and the two rounds pooled (400 project-years).
Usage (from validation_pooled/code): python3 score_v11e_validation.py [--reps 2000] [--out ../results/pooled_validation_scores.csv]
Inputs: ../../validation_v12/results/v12_validation_items.csv (total WHR set), ../../validation_v13/results/v13_validation_items.csv
and ../results/v11e_calls.csv (the v11e WHR call for each reviewed project-year; code/extract_v11e_calls.R rebuilds it
from a pipeline run on data/shipped/).
Method = validation_v12 / validation_v13 scorers: reviewer = reference, v11e call = test; unweighted, project-year
weighted (N_h/n_h) and dollar weighted (N_h/n_h x USD); 95% CI = stratified bootstrap (resample within sampling strata),
percentile. When rows are dropped, weights are N_h / remaining n_h.
Pooled (400): see README.md. Each round's weights are rescaled to sum to the same portfolio total and each round gets
half the pooled weight (= averaging the two rounds' estimated population cell totals); ratios are computed from the
pooled totals. The bootstrap resamples each round within its own strata."""
import argparse, os, pandas as pd, numpy as np
ap=argparse.ArgumentParser(); ap.add_argument('--reps',type=int,default=2000); ap.add_argument('--out')
ap.add_argument('--root',default=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..'),help='repository root')
ap.add_argument('--v12-insample',default='W342',help='comma-separated v12 IDs that informed a rule (dropped in sensitivity analyses)'); a=ap.parse_args()
INS=a.v12_insample.split(','); INSL='+'.join(INS)
CALLS='v11e'; TC=f'{CALLS} WHR'
def yn(s): return s.astype(str).str.strip().str.lower().map({'yes':1,'y':1,'no':0,'n':0})
def cells(p,t,w): return np.array([(w*(p&t)).sum(),(w*(p&~t)).sum(),(w*(~p&t)).sum(),(w*(~p&~t)).sum()])
def stats_c(c):
    tp,fp,fn,tn=c; n=c.sum(); po=(tp+tn)/n; pe=((tp+fp)*(tp+fn)+(fn+tn)*(fp+tn))/n**2
    f=lambda x,y: x/y if y>0 else np.nan
    return dict(sensitivity=f(tp,tp+fn),specificity=f(tn,tn+fp),PPV=f(tp,tp+fp),NPV=f(tn,tn+fn),agreement=po,
                kappa=(po-pe)/(1-pe) if pe<1 else np.nan,prevalence=f(tp+fn,n))
W=('w_raw','w_cnt','w_usd'); WL={'w_raw':'unweighted','w_cnt':'weighted (project-years)','w_usd':'weighted (dollars)'}
def prep(D,test,ref):
    t=yn(D[ref]); p=yn(D[test]); m=t.notna()&p.notna(); d=D[m].copy().reset_index(drop=True)
    d['t']=t[m].astype(bool).values; d['p']=p[m].astype(bool).values
    d['w_cnt']=d['N_h (population)']/d.groupby('Stratum').Review_ID.transform('size')
    d['w_usd']=d.w_cnt*d.USD.clip(lower=0); d['w_raw']=1.0
    return d
def round_cells(d,idx=None,norm=False):
    b=d if idx is None else d.loc[idx]; out={}
    for k in W:
        c=cells(b.p.values,b.t.values,b[k].values)
        out[k]=c/c.sum() if (norm and k!='w_raw') else c
    return out
def score(rounds,label,seed,reps):
    """rounds: list of prepared frames; one frame = single-round analysis, two = pooled."""
    rng=np.random.default_rng(seed); pooled=len(rounds)>1
    def combine(cs):
        if not pooled: return cs[0]
        return {k:(sum(c[k] for c in cs) if k=='w_raw' else 0.5*sum(c[k] for c in cs)) for k in W}
    est=combine([round_cells(d,norm=pooled) for d in rounds])
    grp=[[g.index.values for _,g in d.groupby('Stratum')] for d in rounds]
    boots={k:[] for k in W}
    for _ in range(reps):
        cs=[round_cells(d,np.concatenate([rng.choice(g,len(g),replace=True) for g in G]),norm=pooled) for d,G in zip(rounds,grp)]
        c=combine(cs)
        for k in W: boots[k].append(stats_c(c[k]))
    rows=[]
    for k in W:
        e=stats_c(est[k]); B=pd.DataFrame(boots[k])
        for s,v in e.items():
            lo,hi=np.nanpercentile(B[s],[2.5,97.5]) if B[s].notna().any() else (np.nan,np.nan)
            rows.append(dict(analysis=label,weighting=WL[k],n=sum(len(d) for d in rounds),statistic=s,estimate=v,ci_low=lo,ci_high=hi))
    c=est['w_raw']; print(f'[{label}] raw TP {int(c[0])} FP {int(c[1])} FN {int(c[2])} TN {int(c[3])} (n={int(c.sum())})')
    return pd.DataFrame(rows), dict(analysis=label,TP=int(c[0]),FP=int(c[1]),FN=int(c[2]),TN=int(c[3]),n=int(c.sum()))
def show(O):
    P=O.assign(cell=lambda x:x.apply(lambda r:'NA' if pd.isna(r.estimate) else (f'{r.estimate*100:.1f} ({r.ci_low*100:.1f}-{r.ci_high*100:.1f})' if r.statistic!='kappa' else f'{r.estimate:.2f} ({r.ci_low:.2f}-{r.ci_high:.2f})'),axis=1))
    order=list(dict.fromkeys(O.analysis))
    T=P.pivot_table(index=['analysis','weighting'],columns='statistic',values='cell',aggfunc='first')[['sensitivity','specificity','PPV','NPV','kappa','agreement','prevalence']]
    T=T.reindex(pd.MultiIndex.from_product([order,list(WL.values())])); print('\n'+T.to_string()); return T

R=a.root; C=pd.read_csv(os.path.join(R,'validation_pooled/results/v11e_calls.csv'),dtype={'Project_Number':str})
v13=pd.read_csv(os.path.join(R,'validation_v13/results/v13_validation_items.csv'),dtype={'Project_Number':str})
v13=v13.rename(columns={'Review WHR':'WHR (yes/no)'}).merge(C[C.Round=='v13'][['Review_ID','Project_Number','FY',TC]],on=['Review_ID','Project_Number','FY'],how='left',validate='1:1')
v12=pd.read_csv(os.path.join(R,'validation_v12/results/v12_validation_items.csv'),dtype={'Project_Number':str})
v12=v12[v12.Set=='totalWHR'].reset_index(drop=True).rename(columns={'Review WHR':'WHR (yes/no)'})
v12=v12.merge(C[C.Round=='v12'][['Review_ID','Project_Number','FY',TC]],on=['Review_ID','Project_Number','FY'],how='left',validate='1:1')
assert v13[TC].notna().all() and v12[TC].notna().all() and len(v13)==200 and len(v12)==200
scr=v13['Seen in rule-design screening'].astype(str).str.lower().eq('yes'); w342=v12.Review_ID.isin(INS); assert w342.sum()==len(INS)
d13=prep(v13,TC,'WHR (yes/no)'); d13x=prep(v13[~scr],TC,'WHR (yes/no)')
d12=prep(v12,TC,'WHR (yes/no)'); d12x=prep(v12[~w342],TC,'WHR (yes/no)')
res=[]; raw=[]
for rounds,lab,seed in (([d13],f'v13 on {CALLS}: all 200',20261114),([d13x],f'v13 on {CALLS}: drop {int(scr.sum())} rule-design-flagged',20261114),
                        ([d12],f'v12 W201-W400 on {CALLS}: all 200',20261102),([d12x],f'v12 W201-W400 on {CALLS}: drop {INSL}',20261102),
                        ([d12,d13],f'pooled 400 on {CALLS}: all',20261114),([d12x,d13],f'pooled on {CALLS}: drop {INSL}',20261114),
                        ([d12x,d13x],f'pooled on {CALLS}: drop {INSL} + {int(scr.sum())} v13 flagged',20261114)):
    O,r=score(rounds,lab,seed,a.reps); res.append(O); raw.append(r)
O=pd.concat(res); T=show(O)
print('\nPercentages except kappa; 95% CIs: stratified bootstrap,',a.reps,'reps. Test =',CALLS,'WHR call; reference = reviewer.')
if a.out:
    O.to_csv(a.out,index=False); pd.DataFrame(raw).to_csv(os.path.splitext(a.out)[0]+'_raw_counts.csv',index=False)
