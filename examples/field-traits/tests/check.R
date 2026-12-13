run_analysis <- function(input) {
  output <- tempfile(fileext = ".csv")
  on.exit(unlink(output))
  status <- system2("Rscript", c("--vanilla", "analyse.R", shQuote(input), shQuote(output)))
  stopifnot(status == 0L)
  read.csv(output, colClasses = c(plant = "character"))
}

plants <- read.delim("data/traits.tsv", colClasses = c(plant = "character"))
scores <- run_analysis("data/traits.tsv")
stopifnot(identical(scores$plant, plants$plant),
          identical(scores$habitat, plants$habitat),
          abs(mean(scores$PC1)) < 1e-8,
          abs(sum(vapply(scores[c("PC1", "PC2")], var, numeric(1))) - 2) < 1e-8)

order_changed <- c(5, 1, 4, 2, 6, 3)
shuffled <- tempfile(fileext = ".tsv")
write.table(plants[order_changed, ], shuffled, sep = "\t", row.names = FALSE)
rerun <- run_analysis(shuffled)
unlink(shuffled)
stopifnot(identical(rerun$plant, plants$plant[order_changed]))
aligned <- rerun[match(scores$plant, rerun$plant), ]
stopifnot(identical(aligned$habitat, scores$habitat))
for (pc in c("PC1", "PC2")) {
  # The direction of an entire PCA axis may flip across fits.
  original <- scores[[pc]]
  reordered <- aligned[[pc]]
  stopifnot(isTRUE(all.equal(original, reordered)) ||
            isTRUE(all.equal(original, -reordered)))
}
