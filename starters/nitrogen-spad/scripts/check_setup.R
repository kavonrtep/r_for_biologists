# Check that the project is complete before you start. It works before and after
# you move the data files into data/raw/.
find_file <- function(name) {
  places <- c(name, file.path("data", "raw", name))
  found <- places[file.exists(places)]
  if (length(found) == 0) {
    stop("Cannot find ", name, ". Run this script from the project folder (check getwd()).",
         call. = FALSE)
  }
  found[1]
}
readings <- read.csv(find_file("spad_readings.csv"))
plots <- read.csv(find_file("plots.csv"))
for (pkg in c("readr", "dplyr", "ggplot2", "knitr", "rmarkdown")) {
  if (!requireNamespace(pkg, quietly = TRUE)) stop("Package ", pkg, " is not installed.")
}
stopifnot(nrow(readings) == 180, nrow(plots) == 36)
cat("The data are present:", nrow(readings), "readings from", nrow(plots), "plots.\n")
