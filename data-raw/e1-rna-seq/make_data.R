# Simulated RNA-seq counts for extension module E1 (case study and practice).
#
# Arabidopsis seedlings, control or 24 h at 4 °C, grown in four growth-chamber
# runs with one control and one cold sample per run (8 samples). Counts are
# negative-binomial draws with a known log2 fold change per gene, a per-gene
# run effect, a mean-dependent dispersion and a size factor per sample, so the
# true answer is known. Eight real cold-marker genes (CBF1-3, COR15A, COR47,
# KIN1, RD29A, ERD10) carry real AGI codes; every other identifier is invented
# and none of the numbers describe real expression.
#
# Planted teaching problems:
#   - samples.csv is sorted by condition, not in the column order of counts.csv;
#   - condition sorts alphabetically with "cold" first, so the default
#     reference level is the treatment, not the control;
#   - the run effect is strong enough that ~ run + condition finds more true
#     genes than ~ condition;
#   - a few genes have zero or near-zero counts (filtering, NA padj);
#   - genes.csv has symbols for some genes only, and one gene twice.
#
# Run from the repository root with the Bioconductor environment:
#   .conda-bioc/bin/Rscript --vanilla data-raw/e1-rna-seq/make_data.R

set.seed(20261220)
out <- "website/lessons/e1-rna-seq/data"
dir.create(out, recursive = TRUE, showWarnings = FALSE)

n_genes <- 4000
samples <- data.frame(
  sample = sprintf("S%02d", 1:8),
  run = rep(paste0("run", 1:4), each = 2),
  condition = rep(c("control", "cold"), 4)
)

base <- exp(rnorm(n_genes, log(150), 1.6))
lfc <- numeric(n_genes)
lfc[1:300] <- rgamma(300, shape = 2, rate = 1.3)       # up in cold
lfc[301:500] <- -rgamma(200, shape = 2, rate = 1.6)    # down in cold
# The eight markers: strongly up, at moderate to high expression.
markers <- c(CBF1 = "AT4G25490", CBF2 = "AT4G25470", CBF3 = "AT4G25480",
             COR15A = "AT2G42540", COR47 = "AT1G20440", KIN1 = "AT5G15960",
             RD29A = "AT5G52310", ERD10 = "AT1G20450")
lfc[1:8] <- c(5.2, 4.8, 5.5, 6.1, 3.9, 4.4, 5.0, 2.6)
base[1:8] <- c(40, 35, 30, 400, 900, 250, 300, 1200)
# Low-count genes: never or almost never detected.
base[3991:4000] <- c(rep(0, 5), rep(0.3, 5))

run_eff <- sapply(1:4, function(r) rnorm(n_genes, 0, 0.35))
sf <- c(0.8, 1.1, 1.3, 0.9, 1.0, 1.25, 0.7, 1.05)
disp <- 0.02 + 2 / pmax(base, 1)
counts <- matrix(0L, n_genes, 8)
for (j in 1:8) {
  r <- as.integer(sub("run", "", samples$run[j]))
  mu <- sf[j] * base * 2^(lfc * (samples$condition[j] == "cold")) * 2^run_eff[, r]
  counts[, j] <- rnbinom(n_genes, mu = mu, size = 1 / disp)
}

# Invented AGI-style codes for every other gene.
repeat {
  ids <- sprintf("AT%dG%05d", sample(1:5, n_genes, TRUE), sample(1:9999, n_genes) * 10)
  ids[1:8] <- markers
  if (!anyDuplicated(ids)) break
}
# Shuffle the genes so that the DE genes are not the first rows.
ord <- sample(n_genes)
counts <- counts[ord, ]; ids <- ids[ord]; lfc <- lfc[ord]
colnames(counts) <- samples$sample

write.csv(data.frame(gene_id = ids, counts, check.names = FALSE),
          file.path(out, "counts.csv"), row.names = FALSE)
# The sample sheet is sorted by condition (cold first), as a spreadsheet would.
sheet <- samples[order(samples$condition, samples$run), ]
write.csv(sheet, file.path(out, "samples.csv"), row.names = FALSE)

# Gene symbols: the eight markers, plus 150 invented symbols for other genes;
# one marker (COR47) appears twice, as in a careless annotation export.
others <- sample(setdiff(ids, markers), 150)
genes <- data.frame(
  gene_id = c(unname(markers), others, markers[["COR47"]]),
  symbol = c(names(markers), sprintf("GENE%03d", seq_along(others)), "COR47")
)
write.csv(genes, file.path(out, "genes.csv"), row.names = FALSE)

# The truth, for the reference script only (not published).
write.csv(data.frame(gene_id = ids, true_lfc = round(lfc, 3)),
          "data-raw/e1-rna-seq/truth.csv", row.names = FALSE)
cat("Wrote", n_genes, "genes x", ncol(counts), "samples to", out, "\n")
