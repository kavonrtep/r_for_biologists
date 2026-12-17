# Check that the project is complete before you start.
for (pkg in c("Matrix", "knitr", "rmarkdown")) {
  if (!requireNamespace(pkg, quietly = TRUE)) stop("Package ", pkg, " is not installed.", call. = FALSE)
}
files <- file.path("data", c("root_counts.rds", "root_cells.csv", "root_genes.csv"))
missing <- files[!file.exists(files)]
if (length(missing) > 0) {
  stop("Cannot find ", paste(missing, collapse = ", "),
       ". Run this script from the project folder (check getwd()).", call. = FALSE)
}
library(Matrix)
counts <- readRDS(files[1])
cells <- read.csv(files[2])
genes <- read.csv(files[3])
stopifnot(inherits(counts, "dgCMatrix"), nrow(counts) == nrow(genes), ncol(counts) == nrow(cells),
          setequal(colnames(counts), cells$cell_id))
cat("The data are present:", nrow(counts), "genes,", ncol(counts), "cells.\n")
