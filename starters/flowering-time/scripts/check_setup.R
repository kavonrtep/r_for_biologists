# Check that the project is complete before you start.
files <- c("data/raw/flowering.csv", "data/raw/temperature.csv")
missing <- files[!file.exists(files)]
if (length(missing) > 0) {
  stop("Missing: ", paste(missing, collapse = ", "),
       ". Run this script from the project folder (check getwd()).")
}
for (pkg in c("readr", "dplyr", "tidyr", "ggplot2", "patchwork")) {
  if (!requireNamespace(pkg, quietly = TRUE)) stop("Package ", pkg, " is not installed.")
}
flowering <- read.csv(files[1])
temperature <- read.csv(files[2])
stopifnot(nrow(flowering) == 96, ncol(flowering) == 7, nrow(temperature) == 123)
cat("The data are present:", nrow(flowering), "plants and", nrow(temperature), "days of temperatures.\n")
