# Check that the project is complete before you start.
files <- c("PLAN.md", "AGENTS.md", "data/raw/qpcr_wells.csv", "data/raw/samples.csv",
           "tests/test_fold_change.R")
missing <- files[!file.exists(files)]
if (length(missing) > 0) {
  stop("Missing: ", paste(missing, collapse = ", "),
       ". Run this script from the project folder (check getwd()).", call. = FALSE)
}
for (pkg in c("dplyr", "readr", "ggplot2")) {
  if (!requireNamespace(pkg, quietly = TRUE)) stop("Package ", pkg, " is not installed.", call. = FALSE)
}
wells <- read.csv("data/raw/qpcr_wells.csv")
samples <- read.csv("data/raw/samples.csv")
stopifnot(nrow(wells) == 54, nrow(samples) == 6, all(wells$sample %in% samples$sample))
if (file.exists("~/.e-infra-key")) {
  mode <- format(file.mode(path.expand("~/.e-infra-key")))
  if (mode != "600") message("Note: ~/.e-infra-key has mode ", mode, "; run chmod 600 ~/.e-infra-key")
} else {
  message("Note: no ~/.e-infra-key found. You need it for the agent, not for this check.")
}
cat("The project is complete: 54 wells from 6 plants, 3 genes.\n")
