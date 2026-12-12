library(Biostrings)
library(GenomicRanges)

# Five invented characters; choose the denominator explicitly.
toy <- DNAStringSet(c(example = "ACNGC", unknown = "NNNN"))
counts <- letterFrequency(toy, c("A", "C", "G", "T"))
known <- rowSums(counts)
gc <- rowSums(counts[, c("C", "G"), drop = FALSE])
fraction <- rep(NA_real_, length(toy))
fraction[known > 0] <- gc[known > 0] / known[known > 0]
stopifnot(isTRUE(all.equal(unname(fraction), c(0.75, NA_real_))))

# Convert a pair of invented BED intervals to one-based closed ranges.
to_range <- function(start0, end0) {
  stopifnot(length(start0) == length(end0), all(start0 >= 0), all(end0 > start0))
  GRanges("toy", IRanges(start = start0 + 1L, end = end0), strand = "*")
}
left <- to_range(0L, 3L)
adjacent <- to_range(3L, 5L)
shared <- to_range(2L, 5L)
stopifnot(width(left) == 3L,
          countOverlaps(left, adjacent, ignore.strand = TRUE) == 0L,
          countOverlaps(left, shared, ignore.strand = TRUE) == 1L,
          width(intersect(left, shared)) == 1L)
sessionInfo()
