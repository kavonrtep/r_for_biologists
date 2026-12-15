# Check that the project is complete before you start.
files <- c("data/raw/plate_layout.tsv", "data/raw/germination_counts.csv")
missing <- files[!file.exists(files)]
if (length(missing) > 0) {
  stop("Missing: ", paste(missing, collapse = ", "),
       ". Run this script from the project folder (check getwd()).")
}
stopifnot(length(readLines(files[1])) == 13, length(readLines(files[2])) == 17)
cat("Both raw files are present.\n")
