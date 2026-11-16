# Provenance only (intermediate files of a full raw run; not shipped).
# v13 sampling frame: all v11d project-years FY2013-2025 with a verbatim abstract, plus USD, IC, signal flags.
suppressMessages({library(data.table); library(stringi)})
C <- fread("work/v11d_calls.csv", colClasses=c(FULL_PROJECT_NUM="character"))
NEW <- fread("work/new_grants_candidate.csv", colClasses=c(FULL_PROJECT_NUM="character"))
FD <- "work/whr"
J <- jsonlite::fromJSON("work/api_z.json", simplifyVector=FALSE)
nz <- function(v) if (is.null(v) || identical(v, "")) NA_character_ else as.character(v)
API <- lapply(J, function(recs) data.table(appl_id=vapply(recs, function(x) as.numeric(x$appl_id), numeric(1)),
  abstract_text=vapply(recs, function(x) nz(x$abstract_text), character(1)), phr_text=vapply(recs, function(x) nz(x$phr_text), character(1))))
X <- rbindlist(lapply(2013:2025, function(fy) {
  f <- readRDS(sprintf("%s/feat_%d.rds", FD, fy))
  fpc <- grep("^(t_)?fp_", names(f), value=TRUE)
  f[, anyfp := rowSums(as.data.frame(lapply(.SD, function(v) as.numeric(v) > 0)), na.rm=TRUE) > 0, .SDcols=fpc]
  f <- f[, .(FY=fy, FULL_PROJECT_NUM, CORE_PROJECT_NUM, IC, USD, ACT, zfixed,
             women=as.numeric(women), t_women=as.numeric(t_women), sexdiff=as.logical(sexdiff), sexd_good=as.logical(sexd_good),
             anyfp, kneeoa=as.numeric(fp_kneeoa)+as.numeric(t_fp_kneeoa), ddx=as.numeric(fp_ddx3x)+as.numeric(t_fp_ddx3x),
             breast=as.numeric(breast), repro=as.numeric(repro), mat=as.numeric(mat), femprev=as.numeric(femprev))]
  # verbatim abstract: parent row (no SUBPROJECT_ID), else first row; Z rows FY2020/2024 from the API overlay
  r <- readRDS(sprintf("work/rows/rows_%d.rds", fy))
  r <- r[!is.na(FULL_PROJECT_NUM)]
  if (fy %in% c(2020, 2024)) {
    A <- API[[as.character(fy)]]; iz <- which(startsWith(r$ACTIVITY, "Z") %in% TRUE)
    i <- match(suppressWarnings(as.numeric(r$APPLICATION_ID[iz])), A$appl_id)
    set(r, iz, "ABSTRACT_TEXT", A$abstract_text[i]); set(r, iz, "PHR", A$phr_text[i])
  }
  r[, par := is.na(SUBPROJECT_ID)]; setorder(r, FULL_PROJECT_NUM, -par)
  a <- r[, .(PROJECT_TITLE=PROJECT_TITLE[1], ABSTRACT=ABSTRACT_TEXT[1], PHR=PHR[1],
             anyddx = any(stri_detect_regex(paste(PROJECT_TITLE, ABSTRACT_TEXT, PHR), "(?i)\\bddx3x\\b"), na.rm=TRUE)), by=FULL_PROJECT_NUM]
  f <- merge(f, a[, .(FULL_PROJECT_NUM, absn=nchar(fifelse(is.na(ABSTRACT), "", ABSTRACT)), anyddx)], by="FULL_PROJECT_NUM", all.x=TRUE)
  cat(fy, nrow(f), "\n"); f }))
X <- merge(X, C, by=c("FY","FULL_PROJECT_NUM"))
X[, new_v11d := paste(FY, FULL_PROJECT_NUM) %in% paste(NEW$FY, NEW$FULL_PROJECT_NUM)]
X[is.na(USD), USD := 0]; X[is.na(absn), absn := 0]; X[is.na(anyddx), anyddx := FALSE]
cat("all project-years FY2013-2025:", nrow(X), " with abstract >=100 chars:", X[absn >= 100, .N], "\n")
X <- X[absn >= 100]
fwrite(X, "work/frame.csv.gz")
