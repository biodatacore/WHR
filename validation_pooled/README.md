# Pooled two-round validation of the v11e total-WHR rules

The current total-WHR rules (pipeline v11e = v11c plus DDX3X syndrome) are scored against the reviewer's answers in both independent validation rounds, separately and pooled (400 project-years, no project in both rounds). CV-WHR is not rescored here: the CV pipeline is unchanged from v11c, and its validation is in `validation_v12/`.

## Headline (pooled 400, all items)

| | Sensitivity, % | Specificity, % | PPV, % | Kappa |
|---|---|---|---|---|
| Unweighted | 95.0 | 84.2 | 79.9 | 0.77 |
| Weighted to the portfolio (project-years) | 78.3 (95% CI 63.8-94.1) | 98.3 | 82.6 | 0.78 |

**Unweighted vs weighted.** Unweighted figures count each reviewed grant once, so they describe accuracy on the sample as drawn, which deliberately over-samples grants the pipeline calls WHR and borderline grants. Weighted figures give each grant the number of portfolio project-years it stands for (N_h/n_h), so they estimate accuracy across the whole NIH portfolio, where most grants are clearly not WHR. A single missed grant drawn from the large "not WHR" strata stands for thousands of project-years, which is why weighted sensitivity is lower and less precise, while weighted specificity is high.

## Method

**Samples.** Two masked validation rounds ([`../validation_v12/`](../validation_v12/) and [`../validation_v13/`](../validation_v13/)) were drawn independently from the NIH portfolio of FY2013–2025 project-years with text:
- **Round 1 (v12, W201–W400):** 200 project-years. The strata were the round-1 pipeline label (WHR yes/no) × fiscal-year band (4 strata).
- **Round 2 (v13, V001–V200):** 200 project-years. There were 13 mutually exclusive strata, defined by the round-2 pipeline labels and by mentions of the conditions under review.

Each round used simple random sampling within strata, one project-year per project. Round 2 excluded every project reviewed in round 1 or earlier, so the two samples share no project. In both rounds the reviewer's call is the reference standard, and the current pipeline call (v11e) is the test for every item. Strata were defined on earlier pipeline versions, but the design weights depend only on how items were sampled, not on the test being scored, so each round stays a valid probability sample for any test.

**Per-round estimator.** Each round keeps its own design weight: w_i = N_h / n_h for item i in stratum h, where N_h is the stratum's portfolio size and n_h the number of items sampled from it. The dollar-weighted analysis uses w_i × USD_i. For round r, the weighted 2×2 cell totals (TP, FP, FN, TN) estimate that round's portfolio totals, T̂_r.

**Pooled estimator.** Both rounds estimate the same population quantities, so the pooled estimate averages the two rounds' estimated population cell distributions:

  T̂_pool = ½ · (N*/N̂_1) · T̂_1 + ½ · (N*/N̂_2) · T̂_2,

where N̂_r is the sum of round r's weights (its portfolio total) and N* is a common portfolio total.

This is the same as treating the 400 items as one combined stratified sample in which each round's stratum weights are multiplied by ½ · N*/N̂_r. The pooled weights then sum to the portfolio total N*, and each round carries half of it.

The two frames differ only slightly: round 1 N̂ = 804,561 project-years and round 2 N̂ = 794,989, because round 2 removed previously reviewed projects. Rescaling to the same N* puts the two rounds on one scale. For the dollar weights, each round's weights are rescaled so that its estimated dollar total is the same.

Sensitivity, specificity, PPV, NPV, observed agreement and Cohen's κ are then computed from the pooled cell totals. Because all of these are ratios of cell totals, they do not depend on the value chosen for N*. Equal round weights (½, ½) were used because the two rounds have the same size (n = 200 each).

The unweighted pooled analysis is the raw 2×2 table of the 400 items.

**Variance.** 95% CIs come from a stratified bootstrap with 2,000 replicates, using the percentile method. In each replicate, items are resampled with replacement within every stratum of each round, independently across rounds, and the pooled estimator is recomputed. Round weights are re-normalised within each replicate.

**Exclusions.** When items are excluded (for example, items that informed a rule), the weights in their stratum are recomputed as N_h / (remaining n_h). Item W342 (round 1) informed the DDX3X-syndrome rule, so it is in-sample for that rule. Results are therefore also reported with W342 excluded, and with W342 plus the 8 round-2 items whose projects were examined while the round-2 rules were designed.

**Single-round results.** These follow the same per-round method. With the original test calls, the same code reproduces the round-1 scores in `validation_v12/` (v11c calls) and the round-2 scores in `validation_v13/` (candidate-rule calls) exactly.

## All results (estimate, 95% CI; percentages except kappa)

Test = v11e WHR call; reference = reviewer. Raw 2x2 counts are in `results/pooled_validation_scores_raw_counts.csv`.

| Analysis | Weighting | Sensitivity | Specificity | PPV | NPV | Kappa |
|---|---|---|---|---|---|---|
| v13 on v11e: all 200 | unweighted | 94.1 (88.6-98.6) | 81.8 (76.8-86.7) | 72.7 (63.6-80.7) | 96.4 (92.9-99.1) | 0.71 (0.60-0.79) |
| v13 on v11e: all 200 | weighted (project-years) | 95.3 (86.6-100.0) | 98.0 (97.0-98.9) | 77.1 (65.0-87.2) | 99.7 (99.0-100.0) | 0.84 (0.75-0.92) |
| v13 on v11e: all 200 | weighted (dollars) | 98.7 (95.5-100.0) | 97.9 (95.2-99.1) | 70.1 (52.7-84.9) | 99.9 (99.7-100.0) | 0.81 (0.67-0.91) |
| v13 on v11e: drop 8 rule-design-flagged | unweighted | 98.4 (94.9-100.0) | 81.4 (76.5-86.8) | 72.1 (62.8-81.4) | 99.1 (97.2-100.0) | 0.73 (0.63-0.82) |
| v13 on v11e: drop 8 rule-design-flagged | weighted (project-years) | 95.4 (86.4-100.0) | 98.0 (97.1-98.9) | 77.1 (66.5-87.2) | 99.7 (99.0-100.0) | 0.84 (0.75-0.92) |
| v13 on v11e: drop 8 rule-design-flagged | weighted (dollars) | 98.8 (95.5-100.0) | 97.9 (95.4-99.1) | 70.1 (52.2-85.6) | 99.9 (99.7-100.0) | 0.81 (0.67-0.91) |
| v12 W201-W400 on v11e: all 200 | unweighted | 95.6 (91.3-98.9) | 87.2 (81.8-93.1) | 86.1 (79.2-93.1) | 96.0 (91.8-99.0) | 0.82 (0.74-0.90) |
| v12 W201-W400 on v11e: all 200 | weighted (project-years) | 68.7 (50.4-91.1) | 98.7 (98.0-99.3) | 87.4 (80.0-93.7) | 96.0 (91.9-99.0) | 0.74 (0.59-0.90) |
| v12 W201-W400 on v11e: all 200 | weighted (dollars) | 76.2 (54.7-98.2) | 98.3 (95.7-99.7) | 82.3 (64.0-96.2) | 97.6 (93.8-99.9) | 0.77 (0.59-0.92) |
| v12 W201-W400 on v11e: drop W342 | unweighted | 95.6 (91.1-98.9) | 87.2 (81.9-92.4) | 86.0 (79.0-92.0) | 96.0 (91.9-99.0) | 0.82 (0.74-0.89) |
| v12 W201-W400 on v11e: drop W342 | weighted (project-years) | 65.8 (47.7-89.0) | 98.7 (98.1-99.3) | 86.0 (79.0-92.0) | 96.0 (91.8-99.0) | 0.72 (0.57-0.88) |
| v12 W201-W400 on v11e: drop W342 | weighted (dollars) | 72.8 (52.0-98.0) | 98.3 (95.7-99.7) | 79.8 (59.7-94.9) | 97.6 (93.6-99.9) | 0.74 (0.56-0.91) |
| pooled 400 on v11e: all | unweighted | 95.0 (91.7-98.1) | 84.2 (80.6-87.9) | 79.9 (74.3-85.3) | 96.2 (93.4-98.6) | 0.77 (0.71-0.83) |
| pooled 400 on v11e: all | weighted (project-years) | 78.3 (63.8-94.1) | 98.3 (97.8-98.9) | 82.6 (76.0-88.5) | 97.8 (95.6-99.5) | 0.78 (0.68-0.88) |
| pooled 400 on v11e: all | weighted (dollars) | 83.7 (68.4-98.6) | 98.1 (96.3-99.1) | 77.0 (62.6-88.8) | 98.8 (97.0-99.9) | 0.79 (0.66-0.89) |
| pooled on v11e: drop W342 | unweighted | 94.9 (91.5-98.1) | 84.2 (80.8-87.6) | 79.8 (74.5-84.6) | 96.2 (93.4-98.6) | 0.77 (0.71-0.82) |
| pooled on v11e: drop W342 | weighted (project-years) | 77.0 (62.6-93.6) | 98.3 (97.8-98.9) | 81.6 (75.3-87.5) | 97.8 (95.8-99.5) | 0.77 (0.67-0.87) |
| pooled on v11e: drop W342 | weighted (dollars) | 82.2 (65.1-98.4) | 98.1 (96.4-99.2) | 75.3 (61.5-87.7) | 98.8 (96.9-99.9) | 0.77 (0.64-0.88) |
| pooled on v11e: drop W342 + 8 v13 flagged | unweighted | 96.7 (93.7-99.3) | 84.0 (80.5-87.8) | 79.6 (74.2-84.9) | 97.6 (95.1-99.5) | 0.78 (0.72-0.83) |
| pooled on v11e: drop W342 + 8 v13 flagged | weighted (project-years) | 77.0 (62.4-93.6) | 98.3 (97.8-98.9) | 81.6 (75.3-87.7) | 97.8 (95.6-99.5) | 0.77 (0.67-0.87) |
| pooled on v11e: drop W342 + 8 v13 flagged | weighted (dollars) | 82.2 (65.3-98.3) | 98.1 (96.4-99.1) | 75.3 (62.2-87.4) | 98.8 (96.9-99.9) | 0.77 (0.65-0.88) |

## Files
| File | Content |
|---|---|
| `results/v11e_calls.csv` | the v11e WHR call for each reviewed project-year of both rounds (round, review ID, public NIH project number, FY) |
| `results/pooled_validation_scores.csv` | every statistic, weighting and CI above |
| `results/pooled_validation_scores_raw_counts.csv` | unweighted TP, FP, FN, TN per analysis |
| `code/score_v11e_validation.py` | scoring; reads the item files of `validation_v12/` and `validation_v13/` and reproduces `results/` exactly |
| `code/extract_v11e_calls.R` | rebuilds `results/v11e_calls.csv` from a total-WHR pipeline run on `data/shipped/` and checks that it matches |

```sh
cd validation_pooled/code
python3 score_v11e_validation.py --out ../results/pooled_validation_scores.csv
# optional, after (cd nih-womens-health-funding-topics && Rscript R/run_all.R):
Rscript extract_v11e_calls.R ../../nih-womens-health-funding-topics/data/work
```
