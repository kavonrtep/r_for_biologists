# Check that the project is complete before you start.
for (pkg in c("shiny", "bslib", "ggplot2", "Matrix", "testthat")) {
  if (!requireNamespace(pkg, quietly = TRUE)) stop("Package ", pkg, " is not installed.", call. = FALSE)
}
files <- c("app.R", file.path("data", c("root_counts.rds", "root_cells.csv", "root_genes.csv")))
missing <- files[!file.exists(files)]
if (length(missing) > 0) {
  stop("Cannot find ", paste(missing, collapse = ", "),
       ". Run this script from the project folder (check getwd()).", call. = FALSE)
}
library(Matrix)
counts <- readRDS(files[2])
cells <- read.csv(files[3])
genes <- read.csv(files[4])
stopifnot(inherits(counts, "dgCMatrix"), nrow(counts) == nrow(genes), ncol(counts) == nrow(cells),
          setequal(colnames(counts), cells$cell_id))
cat("The data are present:", nrow(counts), "genes,", ncol(counts), "cells.\n")
cat("Shiny", as.character(packageVersion("shiny")), "and bslib", as.character(packageVersion("bslib")),
    "are installed.\n")
