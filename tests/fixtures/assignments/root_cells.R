# Reference solution for the module 8 assignment (starter root-cells), run from the
# project folder. It writes results/ and leaves the key objects in the environment.
library(Matrix)

counts <- readRDS("data/root_counts.rds")
cells <- read.csv("data/root_cells.csv")
genes <- read.csv("data/root_genes.csv")

# Align the cell table with the matrix columns (the table is in a different order).
stopifnot(setequal(cells$cell_id, colnames(counts)), !anyDuplicated(cells$cell_id),
          identical(genes$gene_id, rownames(counts)))
cells <- cells[match(colnames(counts), cells$cell_id), ]
stopifnot(identical(cells$cell_id, colnames(counts)))

# Task 1: quality control on the mitochondrial fraction.
mito_cutoff <- 5
keep <- cells$pct_mito <= mito_cutoff
removed_by_lineage <- table(cells$lineage[!keep])
counts <- counts[, keep]
cells <- cells[keep, ]

# Task 3: normalise with the library size of the whole transcriptome, log-transform,
# choose variable nuclear genes, PCA, Ward clustering.
normalise_log <- function(counts, library_size, scale_to = 1e4) {
  stopifnot(ncol(counts) == length(library_size), all(library_size > 0))
  log1p(t(t(as.matrix(counts)) / library_size * scale_to))
}
logx <- normalise_log(counts, cells$total_counts)
nuclear <- !genes$mitochondrial
gene_var <- apply(logx[nuclear, ], 1, var)
variable <- names(sort(gene_var, decreasing = TRUE))[1:500]
pca <- prcomp(t(logx[variable, ]), center = TRUE, scale. = TRUE)
variance_explained <- pca$sdev^2 / sum(pca$sdev^2)
n_pcs <- 15
tree <- hclust(dist(pca$x[, 1:n_pcs]), method = "ward.D2")
k <- 9
cluster <- cutree(tree, k = k)
agreement <- table(cluster = cluster, lineage = cells$lineage)

# Task 4: mean log expression of the known markers in each cluster.
symbol <- setNames(genes$symbol, genes$gene_id)
marker_ids <- genes$gene_id[genes$known_marker]
marker_ids <- marker_ids[rowSums(counts[marker_ids, ]) > 0]   # FEZ is not detected in these cells
marker_means <- sapply(split(seq_along(cluster), cluster), function(i) rowMeans(logx[marker_ids, i, drop = FALSE]))
rownames(marker_means) <- symbol[marker_ids]

# Task 5: each marker in its top cluster against all other cells (Wilcoxon), BH over the markers.
marker_tests <- do.call(rbind, lapply(marker_ids, function(g) {
  top <- as.integer(colnames(marker_means)[which.max(marker_means[symbol[g], ])])
  inside <- cluster == top
  data.frame(gene_id = g, symbol = symbol[[g]], cluster = top,
             mean_in = mean(logx[g, inside]), mean_out = mean(logx[g, !inside]),
             p = wilcox.test(logx[g, inside], logx[g, !inside], exact = FALSE)$p.value)
}))
marker_tests$fdr <- p.adjust(marker_tests$p, method = "BH")

dir.create("results", showWarnings = FALSE)
write.csv(data.frame(cell_id = cells$cell_id, cluster = cluster, lineage = cells$lineage,
                     PC1 = pca$x[, 1], PC2 = pca$x[, 2]),
          "results/clusters.csv", row.names = FALSE)
write.csv(marker_tests, "results/marker_tests.csv", row.names = FALSE)
png("results/pca_clusters.png", width = 1600, height = 1200, res = 200)
plot(pca$x[, 1], pca$x[, 2], col = cluster, pch = 16, cex = 0.6,
     xlab = sprintf("PC1 (%.1f%%)", 100 * variance_explained[1]),
     ylab = sprintf("PC2 (%.1f%%)", 100 * variance_explained[2]))
dev.off()
