# Simulated qPCR data for the E4 case study (git-collaboration).
#
# Arabidopsis seedlings, three control and three drought plants, one target
# gene (DREB2A) and three candidate reference genes, three technical wells per
# sample and gene. ACT2 responds to drought (its Ct falls by one cycle), so it
# is not a valid reference here; UBQ10 and PP2A are stable. One DREB2A well of
# plant D2 is a pipetting outlier.
#
# Run from the repository root:
#   Rscript --vanilla data-raw/e4-git-collaboration/make_data.R
set.seed(4021)

samples <- data.frame(sample = c("C1", "C2", "C3", "D1", "D2", "D3"),
                      condition = rep(c("control", "drought"), each = 3))
genes <- data.frame(gene = c("DREB2A", "ACT2", "UBQ10", "PP2A"),
                    base = c(27.0, 19.0, 21.0, 23.0),
                    drought = c(-3.0, -1.0, 0.0, 0.0))

rows <- list()
for (i in seq_len(nrow(samples))) {
  # Plant-to-plant variation in the amount of cDNA moves every gene together.
  input <- rnorm(1, 0, 0.25)
  for (j in seq_len(nrow(genes))) {
    shift <- if (samples$condition[i] == "drought") genes$drought[j] else 0
    biological <- rnorm(1, 0, 0.12)
    ct <- genes$base[j] + shift + input + biological + rnorm(3, 0, 0.07)
    rows[[length(rows) + 1]] <- data.frame(sample = samples$sample[i],
                                           condition = samples$condition[i],
                                           gene = genes$gene[j], well = 1:3,
                                           ct = round(ct, 2))
  }
}
wells <- do.call(rbind, rows)
outlier <- wells$sample == "D2" & wells$gene == "DREB2A" & wells$well == 2
wells$ct[outlier] <- wells$ct[outlier] + 1.9

out <- "website/lessons/e4-git-collaboration/data"
dir.create(out, recursive = TRUE, showWarnings = FALSE)
write.csv(wells, file.path(out, "qpcr_wells.csv"), row.names = FALSE, quote = FALSE)
cat("Wrote", nrow(wells), "wells to", out, "\n")
