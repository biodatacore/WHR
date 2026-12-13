#' explore_prepare.R -- replace the API fiscal years in a shipped work directory.
#'
#' Run after R/02_load_shipped.R (default years, so every shipped year is loaded) and after
#' R/01_download.R --fetch --api-only has written work_dir/{fy}/prj.csv and abs.csv.
#' Classification rules are not changed. This step only rebuilds the project tables for the
#' API years, drops their cached feature files so R/03_classify.R recomputes them, and
#' replaces those years in the project universe.
#'
#' Env: WHR_WORK_DIR, WHR_RAW_DIR, WHR_API_YEARS (for example 2026,2027).

source("R/00_setup.R")
if (!file.exists(work_path("SHIPPED"))) stop("Load data/shipped into this work_dir before explore_prepare.R")
for (fy in CONFIG$api_years) {
  d <- load_rows(fy)
  P <- project_table(copy(d))
  saveRDS(P, work_path("proj", sprintf("proj_%d.rds", fy)))
  unlink(work_path("whr", sprintf("feat_%d.rds", fy)))
  z <- sum(!is.na(d$ACTIVITY) & startsWith(d$ACTIVITY, "Z"))
  say("FY", fy, ": raw rows ", nrow(d), ", projects ", nrow(P), ", intramural rows ", z)
}
U <- readRDS(work_path("whr", "universe.rds"))
U <- U[!FY %in% CONFIG$api_years]
add <- rbindlist(lapply(CONFIG$api_years, function(fy) {
  d <- nih_rows(fy, load_rows(fy))
  unique(data.table(FY = as.integer(fy), FULL_PROJECT_NUM = d$FULL_PROJECT_NUM[!is.na(d$FULL_PROJECT_NUM) & d$FULL_PROJECT_NUM != ""]))
}))
saveRDS(rbind(U, add), work_path("whr", "universe.rds"))
say("universe rows ", nrow(U) + nrow(add), "; API years ", paste(CONFIG$api_years, collapse = ","))
