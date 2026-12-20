# Reference solution of the E1 assignment (airway-dex starter), run from the
# starter folder. Writes results/ and leaves the key objects in the environment.
suppressPackageStartupMessages(library(DESeq2))

counts <- read.csv("data/counts.csv")
samples <- read.csv("data/samples.csv")
genes <- read.csv("data/genes.csv")
m <- as.matrix(counts[, -1])
rownames(m) <- counts$gene_id

# Task 1: align and set the reference.
sheet <- samples[match(colnames(m), samples$run), ]
rownames(sheet) <- sheet$run
stopifnot(identical(rownames(sheet), colnames(m)))
sheet$treatment <- factor(sheet$treatment, levels = c("untrt", "trt"))
sheet$cell_line <- factor(sheet$cell_line)

# Task 2: two designs.
dds_simple <- DESeq(DESeqDataSetFromMatrix(m, sheet, ~ treatment), quiet = TRUE)
dds <- DESeq(DESeqDataSetFromMatrix(m, sheet, ~ cell_line + treatment), quiet = TRUE)
res_simple <- results(dds_simple, alpha = 0.05)
res <- results(dds, alpha = 0.05)
n_simple <- sum(res_simple$padj < 0.05, na.rm = TRUE)
n_blocked <- sum(res$padj < 0.05, na.rm = TRUE)

# Task 3: PCA.
vsd <- vst(dds, blind = TRUE)
pca <- plotPCA(vsd, intgroup = c("treatment", "cell_line"), returnData = TRUE)
pct <- round(100 * attr(pca, "percentVar"))

# Task 4: known glucocorticoid-responsive genes.
res_df <- data.frame(gene_id = rownames(res), as.data.frame(res))
annotated <- merge(res_df, genes[, c("gene_id", "symbol")], by = "gene_id", all.x = TRUE)
stopifnot(nrow(annotated) == nrow(res_df))
known <- c("DUSP1", "FKBP5", "KLF15", "TSC22D3", "PER1", "CRISPLD2")
known_tab <- annotated[annotated$symbol %in% known, c("symbol", "baseMean", "log2FoldChange", "padj")]
known_tab <- known_tab[match(known, known_tab$symbol), ]

# Task 5: effect size.
sig <- subset(annotated, padj < 0.05)
n_up <- sum(sig$log2FoldChange > 0); n_down <- sum(sig$log2FoldChange < 0)
n_twofold <- sum(abs(sig$log2FoldChange) >= 1)
res_lfc1 <- results(dds, lfcThreshold = 1, alpha = 0.05)
n_lfc1 <- sum(res_lfc1$padj < 0.05, na.rm = TRUE)

dir.create("results", showWarnings = FALSE)
write.csv(annotated[order(annotated$padj), ], "results/dex_results.csv", row.names = FALSE)
