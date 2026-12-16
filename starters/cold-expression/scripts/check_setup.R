# Check that the project is complete before you start.
files <- c("data/raw/cold_array.csv", "data/raw/probe_annotation.csv", "data/raw/samples.csv")
missing <- files[!file.exists(files)]
if (length(missing) > 0) {
  stop("Missing: ", paste(missing, collapse = ", "),
       ". Run this script from the project folder (check getwd()).")
}
for (pkg in c("readr", "dplyr", "tidyr", "stringr")) {
  if (!requireNamespace(pkg, quietly = TRUE)) stop("Package ", pkg, " is not installed.")
}
array <- read.csv(files[1], check.names = FALSE)
stopifnot(nrow(array) == 400, ncol(array) == 25)
cat("The data are present:", nrow(array), "probes in", (ncol(array) - 1) / 2, "samples.\n")
