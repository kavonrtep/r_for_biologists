# Build the draft assemblies for module 11 (R packages).
#
# The teaching problem is the same in both halves: an assembly whose
# scaffolds are held together by runs of N has a flattering N50. The
# number improves because the gaps are counted as sequence, not because
# any more of the genome was assembled. Splitting the scaffolds at their
# gaps recovers the contigs that were actually determined, and the
# ranking of the assemblies changes.
#
# Run from the repository root:
#   Rscript --vanilla data-raw/module-11/make_assemblies.R

set.seed(1106)

# ---------------------------------------------------------------- helpers

random_genome <- function(n, gc = 0.46) {
  probs <- c(A = (1 - gc) / 2, C = gc / 2, G = gc / 2, T = (1 - gc) / 2)
  paste(sample(names(probs), n, replace = TRUE, prob = probs), collapse = "")
}

# Cut a sequence into pieces whose lengths are drawn around a mean. The
# last piece takes whatever is left, so the pieces always sum to the
# whole sequence: an assembly loses no bases in this simulation.
cut_into <- function(seq, mean_len, sd_len, min_len) {
  n <- nchar(seq)
  starts <- 1L
  while (starts[length(starts)] <= n) {
    len <- max(min_len, round(rnorm(1, mean_len, sd_len)))
    starts <- c(starts, starts[length(starts)] + len)
  }
  starts <- starts[starts <= n]
  ends <- c(starts[-1] - 1L, n)
  keep <- ends >= starts
  mapply(function(s, e) substr(seq, s, e), starts[keep], ends[keep],
         USE.NAMES = FALSE)
}

write_fasta <- function(seqs, names, path, width = 70) {
  con <- file(path, "wt")
  on.exit(close(con))
  for (i in seq_along(seqs)) {
    writeLines(paste0(">", names[i]), con)
    s <- seqs[[i]]
    starts <- seq(1, nchar(s), by = width)
    writeLines(substring(s, starts, pmin(starts + width - 1, nchar(s))), con)
  }
}

# Join consecutive contigs into scaffolds, with a run of N between the
# pieces of one scaffold. This is what a mate-pair or Hi-C scaffolder
# does: it decides that two contigs are neighbours and how far apart,
# without determining the sequence in between.
scaffold <- function(contigs, per_scaffold, gap_sizes) {
  out <- character(0)
  i <- 1L
  g <- 1L
  while (i <= length(contigs)) {
    k <- min(per_scaffold[(length(out) %% length(per_scaffold)) + 1L],
             length(contigs) - i + 1L)
    pieces <- contigs[i:(i + k - 1L)]
    if (k == 1L) {
      out <- c(out, pieces)
    } else {
      gaps <- vapply(seq_len(k - 1L), function(j) {
        n <- gap_sizes[((g + j - 2L) %% length(gap_sizes)) + 1L]
        strrep("N", n)
      }, character(1))
      g <- g + k - 1L
      joined <- pieces[1]
      for (j in seq_len(k - 1L)) joined <- paste0(joined, gaps[j], pieces[j + 1L])
      out <- c(out, joined)
    }
    i <- i + k
  }
  out
}

n50_of <- function(lengths) {
  ordered <- sort(as.double(lengths), decreasing = TRUE)
  ordered[which(cumsum(ordered) >= sum(ordered) / 2)[1L]]
}

# ------------------------------------------------- case study: 3 assemblies

# One bacterial-sized region, assembled three ways.
genome <- random_genome(100000, gc = 0.46)

# Long reads: few long contigs, no gaps. A long-read assembly does carry a
# scattering of ambiguous bases, written as a single N. Those are not gaps,
# and a reader that splits at every N would shatter these contigs.
long_contigs <- cut_into(genome, mean_len = 12500, sd_len = 6000, min_len = 1200)
long_contigs <- vapply(long_contigs, function(s) {
  at <- sort(sample(seq_len(nchar(s)), max(1L, round(nchar(s) / 3500))))
  for (pos in at) substr(s, pos, pos) <- "N"
  s
}, character(1), USE.NAMES = FALSE)

# Short reads: many short contigs, no gaps.
short_contigs <- cut_into(genome, mean_len = 2600, sd_len = 1400, min_len = 400)

# The same short-read contigs, joined into scaffolds with gaps. Not one
# extra base of the genome is determined here.
short_scaffolds <- scaffold(short_contigs,
                            per_scaffold = c(8L, 6L, 9L, 7L, 10L, 4L),
                            gap_sizes = c(250L, 480L, 180L, 620L, 310L, 400L))

dir.create("website/lessons/11-r-packages/data", recursive = TRUE,
           showWarnings = FALSE)

write_fasta(long_contigs,
            sprintf("tig%05d", seq_along(long_contigs)),
            "website/lessons/11-r-packages/data/long_reads.fasta")
write_fasta(short_contigs,
            sprintf("NODE_%d", seq_along(short_contigs)),
            "website/lessons/11-r-packages/data/short_reads.fasta")
write_fasta(short_scaffolds,
            sprintf("scaffold_%d", seq_along(short_scaffolds)),
            "website/lessons/11-r-packages/data/scaffolds.fasta")

cat("Case study\n")
cat(sprintf("  long_reads  %3d contigs, %6d bp, N50 %6.0f\n",
            length(long_contigs), sum(nchar(long_contigs)),
            n50_of(nchar(long_contigs))))
cat(sprintf("  short_reads %3d contigs, %6d bp, N50 %6.0f\n",
            length(short_contigs), sum(nchar(short_contigs)),
            n50_of(nchar(short_contigs))))
cat(sprintf("  scaffolds   %3d records, %6d bp, N50 %6.0f (gaps included)\n",
            length(short_scaffolds), sum(nchar(short_scaffolds)),
            n50_of(nchar(short_scaffolds))))
split_gaps <- function(seqs, min_gap) {
  pieces <- unlist(strsplit(seqs, paste0("[Nn]{", min_gap, ",}")))
  pieces <- gsub("[Nn]", "", pieces)
  nchar(pieces[nchar(pieces) > 0])
}
cat(sprintf("  scaffolds   %3d contigs after splitting at gaps of 10+ N, N50 %6.0f\n",
            length(split_gaps(short_scaffolds, 10)),
            n50_of(split_gaps(short_scaffolds, 10))))
cat(sprintf("  long_reads  %3d ambiguous single N bases; splitting at every N would give %d pieces, N50 %6.0f\n",
            sum(vapply(gregexpr("N", long_contigs), function(m) sum(m > 0), numeric(1))),
            length(split_gaps(long_contigs, 1)), n50_of(split_gaps(long_contigs, 1))))

# ------------------------------------------------ assignment: 4 assemblies

set.seed(2211)

# A different region, and a genome size the group estimated by flow
# cytometry, so that NG50 is not the same as N50.
genome2 <- random_genome(180000, gc = 0.38)
estimated_size <- 200000   # the genome is bigger than any assembly of it

sprinkle_ambiguous <- function(seqs, per_bases) {
  vapply(seqs, function(s) {
    at <- sort(sample(seq_len(nchar(s)), max(1L, round(nchar(s) / per_bases))))
    for (pos in at) substr(s, pos, pos) <- "N"
    s
  }, character(1), USE.NAMES = FALSE)
}

a_hifi <- sprinkle_ambiguous(
  cut_into(genome2, mean_len = 20000, sd_len = 9000, min_len = 2000), 6000)
a_ont  <- sprinkle_ambiguous(
  cut_into(genome2, mean_len = 9000, sd_len = 4500, min_len = 1500), 2500)
a_illu <- cut_into(genome2, mean_len = 1800, sd_len = 900, min_len = 300)
a_scaf <- scaffold(a_illu,
                   per_scaffold = c(12L, 9L, 15L, 10L),
                   gap_sizes = c(210L, 340L, 150L, 270L, 420L))

dir.create("starters/contig-stats/data/raw", recursive = TRUE,
           showWarnings = FALSE)
write_fasta(a_hifi, sprintf("hifi_ctg%03d", seq_along(a_hifi)),
            "starters/contig-stats/data/raw/asm_hifi.fasta")
write_fasta(a_ont, sprintf("ont_ctg%03d", seq_along(a_ont)),
            "starters/contig-stats/data/raw/asm_nanopore.fasta")
write_fasta(a_illu, sprintf("NODE_%d", seq_along(a_illu)),
            "starters/contig-stats/data/raw/asm_illumina.fasta")
write_fasta(a_scaf, sprintf("scaffold_%d", seq_along(a_scaf)),
            "starters/contig-stats/data/raw/asm_scaffolded.fasta")

cat("\nAssignment (estimated genome size ", estimated_size, " bp)\n", sep = "")
for (nm in c("asm_hifi", "asm_nanopore", "asm_illumina", "asm_scaffolded")) {
  seqs <- switch(nm, asm_hifi = a_hifi, asm_nanopore = a_ont,
                 asm_illumina = a_illu, asm_scaffolded = a_scaf)
  ung <- unlist(strsplit(seqs, "[Nn]{10,}")); ung <- gsub("[Nn]", "", ung); ung <- ung[nchar(ung) > 0]
  cat(sprintf("  %-15s %3d records, %6d bp, N50 %6.0f, contig N50 %6.0f, gap bases %5d\n",
              nm, length(seqs), sum(nchar(seqs)), n50_of(nchar(seqs)),
              n50_of(nchar(ung)), sum(nchar(seqs)) - sum(nchar(ung))))
}
