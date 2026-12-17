# Build the course subset of an Arabidopsis root-tip single-cell RNA-seq sample.
#
# Source: object_RL4209_col_through_agar.rds, Zenodo record 17411065
# ("Single-cell atlas of the Arabidopsis root tip - part 2", CC BY 4.0),
# md5 18390bc2588b26ed45019b30cad4094e. See README.md for the citation.
#
# Needs SeuratObject, Matrix, SingleCellExperiment, scuttle, scran and
# org.At.tair.db. These are not part of the course environment; use a separate one.
#
# Usage: Rscript build_subset.R SOURCE.rds OUTDIR

suppressPackageStartupMessages({
  library(SeuratObject)
  library(Matrix)
  library(SingleCellExperiment)
  library(scuttle)
  library(scran)
  library(org.At.tair.db)
})

args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 2, file.exists(args[1]))
source_file <- args[1]
out_dir <- args[2]
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

cells_per_lineage <- 220
n_variable_genes <- 1500
set.seed(2026)

# ---- Read the published object -------------------------------------------
obj <- readRDS(source_file)
counts <- LayerData(obj, assay = "RNA", layer = "counts")
meta <- obj[[]]
umap <- Embeddings(obj, "ref.umap")
rm(obj)
stopifnot(identical(colnames(counts), rownames(meta)),
          identical(colnames(counts), rownames(umap)),
          all(counts@x == round(counts@x)))

# ---- Quality metrics from the whole transcriptome ------------------------
mito <- grepl("^ATMG", rownames(counts))
plastid <- grepl("^ATCG", rownames(counts))
total <- colSums(counts)
qc <- data.frame(
  total_counts = as.integer(total),
  detected_genes = as.integer(colSums(counts > 0)),
  pct_mito = round(100 * colSums(counts[mito, ]) / total, 2),
  pct_plastid = round(100 * colSums(counts[plastid, ]) / total, 2)
)

# ---- Sample cells: the same number from each lineage ---------------------
# Equal numbers keep the rare lineages (xylem, phloem) visible in a small
# subset. Sampling is random within a lineage, so low-quality cells stay at
# their original rate.
lineage <- meta$predicted.lineage
keep <- unlist(lapply(split(seq_along(lineage), lineage), function(i) {
  if (length(i) <= cells_per_lineage) i else sample(i, cells_per_lineage)
}))
keep <- sort(keep)

# ---- Choose genes ---------------------------------------------------------
# Variable genes are chosen on all cells of the sample, so the choice does not
# depend on the random subset.
sce_all <- logNormCounts(SingleCellExperiment(list(counts = counts)))
gene_var <- modelGeneVar(sce_all)
hvg <- getTopHVGs(gene_var, n = n_variable_genes)

# Known root cell-type markers, from the literature.
markers <- c(
  SCR = "AT3G54220", SHR = "AT4G37650", MYB36 = "AT5G57620", CASP1 = "AT2G36100",
  WER = "AT5G14750", GL2 = "AT1G79840", COBL9 = "AT5G49270", EXPA7 = "AT1G12560",
  RSL4 = "AT1G27740", SMB = "AT1G79580", FEZ = "AT1G26870", BRN1 = "AT1G33280",
  VND7 = "AT1G71930", VND6 = "AT5G62380", APL = "AT1G79430", SUC2 = "AT1G22710",
  TMO5 = "AT3G25710", PLT1 = "AT3G20840", WOX5 = "AT3G11260"
)
markers <- markers[markers %in% rownames(counts)]

# The strongest data-driven markers of each authors' cell type.
identity <- meta$predicted.identity
found <- findMarkers(sce_all, groups = identity, test.type = "wilcox",
                     direction = "up", pval.type = "some")
top_by_identity <- unique(unlist(lapply(found, function(tab) head(rownames(tab), 5))))

genes <- union(union(hvg, markers), union(top_by_identity, rownames(counts)[mito]))
genes <- rownames(counts)[rownames(counts) %in% genes]   # keep genome order

# ---- Gene table -----------------------------------------------------------
symbol <- mapIds(org.At.tair.db, genes, "SYMBOL", "TAIR", multiVals = "first")
symbol[match(markers, genes)] <- names(markers)
gene_table <- data.frame(
  gene_id = genes,
  symbol = unname(symbol),
  known_marker = genes %in% markers,
  variable_rank = match(genes, hvg),
  mitochondrial = grepl("^ATMG", genes)
)

# ---- Cell table -----------------------------------------------------------
cell_ids <- sprintf("cell%04d", seq_along(keep))
cell_table <- data.frame(
  cell_id = cell_ids,
  barcode = colnames(counts)[keep],
  lineage = lineage[keep],
  cell_type = identity[keep],
  label_score = round(meta$predicted.identity.score[keep], 3),
  umap_1 = round(umap[keep, 1], 3),
  umap_2 = round(umap[keep, 2], 3),
  qc[keep, ]
)

sub <- counts[genes, keep]
colnames(sub) <- cell_ids
sub <- as(sub, "CsparseMatrix")

stopifnot(nrow(cell_table) == ncol(sub), identical(gene_table$gene_id, rownames(sub)))

saveRDS(sub, file.path(out_dir, "root_counts.rds"), compress = "xz")
write.csv(cell_table, file.path(out_dir, "root_cells.csv"), row.names = FALSE)
write.csv(gene_table, file.path(out_dir, "root_genes.csv"), row.names = FALSE)

cat(sprintf("Kept %d cells and %d genes (%d variable, %d known markers, %d mitochondrial).\n",
            ncol(sub), nrow(sub), sum(!is.na(gene_table$variable_rank)),
            sum(gene_table$known_marker), sum(gene_table$mitochondrial)))
print(table(cell_table$lineage))
print(sessionInfo()$otherPkgs |> names())
