# Female-predominant conditions (pipeline v11)

One count column per condition in the WHR feature tables (`fp_<name>`, title flag `t_fp_<name>`; patterns in `R/v11.R`). The Tier column is the counting rule with the default switches on. In `V11_FP` the code field `tier` is a different key: `"A"` selects the Tier A rule and `"B"` selects the focus-gated rule. Tier B is switches D1 and D2, not `tier = "B"`.

**Tier A** (switch A; further conditions added by switch B; DDX3X syndrome by switch E in the total-WHR pipeline). A title hit counts on its own, including the title acronyms MS, SLE, IBS, ME/CFS and POTS. At least 2 mentions count only when the grant is women-focused (women in the title, at least 3 mentions of women, or substantive sex-differences research). The code rule is `centralA`. Men-only studies (`menonly`: a men-only phrase such as "older men", "men only", MrOS or the Testosterone Trials, and no women terms) never qualify through this rule.

**Tier B** (switches D1 and D2). Five conditions count at a single mention in the title or abstract, with no women-focus requirement. Men-only studies are excluded (when switch A is on, that gate applies to this rule as well; D5 drops men-only studies from WHR). D1: pulmonary arterial hypertension (the acronym PAH only with pulmonary-hypertension context and no aromatic-hydrocarbon context), irritable bowel syndrome (acronym IBS), and binge-eating disorder. D2: INOCA, MINOCA, and coronary microvascular dysfunction (column `cmd`, any "coronary microvascular ..." phrase; CV-WHR when the grant is CV). These rows are stored as `tier = "A"`; D1 and D2 add the one-mention count (`fpD`) on top of the Tier A rule.

**Focus-gated** (switch B; code field `tier = "B"`, combined in `fpB`). HFpEF and intimate partner violence only. They count when the condition is central (in the title or at least 2 mentions) and the grant is women-focused or has substantive sex-differences research (`central & focus`). A title hit alone does not count, and one abstract mention is not enough.

Depression, anxiety, PTSD and Alzheimer's disease keep the women-focus rule of earlier versions. Not added as stand-alone terms: generic "autoimmune", knee osteoarthritis, long COVID, hypermobile Ehlers-Danlos syndrome, borderline personality disorder. Ratios are approximate literature values from public sources; check them before citing.

v11e (switch E, total WHR only): DDX3X syndrome is a Tier A condition. Only syndrome, intellectual-disability or neurodevelopmental contexts count ("DDX3X syndrome", "DDX3X-related ...", or DDX3X within 80 characters of intellectual disability, neurodevelopmental disorder, developmental delay or autism); plain DDX3X gene or protein mentions do not.

| Column | Condition | Tier | Female:male | Source | Added |
|---|---|---|---|---|---|
| `fp_lupus` | Systemic lupus erythematosus | A | ~9:1 | https://www.niams.nih.gov/health-topics/lupus | v10 list |
| `fp_sjogren` | Sjogren disease | A | ~9:1 | https://www.niams.nih.gov/health-topics/sjogrens-disease | v10 list |
| `fp_ra` | Rheumatoid arthritis | A | 2-3:1 | https://www.cdc.gov/arthritis/rheumatoid-arthritis/ ; https://www.ncbi.nlm.nih.gov/books/NBK612404/ | v10 list |
| `fp_ms` | Multiple sclerosis | A | ~3:1 | https://www.ninds.nih.gov/health-information/disorders/multiple-sclerosis | v10 list |
| `fp_ssc` | Systemic sclerosis/scleroderma | A | ~4:1 | https://www.niams.nih.gov/health-topics/scleroderma | v10 list |
| `fp_aithyroid` | Hashimoto thyroiditis / hypothyroidism | A | ~5-8:1 | https://www.niddk.nih.gov/health-information/endocrine-diseases/hashimotos-disease | v10 list |
| `fp_aps` | Antiphospholipid syndrome | A | ~3.5-5:1 (primary) | https://www.nhlbi.nih.gov/health/antiphospholipid-syndrome | v10 list |
| `fp_pbc` | Primary biliary cholangitis | A | ~9:1 | https://www.niddk.nih.gov/health-information/liver-disease/primary-biliary-cholangitis | v10 list |
| `fp_osteopor` | Osteoporosis | A | ~4:1 age 50+ (19.6% vs 4.4%) | https://www.cdc.gov/nchs/products/databriefs/db405.htm | v10 list |
| `fp_migraine` | Migraine | A | ~3:1 | https://www.ninds.nih.gov/health-information/disorders/migraine | v10 list |
| `fp_fibro` | Fibromyalgia | A | ~2:1 population (higher in clinics) | https://www.cdc.gov/arthritis/fibromyalgia/ | v10 list |
| `fp_cfs` | ME/CFS | A | ~3:1 | https://www.cdc.gov/me-cfs/ ; https://www.ncbi.nlm.nih.gov/books/NBK612404/ | v10 list |
| `fp_tmd` | Temporomandibular disorders | A | ~2:1 or more | https://www.nidcr.nih.gov/health-info/tmd | v10 list |
| `fp_ic` | Interstitial cystitis/bladder pain | A | ~2-5:1 | https://www.niddk.nih.gov/health-information/urologic-diseases/interstitial-cystitis-painful-bladder-syndrome | v10 list |
| `fp_pelvicpain` | Vulvodynia, chronic pelvic pain | A | female-specific / mostly female | https://www.ncbi.nlm.nih.gov/books/NBK612404/ | v10 list |
| `fp_uro` | Urinary incontinence | A | ~2:1 | https://www.niddk.nih.gov/health-information/urologic-diseases/bladder-control-problems | v10 list |
| `fp_uti` | Urinary tract infection | A | ~30:1 adults | https://www.niddk.nih.gov/health-information/urologic-diseases/bladder-infection-uti-in-adults | v10 list |
| `fp_ed` | Anorexia nervosa / bulimia | A | ~3:1 | https://www.nimh.nih.gov/health/statistics/eating-disorders | v10 list |
| `fp_lam` | Lymphangioleiomyomatosis | A | almost exclusively women | https://www.nhlbi.nih.gov/health/lam | v10 list |
| `fp_ibs` | Irritable bowel syndrome | B (D1) | ~1.5-2:1 | https://www.niddk.nih.gov/health-information/digestive-diseases/irritable-bowel-syndrome | v10 list |
| `fp_binge` | Binge-eating disorder | B (D1) | ~1.7:1 (3.5% vs 2.0% lifetime) | https://www.nimh.nih.gov/health/statistics/eating-disorders | v10 list |
| `fp_scad` | Spontaneous coronary artery dissection | A | ~90% women | https://doi.org/10.1161/CIR.0000000000000564 | v11 |
| `fp_takotsubo` | Takotsubo cardiomyopathy | A | ~90% women (mostly postmenopausal) | https://doi.org/10.1161/CIR.0000000000000564 | v11 |
| `fp_pah` | Pulmonary arterial hypertension | B (D1) | ~4:1 (registry ~80% women) | https://www.nhlbi.nih.gov/health/pulmonary-hypertension | v11 |
| `fp_pots` | POTS | A | ~4-5:1 | https://www.ninds.nih.gov/health-information/disorders/postural-tachycardia-syndrome-pots | v11 |
| `fp_aih` | Autoimmune hepatitis | A | ~3.5:1 (70-80% women) | https://www.niddk.nih.gov/health-information/liver-disease/autoimmune-hepatitis | v11 |
| `fp_thyroidfx` | Graves disease / hyperthyroidism | A | ~5-10:1 | https://www.niddk.nih.gov/health-information/endocrine-diseases/graves-disease | v11 |
| `fp_thyca` | Thyroid cancer | A | ~3:1 incidence | https://seer.cancer.gov/statfacts/html/thyro.html | v11 |
| `fp_gall` | Gallstones | A | ~2:1 | https://www.niddk.nih.gov/health-information/digestive-diseases/gallstones | v11 |
| `fp_mcolitis` | Microscopic colitis | A | more common in women (~2-3:1) | https://www.niddk.nih.gov/health-information/digestive-diseases/microscopic-colitis | v11 |
| `fp_iih` | Idiopathic intracranial hypertension | A | ~90% women of childbearing age | https://www.nei.nih.gov/learn-about-eye-health/eye-conditions-and-diseases/idiopathic-intracranial-hypertension | v11 |
| `fp_crps` | Complex regional pain syndrome | A | ~3-4:1 | https://www.ninds.nih.gov/health-information/disorders/complex-regional-pain-syndrome | v11 |
| `fp_raynaud` | Raynaud phenomenon (primary) | A | more common in women (~2-4:1) | https://www.nhlbi.nih.gov/health/raynauds | v11 |
| `fp_gcapmr` | Giant cell arteritis / PMR | A | ~2-3:1 | https://www.niams.nih.gov/health-topics/polymyalgia-rheumatica-giant-cell-arteritis | v11 |
| `fp_lichen` | Lichen sclerosus | A | ~6-10:1 | https://www.niams.nih.gov/health-topics/lichen-sclerosus | v11 |
| `fp_pop` | Pelvic floor disorders / pelvic organ prolapse | A | prolapse female-specific; ~25% of women | https://www.nichd.nih.gov/health/topics/pelvicfloor | v11 |
| `fp_inoca` | INOCA / coronary microvascular dysfunction | B (D2) | majority women in angina-no-obstruction cohorts; worse outcomes | https://doi.org/10.1161/CIR.0000000000000564 | v11 |
| `fp_minoca` | MINOCA | B (D2) | ~40-50% women (vs ~25% of MI) | https://doi.org/10.1161/CIR.0000000000000670 | v11 |
| `fp_ddx3x` | DDX3X syndrome (DDX3X-related neurodevelopmental disorder) | A | occurs almost exclusively in females (de novo X-linked variants) | https://www.ncbi.nlm.nih.gov/books/NBK561282/ | v11e |
| `fp_hfpef` | HFpEF | Focus-gated | ~55-65% women | https://www.nhlbi.nih.gov/health/heart-failure | v11 |
| `fp_ipv` | Intimate partner violence (severe) | Focus-gated | severe IPV ~1 in 4 women vs 1 in 10 men; profound | https://www.cdc.gov/intimate-partner-violence/about/ | v11 |
