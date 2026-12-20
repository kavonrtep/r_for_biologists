# Check that the project is complete before you start.
for (pkg in c("ggplot2", "patchwork")) {
  if (!requireNamespace(pkg, quietly = TRUE)) {
    stop("Package ", pkg, " is not installed. On the course server, run conda activate r-course-bioc first.",
         call. = FALSE)
  }
}
files <- file.path("data", c("genes.gff3", "atac_root.bedGraph", "atac_leaf.bedGraph",
                             "rna_root.bedGraph", "rna_leaf.bedGraph", "association.csv"))
missing <- files[!file.exists(files)]
if (length(missing) > 0) {
  stop("Cannot find ", paste(missing, collapse = ", "),
       ". Run this script from the project folder (check getwd()).", call. = FALSE)
}
gff <- read.delim(files[1], header = FALSE, comment.char = "#")
bins <- vapply(files[2:5], function(f) nrow(read.delim(f, header = FALSE)), 0)
assoc <- read.csv(files[6])
stopifnot(ncol(gff) == 9, length(unique(bins)) == 1)
cat("The data are present:", sum(gff$V3 == "gene"), "genes,", bins[1], "bins per signal track,",
    nrow(assoc), "variants.\n")
