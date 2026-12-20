# Build the data of the airway-dex starter (E1 assignment) from the Bioconductor
# airway data package (Love, LGPL; the data are from Himes et al. 2014, PLoS ONE
# 9: e99625, CC BY 4.0, GEO GSE52778).
#
#   curl -O https://bioconductor.org/packages/release/data/experiment/src/contrib/airway_1.34.0.tar.gz
#   tar xzf airway_1.34.0.tar.gz airway/data/airway.RData
#   .conda-bioc/bin/Rscript --vanilla data-raw/e1-rna-seq/make_airway_starter.R airway/data/airway.RData
#
# Keeps genes with at least 10 reads over the 8 samples, so the starter stays
# small; the README says so. The sample sheet keeps the GEO run order.
suppressPackageStartupMessages(library(SummarizedExperiment))
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 1, file.exists(args[1]))
load(args[1])
out <- "starters/airway-dex/data"
dir.create(out, recursive = TRUE, showWarnings = FALSE)

m <- assay(airway)
m <- m[rowSums(m) >= 10, ]
write.csv(data.frame(gene_id = rownames(m), m, check.names = FALSE),
          file.path(out, "counts.csv"), row.names = FALSE)

cd <- as.data.frame(colData(airway))
samples <- data.frame(run = cd$Run, cell_line = as.character(cd$cell),
                      treatment = as.character(cd$dex))
write.csv(samples, file.path(out, "samples.csv"), row.names = FALSE)

rd <- as.data.frame(rowData(airway))[rownames(m), ]
genes <- data.frame(gene_id = rownames(m), symbol = rd$gene_name,
                    biotype = rd$gene_biotype, chromosome = rd$seq_name)
write.csv(genes, file.path(out, "genes.csv"), row.names = FALSE)
cat("Wrote", nrow(m), "genes x", ncol(m), "samples\n")
