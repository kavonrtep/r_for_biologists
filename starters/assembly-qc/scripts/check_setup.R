x <- read.delim("data/lengths.tsv")
stopifnot(identical(names(x), c("contig", "bases")), nrow(x) == 3,
          anyDuplicated(x$contig) == 0L, all(x$bases > 0))
message("The three synthetic contig lengths are ready.")
