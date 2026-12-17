# The contract for fold_change(), written before the function.
# Run from the project folder: Rscript --vanilla tests/test_fold_change.R
suppressPackageStartupMessages(library(dplyr))
source("R/fold_change.R")

# Toy input worked by hand in PLAN.md: one well per sample and gene.
toy_wells <- data.frame(sample = c("c", "c", "t", "t"),
                        gene = c("REF", "GENE", "REF", "GENE"),
                        ct = c(20, 30, 20, 27))
toy_samples <- data.frame(sample = c("c", "t"), condition = c("control", "treated"))
fc <- fold_change(toy_wells, toy_samples, reference = "REF")

stopifnot(
  "one row per sample and target gene" = nrow(fc) == 2,
  "reference gene removed" = !"REF" %in% fc$gene,
  "control fold change is 1" = isTRUE(all.equal(fc$fold[fc$sample == "c"], 1)),
  "treated fold change is 8" = isTRUE(all.equal(fc$fold[fc$sample == "t"], 8))
)

# Technical wells are averaged before the comparison: two wells per sample and gene.
toy_wells2 <- data.frame(sample = rep(c("c", "t"), each = 4),
                         gene = rep(rep(c("REF", "GENE"), each = 2), 2),
                         ct = c(19.9, 20.1, 29.8, 30.2, 20, 20, 26.9, 27.1))
fc2 <- fold_change(toy_wells2, toy_samples, reference = "REF")
stopifnot(
  "technical wells averaged: one row per sample" = nrow(fc2) == 2,
  "treated fold change is 8 with duplicate wells" =
    isTRUE(all.equal(fc2$fold[fc2$sample == "t"], 8))
)
cat("All fold-change tests passed.\n")
