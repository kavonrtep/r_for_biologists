# Run the reference solutions in tests/fixtures/assignments against fresh copies of the
# starters, and check the numbers that the assignment pages and review notes quote.
#   Rscript --vanilla scripts/check_assignment_refs.R
fixtures <- normalizePath("tests/fixtures/assignments")
starters <- normalizePath("starters")

in_copy <- function(starter, code) {
  dir <- file.path(tempfile("assignment-ref-"), starter)
  dir.create(dir, recursive = TRUE)
  file.copy(list.files(file.path(starters, starter), full.names = TRUE, all.files = TRUE, no.. = TRUE),
            dir, recursive = TRUE)
  old <- setwd(dir)
  on.exit({ setwd(old); unlink(dirname(dir), recursive = TRUE) })
  code()
}
quietly <- function(file) invisible(capture.output(source(file, local = new.env())))

in_copy("tdna-genotyping", function() {
  quietly(file.path(fixtures, "clean_genotypes.R"))
  seg <- as.matrix(read.csv("results/segregation.csv", row.names = 1))
  stopifnot(identical(rownames(seg), c("ess1-1", "ess1-2", "ess1-3")),
            all.equal(unname(round(seg, 1)), rbind(c(32.3, 67.7, 0), c(34.2, 65.8, 0), c(22.9, 50, 27.1))))
  clean <- readRDS("data/derived/genotypes_clean.rds")
  stopifnot(nrow(clean) == 12, sum(is.na(clean$wt)) == 1)
})
cat("Module 2 reference: ess1-1 and ess1-2 give no homozygotes; ess1-3 segregates 22.9 : 50 : 27.1.\n")
