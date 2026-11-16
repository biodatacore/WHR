# v13 validation round (candidate condition rules)

A second, independent stratified random sample of 200 NIH project-years (`V001`-`V200`) was reviewed by hand, masked to the pipeline's calls, and scored for total WHR, CV and CV-WHR. The round was drawn to test candidate rules ("v11d": v11c plus knee osteoarthritis and DDX3X syndrome as Tier A conditions). Knee osteoarthritis was not adopted (the reviewer accepted 2 of the 30 sampled grants it added); DDX3X syndrome was adopted as switch E (pipeline v11e). The current v11e calls for this round, and the round pooled with `validation_v12/`, are scored in [`../validation_pooled/`](../validation_pooled/).

## Design
* Frame: every candidate-rule project-year FY2013-2025 with a verbatim NIH abstract of at least 100 characters (804,565). Every project in any earlier review round, validation set or fresh set was removed, matched on IC + serial number so that R01/R56/R00 versions of the same project are also caught (`prior_core_all.txt`, 1,598 core numbers). This leaves 794,989 project-years. No project is shared with `validation_v12/`.
* Strata (mutually exclusive, assigned in priority order; `strata.csv`): A1/A2 grants newly added by the candidate rules (knee osteoarthritis; DDX3X syndrome); B1/B2 not WHR but mentioning DDX3X or knee osteoarthritis; C CV-WHR yes; D/E CV yes and CV-WHR no, with or without a women or sex-difference signal; F WHR yes and CV no; G/H neither, with or without a signal. C, F and H are split by fiscal-year band (FY2013-2018, FY2019-2025) as in v12.
* Sampling: simple random sampling of project-years within strata, seed 20261114, one project-year per project. Weight = N_h/n_h (portfolio project-years); the dollar weight is weight x project USD.
* Reviewer workbook: the same instructions and category list as v12 (`reviewer_instructions.txt`), rows in random order, with review ID, project number, title and verbatim abstract only. No pipeline calls, strata or weights were shown.
* Rule-design flag: 8 rows (`Seen in rule-design screening` = yes) are projects that were looked at by hand while the candidate rules were designed or checked (`design_screened_core.txt`). The scorer reports a sensitivity analysis without them.
* Reference standard: the reviewer's answer. 95% CIs: stratified bootstrap (2,000 replicates, resampling within strata), percentile method.

## Results for the candidate rules (unweighted / weighted to the portfolio, project-years)

| | Sensitivity, % | Specificity, % | PPV, % | Kappa |
|---|---|---|---|---|
| Overall WHR | 97.1 / 95.4 | 60.6 / 98.0 | 55.9 / 76.7 | 0.49 / 0.84 |

The low unweighted specificity comes from the knee osteoarthritis stratum (28 of 30 added grants rejected), which is why that condition was not adopted. Every statistic, weighting and CI (including CV-WHR, CV and the rule-design sensitivity analysis) is in `results/v13_validation_scores.csv`. For the adopted v11e rules see [`../validation_pooled/`](../validation_pooled/).

## Files
| File | Content |
|---|---|
| `results/v13_validation_items.csv` | one row per reviewed project-year: review ID, public NIH project number, core project, FY, administering IC, USD, stratum, N_h, n_h, weight, candidate-rule calls (WHR, CV, CV-WHR), the v11c WHR call, the rule-design flag, and the reviewer's calls and WHR category. No titles, abstracts, reviewer comments, reviewer identities, investigator or organization names. |
| `results/v13_validation_scores.csv` | sensitivity, specificity, PPV, NPV, agreement, kappa and prevalence for the candidate rules, unweighted, count-weighted and dollar-weighted, with bootstrap CIs |
| `strata.csv` | sampling strata (N_h, n_h, weight, stratum dollars, sampling fraction) |
| `reviewer_instructions.txt` | the rules sheet given to the reviewer (identical to v12) |
| `prior_core_all.txt` | core projects excluded because they were in an earlier review set |
| `design_screened_core.txt` | core projects looked at while the candidate rules were designed |
| `code/score_v13_validation.py` | scoring; reproduces `results/v13_validation_scores.csv` exactly |
| `code/build_samples.py`, `code/frame.R` | provenance: how the frame, sample and reviewer workbooks were built from a full raw run (needs intermediate files that are not shipped) |

Rescore from the shipped files:

```sh
cd validation_v13/code
python3 score_v13_validation.py --items ../results/v13_validation_items.csv --out v13_scores.csv            # candidate rules
python3 score_v13_validation.py --items ../results/v13_validation_items.csv --test v11c --out v13_v11c.csv  # v11c WHR call
```
