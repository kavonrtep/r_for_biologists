# Small slice of the root-tip subset for the module 8 Concepts guide:
# 40 cells with less than 5% mitochondrial reads from each of four lineages, 40 genes.
# Run from the repository root: Rscript data-raw/root-atlas/make_concepts_slice.R
suppressPackageStartupMessages(library(Matrix))
A <- "website/assets/root-atlas"
m <- readRDS(file.path(A, "root_counts.rds")); cells <- read.csv(file.path(A, "root_cells.csv")); genes <- read.csv(file.path(A, "root_genes.csv"))
set.seed(88)
lin <- c("rootcap", "cortex", "endodermis", "epidermis")
keep <- unlist(lapply(lin, function(l) sample(which(cells$lineage == l & cells$pct_mito < 5), 40)))
sym <- setNames(ifelse(is.na(genes$symbol) | !grepl("^[A-Za-z][A-Za-z0-9.]*$", genes$symbol), genes$gene_id, genes$symbol), genes$gene_id)
lib <- cells$total_counts
logm <- log1p(t(t(as.matrix(m[, keep])) / lib[keep] * 1e4))
# genes: known markers + the most variable among these cells, expressed in >= 10% of cells
expressed <- rowMeans(m[, keep] > 0) >= 0.1
v <- apply(logm, 1, var); v[!expressed] <- -1
mk <- genes$gene_id[genes$known_marker & genes$symbol %in% c("SMB","BRN1","MYB36","CASP1","SCR","COBL9","EXPA7","GL2","WER","WOX5")]
sel <- union(mk, names(sort(v, decreasing = TRUE))[1:40])
sel <- sel[1:40]
out <- data.frame(cell = cells$cell_id[keep], lineage = cells$lineage[keep], total_counts = lib[keep],
                  as.matrix(t(m[sel, keep])), check.names = FALSE)
names(out)[-(1:3)] <- make.unique(unname(sym[sel]))
write.csv(out, "website/lessons/08-statistics-reporting/data/root_slice.csv", row.names = FALSE)
cat(dim(out), "\n"); print(names(out)[-(1:3)])
