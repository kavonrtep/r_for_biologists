#!/usr/bin/env Rscript
# Build the browser data for module 12 (the single-cell explorer) from the
# root-tip subset in website/assets/root-atlas (see data-raw/root-atlas).
# Run from the repository root.
#
# webR has no Matrix package by default, so the pages use a small dense table:
#   cells.csv          the 1,980 cells, in the shuffled row order of the
#                      module 8 starter (not the order of the count columns)
#   marker_counts.csv  raw counts of 25 genes: the 19 known markers, the four
#                      genes named H3.1 and the two named RPL16; one row per
#                      gene, one column per cell in the order cell0001..cell1980
#   genes.csv          those 25 genes: gene_id, symbol, known_marker
#
# The assignment starter (starters/cell-explorer) uses the full sparse files.

suppressPackageStartupMessages(library(Matrix))
a <- "website/assets/root-atlas"
out <- "website/lessons/12-shiny/data"
counts <- readRDS(file.path(a, "root_counts.rds"))
genes <- read.csv(file.path(a, "root_genes.csv"))
shuffled <- read.csv("starters/root-cells/data/root_cells.csv")

keep <- genes$known_marker | genes$symbol %in% c("H3.1", "RPL16")
sub <- genes[keep, c("gene_id", "symbol", "known_marker")]
sub <- sub[order(!sub$known_marker, sub$symbol, sub$gene_id), ]
m <- as.matrix(counts[sub$gene_id, ])
storage.mode(m) <- "integer"

cells <- shuffled[, c("cell_id", "lineage", "umap_1", "umap_2", "total_counts", "pct_mito")]
stopifnot(setequal(cells$cell_id, colnames(m)), !identical(cells$cell_id, colnames(m)))

write.csv(cells, file.path(out, "cells.csv"), row.names = FALSE)
write.csv(data.frame(gene_id = rownames(m), m, check.names = FALSE),
          file.path(out, "marker_counts.csv"), row.names = FALSE)
write.csv(sub, file.path(out, "genes.csv"), row.names = FALSE)
cat("cells:", nrow(cells), "| genes:", nrow(m), "\n")
