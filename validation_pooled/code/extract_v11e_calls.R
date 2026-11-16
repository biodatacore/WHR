# Rebuild results/v11e_calls.csv (the v11e WHR call for each reviewed project-year of the v12 and v13 rounds)
# from a total-WHR pipeline run on data/shipped/:
#   cd nih-womens-health-funding-topics && Rscript R/run_all.R          # writes <work_dir>/whr/tiers.rds
#   cd ../validation_pooled/code && Rscript extract_v11e_calls.R [path/to/work_dir]   # default ../../nih-womens-health-funding-topics/data/work
# Writes v11e_calls_rebuilt.csv and reports whether it matches ../results/v11e_calls.csv.
suppressMessages(library(data.table))
args <- commandArgs(trailingOnly = TRUE)
wd <- if (length(args)) args[1] else Sys.getenv("WHR_WORK_DIR", "../../nih-womens-health-funding-topics/data/work")
X <- readRDS(file.path(wd, "whr", "tiers.rds"))
X <- unique(X[, .(FY, Project_Number = as.character(FULL_PROJECT_NUM), t3)])
v12 <- fread("../../validation_v12/results/v12_validation_items.csv", colClasses = c(Project_Number = "character"))[Set == "totalWHR"]
v13 <- fread("../../validation_v13/results/v13_validation_items.csv", colClasses = c(Project_Number = "character"))
I <- rbind(v12[, .(Round = "v12", Review_ID, Project_Number, FY)], v13[, .(Round = "v13", Review_ID, Project_Number, FY)])
M <- merge(I, X, by = c("FY", "Project_Number"), all.x = TRUE, sort = FALSE)
stopifnot(nrow(M) == nrow(I), !anyNA(M$t3))
M[, `v11e WHR` := fifelse(t3, "yes", "no")]
M <- M[match(paste(I$Round, I$Review_ID), paste(Round, Review_ID)), .(Round, Review_ID, Project_Number, FY, `v11e WHR`)]
fwrite(M, "v11e_calls_rebuilt.csv")
S <- fread("../results/v11e_calls.csv", colClasses = c(Project_Number = "character"))
same <- isTRUE(all.equal(as.data.frame(S), as.data.frame(M), check.attributes = FALSE))
cat("rows", nrow(M), " v11e WHR yes", sum(M$`v11e WHR` == "yes"), " identical to results/v11e_calls.csv:", same, "\n")
if (!same) quit(status = 1)
