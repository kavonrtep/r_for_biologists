# Simulated sequence data for module 9 (biological sequences).
# Run from the repository root:  Rscript data-raw/module-09/make_sequences.R
#
# Writes
#   website/lessons/09-sequence-analysis/data/   case study: two mini genomes and TSS tables
#   starters/guide-design/data/raw/              assignment: a PDS3-like locus and a background
# Nothing here is a real sequence: every base is drawn from a position-dependent model.
suppressPackageStartupMessages(library(Biostrings))

CASE <- "website/lessons/09-sequence-analysis/data"
STARTER <- "starters/guide-design/data/raw"
dir.create(CASE, recursive = TRUE, showWarnings = FALSE)
dir.create(STARTER, recursive = TRUE, showWarnings = FALSE)

# --- helpers ---------------------------------------------------------------

# Draw a DNA string base by base, with GC probability gc[i] at position i.
draw_dna <- function(gc) {
  n <- length(gc)
  is_gc <- runif(n) < gc
  paste(ifelse(is_gc, sample(c("G", "C"), n, replace = TRUE),
               sample(c("A", "T"), n, replace = TRUE)), collapse = "")
}

# GC along a gene's own strand: pos is the distance from the TSS, negative upstream.
gc_profile <- function(pos, base_gc, peak, upstream_sd, downstream_sd) {
  bump <- ifelse(pos < 0, peak * exp(-(pos / upstream_sd)^2),
                 peak * exp(-(pos / downstream_sd)^2))
  pmin(pmax(base_gc + bump, 0.05), 0.95)
}

# One simulated genome: contigs with genes at regular intervals. Each gene's GC
# profile is written in the gene's own orientation, so a minus-strand gene is
# mirrored on the contig, exactly as in a real genome.
make_genome <- function(seed, n_contig, contig_len, spacing, base_gc, peak,
                        upstream_sd, downstream_sd, contig_names, prefix) {
  set.seed(seed)
  win <- 400
  contigs <- character(n_contig)
  tss <- data.frame()
  for (k in seq_len(n_contig)) {
    gc <- rep(base_gc, contig_len)
    starts <- seq(2000, contig_len - 2000, by = spacing)
    strand <- sample(c("+", "-"), length(starts), replace = TRUE)
    for (j in seq_along(starts)) {
      p <- gc_profile((-win):win, base_gc, peak, upstream_sd, downstream_sd)
      if (strand[j] == "-") p <- rev(p)
      gc[(starts[j] - win):(starts[j] + win)] <- p
    }
    contigs[k] <- draw_dna(gc)
    tss <- rbind(tss, data.frame(
      gene = sprintf("%s%s%03d", prefix, k, seq_along(starts)),
      chrom = contig_names[k], tss = starts, strand = strand))
  }
  names(contigs) <- contig_names
  list(dna = DNAStringSet(contigs), tss = tss)
}

# --- the two species -------------------------------------------------------
# Species 1 is AT-rich with a small, almost symmetric GC peak at the TSS.
# Species 2 is GC-rich with a strong peak that reaches far into the gene body,
# as the 5' GC gradient of grasses does.

sp1 <- make_genome(109, 2, 60000, 3000, base_gc = 0.33, peak = 0.10,
                   upstream_sd = 130, downstream_sd = 140,
                   contig_names = c("chr1", "chr2"), prefix = "SONE")
sp2 <- make_genome(209, 2, 60000, 3000, base_gc = 0.44, peak = 0.21,
                   upstream_sd = 110, downstream_sd = 330,
                   contig_names = c("chr1", "chr2"), prefix = "STWO")

# The genome FASTA of species 1 carries Ensembl-style headers ("1 dna:chromosome ...")
# while its TSS table uses UCSC-style names ("chr1"): the name mismatch the students
# have to notice and repair. Species 2 is written with plain matching names.
sp1_fa <- sp1$dna
plain <- sub("^chr", "", names(sp1_fa))
names(sp1_fa) <- paste0(plain, " dna:chromosome chromosome:SIM1:", plain,
                        ":1:", width(sp1_fa), ":1 simulated")
writeXStringSet(sp1_fa, file.path(CASE, "species1_genome.fa"), width = 60)
writeXStringSet(sp2$dna, file.path(CASE, "species2_genome.fa"), width = 60)
write.csv(sp1$tss, file.path(CASE, "species1_tss.csv"), row.names = FALSE)
write.csv(sp2$tss, file.path(CASE, "species2_tss.csv"), row.names = FALSE)

cat("species 1:", sum(width(sp1$dna)), "bp,", nrow(sp1$tss), "genes; ",
    "species 2:", sum(width(sp2$dna)), "bp,", nrow(sp2$tss), "genes\n")

# --- the assignment: a PDS3-like locus and a background genome -------------
# Module 7 counted the edits made by three guides in PDS3; here the students
# design guides for the same gene. The simulated locus holds one uninterrupted
# coding sequence; exon structure waits for module 10.

set.seed(309)
codons <- names(GENETIC_CODE)
sense <- codons[GENETIC_CODE != "*"]

# A block of 8 codons (24 bp) whose first 23 bases are a protospacer plus an NGG
# PAM, with the GC content of the 20-base protospacer in the wanted range.
make_guide_block <- function(gc_lo, gc_hi, avoid_polyt = TRUE) {
  repeat {
    block <- paste(sample(sense, 8, replace = TRUE), collapse = "")
    proto <- substr(block, 1, 20)
    pam <- substr(block, 21, 23)
    gc <- (nchar(gsub("[AT]", "", proto))) / 20
    if (substr(pam, 2, 3) == "GG" && gc >= gc_lo && gc <= gc_hi &&
        (!avoid_polyt || !grepl("TTTT", proto))) return(block)
  }
}

# The three guides tested in module 7: g3 edits best, g2 worst.
g_blocks <- list(g1 = make_guide_block(0.45, 0.55),
                 g2 = make_guide_block(0.25, 0.32),
                 g3 = make_guide_block(0.50, 0.60))

n_codon <- 400                      # 1200 bp of coding sequence
cds_codons <- c("ATG", sample(sense, n_codon - 2, replace = TRUE), "TAA")
# Put the three guides at codon positions 30, 150 and 300 (8 codons each).
at <- c(g1 = 30, g2 = 150, g3 = 300)
for (nm in names(at)) {
  blk <- g_blocks[[nm]]
  cds_codons[at[[nm]] + 0:7] <- substring(blk, seq(1, 22, by = 3), seq(3, 24, by = 3))
}
cds <- paste(cds_codons, collapse = "")
stopifnot(nchar(cds) == n_codon * 3)

upstream <- draw_dna(rep(0.36, 800))
downstream <- draw_dna(rep(0.36, 1000))
locus <- DNAStringSet(c(PDS3_sim = paste0(upstream, cds, downstream)))
cds_start <- nchar(upstream) + 1
cds_end <- cds_start + nchar(cds) - 1

# No stop codon inside the reading frame, and one at its end.
prot <- translate(subseq(locus[[1]], cds_start, cds_end))
stopifnot(length(gregexpr("\\*", as.character(prot))[[1]]) == 1,
          substr(as.character(prot), nchar(prot), nchar(prot)) == "*",
          substr(as.character(prot), 1, 1) == "M")

guides <- data.frame(
  guide = names(g_blocks),
  protospacer = vapply(g_blocks, function(b) substr(b, 1, 20), ""),
  pam = vapply(g_blocks, function(b) substr(b, 21, 23), ""),
  editing_percent = c(g1 = 59.7, g2 = 37.9, g3 = 77.7), row.names = NULL)
guides$gc_percent <- round(100 * nchar(gsub("[AT]", "", guides$protospacer)) / 20, 1)

# Every NGG site on both strands inside the coding sequence, as the students
# will enumerate them. Used here to plant off-targets for a few of them.
all_protospacers <- function(dna, from, to) {
  plus <- start(matchPattern("NGG", dna, fixed = FALSE))
  plus <- plus[plus > 20]
  minus <- start(matchPattern("CCN", dna, fixed = FALSE))
  minus <- minus[minus + 22 <= length(dna)]
  p <- c(vapply(plus, function(h) if (h - 20 >= from && h - 1 <= to)
                  as.character(subseq(dna, h - 20, h - 1)) else NA_character_, ""),
         vapply(minus, function(h) if (h + 3 >= from && h + 22 <= to)
                  as.character(reverseComplement(subseq(dna, h + 3, h + 22))) else NA_character_, ""))
  unique(p[!is.na(p)])
}

# The background genome, for off-target searching: three contigs, with planted
# near-matches. g2 has an off-target with one mismatch next to a real PAM; g1
# has one with three mismatches; g3 has none within three. Six other candidate
# guides also get a near-match, so that the off-target filter does real work.
mutate_seq <- function(s, n) {
  chars <- strsplit(s, "")[[1]]
  pos <- sample(seq_along(chars), n)
  for (p in pos) chars[p] <- sample(setdiff(c("A", "C", "G", "T"), chars[p]), 1)
  paste(chars, collapse = "")
}

contig_len <- 40000
background <- vapply(1:3, function(i) draw_dna(rep(0.37, contig_len)), "")
names(background) <- paste0("scaffold", 1:3)
plant <- function(seq, what, at) {
  substr(seq, at, at + nchar(what) - 1) <- what
  seq
}
# guide, mismatches, contig, position, strand of the planted copy
plant_site <- function(seq_vec, protospacer, mismatches, contig, at, strand) {
  site <- paste0(mutate_seq(protospacer, mismatches), "TGG")
  if (strand == "-") site <- as.character(reverseComplement(DNAString(site)))
  seq_vec[contig] <- plant(seq_vec[contig], site, at)
  seq_vec
}
for (p in list(list("g2", 1, 1, 12000, "+"), list("g2", 2, 2, 7000, "-"),
               list("g1", 3, 1, 25000, "+"), list("g1", 3, 3, 31000, "-"))) {
  background <- plant_site(background, guides$protospacer[guides$guide == p[[1]]],
                           p[[2]], p[[3]], p[[4]], p[[5]])
}
others <- setdiff(all_protospacers(locus[[1]], cds_start, cds_end), guides$protospacer)
set.seed(409)
chosen <- sample(others, 6)
spots <- list(c(1, 5000), c(1, 18000), c(2, 15000), c(2, 28000), c(3, 9000), c(3, 22000))
for (i in seq_along(chosen)) {
  background <- plant_site(background, chosen[i], c(1, 1, 2, 1, 2, 1)[i],
                           spots[[i]][1], spots[[i]][2], c("+", "-", "+", "+", "-", "-")[i])
}
cat("planted near-matches for 6 further candidate guides\n")
background <- DNAStringSet(background)

writeXStringSet(locus, file.path(STARTER, "pds3_locus.fa"), width = 60)
writeXStringSet(background, file.path(STARTER, "background_genome.fa"), width = 60)
write.csv(data.frame(locus = "PDS3_sim", cds_start = cds_start, cds_end = cds_end,
                     strand = "+"),
          file.path(STARTER, "pds3_cds.csv"), row.names = FALSE)
write.csv(guides, file.path(STARTER, "guides_tested.csv"), row.names = FALSE)

cat("locus:", width(locus), "bp, CDS", cds_start, "-", cds_end,
    "(", n_codon, "codons )\n")
print(guides)
cat("background:", sum(width(background)), "bp\n")
