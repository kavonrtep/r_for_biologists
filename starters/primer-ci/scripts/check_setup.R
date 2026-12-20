# Check that the project is complete before you start.
if (!requireNamespace("testthat", quietly = TRUE)) {
  stop("Package testthat is not installed. On the course server it is in the r-course environment.",
       call. = FALSE)
}
files <- c("data/primers.csv", "R/primers.R", "tests/testthat/test-primers.R", "scripts/make_history.sh")
missing <- files[!file.exists(files)]
if (length(missing) > 0) {
  stop("Cannot find ", paste(missing, collapse = ", "),
       ". Run this script from the project folder (check getwd()).", call. = FALSE)
}
if (Sys.which("git") == "") stop("Git is not on the PATH.", call. = FALSE)
primers <- read.csv("data/primers.csv")
stopifnot(identical(names(primers), c("name", "target", "sequence")))
n_tests <- length(grep("^test_that\\(", readLines("tests/testthat/test-primers.R")))
cat("The data are present:", nrow(primers), "primers,", n_tests, "tests.\n")
if (!dir.exists(".git")) cat("Next: bash scripts/make_history.sh\n")
