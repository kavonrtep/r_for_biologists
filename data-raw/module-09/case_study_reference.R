# Reference analysis for the module 9 case study: the GC profile around the
# transcription start site in two simulated genomes.
# Run from the repository root:  Rscript data-raw/module-09/case_study_reference.R
suppressPackageStartupMessages(library(Biostrings))
D <- "website/lessons/09-sequence-analysis/data"

# Step 1: read the files ----------------------------------------------------
g1 <- readDNAStringSet(file.path(D, "species1_genome.fa"))
t1 <- read.csv(file.path(D, "species1_tss.csv"))
cat("species 1 FASTA names:", paste(names(g1), collapse = " | "), "\n")
cat("TSS table names:", paste(unique(t1$chrom), collapse = ", "), "\n")
cat("names match:", all(t1$chrom %in% names(g1)), "\n")

# Step 2: repair the names --------------------------------------------------
names(g1) <- paste0("chr", sub(" .*", "", names(g1)))
cat("after repair:", paste(names(g1), collapse = ", "),
    "| match:", all(t1$chrom %in% names(g1)), "\n")

g2 <- readDNAStringSet(file.path(D, "species2_genome.fa"))
t2 <- read.csv(file.path(D, "species2_tss.csv"))
cat("species 2 names match from the start:", all(t2$chrom %in% names(g2)), "\n")

# Step 3: windows around each TSS, in the gene's own orientation -------------
tss_windows <- function(genome, tss, flank = 300, use_strand = TRUE) {
  out <- lapply(seq_len(nrow(tss)), function(i) {
    chrom <- genome[[tss$chrom[i]]]
    from <- tss$tss[i] - flank
    to <- tss$tss[i] + flank
    if (from < 1 || to > length(chrom)) return(NULL)
    w <- subseq(chrom, start = from, end = to)
    if (use_strand && tss$strand[i] == "-") w <- reverseComplement(w)
    w
  })
  keep <- !vapply(out, is.null, logical(1))
  DNAStringSet(out[keep])
}

w1 <- tss_windows(g1, t1)
w2 <- tss_windows(g2, t2)
cat("windows:", length(w1), "and", length(w2), "of width", unique(width(w1)), "\n")

# Step 4: mean GC in a sliding window ---------------------------------------
gc_profile <- function(windows, view = 50) {
  m <- sapply(windows, function(s) letterFrequencyInSlidingView(s, view, "GC"))
  rowMeans(m) / view
}
p1 <- gc_profile(w1)
p2 <- gc_profile(w2)
pos <- seq_along(p1) - 1 - 300 + 25   # centre of each 50 bp window, relative to the TSS

cat(sprintf("species 1: peak GC %.3f at %+d bp; at -300 %.3f; at +300 %.3f\n",
            max(p1), pos[which.max(p1)], p1[1], p1[length(p1)]))
cat(sprintf("species 2: peak GC %.3f at %+d bp; at -300 %.3f; at +300 %.3f\n",
            max(p2), pos[which.max(p2)], p2[1], p2[length(p2)]))

# Step 5: the genome-wide baseline ------------------------------------------
baseline <- function(genome) {
  f <- colSums(alphabetFrequency(genome, baseOnly = TRUE))
  sum(f[c("C", "G")]) / sum(f)
}
b1 <- baseline(g1); b2 <- baseline(g2)
cat(sprintf("baseline GC: species 1 %.3f, species 2 %.3f\n", b1, b2))
cat(sprintf("peak above baseline: species 1 %+.1f points, species 2 %+.1f points\n",
            100 * (max(p1) - b1), 100 * (max(p2) - b2)))

# How far into the gene body does the peak reach? Half-height above baseline.
reach <- function(p, b, pos) {
  half <- b + (max(p) - b) / 2
  above <- pos[p >= half]
  c(min(above), max(above))
}
cat("half-height span species 1:", paste(reach(p1, b1, pos), collapse = " to "), "bp\n")
cat("half-height span species 2:", paste(reach(p2, b2, pos), collapse = " to "), "bp\n")

# Step 6: what if the strand is ignored? ------------------------------------
w2_nostrand <- tss_windows(g2, t2, use_strand = FALSE)
p2_nostrand <- gc_profile(w2_nostrand)
cat(sprintf("species 2 ignoring strand: peak %.3f at %+d bp; +300 %.3f (with strand %.3f)\n",
            max(p2_nostrand), pos[which.max(p2_nostrand)],
            p2_nostrand[length(p2_nostrand)], p2[length(p2)]))
asym <- function(p) mean(p[pos > 50]) - mean(p[pos < -50])
cat(sprintf("downstream minus upstream GC: with strand %+.3f, ignoring strand %+.3f\n",
            asym(p2), asym(p2_nostrand)))

# A plot for checking
png("/tmp/claude-1000/s/550013016759/scratchpad/m09-gc-profile.png", 900, 500)
plot(pos, p1, type = "l", lwd = 2, col = "#1e4d33", ylim = c(0.25, 0.70),
     xlab = "Position relative to the TSS (bp)", ylab = "GC content")
lines(pos, p2, lwd = 2, col = "#9a4a1e")
lines(pos, p2_nostrand, lwd = 2, lty = 3, col = "#9a4a1e")
abline(h = c(b1, b2), lty = 2, col = c("#1e4d33", "#9a4a1e"))
abline(v = 0, col = "grey60")
legend("topleft", bty = "n",
       legend = c("species 1", "species 2", "species 2, strand ignored"),
       col = c("#1e4d33", "#9a4a1e", "#9a4a1e"), lwd = 2, lty = c(1, 1, 3))
dev.off()

# Step 7: a check a student can repeat --------------------------------------
one <- w2[[1]]
cat("first window of species 2: width", length(one),
    "GC", round(letterFrequency(one, "GC", as.prob = TRUE), 3), "\n")
cat("alphabetFrequency of the first window:",
    paste(names(alphabetFrequency(one, baseOnly = TRUE)),
          alphabetFrequency(one, baseOnly = TRUE), collapse = " "), "\n")
