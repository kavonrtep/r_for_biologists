# Check that the project is complete before you start.
for (pkg in c("SingleCellExperiment", "scuttle", "scran", "scater", "edgeR", "ggplot2", "Matrix")) {
  if (!requireNamespace(pkg, quietly = TRUE)) {
    stop("Package ", pkg, " is not installed. On the course server, run conda activate r-course-bioc first.",
         call. = FALSE)
  }
}
files <- file.path("data", c("root_mutant_counts.rds", "root_mutant_cells.csv", "root_mutant_genes.csv",
                             "pseudobulk_counts.rds", "pseudobulk_samples.csv", "pseudobulk_genes.csv"))
missing <- files[!file.exists(files)]
if (length(missing) > 0) {
  stop("Cannot find ", paste(missing, collapse = ", "),
       ". Run this script from the project folder (check getwd()).", call. = FALSE)
}
suppressPackageStartupMessages(library(Matrix))
counts <- readRDS(files[1])
cells <- read.csv(files[2])
genes <- read.csv(files[3])
pb <- readRDS(files[4])
pb_samples <- read.csv(files[5])
stopifnot(identical(colnames(counts), cells$cell_id), identical(rownames(counts), genes$gene_id),
          identical(colnames(pb), pb_samples$column))
cat("The data are present:", ncol(counts), "cells,", nrow(counts), "genes,",
    length(unique(cells$sample)), "samples.\n")
