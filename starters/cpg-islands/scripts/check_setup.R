# Check that the project is complete before you start.
fasta <- "data/raw/contig_7.fa"
if (!file.exists(fasta)) {
  stop("Missing: ", fasta, ". Run this script from the project folder (check getwd()).")
}
lines <- readLines(fasta)
stopifnot(startsWith(lines[1], ">"), length(lines) == 168)
cat("The sequence file is present:", length(lines) - 1, "sequence lines.\n")
