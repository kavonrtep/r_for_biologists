# Reference analysis for the E1 case study: every number quoted in the prose.
#   .conda-bioc/bin/Rscript --vanilla data-raw/e1-rna-seq/case_study_reference.R
suppressPackageStartupMessages(library(DESeq2))
d <- "website/lessons/e1-rna-seq/data"
counts <- read.csv(file.path(d, "counts.csv"))
samples <- read.csv(file.path(d, "samples.csv"))
genes <- read.csv(file.path(d, "genes.csv"))
truth <- read.csv("data-raw/e1-rna-seq/truth.csv")
m <- as.matrix(counts[, -1]); rownames(m) <- counts$gene_id
cat("genes", nrow(m), "samples", ncol(m), "\n")
cat("library sizes (millions not; raw):", colSums(m), "\n")
cat("zero-count genes:", sum(rowSums(m) == 0), " rowSums < 10:", sum(rowSums(m) < 10), "\n")

is_true <- function(ids) truth$true_lfc[match(ids, truth$gene_id)] != 0
summ <- function(res, label) {
  sig <- which(res$padj < 0.05)
  tp <- sum(is_true(rownames(res)[sig]))
  cat(sprintf("%-28s sig %4d  true %4d  false %3d  NA padj %4d\n", label, length(sig), tp,
              length(sig) - tp, sum(is.na(res$padj))))
}

# 1. Wrong: the sheet used in its own order, without row names.
wrong <- samples
wrong$condition <- factor(wrong$condition, levels = c("control", "cold"))
dds_w <- DESeqDataSetFromMatrix(m, wrong, ~ condition)
dds_w <- DESeq(dds_w[rowSums(counts(dds_w)) >= 10, ], quiet = TRUE)
summ(results(dds_w, alpha = 0.05), "misaligned sheet")
cat("labels given to S01..S08:", as.character(wrong$condition), "\n")

# Right: align by sample ID.
cd <- samples[match(colnames(m), samples$sample), ]
rownames(cd) <- cd$sample
stopifnot(identical(rownames(cd), colnames(m)))
cd$run <- factor(cd$run)

# 2. Reference level.
cd_default <- cd; cd_default$condition <- factor(cd_default$condition)
cat("default levels:", levels(cd_default$condition), "\n")
dds_d <- DESeqDataSetFromMatrix(m, cd_default, ~ condition)
dds_d <- DESeq(dds_d[rowSums(counts(dds_d)) >= 10, ], quiet = TRUE)
res_d <- results(dds_d, alpha = 0.05)
cat("default resultsNames:", resultsNames(dds_d), "\n")
cat("COR15A LFC with default reference:", round(res_d["AT2G42540", "log2FoldChange"], 2), "\n")

cd$condition <- factor(cd$condition, levels = c("control", "cold"))

# 3-4. Designs.
dds1 <- DESeqDataSetFromMatrix(m, cd, ~ condition)
keep <- rowSums(counts(dds1)) >= 10
cat("kept after filter >= 10:", sum(keep), "\n")
dds1 <- DESeq(dds1[keep, ], quiet = TRUE)
res1 <- results(dds1, alpha = 0.05)
summ(res1, "~ condition")
dds2 <- DESeqDataSetFromMatrix(m, cd, ~ run + condition)
dds2 <- DESeq(dds2[keep, ], quiet = TRUE)
res2 <- results(dds2, alpha = 0.05)
summ(res2, "~ run + condition")
cat("resultsNames:", resultsNames(dds2), "\n")
print(summary(res2))
cat("size factors:", round(sizeFactors(dds2), 2), "\n")
cat("true DE genes among kept:", sum(is_true(rownames(res2))), "\n")

# 5. Markers.
mk <- c("AT4G25490","AT4G25470","AT4G25480","AT2G42540","AT1G20440","AT5G15960","AT5G52310","AT1G20450")
tab <- data.frame(gene_id = mk, lfc = round(res2[mk, "log2FoldChange"], 2),
                  padj = signif(res2[mk, "padj"], 2), true = truth$true_lfc[match(mk, truth$gene_id)])
print(tab)

# 6. VST and PCA.
vsd <- vst(dds2, blind = TRUE)
pca <- plotPCA(vsd, intgroup = c("condition", "run"), returnData = TRUE)
cat("PCA % variance:", round(100 * attr(pca, "percentVar")), "\n")
print(pca[, c("PC1", "PC2", "condition", "run")])
# Remove the run effect for display only.
a <- limma_free <- assay(vsd)
# 7. Annotation join.
res_df <- data.frame(gene_id = rownames(res2), as.data.frame(res2))
joined <- merge(res_df, genes, by = "gene_id", all.x = TRUE)
cat("rows before join", nrow(res_df), "after", nrow(joined), "\n")
cat("genes with a symbol:", sum(!is.na(joined$symbol)), "\n")
# 8. Effect size versus significance.
sig <- subset(res_df, padj < 0.05)
cat("significant with |LFC| < 0.5:", sum(abs(sig$log2FoldChange) < 0.5), "\n")
cat("significant with |LFC| >= 1:", sum(abs(sig$log2FoldChange) >= 1), "\n")
cat("up", sum(sig$log2FoldChange > 0), "down", sum(sig$log2FoldChange < 0), "\n")
# Independent filtering and outliers.
cat("NA pvalue (all-zero or outlier):", sum(is.na(res2$pvalue)), " NA padj only:", sum(is.na(res2$padj) & !is.na(res2$pvalue)), "\n")
cat("filter threshold (mean count):", round(metadata(res2)$filterThreshold, 2), "\n")

# Tables for the browser examples (webR cannot run DESeq2).
out <- data.frame(gene_id = rownames(res2),
                  baseMean = round(res2$baseMean, 1),
                  log2FoldChange = round(res2$log2FoldChange, 3),
                  lfcSE = round(res2$lfcSE, 3),
                  pvalue = signif(res2$pvalue, 3),
                  padj = signif(res2$padj, 3))
write.csv(out, file.path(d, "results.csv"), row.names = FALSE)
top <- head(order(res2$padj), 30)
v <- round(assay(vsd)[top, ], 2)
write.csv(data.frame(gene_id = rownames(v), v, check.names = FALSE), file.path(d, "vst_top30.csv"), row.names = FALSE)
cat("wrote results.csv and vst_top30.csv\n")
