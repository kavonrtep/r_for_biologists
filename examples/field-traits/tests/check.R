output <- tempfile(fileext = ".csv")
status <- system2("Rscript", c("--vanilla", "analyse.R", "data/traits.tsv", output))
stopifnot(status == 0L)
scores <- read.csv(output)
stopifnot(identical(scores$plant, LETTERS[1:6]),
          abs(mean(scores$PC1)) < 1e-8,
          abs(sum(vapply(scores[c("PC1", "PC2")], var, numeric(1))) - 2) < 1e-8)
unlink(output)
