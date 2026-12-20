# A second, smaller simulated data set for the E1 Concepts guide and practice:
# rice roots, control or 150 mM NaCl for 6 h, three replicates each, 1,000
# genes. All identifiers are invented (OsS0001...). DESeq2 results are
# precomputed so the browser examples can plot them (webR cannot run DESeq2).
#   .conda-bioc/bin/Rscript --vanilla data-raw/e1-rna-seq/make_concepts_data.R
suppressPackageStartupMessages(library(DESeq2))
set.seed(611)
out <- "website/lessons/e1-rna-seq/data"
n <- 1000
samples <- data.frame(sample = paste0("R", 1:6),
                      treatment = rep(c("control", "salt"), each = 3))
base <- exp(rnorm(n, log(120), 1.5))
lfc <- numeric(n)
lfc[1:60] <- rnorm(60, 2.2, 0.8)
lfc[61:100] <- -abs(rnorm(40, 1.8, 0.7))
base[991:1000] <- 0.2
sf <- c(1.0, 0.6, 1.4, 0.9, 1.2, 0.75)
disp <- 0.03 + 1.5 / pmax(base, 1)
counts <- sapply(1:6, function(j) {
  mu <- sf[j] * base * 2^(lfc * (samples$treatment[j] == "salt"))
  rnbinom(n, mu = mu, size = 1 / disp)
})
ord <- sample(n)
counts <- counts[ord, ]
ids <- sprintf("OsS%04d", 1:n)
dimnames(counts) <- list(ids, samples$sample)
write.csv(data.frame(gene_id = ids, counts, check.names = FALSE),
          file.path(out, "salt_counts.csv"), row.names = FALSE)
write.csv(samples, file.path(out, "salt_samples.csv"), row.names = FALSE)

cd <- samples; rownames(cd) <- cd$sample
cd$treatment <- factor(cd$treatment, levels = c("control", "salt"))
dds <- DESeqDataSetFromMatrix(counts, cd, ~ treatment)
dds <- DESeq(dds[rowSums(counts(dds)) >= 10, ], quiet = TRUE)
res <- results(dds, alpha = 0.05)
write.csv(data.frame(gene_id = rownames(res), baseMean = round(res$baseMean, 1),
                     log2FoldChange = round(res$log2FoldChange, 3),
                     lfcSE = round(res$lfcSE, 3), pvalue = signif(res$pvalue, 3),
                     padj = signif(res$padj, 3)),
          file.path(out, "salt_results.csv"), row.names = FALSE)
cat("size factors:", round(sizeFactors(dds), 3), "\n")
cat("kept", nrow(dds), "significant", sum(res$padj < 0.05, na.rm = TRUE), "\n")
cat("NA padj", sum(is.na(res$padj)), "\n")
