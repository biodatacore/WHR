# CHANGE_LOG — WHR pipeline v11e (2026-11-14; women's health research overall)

No new raw data (FY2026 is still the RePORTER freeze of 2026-10-31). Only `nih-womens-health-funding-topics/` changes; the women's cardiovascular pipeline, its shipped data and its expected values stay at v11c.

## Rule
* **v11e (switch E).** DDX3X syndrome (DDX3X-related neurodevelopmental disorder, which occurs almost exclusively in females) is added as a Tier A female-predominant condition under the same rule as the other Tier A conditions (a title hit, or at least 2 mentions in a women-focused grant; men-only studies never qualify). Only syndrome, intellectual-disability or neurodevelopmental contexts count; plain DDX3X gene or protein mentions do not. It joins the "Other female-predominant" subtopic. `WHR_V11_RULES=A,B,C,D` reproduces v11c. Details: `nih-womens-health-funding-topics/CHANGE_LOG_v11.md` and `docs/female_predominant_conditions.md`.

## Results

| | v11c | v11e |
|---|---|---|
| Total WHR, FY2013-15 | 9.02% | 9.02% |
| Total WHR, FY2023-25 | 8.93% | 8.93% |
| Total WHR excl. 7 key award groups, FY2023-25 | 8.59% | 8.60% |
| WHR project-years, FY2013-2026 | 74,124 | 74,141 |

17 project-years (3 core projects, FY2019-2025, $6.29 million) are added and none removed. `data/shipped/` in `nih-womens-health-funding-topics/` adds the columns `fp_ddx3x`, `t_fp_ddx3x` and the text of the added project-years. `tests/expected_values.csv` holds the v11e values; the v11c values are kept in `tests/expected_values_v11c.csv`.

## Validation
* **v13 round** (`validation_v13/`): a second independent masked sample of 200 project-years (no project shared with any earlier round), drawn to test candidate condition rules. Of the candidates, only DDX3X syndrome was adopted.
* **Pooled validation** (`validation_pooled/`): the v12 and v13 rounds scored on the v11e calls and pooled (each round keeps its own stratum weights and carries half the portfolio weight). Overall WHR, unweighted / weighted: sensitivity 95.0% / 78.3%, specificity 84.2% / 98.3%, PPV 79.9% / 82.6%, κ 0.77 / 0.78. Item W342 (v12) informed the DDX3X rule, and 8 v13 items were seen while candidate rules were designed; results without them are reported there.

## Verification

From a fresh clone with `data/shipped/` only: total WHR 84/84 (v11e values), women's CV 265/265 and `mortality_u55/check_u55.R` 32/32 pass; `WHR_V11_RULES=A,B,C,D WHR_EXPECTED=tests/expected_values_v11c.csv` reproduces the v11c total-WHR values 84/84.

# CHANGE_LOG — WHR pipelines v11 to v11c (2026-11-01)

No new raw data: FY2013-2025 are unchanged and FY2026 is still the RePORTER freeze of 2026-10-31. `data/shipped/` was rebuilt as the v11c cache because the new rules need new keyword-count columns. Every v10 rule is kept; the v11 rules sit behind `WHR_V11_RULES` (`all` by default; `none` reproduces v10 exactly; `A,B,C` reproduces v11 without the v11b/v11c topic decisions). Full rule text and file-by-file changes are in each folder's `CHANGE_LOG_v11.md` and `docs/female_predominant_conditions.md`.

## Rules

* **v11 (A, B, Cw, Ct, Cv).** Tiered female-predominant criterion: a Tier A condition (switch A) counts with a title hit, or with at least 2 mentions of the same condition plus a women focus (women in the title, at least 3 women mentions, or a sex-differences flag); men-only studies never qualify this way. New conditions (including INOCA/coronary microvascular dysfunction, MINOCA, IBS and binge-eating disorder) and focus-gated conditions (HFpEF, intimate partner violence; code `tier = "B"`, not Tier B). Precision fixes for offspring-only pregnancy studies, preclinical tool contexts, centre/training/network grants, profound topic thresholds, and background-only or isolated CV mentions (blood-brain-barrier injury and white-matter lesions alone are not CV).
* **v11b (D1-D6).** Tier B is D1 and D2. D1 PAH (with pulmonary-hypertension context), IBS and binge-eating disorder count at one mention, with no women-focus requirement. D2 INOCA, MINOCA and coronary microvascular dysfunction count the same way (CV-WHR when the grant is CV). D3 fetal- or offspring-dominant grants are not WHR. D4 explicit sex-difference aims set the sex-differences flag ("sex as a biological variable" boilerplate does not). D5 men-only studies are never WHR. D6 women-only cohorts (WHI, Nurses' Health Study, SWAN, Women's Health Study, Sister Study, SOF, Black Women's Health Study, WHIMS, women-only enrollment) are always WHR.
* **v11c (D3 softened).** A grant the D3 rule would drop is kept as WHR when it has at least 2 maternal-fetal protection terms (new column `mfprot`: preeclampsia/HDP, maternal-fetal medicine or network, MFMU, pregnancy complications, obstetric disease, pregnant women, ...) and those terms plus IUGR terms (`iugr`) outnumber birthweight/fetal-growth terms (`bw`). Grants with purely fetal or offspring outcomes are still excluded.

## Results (pooled dollar-weighted shares)

| | v10 | v11 | v11b | v11c |
|---|---|---|---|---|
| Total WHR, FY2013-15 | 9.38% | 8.74% | 8.97% | 9.02% |
| Total WHR, FY2023-25 | 8.98% | 8.65% | 8.85% | 8.93% |
| Total WHR trend FY2013-26, pp/yr (95% CI) | -0.006 (-0.079 to 0.067) | +0.022 (-0.047 to 0.092) | +0.015 (-0.053 to 0.083) | +0.017 (-0.049 to 0.083) |
| Total WHR excl. OT2HL158287, FY2023-25 | 8.81% | 8.48% | 8.68% | 8.76% |
| Women's CV share of CV, FY2013-15 | 6.19% | 5.50% | 7.70% | 7.80% |
| Women's CV share of CV, FY2023-25 | 10.26% | 10.77% | 12.83% | 12.92% |
| WHR project-years | 76,374 | 72,953 | 73,314 | 74,124 |
| Women's CV project-years | 6,338 | – | – | 7,712 |

## Added after v11c

* **Mortality, women aged <55** (`nih-womens-cv-funding/mortality_u55/`): CDC WONDER queries (request and response XML), parsing, trend script, outputs and an offline check (`tests/expected_values_u55.csv`, 32 values). Figure 1B now shows women aged <55 (`R/06b_figure1_mortality.R` reads `inst/extdata/cdc_wonder_women_u55_mortality_2013_2024.csv`).
* **Figures.** CV Figure 2 panels are labelled A-L and spell out "women's cardiovascular"; type sizes and line weights were increased for legibility. Total WHR figure code updated to the colour/hatching style of the reports. Figures generated from `data/shipped/` are byte-identical to those in the reports.
* **v12 validation** (`validation_v12/`): two new out-of-sample stratified samples of 200 project-years each, scored unweighted and weighted to the portfolio (see that README).

## Verification

From a fresh clone with `data/shipped/` only (`Rscript R/run_all.R`): total WHR 84/84 and women's CV 265/265 expected values pass; `Rscript mortality_u55/check_u55.R` passes 32/32.

# CHANGE_LOG — WHR pipelines v10 (data freeze 2026-10-31)

Both pipelines (`nih-womens-cv-funding` and `nih-womens-health-funding-topics`) now use the v10 rules by default. Set `WHR_V10_RULES=none` to recover the previous classification logic. The switches live in `R/v10.R`.

`data/shipped/` is the v10 cache for that freeze: 869,672 project-years in the universe, text for 76,374 WHR project-years (and, in the cardiovascular pipeline, every broad-CV project-year as well). `tests/expected_values.csv` stores the v10 numbers. The default rules reproduce them from `data/shipped/` with no raw files. `WHR_V10_RULES=none` may miss some topic text.

## Data refresh

* FY2026 was re-fetched from the RePORTER API v2 on 2026-10-31. FY2026 now has 69,809 records ($37.65 billion total cost), up from 69,556 ($36.92 billion) on 2026-10-20. FY2026 is still incomplete and still contains no intramural projects. The derived `data/shipped/` cache from that freeze is in the repository. The raw API responses are not.
* The 47 FY2020/FY2024 intramural project-years that lack text were re-queried on 2026-10-31. None has an abstract yet.
* FY2013–2025 inputs are unchanged.

## Code

| File | Change |
|---|---|
| `R/v10.R` (new) | Every v10 rule sits behind a switch (`WHR_V10_RULES`: `imp0`, `topics`, `a`–`f`, `excl`; `all` by default, `none` = previous logic) and the new term lists. |
| `R/00_setup.R` | Sources `R/v10.R`. Paths stay in `config.R` (`WHR_RAW_DIR`, `WHR_WORK_DIR`, `WHR_OUT_DIR`). |
| `R/utils.R` | `keyword_classify()` keeps the previous if/else chain in `.kw_logic()` and also returns variants without pregnancy terms and without the blanket centre/training downgrade. |
| `R/03_classify.R` | `features`, `assign_tiers` and `yearly` are the v10 versions. The observed intramural rate is saved beside the main (0%) rate. The CV pipeline also replaces `cv_tiers` and keeps audit flags. A cached feature table that lacks the v10 columns stops with an explicit error. |
| `R/05_topics.R` | WHR: autoimmune disease moves to profound and osteoporosis to predominant. Exclusion sensitivities remove the award dollars from the NIH denominator as well. CV: OT2HL158287 leaves the CV denominator, and an all-seven-group exclusion is added. |
| `R/06_figures.R` | WHR Figure 2 panel C shows autoimmune disease in place of osteoporosis. CV Figure 2 uses the award-excluded denominator for the dashed series. Label spacing and type size were adjusted for legibility only. |

## Rules

1. **Imputation at 0%.** The 47 intramural project-years still without text (FY2020 n=24, FY2024 n=23; mostly ZIF facility and administrative awards) are imputed at 0% WHR. A WHR call is not possible without text. The observed-rate method (6.53% under the previous rules; 7.29%, +$89.5 million, when re-estimated under the v10 rules) is kept as the `_imp` sensitivity columns.
2. **Topic mapping.** Autoimmune disease moves to *profound* (NASEM Table 7-1 places autoimmune disorders among conditions that differentially or disproportionately affect women, through disability and early mortality). Osteoporosis moves to *predominant* (NASEM Chapter 3 lists it among conditions that predominantly affect women). The scheme is described as adapted from NASEM only where it still differs: the 2×3 DALY matrix is collapsed to two categories; thyroid disease, chronic pain and urinary conditions are placed as predominant; diabetes/obesity is added as profound; there is a cross-cutting group. Fractional allocation is independent at the category level and at the subtopic level (two separate equal splits of the full project-year cost), so the two levels are not additive.
3. **Classification.**
   * Pregnancy and maternal-fetal studies count only with maternal-outcome evidence (at least two maternal-outcome terms, or one in the title). Otherwise the call falls back to the version without pregnancy terms.
   * Centre, training and network grants are not blanket-downgraded when the project shows women's or maternal outcome evidence. The CV code never had a blanket centre exclusion.
   * Blood-disorder grants and tumour-vessel or tumour-endothelium grants are not CV, unless a blood-disorder grant's title names cardiac, pulmonary-hypertension, thrombotic or cerebrovascular disease. Cancer projects whose CV signal is only weak vascular language are not CV.
   * Breast cancer counts as WHR.
   * Any cardiotoxicity counts as CV and overrides the exclusions above.
   * Female-predominant conditions on the NASEM list count as WHR when the condition is central, without a separate women mention. Psoriasis, inflammatory bowel disease, celiac disease and type 1 diabetes are not on that list.
4. **Exclusions are definitional sensitivities, not spending bounds.** The strict and NASEM-comparable definitions are alternative definitions. They are not lower and upper bounds on dollars. The seven award groups (OT2HL158287, National Children's Study contracts, ECHO, the Women's Health Initiative, NRG Oncology, UM1AI068619, and the NCI pooled contracts N01CO000000 and N01CA000000) are removed from both the numerator and the denominator in the sensitivity. OT2HL158287 stays in every main estimate at full project cost. Funding attribution is at the full project: parent total cost, or the sum of component costs when there is no parent.

## Headline results (previous rules to v10)

* Total WHR share: FY2013–15 8.78% to 9.38%; FY2023–25 8.74% to 8.98%. Slope +0.025 to −0.006 percentage points per year.
* Excluding the seven award groups from numerator and denominator: 9.06% to 8.65% (FY2013–15 to FY2023–25).
* Women's CV share: FY2013–15 5.81% to 6.19%; FY2023–25 10.37% to 10.26%; change +4.55 to +4.07 percentage points.
* OT2HL158287 removed from both the women's-CV numerator and the CV denominator: 8.51% in FY2023–25. The award is 1.75 percentage points and 43% of the gain.
* Profound share of WHR in FY2013–15: 11.4% to 16.6%, mainly because autoimmune disease moved to profound.

The female-predominant rule (conditions count without a separate women mention) is the largest single classification change. The shipped text extract includes those project-years.
