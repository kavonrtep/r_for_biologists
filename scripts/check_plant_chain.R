# Run the module 6 plant-visits project from a clean copy, as a student would after the
# documented fix, and check the results row by row, not only the mean.
#   Rscript --vanilla scripts/check_plant_chain.R [--render]
args <- commandArgs(trailingOnly = TRUE)
starter <- normalizePath("starters/plant-visits", mustWork = TRUE)
work <- file.path(tempfile("plant-visits-"), "plant-visits")
dir.create(dirname(work))
stopifnot(file.copy(starter, dirname(work), recursive = TRUE))
old <- setwd(work)
on.exit(setwd(old), add = TRUE)

run <- function(...) {
  status <- system2(file.path(R.home("bin"), "Rscript"), c("--vanilla", ...),
                    stdout = FALSE, stderr = FALSE)
  status
}
# As shipped, prepare.R reads a wrong path: the case study's first problem.
stopifnot(run("scripts/prepare.R") != 0)
prepare <- readLines("scripts/prepare.R")
fixed <- sub('read_tsv("data/heights.tsv"', 'read_tsv("data/raw/heights.tsv"', prepare, fixed = TRUE)
stopifnot(sum(prepare != fixed) == 1)
writeLines(fixed, "scripts/prepare.R")
for (script in c("scripts/check_setup.R", "scripts/prepare.R", "scripts/figure.R")) {
  if (run(script) != 0) stop(script, " failed after the documented fix")
}

visits <- read.csv("data/derived/plant-visits-long.csv", colClasses = c(plant = "character"))
stopifnot(nrow(visits) == 10, sum(!is.na(visits$cm)) == 9,
          !anyDuplicated(visits[c("plant", "day")]), !anyNA(visits$habitat))
wide <- reshape(visits[c("plant", "day", "cm")], idvar = "plant", timevar = "day",
                direction = "wide")
change <- setNames(wide$cm.7 - wide$cm.0, wide$plant)
expected <- c(P01 = 2, P02 = 1, P03 = 3, P04 = 2, P05 = NA)
stopifnot(identical(as.numeric(change[names(expected)]), unname(expected)),
          sum(!is.na(change)) == 4, mean(change, na.rm = TRUE) == 2,
          file.exists("results/plant-visits.png"))

if ("--render" %in% args) {
  if (system2("quarto", c("render", "report.qmd", "--quiet")) != 0) stop("report.qmd did not render")
  text <- paste(readLines("report.html", warn = FALSE), collapse = " ")
  for (claim in c("9 measured heights", "P05 was not measured", "grew by 2 cm")) {
    if (!grepl(claim, text, fixed = TRUE)) stop("report.html lacks: ", claim)
  }
}
cat("Plant chain verified: 9 heights, 4 complete pairs, P05 without a change, mean 2 cm.\n")
