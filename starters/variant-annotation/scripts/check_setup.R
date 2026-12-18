# Check that the project is complete before you start.
files <- file.path("data/raw", c("genome.fa", "annotation.gff3", "calls.tsv",
                                 "candidates.csv"))
missing <- files[!file.exists(files)]
if (length(missing) > 0) {
  stop("Cannot find ", paste(missing, collapse = ", "),
       ". Run this script from the project folder (check getwd()).", call. = FALSE)
}
for (pkg in c("GenomicRanges", "Biostrings", "knitr", "rmarkdown")) {
  if (!requireNamespace(pkg, quietly = TRUE)) {
    stop("Package ", pkg, " is not installed. In a terminal on the course server, run ",
         "conda activate r-course-bioc", call. = FALSE)
  }
}
suppressPackageStartupMessages({
  library(GenomicRanges)
  library(Biostrings)
})
genome <- readDNAStringSet(files[1])
gff <- read.delim(files[2], header = FALSE, comment.char = "#",
                  col.names = c("seqid", "source", "type", "start", "end",
                                "score", "strand", "phase", "attributes"))
calls <- read.delim(files[3])
candidates <- read.csv(files[4])

genes <- gff[gff$type == "gene", ]
stopifnot(
  length(genome) == 5,
  all(calls$chrom %in% names(genome)),
  all(gff$seqid %in% names(genome)),
  all(genes$end <= width(genome)[match(genes$seqid, names(genome))]),
  nrow(candidates) == 3,
  all(candidates$gene_id %in% sub(".*ID=([^;]+).*", "\\1", genes$attributes))
)
# Every call's reference base must match the assembly.
ref_in_genome <- as.character(subseq(genome[calls$chrom], start = calls$pos, width = 1))
if (!identical(unname(ref_in_genome), calls$ref)) {
  stop("Some calls disagree with the assembly at their position.", call. = FALSE)
}
cat("The data are present: ", length(genome), " chromosomes, ",
    format(sum(width(genome)), big.mark = ","), " bp, ", nrow(genes), " genes, ",
    nrow(calls), " calls, ", nrow(candidates), " candidates.\n", sep = "")
