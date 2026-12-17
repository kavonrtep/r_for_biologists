# Check that the project is complete before you start.
files <- c("data/raw/calls.tsv", "data/raw/samples.tsv", "scripts/prepare.R",
           "scripts/figure.R", "report.qmd")
missing <- files[!file.exists(files)]
if (length(missing) > 0) {
  stop("Missing: ", paste(missing, collapse = ", "),
       ". Run this script from the project folder (check getwd()).")
}
for (pkg in c("readr", "dplyr", "stringr", "ggplot2", "knitr", "rmarkdown")) {
  if (!requireNamespace(pkg, quietly = TRUE)) stop("Package ", pkg, " is not installed.")
}
calls <- read.delim(files[1])
samples <- read.delim(files[2])
stopifnot(nrow(calls) == 28, ncol(calls) == 7, nrow(samples) == 5)
cat("The project is complete: 28 variant calls and 5 samples.\n")
