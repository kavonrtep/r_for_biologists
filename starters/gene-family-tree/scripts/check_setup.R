# Check that the project is complete before you start.
for (pkg in c("ape", "phangorn", "ggtree", "ggplot2")) {
  if (!requireNamespace(pkg, quietly = TRUE)) {
    stop("Package ", pkg, " is not installed. On the course server, run conda activate r-course-bioc first.",
         call. = FALSE)
  }
}
files <- file.path("data", c("ntl_alignment.fasta", "ntl_genes.csv"))
missing <- files[!file.exists(files)]
if (length(missing) > 0) {
  stop("Cannot find ", paste(missing, collapse = ", "),
       ". Run this script from the project folder (check getwd()).", call. = FALSE)
}
aln <- ape::read.FASTA(files[1])
genes <- read.csv(files[2])
cat("The data are present:", length(aln), "sequences of", ncol(as.matrix(aln)), "sites,",
    nrow(genes), "rows of gene data.\n")
