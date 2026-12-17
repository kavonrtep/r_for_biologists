# Check that the project is complete before you start.
files <- c("PLAN.md", "AGENTS.md", "data/raw/amplicon_counts.csv", "data/raw/samples.csv")
missing <- files[!file.exists(files)]
if (length(missing) > 0) {
  stop("Missing: ", paste(missing, collapse = ", "),
       ". Run this script from the project folder (check getwd()).", call. = FALSE)
}
for (pkg in c("dplyr", "readr", "ggplot2", "knitr", "rmarkdown")) {
  if (!requireNamespace(pkg, quietly = TRUE)) stop("Package ", pkg, " is not installed.", call. = FALSE)
}
counts <- read.csv("data/raw/amplicon_counts.csv")
samples <- read.csv("data/raw/samples.csv")
stopifnot(nrow(counts) == 24, nrow(samples) == 12, all(counts$sample %in% samples$sample))
if (!file.exists("~/.e-infra-key")) {
  message("Note: no ~/.e-infra-key found. You need it for the agent; see the setup page.")
}
cat("The data are present: 12 samples, 2 lanes each, 4 guides.\n")
