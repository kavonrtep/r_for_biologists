# Check that the project is complete before you start.
files <- c("data/raw/heights.tsv", "data/raw/habitat.tsv", "scripts/prepare.R",
           "scripts/figure.R", "report.qmd")
missing <- files[!file.exists(files)]
if (length(missing) > 0) {
  stop("Missing: ", paste(missing, collapse = ", "),
       ". Run this script from the project folder (check getwd()).")
}
for (pkg in c("readr", "dplyr", "tidyr", "stringr", "ggplot2", "knitr", "rmarkdown")) {
  if (!requireNamespace(pkg, quietly = TRUE)) stop("Package ", pkg, " is not installed.")
}
heights <- read.delim(files[1])
stopifnot(nrow(heights) == 5, ncol(heights) == 3)
cat("The project is complete: 5 plants with 2 scheduled visits each.\n")
