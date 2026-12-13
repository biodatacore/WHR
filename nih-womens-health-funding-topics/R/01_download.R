#' 01_download.R -- obtain and check the raw data (Supplementary Methods S2).
#'
#' PURPOSE
#'   1. FY2026 (S2.3): query NIH RePORTER API v2 for every agency code, page through all FY2026
#'      records (500 per request, sorted by appl_id) and save the raw JSON per agency.
#'   2. Intramural abstracts (S2.4): the FY2020 and FY2024 bulk files lack abstracts for most
#'      intramural (Z-activity) projects; fetch title/abstract/PHR for those application IDs
#'      from API v2 and save them as zfix/api_z.json.
#'   3. Convert the FY2026 JSON into ExPORTER-shaped prj.csv / abs.csv (work_dir/2026/) so that
#'      every year is read by the same loader (S2.3).
#'   Steps 1-2 run only with --fetch (network); by default the script works offline from the
#'   saved files. FY2013-2023 committee workbooks and FY2024-2025 ExPORTER CSVs are NOT
#'   downloaded here (see README.md, "Data", for where to get them).
#'
#' USAGE    Rscript R/01_download.R            # offline: check raw files, rebuild FY2026 CSVs
#'          Rscript R/01_download.R --fetch    # also download anything missing from the API
#'          Rscript R/01_download.R --fetch --api-only
#'            # fiscal years in WHR_API_YEARS only; skip the intramural step and the raw-file check.
#'            # WHR_API_FREEZE=YYYY-MM-DD keeps records with date_added on or before that day.
#'
#' INPUTS   raw_dir/2026/raw/*.json (offline), raw_dir/zfix/api_z.json
#' OUTPUTS  work_dir/2026/prj.csv, work_dir/2026/abs.csv; with --fetch also
#'          raw_dir/2026/counts.json, raw_dir/2026/raw/{agency}.json, raw_dir/zfix/api_z.json
#'
#' RATIONALE
#'   The API is the only source for the current, incomplete fiscal year. Records are added
#'   and revised daily, so re-fetching gives different FY2026 numbers: the published results
#'   are tied to a saved JSON freeze. data/shipped and the v10 estimates use the RePORTER
#'   freeze of 2026-10-31 (FY2026: 69,809 records). A later download will differ.
#'   Exact reproduction of that freeze needs those saved responses.

source("R/00_setup.R")
args <- commandArgs(trailingOnly = TRUE)

#' POST a JSON body to RePORTER API v2 with simple linear back-off retries.
api_post <- function(body, tries = 5) {
  for (t in seq_len(tries)) {
    res <- tryCatch({
      h <- curl::new_handle()
      curl::handle_setopt(h, postfields = jsonlite::toJSON(body, auto_unbox = TRUE), timeout = 120)
      curl::handle_setheaders(h, "Content-Type" = "application/json", "Accept" = "application/json")
      r <- curl::curl_fetch_memory(CONFIG$api_url, handle = h)
      if (r$status_code >= 400) stop("HTTP ", r$status_code)
      jsonlite::fromJSON(rawToChar(r$content), simplifyVector = FALSE)
    }, error = function(e) { message("retry ", t, ": ", conditionMessage(e)); Sys.sleep(5 * t); NULL })
    if (!is.null(res)) return(res)
  }
  stop("API request failed repeatedly")
}

#' Criteria for one agency in one fiscal year. A freeze date, when set, keeps records whose
#' date_added is on or before that day. RePORTER has no as-of snapshot: dollars and text are
#' the values at pull time, and records added later are omitted.
api_criteria <- function(fy, agency) {
  crit <- list(fiscal_years = list(as.integer(fy)), agencies = list(agency))
  if (nzchar(CONFIG$api_freeze)) crit$date_added <- list(from_date = "", to_date = CONFIG$api_freeze)
  crit
}

#' Drop investigator, officer, organization and location fields before the JSON is written.
deidentify_results <- function(res) {
  drop <- c("contact_pi_name", "principal_investigators", "program_officers", "organization", "cong_dist", "geo_lat_lon")
  lapply(res, function(r) { r[drop] <- NULL; r })
}

#' S2.3: per-agency record counts, then every page per agency (agencies already saved are skipped).
fetch_api_year <- function(fy) {
  dir.create(raw_path(fy, "raw"), recursive = TRUE, showWarnings = FALSE)
  cnt_f <- raw_path(fy, "counts.json")
  if (!file.exists(cnt_f)) {
    cnt <- list()
    for (a in CONFIG$api_agencies) {
      j <- api_post(list(criteria = api_criteria(fy, a), limit = 1))
      cnt[[a]] <- j$meta$total
      Sys.sleep(CONFIG$api_sleep_s)
    }
    jsonlite::write_json(cnt, cnt_f, auto_unbox = TRUE)
  }
  cnt <- jsonlite::fromJSON(cnt_f)
  for (a in names(cnt)) {
    n <- cnt[[a]]; f <- raw_path(fy, "raw", paste0(a, ".json"))
    if (is.null(n) || n == 0 || file.exists(f)) next
    if (n > 14999) stop("Agency ", a, " FY", fy, " has ", n, " records; the API offset limit is 14999")
    res <- list(); off <- 0
    while (off < n) {
      j <- api_post(list(criteria = api_criteria(fy, a), limit = CONFIG$api_page,
                         offset = off, sort_field = "appl_id", sort_order = "asc"))
      res <- c(res, j$results); off <- off + CONFIG$api_page
      Sys.sleep(CONFIG$api_sleep_s)
    }
    jsonlite::write_json(list(agency = a, meta_total = n, results = deidentify_results(res)), f, auto_unbox = TRUE, null = "null", digits = NA)
    say("FY", fy, " ", a, ": ", n, " expected, ", length(res), " saved")
  }
}

fetch_api_years <- function() for (fy in CONFIG$api_years) fetch_api_year(fy)

#' The published fetch is fiscal year 2026 with no date bound.
fetch_fy2026 <- function() fetch_api_year(2026)

#' S2.4: application IDs of Z-activity rows in FY2020 and FY2024, 500 IDs per request.
#' Needs the FY2020 workbook and the FY2024 ExPORTER CSVs.
fetch_intramural <- function() {
  f <- raw_path("zfix", "api_z.json")
  if (file.exists(f)) return(invisible())
  out <- list()
  for (y in CONFIG$zfix_years) {
    d <- load_rows(y)
    ids <- sort(unique(as.numeric(d$APPLICATION_ID[is_intramural(d)])))
    res <- list()
    for (i in seq(1, length(ids), by = CONFIG$api_page)) {
      j <- api_post(list(criteria = list(appl_ids = as.list(ids[i:min(i + CONFIG$api_page - 1, length(ids))])),
                         include_fields = list("ApplId", "ProjectTitle", "AbstractText", "PhrText"),
                         offset = 0, limit = CONFIG$api_page))
      res <- c(res, lapply(j$results, function(x) x[c("appl_id", "project_title", "abstract_text", "phr_text")]))
      Sys.sleep(CONFIG$api_sleep_s)
    }
    out[[as.character(y)]] <- res
    say(y, ": ", length(ids), " intramural ids, ", length(res), " returned")
  }
  dir.create(dirname(f), recursive = TRUE, showWarnings = FALSE)
  jsonlite::write_json(out, f, auto_unbox = TRUE, null = "null", digits = NA)
}

#' S2.3: map API v2 JSON fields onto ExPORTER column names (only the columns the analysis
#' uses). Component (sub-project) records carry their award amount in TOTAL_COST_SUB_PROJECT,
#' parents in TOTAL_COST, mirroring ExPORTER so the dollar rule of S3.2 applies unchanged.
#' Abstracts go to a separate abs.csv, written only for non-empty abstracts.
build_fy_csv <- function(fy) {
  files <- sort(Sys.glob(raw_path(fy, "raw", "*.json")), method = "radix")   # byte order
  nz <- function(v) if (is.null(v)) NA else v
  rows <- vector("list", length(files)); ab <- vector("list", length(files))
  for (k in seq_along(files)) {
    R <- jsonlite::fromJSON(files[k], simplifyVector = FALSE)$results
    if (!length(R)) next
    g <- function(f) vapply(R, function(r) { v <- f(r); if (is.null(v)) NA_character_ else as.character(v) }, character(1))
    sub <- g(function(r) r$subproject_id)
    is_sub <- !is.na(sub) & sub != ""
    amt <- g(function(r) r$award_amount)
    rows[[k]] <- data.table(
      APPLICATION_ID = g(function(r) r$appl_id), ACTIVITY = g(function(r) r$activity_code),
      ADMINISTERING_IC = g(function(r) r$agency_ic_admin$code),
      CORE_PROJECT_NUM = g(function(r) r$core_project_num), FULL_PROJECT_NUM = g(function(r) r$project_num),
      PHR = g(function(r) r$phr_text), PROJECT_TITLE = g(function(r) r$project_title), SUBPROJECT_ID = sub,
      TOTAL_COST = ifelse(is_sub, NA, amt), TOTAL_COST_SUB_PROJECT = ifelse(is_sub, amt, NA))
    abst <- g(function(r) r$abstract_text)
    keep <- !is.na(abst) & abst != ""
    ab[[k]] <- data.table(APPLICATION_ID = rows[[k]]$APPLICATION_ID[keep], ABSTRACT_TEXT = abst[keep])
    rm(R); gc(verbose = FALSE)
  }
  P <- rbindlist(rows); A <- rbindlist(ab)
  fwrite(P, work_path(as.character(fy), "prj.csv")); fwrite(A, work_path(as.character(fy), "abs.csv"))
  say("FY", fy, " rows ", nrow(P), ", abstracts ", nrow(A))
}

build_fy2026_csv <- function() build_fy_csv(2026)

#' List every raw input and stop with a clear message if one is missing.
check_raw <- function() {
  need <- c(raw_path(CONFIG$committee_years, sprintf("AllData_%d.xlsx", CONFIG$committee_years)),
            as.vector(outer(CONFIG$exporter_years, c("prj.csv", "abs.csv"), function(y, f) raw_path(y, f))),
            raw_path("zfix", "api_z.json"))
  miss <- need[!file.exists(need)]
  if (!length(Sys.glob(raw_path(2026, "raw", "*.json")))) miss <- c(miss, raw_path(2026, "raw", "*.json"))
  if (length(miss)) stop("Missing raw inputs:\n  ", paste(miss, collapse = "\n  "))
  say("all raw inputs present")
}

if (sys.nframe() == 0L) {
  api_only <- "--api-only" %in% args
  t_start <- Sys.time()
  if ("--fetch" %in% args) {
    fetch_api_years()
    if (!api_only) fetch_intramural()
  }
  if (api_only) {
    for (fy in CONFIG$api_years) build_fy_csv(fy)
    log <- c(
      paste("pull_started_utc", format(t_start, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")),
      paste("pull_finished_utc", format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")),
      paste("freeze_date_added_to", if (nzchar(CONFIG$api_freeze)) CONFIG$api_freeze else "none"),
      paste("note", "RePORTER has no as-of snapshot. date_added on or before the freeze day is kept. Field values are those returned at pull time."),
      paste("api_years", paste(CONFIG$api_years, collapse = ",")))
    for (fy in CONFIG$api_years) {
      cnt <- unlist(jsonlite::fromJSON(raw_path(fy, "counts.json")))
      ncsv <- nrow(data.table::fread(work_path(as.character(fy), "prj.csv"), select = 1L))
      log <- c(log, paste("fy", fy, "agency_list_meta_sum", sum(cnt), "csv_rows", ncsv))
      j <- api_post(list(criteria = list(fiscal_years = list(as.integer(fy)),
        date_added = if (nzchar(CONFIG$api_freeze)) list(from_date = "", to_date = CONFIG$api_freeze) else NULL), limit = 1))
      log <- c(log, paste("fy", fy, "all_agencies_meta_total", j$meta$total))
    }
    writeLines(log, raw_path("pull_log.txt"))
    say("pull log written")
  } else {
    check_raw()
    build_fy2026_csv()
  }
}
