# Run the module 6 variant-report project from a clean copy, as a student would after the
# documented fix, and check the results sample by sample, not only the totals.
#   Rscript --vanilla scripts/check_variant_chain.R [--render]
args <- commandArgs(trailingOnly = TRUE)
starter <- normalizePath("starters/variant-report", mustWork = TRUE)
work <- file.path(tempfile("variant-report-"), "variant-report")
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
fixed <- sub('read_tsv("data/calls.tsv"', 'read_tsv("data/raw/calls.tsv"', prepare, fixed = TRUE)
stopifnot(sum(prepare != fixed) == 1)
writeLines(fixed, "scripts/prepare.R")
for (script in c("scripts/check_setup.R", "scripts/prepare.R", "scripts/figure.R")) {
  if (run(script) != 0) stop(script, " failed after the documented fix")
}

variants <- read.csv("data/derived/variants.csv")
per_sample <- table(variants$sample)
ems <- tapply(variants$ems, variants$sample, sum)
mutants <- variants[startsWith(variants$sample, "M"), ]
stopifnot(nrow(variants) == 22, !anyNA(variants$line),
          identical(as.vector(per_sample[c("COL", "M01", "M02", "M03")]), c(1L, 7L, 6L, 8L)),
          identical(as.vector(ems[c("COL", "M01", "M02", "M03")]), c(0L, 7L, 5L, 8L)),
          !"M04" %in% variants$sample, mean(table(mutants$sample)) == 7,
          round(100 * mean(mutants$ems)) == 95, file.exists("results/variants.png"))

if ("--render" %in% args) {
  if (system2("quarto", c("render", "report.qmd", "--quiet")) != 0) stop("report.qmd did not render")
  text <- paste(readLines("report.html", warn = FALSE), collapse = " ")
  for (claim in c("22 calls passed", "M04 has no data", "carry 7 variants", "95%")) {
    if (!grepl(claim, text, fixed = TRUE)) stop("report.html lacks: ", claim)
  }
}
cat("Variant chain verified: 22 of 28 calls pass, 1/7/6/8 per sample, M04 failed, 95% EMS-type.\n")
