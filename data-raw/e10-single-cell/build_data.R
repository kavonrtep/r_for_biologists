# Build the extension E10 data from nine root samples of Shahan et al. (2022).
#
# Source: GEO series GSE152766, the per-sample matrices GSM*_mtx.tar.gz
# (spliced counts, filtered barcodes). See README.md for the samples, the
# citation and how to download them.
#
# Needs Matrix, SingleCellExperiment, scuttle, scran, edgeR and org.At.tair.db,
# and the root-tip subset of module 8 (website/assets/root-atlas/) as the
# reference for cell labels.
#
# Usage: Rscript build_data.R GEO_DIR OUT_DIR
#   GEO_DIR holds one folder per sample, as unpacked from GEO (sc_51/sc_51_mtx/...).

suppressPackageStartupMessages({
  library(Matrix)
  library(SingleCellExperiment)
  library(scuttle)
  library(scran)
  library(edgeR)
  library(org.At.tair.db)
})

args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 2, dir.exists(args[1]))
geo_dir <- args[1]
out_dir <- args[2]
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)
atlas_dir <- "website/assets/root-atlas"
stopifnot(dir.exists(atlas_dir))

cells_per_sample <- 400
n_variable_genes <- 2000
set.seed(2026)

# Sample names follow the paper's. Plants of each sample were grown, dissected
# and sequenced together; the grouping into batches below is not in GEO.
samples <- data.frame(
  sample = c("sc_30", "sc_31", "sc_51", "sc_37", "sc_40", "sc_52", "sc_53", "sc_25", "sc_36"),
  genotype = c("WT", "WT", "WT", "WT", "WT", "shr-2", "shr-2", "scr-4", "scr-4"),
  gsm = c("GSM4626001", "GSM4626002", "GSM4626006", "GSM4626004", "GSM4626005",
          "GSM4626007", "GSM4626008", "GSM4626000", "GSM4626003")
)

# ---- Read the matrices -------------------------------------------------------
read_sample <- function(s) {
  d <- file.path(geo_dir, s, paste0(s, "_mtx"), "spliced_counts_filtered")
  m <- as(readMM(file.path(d, "matrix.mtx")), "CsparseMatrix")
  rownames(m) <- read.delim(file.path(d, "genes.tsv"), header = FALSE)$V1
  colnames(m) <- read.delim(file.path(d, "barcodes.tsv"), header = FALSE)$V1
  stopifnot(all(m@x == round(m@x)))
  m
}
mats <- lapply(samples$sample, read_sample)
genes_all <- Reduce(intersect, lapply(mats, rownames))
counts <- do.call(cbind, lapply(mats, function(m) m[genes_all, ]))
sample_of <- rep(samples$sample, vapply(mats, ncol, integer(1)))
barcode <- colnames(counts)
colnames(counts) <- paste0(sample_of, "_", barcode)
rm(mats)
invisible(gc())

# ---- Quality metrics on all genes -------------------------------------------
mito <- grepl("^ATMG", genes_all)
plastid <- grepl("^ATCG", genes_all)
total <- colSums(counts)
qc <- data.frame(
  sample = sample_of,
  barcode = barcode,
  total_counts = as.integer(total),
  detected_genes = as.integer(colSums(counts > 0)),
  pct_mito = round(100 * colSums(counts[mito, ]) / total, 2),
  pct_plastid = round(100 * colSums(counts[plastid, ]) / total, 2)
)
qc$genotype <- samples$genotype[match(qc$sample, samples$sample)]

# ---- Reference labels from the module 8 root-tip subset ----------------------
# Spearman correlation of each cell's log-normalised expression with the mean
# profile of each of the authors' lineages in Oliva and Lister (2025), on the
# variable genes and known markers both data sets share.
ref <- readRDS(file.path(atlas_dir, "root_counts.rds"))
ref_cells <- read.csv(file.path(atlas_dir, "root_cells.csv"))
ref_genes <- read.csv(file.path(atlas_dir, "root_genes.csv"))
use <- intersect(ref_genes$gene_id[!is.na(ref_genes$variable_rank) | ref_genes$known_marker],
                 genes_all)
log_norm <- function(m, lib) log1p(t(t(as.matrix(m)) / lib * 1e4))
ref_log <- log_norm(ref[use, ], ref_cells$total_counts)
centroids <- sapply(split(seq_len(ncol(ref_log)), ref_cells$lineage),
                    function(i) rowMeans(ref_log[, i]))
qc$ref_lineage <- NA_character_
qc$ref_score <- NA_real_
for (start in seq(1, ncol(counts), 5000)) {
  idx <- start:min(start + 4999, ncol(counts))
  r <- cor(log_norm(counts[use, idx], total[idx]), centroids, method = "spearman")
  qc$ref_lineage[idx] <- colnames(centroids)[max.col(r, ties.method = "first")]
  qc$ref_score[idx] <- round(apply(r, 1, max), 3)
}
rm(ref, ref_log)
invisible(gc())

# ---- Pseudobulk counts from every cell that passes QC ------------------------
# The same thresholds as the case study: at least 500 detected genes and
# under 5% mitochondrial reads.
pass <- qc$detected_genes >= 500 & qc$pct_mito < 5
key <- factor(paste(qc$sample, qc$ref_lineage, sep = ".")[pass])
pb <- counts[, pass] %*% sparse.model.matrix(~ 0 + key)
colnames(pb) <- levels(key)
pb <- as.matrix(pb)
pb <- pb[rowSums(pb) >= 20, ]
storage.mode(pb) <- "integer"
pb_samples <- data.frame(
  column = colnames(pb),
  sample = sub("\\..*$", "", colnames(pb)),
  lineage = sub("^[^.]*\\.", "", colnames(pb)),
  n_cells = as.integer(table(key)[colnames(pb)])
)
pb_samples$genotype <- samples$genotype[match(pb_samples$sample, samples$sample)]

# ---- Choose genes for the cell-level file ------------------------------------
# On up to 1,500 passing cells per sample, which keeps memory use modest.
hvg_cells <- sort(unlist(lapply(split(which(pass), qc$sample[pass]), function(i) {
  if (length(i) <= 1500) i else sample(i, 1500)
})))
sce <- logNormCounts(SingleCellExperiment(list(counts = counts[, hvg_cells])))
hvg <- getTopHVGs(modelGeneVar(sce, block = qc$sample[hvg_cells]), n = n_variable_genes)
rm(sce)
invisible(gc())

markers <- c(
  SCR = "AT3G54220", SHR = "AT4G37650", MYB36 = "AT5G57620", CASP1 = "AT2G36100",
  SCL3 = "AT1G50420", MGP = "AT1G03840", CYCD6.1 = "AT4G03270", JKD = "AT5G03150",
  NUC = "AT5G44160", WER = "AT5G14750", GL2 = "AT1G79840", COBL9 = "AT5G49270",
  EXPA7 = "AT1G12560", SMB = "AT1G79580", FEZ = "AT1G26870", BRN1 = "AT1G33280",
  VND7 = "AT1G71930", APL = "AT1G79430", SUC2 = "AT1G22710", TMO5 = "AT3G25710",
  PLT1 = "AT3G20840", WOX5 = "AT3G11260", PHB = "AT2G34710"
)
markers <- markers[markers %in% genes_all]
keep_genes <- genes_all[genes_all %in% c(hvg, markers, genes_all[mito], genes_all[plastid])]

# ---- Sample cells for the cell-level file ------------------------------------
# All barcodes are candidates, so the low-quality cells stay at their rate.
picked <- sort(unlist(lapply(split(seq_len(nrow(qc)), qc$sample), function(i) {
  if (length(i) <= cells_per_sample) i else sample(i, cells_per_sample)
})))
cell_ids <- sprintf("c%04d", seq_along(picked))
cells <- data.frame(cell_id = cell_ids, qc[picked, c("sample", "genotype", "barcode",
                    "total_counts", "detected_genes", "pct_mito", "pct_plastid",
                    "ref_lineage", "ref_score")])
sub <- counts[keep_genes, picked]
colnames(sub) <- cell_ids
sub <- as(sub, "CsparseMatrix")

symbol <- mapIds(org.At.tair.db, keep_genes, "SYMBOL", "TAIR", multiVals = "first")
symbol[match(markers, keep_genes)] <- sub("\\.", ";", names(markers))
gene_table <- data.frame(
  gene_id = keep_genes,
  symbol = unname(symbol),
  known_marker = keep_genes %in% markers,
  variable_rank = match(keep_genes, hvg),
  mitochondrial = grepl("^ATMG", keep_genes),
  plastid = grepl("^ATCG", keep_genes)
)
pb_symbol <- mapIds(org.At.tair.db, rownames(pb), "SYMBOL", "TAIR", multiVals = "first")
pb_symbol[match(markers, rownames(pb), nomatch = 0)] <-
  sub("\\.", ";", names(markers))[markers %in% rownames(pb)]
pb_genes <- data.frame(gene_id = rownames(pb), symbol = unname(pb_symbol))

stopifnot(identical(cells$cell_id, colnames(sub)), identical(gene_table$gene_id, rownames(sub)),
          identical(pb_samples$column, colnames(pb)))

saveRDS(sub, file.path(out_dir, "root_mutant_counts.rds"), compress = "xz")
write.csv(cells, file.path(out_dir, "root_mutant_cells.csv"), row.names = FALSE)
write.csv(gene_table, file.path(out_dir, "root_mutant_genes.csv"), row.names = FALSE)
saveRDS(pb, file.path(out_dir, "pseudobulk_counts.rds"), compress = "xz")
write.csv(pb_samples, file.path(out_dir, "pseudobulk_samples.csv"), row.names = FALSE)
write.csv(pb_genes, file.path(out_dir, "pseudobulk_genes.csv"), row.names = FALSE)

cat(sprintf("Cells: %d barcodes in total, %d pass QC, %d kept for the cell-level file.\n",
            nrow(qc), sum(pass), length(picked)))
cat(sprintf("Genes: %d in the cell-level file, %d in the pseudobulk file.\n",
            nrow(sub), nrow(pb)))
print(round(100 * prop.table(table(qc$sample[pass], qc$ref_lineage[pass]), 1), 1))
