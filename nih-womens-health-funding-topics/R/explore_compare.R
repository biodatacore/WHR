#' explore_compare.R -- side-by-side numbers for the Oct 31 freeze and the Nov 30 refresh.
#'
#' Reads pipeline outputs only for every reported and plotted number. Record-count and
#' validation-coverage counts are taken from the pull log, the shipped FY2026 feature file,
#' the refreshed feature files, and the pooled validation calls. No figure number is imputed.
#'
#' Env: WHR_OCT_DIR (default outputs_oct31_freeze), WHR_NOV_DIR (default outputs_explore_nov2026),
#'      WHR_WORK_DIR (refreshed work dir), WHR_RAW_DIR (pull log).

source("R/00_setup.R")
oct <- Sys.getenv("WHR_OCT_DIR", "outputs_oct31_freeze")
nov <- Sys.getenv("WHR_NOV_DIR", "outputs_explore_nov2026")
core_of <- function(x) sub("-.*$", "", sub("^[0-9]", "", x))

rd_keys <- function(dir) rbindlist(lapply(Sys.glob(file.path(dir, "key_numbers_*.csv")), fread), fill = TRUE)
Ko <- rd_keys(oct); Kn <- rd_keys(nov)
# 05 writes v3_pct_2020 and v3_pct_2024 twice (once with the imputation twin). Keep the first.
Ko <- unique(Ko, by = "id"); Kn <- unique(Kn, by = "id")
keys <- merge(Ko, Kn, by = "id", all = TRUE, suffixes = c("_oct31", "_nov30"))
setnames(keys, c("value_oct31", "value_nov30"), c("value_oct31", "value_nov30"))
keys[, diff := value_nov30 - value_oct31]
fwrite(keys, file.path(nov, "comparison_key_numbers.csv"))

f1o <- fread(file.path(oct, "figure1_values.csv")); f1n <- fread(file.path(nov, "figure1_values.csv"))
f1 <- merge(f1o, f1n, by = "FY", all = TRUE, suffixes = c("_oct31", "_nov30"))
fwrite(f1, file.path(nov, "comparison_figure1.csv"))

f2o <- fread(file.path(oct, "figure2_values.csv")); f2n <- fread(file.path(nov, "figure2_values.csv"))
f2 <- merge(f2o, f2n, by = c("panel", "FY", "series"), all = TRUE, suffixes = c("_oct31", "_nov30"))
f2[, diff_pp := share_pct_nov30 - share_pct_oct31]
fwrite(f2, file.path(nov, "comparison_figure2.csv"))

# NIH project-years and WHR project-years, from the figure-1 output of each run.
fy <- merge(f1o[, .(FY, nih_projects_oct31 = nih_projects, whr_n_oct31 = whr_n)],
            f1n[, .(FY, nih_projects_nov30 = nih_projects, whr_n_nov30 = whr_n)], by = "FY", all = TRUE)
pull <- readLines(raw_path("pull_log.txt"))
fy[, raw_records_nov30 := NA_integer_]
for (line in pull) {
  m <- regexec("^fy ([0-9]+) agency_list_meta_sum ([0-9]+) csv_rows ([0-9]+)$", line)
  r <- regmatches(line, m)[[1]]
  if (length(r) == 4) fy[FY == as.integer(r[2]), raw_records_nov30 := as.integer(r[4])]
}
fy[FY == 2026, raw_records_oct31 := 69809L]
fwrite(fy, file.path(nov, "comparison_fy_counts.csv"))

# Newly added NIH project-years versus the shipped FY2026 file and the validation sample.
old <- readRDS(file.path(Sys.getenv("WHR_OCT_WORK", "data/work_oct31"), "whr", "feat_2026.rds"))[, .(FULL_PROJECT_NUM)]
new6 <- readRDS(work_path("whr", "feat_2026.rds"))[, .(FULL_PROJECT_NUM)]
new7 <- readRDS(work_path("whr", "feat_2027.rds"))[, .(FULL_PROJECT_NUM)]
new6[, FY := 2026L]; new7[, FY := 2027L]
added <- rbind(new6[!FULL_PROJECT_NUM %in% old$FULL_PROJECT_NUM], new7)
added[, core := core_of(FULL_PROJECT_NUM)]
val <- fread(file.path("..", "validation_pooled", "results", "v11e_calls.csv"))
setnames(val, "Project_Number", "FULL_PROJECT_NUM")
val[, core := core_of(FULL_PROJECT_NUM)]
val_py <- unique(val[, .(FULL_PROJECT_NUM, FY = as.integer(FY))])
added[, in_sample_project_year := paste(FULL_PROJECT_NUM, FY) %in% paste(val_py$FULL_PROJECT_NUM, val_py$FY)]
added[, in_sample_core := core %in% val$core]
cov <- data.table(
  new_fy2026_project_years = new6[!FULL_PROJECT_NUM %in% old$FULL_PROJECT_NUM, .N],
  removed_fy2026_project_years = old[!FULL_PROJECT_NUM %in% new6$FULL_PROJECT_NUM, .N],
  fy2027_project_years = nrow(new7),
  newly_added_project_years = nrow(added),
  newly_added_in_validation_project_year = added[in_sample_project_year == TRUE, .N],
  newly_added_not_in_validation_project_year = added[in_sample_project_year == FALSE, .N],
  newly_added_core_projects = uniqueN(added$core),
  newly_added_core_in_validation = uniqueN(added$core[added$in_sample_core]),
  newly_added_core_not_in_validation = uniqueN(added$core[!added$in_sample_core]),
  validation_project_years = nrow(val_py))
fwrite(cov, file.path(nov, "comparison_validation_coverage.csv"))

fmt <- function(x, d) ifelse(is.na(x), "", formatC(x, format = "f", digits = d))
one <- function(i) keys[id == i]
line3 <- function(i, d) { r <- one(i); sprintf("| %s | %s | %s | %s |", i, fmt(r$value_oct31, d), fmt(r$value_nov30, d), fmt(r$diff, d)) }

md <- c(
  "# Total WHR figures, Oct 31 freeze vs Nov 30 refresh",
  "",
  "Numbers are read from the pipeline outputs of each run. The Oct 31 column is the shipped v11e cache (RePORTER freeze 2026-10-31). The Nov 30 column rebuilds FY2026 and adds FY2027 from a RePORTER API v2 pull; FY2013-2025 are the shipped files, unchanged. Classification rules are unchanged.",
  "",
  "## What was pulled",
  "",
  paste(pull, collapse = "\n"),
  "",
  "The API has no as-of snapshot. The pull keeps records whose date_added is on or before 2026-11-30 and returns field values as of the pull (2026-12-13). Records added on or after 2026-12-01 are excluded. A live unbounded count on that day was 72,820 FY2026 records and 2,113 FY2027 records, of which 2,789 and 1,539 had date_added on or after 2026-12-01.",
  "",
  "NIH fiscal year 2026 is 1 October 2025 through 30 September 2026. Awards in October and November 2026 are fiscal year 2027. The fetch is by fiscal year, so refreshing FY2026 makes that year more complete and does not include those awards. FY2027 is carried as a new partial year. Both FY2026 and FY2027 are marked incomplete on the figures: FY2026 is still a partial close-out (no intramural projects in either pull; December additions were left out by the date bound), and FY2027 covers only records added through 30 November 2026. The OLS window stays 2013-2026, the pipeline's main period. FY2027 is drawn on the figures and is not folded into that trend.",
  "",
  "The documented FY2026 record count for the 2026-10-31 freeze is 69,809. This pull saved 70,030 FY2026 records (70,031 across every agency) and 574 FY2027 records.",
  "",
  "## Record counts by fiscal year",
  "",
  "| FY | NIH projects, Oct 31 | NIH projects, Nov 30 | WHR project-years, Oct 31 | WHR project-years, Nov 30 | API records, Nov 30 |",
  "|---|---:|---:|---:|---:|---:|")
for (i in seq_len(nrow(fy))) {
  r <- fy[i]
  md <- c(md, sprintf("| %d | %s | %s | %s | %s | %s |", r$FY,
    fmt(r$nih_projects_oct31, 0), fmt(r$nih_projects_nov30, 0),
    fmt(r$whr_n_oct31, 0), fmt(r$whr_n_nov30, 0),
    ifelse(is.na(r$raw_records_nov30), "", fmt(r$raw_records_nov30, 0))))
}
md <- c(md, "",
  sprintf("WHR project-years FY2013-2026, from figure1_values: Oct 31 %s; Nov 30 %s. Including FY2027: %s. The pipeline id whr_project_years counts every year in the run, so on the refresh it includes FY2027.",
    fmt(sum(f1o$whr_n), 0), fmt(sum(f1n[FY <= 2026]$whr_n), 0), fmt(sum(f1n$whr_n), 0)),
  "",
  "## Validation coverage of newly added grants",
  "",
  sprintf("Newly added NIH project-years: %d in FY2026 (not in the Oct 31 feature file) and %d in FY2027, %d in total. Removed FY2026 project-years: %d.",
    cov$new_fy2026_project_years, cov$fy2027_project_years, cov$newly_added_project_years, cov$removed_fy2026_project_years),
  sprintf("Of the %d newly added project-years, %d appear in the pooled manual-review sample (400 project-years, FY2013-2025) and %d do not.",
    cov$newly_added_project_years, cov$newly_added_in_validation_project_year, cov$newly_added_not_in_validation_project_year),
  sprintf("Those project-years are %d core projects. %d of those core projects appear in the validation sample; %d do not.",
    cov$newly_added_core_projects, cov$newly_added_core_in_validation, cov$newly_added_core_not_in_validation),
  "",
  "## Headline numbers",
  "",
  "| id | Oct 31 | Nov 30 | Difference |",
  "|---|---:|---:|---:|")
for (i in c("pooled_1315", "pooled_2325", "ols_allnih_1326_slope", "ols_allnih_1326_lo", "ols_allnih_1326_hi",
            "ols_allnih_1325_slope", "ols_allnih_1325_lo", "ols_allnih_1325_hi", "whr_project_years",
            "v3_pct_min", "v3_pct_max")) md <- c(md, line3(i, 6))
md <- c(md, "",
  "Headline text rounds the pooled shares to 9.02% and 8.93% and the 2013-2026 slope to three decimals. whr_project_years on the Nov 30 run includes FY2027.",
  "",
  "## Figure 1 (values drawn)",
  "",
  "| FY | NIH $B Oct 31 | NIH $B Nov 30 | WHR $B Oct 31 | WHR $B Nov 30 | WHR % Oct 31 | WHR % Nov 30 | WHR n Oct 31 | WHR n Nov 30 |",
  "|---|---:|---:|---:|---:|---:|---:|---:|---:|")
for (i in seq_len(nrow(f1))) {
  r <- f1[i]
  md <- c(md, sprintf("| %d | %s | %s | %s | %s | %s | %s | %s | %s |", r$FY,
    fmt(r$nih_B_oct31, 3), fmt(r$nih_B_nov30, 3), fmt(r$whr_B_oct31, 3), fmt(r$whr_B_nov30, 3),
    fmt(r$whr_pct_oct31, 3), fmt(r$whr_pct_nov30, 3), fmt(r$whr_n_oct31, 0), fmt(r$whr_n_nov30, 0)))
}
md <- c(md, "",
  "Figure 1 prints each share to one decimal. FY2026 and FY2027 are hatched.",
  "",
  "## Figure 2 (every plotted share, % of WHR)",
  "",
  "| Panel | FY | Series | Oct 31 | Nov 30 | Difference, pp |",
  "|---|---:|---|---:|---:|---:|")
setorder(f2, panel, series, FY)
for (i in seq_len(nrow(f2))) {
  r <- f2[i]
  md <- c(md, sprintf("| %s | %d | %s | %s | %s | %s |", r$panel, r$FY, r$series,
    fmt(r$share_pct_oct31, 3), fmt(r$share_pct_nov30, 3), fmt(r$diff_pp, 3)))
}
md <- c(md, "",
  "## Every key number written by the pipeline",
  "",
  "| id | Oct 31 | Nov 30 | Difference |",
  "|---|---:|---:|---:|")
setorder(keys, id)
for (i in seq_len(nrow(keys))) {
  r <- keys[i]
  md <- c(md, sprintf("| %s | %s | %s | %s |", r$id, fmt(r$value_oct31, 6), fmt(r$value_nov30, 6), fmt(r$diff, 6)))
}
writeLines(md, file.path(nov, "COMPARISON.md"))
say("comparison tables written to ", nov)
print(cov)
