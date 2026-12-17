# Check that the project is complete before you start.
files <- c("data/raw/barcodes.csv", "data/raw/run_log.csv")
missing <- files[!file.exists(files)]
if (length(missing) > 0) {
  stop("Missing: ", paste(missing, collapse = ", "),
       ". Run this script from the project folder (check getwd()).")
}
for (pkg in c("readr", "dplyr", "tidyr", "ggplot2", "patchwork")) {
  if (!requireNamespace(pkg, quietly = TRUE)) stop("Package ", pkg, " is not installed.")
}
barcodes <- read.csv(files[1])
run_log <- read.csv(files[2])
stopifnot(nrow(barcodes) == 96, ncol(barcodes) == 7, nrow(run_log) == 73)
cat("The data are present:", nrow(barcodes), "barcodes and", nrow(run_log), "hours of pore counts.\n")
