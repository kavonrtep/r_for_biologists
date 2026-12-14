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
# FASTA imports preserve record identifiers and exact match coordinates.
local({
  fasta <- tempfile(fileext = ".fa")
  on.exit(unlink(fasta))
  writeLines(c(">short_record", "TTACGAAA", ">ambiguous_record", "ACNGC"), fasta)
  records <- readDNAStringSet(fasta)
  hit <- matchPattern("ACG", records[[1]], fixed = TRUE)
  stopifnot(identical(names(records), c("short_record", "ambiguous_record")),
            identical(start(hit), 3L), identical(end(hit), 5L),
            length(matchPattern("ACG", records[[2]], fixed = TRUE)) == 0L,
            as.character(reverseComplement(records[[1]])) == "TTTCGTAA")
})

# Identical positions on another reference and adjacent ranges give zero hits.
query <- GRanges("toy1", IRanges(1, 3), strand = "+", id = "Q")
subjects <- GRanges(c("toy1", "toy1", "toy2"), IRanges(c(4, 3, 1), c(5, 5, 3)),
                    strand = c("+", "-", "+"), id = c("adjacent", "shared", "other_reference"))
hits <- findOverlaps(query, subjects, ignore.strand = TRUE)
overlap <- pintersect(ranges(query)[queryHits(hits)], ranges(subjects)[subjectHits(hits)])
stopifnot(identical(mcols(subjects)$id[subjectHits(hits)], "shared"),
          identical(width(overlap), 1L), length(findOverlaps(query, subjects)) == 0L)

# Metadata row order cannot alter the habitat assignment of a given tree tip.
tree <- ape::read.tree(text = "((A:1,B:1):2,(C:2,D:2):1);")
sites <- data.frame(id = c("D", "B", "A", "C"), habitat = c("ridge", "bank", "ridge", "bank"))
matched <- sites[match(tree$tip.label, sites$id), ]
paths <- cophenetic(tree)
stopifnot(identical(matched$id, tree$tip.label),
          identical(matched$habitat, c("ridge", "bank", "bank", "ridge")),
          identical(unname(paths["A", c("B", "C")]), c(2, 6)))

sessionInfo()
