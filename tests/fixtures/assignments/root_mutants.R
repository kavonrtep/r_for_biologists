# Reference solution of the E10 assignment (root-mutants starter), run from the
# starter folder. Writes results/ and leaves the key objects in the environment.
suppressPackageStartupMessages({
  library(SingleCellExperiment)
  library(scuttle)
  library(scran)
  library(scater)
  library(edgeR)
})
dir.create("results", showWarnings = FALSE)

# Task 1: load, check and filter per sample.
counts <- readRDS("data/root_mutant_counts.rds")
cells <- read.csv("data/root_mutant_cells.csv")
genes <- read.csv("data/root_mutant_genes.csv")
stopifnot(identical(colnames(counts), cells$cell_id), identical(rownames(counts), genes$gene_id))
keep_cells <- cells$genotype %in% c("WT", "scr-4")
sce <- SingleCellExperiment(list(counts = counts[, keep_cells]), colData = cells[keep_cells, ],
                            rowData = genes)
qc <- perCellQCFilters(colData(sce), sum.field = "total_counts", detected.field = "detected_genes",
                       sub.fields = "pct_mito", batch = sce$sample)
discarded <- tapply(qc$discard, sce$sample, sum)
sce <- sce[, !qc$discard]

# Task 2: map the cells.
sizeFactors(sce) <- sce$total_counts / mean(sce$total_counts)
sce <- logNormCounts(sce)
hvg <- getTopHVGs(modelGeneVar(sce, block = sce$sample), n = 1000)
set.seed(2026)
sce <- fixedPCA(sce, subset.row = hvg, rank = 20)
sce <- runUMAP(sce, dimred = "PCA")
sce$genotype <- factor(sce$genotype, levels = c("WT", "scr-4"))
p <- plotReducedDim(sce, "UMAP", colour_by = "ref_lineage", other_fields = "genotype", point_size = 0.5) +
  ggplot2::facet_wrap(~ genotype)
ggplot2::ggsave("results/umap.png", p, width = 9, height = 4)
label_table <- table(sce$ref_lineage, sce$genotype)

# Task 3: composition per sample.
pb <- readRDS("data/pseudobulk_counts.rds")
pb_samples <- read.csv("data/pseudobulk_samples.csv")
pb_genes <- read.csv("data/pseudobulk_genes.csv")
stopifnot(identical(colnames(pb), pb_samples$column))
use <- pb_samples$genotype %in% c("WT", "scr-4")
n <- xtabs(n_cells ~ sample + lineage, data = pb_samples[use, ])
pct <- round(100 * prop.table(n, 1), 1)
genotype_of <- setNames(pb_samples$genotype, pb_samples$sample)
endo_pct <- tapply(pct[, "endodermis"], genotype_of[rownames(pct)], range)
long <- as.data.frame(as.table(pct))
names(long) <- c("sample", "lineage", "percent")
long$genotype <- factor(genotype_of[as.character(long$sample)], levels = c("WT", "scr-4"))
p <- ggplot2::ggplot(long, ggplot2::aes(lineage, percent, colour = genotype)) +
  ggplot2::geom_point(position = ggplot2::position_dodge(width = 0.5), size = 2)
ggplot2::ggsave("results/composition.png", p, width = 8, height = 3.5)

# Task 4: pseudobulk within cell types.
test_edger <- function(cols) {
  group <- factor(genotype_of[pb_samples$sample[match(cols, pb_samples$column)]], levels = c("WT", "scr-4"))
  y <- DGEList(pb[, cols], group = group)
  y <- normLibSizes(y[filterByExpr(y, group = group), , keep.lib.sizes = FALSE])
  design <- model.matrix(~ group)
  tab <- topTags(glmQLFTest(glmQLFit(estimateDisp(y, design), design), coef = 2), n = Inf)$table
  tab$symbol <- pb_genes$symbol[match(rownames(tab), pb_genes$gene_id)]
  tab
}
cols_for <- function(lineage) pb_samples$column[use & pb_samples$lineage == lineage & pb_samples$n_cells >= 20]
cortex <- test_edger(cols_for("cortex"))
endodermis <- test_edger(cols_for("endodermis"))
ground_genes <- c(MYB36 = "AT5G57620", CASP1 = "AT2G36100", SCR = "AT3G54220", SCL3 = "AT1G50420",
                  MGP = "AT1G03840")
cortex_ground <- cortex[ground_genes, c("symbol", "logFC", "FDR")]
write.csv(cortex, "results/cortex_scr4_vs_wt.csv")

# Task 5: cells as replicates, for comparison.
i <- sce$ref_lineage == "cortex"
lc <- as.matrix(logcounts(sce)[, i])
lc <- lc[rowSums(counts(sce)[, i] > 0) >= 10, ]
g <- sce$genotype[i] == "scr-4"
p_cells <- apply(lc, 1, function(v) suppressWarnings(wilcox.test(v[g], v[!g])$p.value))
n_cell_level <- sum(p.adjust(p_cells, "BH") < 0.05)

# Task 6: genes that change in every large cell type, and the sample correlations.
lineages <- c("cortex", "epidermis", "rootcap", "procambium", "xpp")
per_lineage <- lapply(lineages, function(l) test_edger(cols_for(l)))
n_per_lineage <- setNames(vapply(per_lineage, function(t) sum(t$FDR < 0.05), integer(1)), lineages)
everywhere <- Reduce(intersect, lapply(per_lineage, function(t) rownames(t)[t$FDR < 0.05]))
bulk <- sapply(split(pb_samples$column[use], pb_samples$sample[use]),
               function(cols) rowSums(pb[, cols, drop = FALSE]))
bulk_log <- cpm(bulk, log = TRUE)
bulk_log <- bulk_log[rowMeans(bulk_log) > 3, ]
sample_cor <- round(cor(bulk_log), 2)
