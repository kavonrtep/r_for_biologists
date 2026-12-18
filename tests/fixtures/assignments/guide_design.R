# Reference solution for the module 9 assignment (starter guide-design), run from
# the project folder. It writes results/ and leaves the key objects in the environment.
suppressPackageStartupMessages(library(Biostrings))

locus <- readDNAStringSet("data/raw/pds3_locus.fa")
cds <- read.csv("data/raw/pds3_cds.csv")
background <- readDNAStringSet("data/raw/background_genome.fa")
tested <- read.csv("data/raw/guides_tested.csv")

dna <- locus[[1]]
stopifnot(length(locus) == 1, cds$strand == "+", cds$cds_end <= length(dna))

# Task 1: the reading frame -------------------------------------------------
coding <- subseq(dna, cds$cds_start, cds$cds_end)
protein <- translate(coding)
stopifnot(length(coding) %% 3 == 0,
          substr(as.character(protein), 1, 1) == "M",
          sum(strsplit(as.character(protein), "")[[1]] == "*") == 1)

# Task 2: every NGG site on both strands ------------------------------------
# A site on the plus strand is  [protospacer 20][PAM NGG]; Cas9 cuts between the
# 17th and 18th base of the protospacer, three bases before the PAM. On the minus
# strand the same site reads CCN on the plus strand, and the protospacer follows
# it to the right. cut_after is the last base before the cut, in locus coordinates.
pam_sites <- function(dna, strand) {
  if (strand == "+") {
    hits <- start(matchPattern("NGG", dna, fixed = FALSE))
    hits <- hits[hits > 20]
    data.frame(strand = strand, pam_start = hits,
               proto_start = hits - 20, proto_end = hits - 1,
               cut_after = hits - 4L)
  } else {
    hits <- start(matchPattern("CCN", dna, fixed = FALSE))
    hits <- hits[hits + 22 <= length(dna)]
    data.frame(strand = strand, pam_start = hits,
               proto_start = hits + 3, proto_end = hits + 22,
               cut_after = hits + 5L)
  }
}
sites <- rbind(pam_sites(dna, "+"), pam_sites(dna, "-"))
# Keep only guides whose protospacer lies inside the coding sequence.
sites <- sites[sites$proto_start >= cds$cds_start & sites$proto_end <= cds$cds_end, ]
sites$protospacer <- vapply(seq_len(nrow(sites)), function(i) {
  s <- subseq(dna, sites$proto_start[i], sites$proto_end[i])
  if (sites$strand[i] == "-") s <- reverseComplement(s)
  as.character(s)
}, "")
sites$pam <- vapply(seq_len(nrow(sites)), function(i) {
  s <- subseq(dna, sites$pam_start[i], sites$pam_start[i] + 2)
  if (sites$strand[i] == "-") s <- reverseComplement(s)
  as.character(s)
}, "")
sites <- sites[!duplicated(sites$protospacer), ]
cat("PAM sites inside the CDS:", nrow(sites),
    "(+", sum(sites$strand == "+"), ", -", sum(sites$strand == "-"), ")\n")

# Task 3: the design filters ------------------------------------------------
proto <- DNAStringSet(sites$protospacer)
sites$gc <- as.numeric(letterFrequency(proto, "GC", as.prob = TRUE))
sites$polyt <- grepl("TTTT", sites$protospacer)
sites$gc_ok <- sites$gc >= 0.40 & sites$gc <= 0.60
cat("fails GC:", sum(!sites$gc_ok), " has TTTT:", sum(sites$polyt),
    " passes both:", sum(sites$gc_ok & !sites$polyt), "\n")

# Task 4: off-targets in the rest of the genome -----------------------------
# Count matches of each protospacer in the background, on both strands,
# allowing up to the given number of mismatches.
count_offtargets <- function(protospacer, subject, mismatches) {
  p <- DNAString(protospacer)
  sum(vcountPattern(p, subject, max.mismatch = mismatches)) +
    sum(vcountPattern(reverseComplement(p), subject, max.mismatch = mismatches))
}
keep <- sites[sites$gc_ok & !sites$polyt, ]
keep$off0 <- vapply(keep$protospacer, count_offtargets, 0L, subject = background, mismatches = 0)
keep$off1 <- vapply(keep$protospacer, count_offtargets, 0L, subject = background, mismatches = 1)
keep$off3 <- vapply(keep$protospacer, count_offtargets, 0L, subject = background, mismatches = 3)
cat("of the", nrow(keep), "filtered guides,", sum(keep$off1 > 0),
    "have an off-target within 1 mismatch and", sum(keep$off3 > 0), "within 3\n")
keep$unique_enough <- keep$off1 == 0

# Task 5: does a repair error break the protein? ----------------------------
# Delete n bases at the cut site, then translate the coding sequence again.
after_deletion <- function(dna, cds, cut_after, n) {
  from <- cut_after + 1                       # first base removed
  edited <- c(subseq(dna, 1, from - 1), subseq(dna, from + n, length(dna)))
  coding <- subseq(edited, cds$cds_start, cds$cds_end - n)
  coding <- subseq(coding, 1, 3 * (length(coding) %/% 3))
  translate(coding, no.init.codon = TRUE)
}
first_stop <- function(aa) {
  pos <- which(strsplit(as.character(aa), "")[[1]] == "*")
  if (length(pos) == 0) NA_integer_ else pos[1]
}
n_codon <- (cds$cds_end - cds$cds_start + 1) / 3
keep$stop_del1 <- vapply(keep$cut_after, function(c) first_stop(after_deletion(dna, cds, c, 1)), 1L)
keep$stop_del3 <- vapply(keep$cut_after, function(c) first_stop(after_deletion(dna, cds, c, 3)), 1L)
# A cut near the end of the gene truncates only a few amino acids, so prefer the
# first third of the coding sequence.
keep$codon_of_cut <- ceiling((keep$cut_after - cds$cds_start + 1) / 3)
keep$early_cut <- keep$codon_of_cut <= n_codon / 3
keep$frameshift_truncates <- !is.na(keep$stop_del1) & keep$stop_del1 < n_codon - 1
cat("deleting 1 base gives an early stop in", sum(keep$frameshift_truncates), "of",
    nrow(keep), "guides; deleting 3 bases in",
    sum(!is.na(keep$stop_del3) & keep$stop_del3 < n_codon - 1), "\n")

# Task 6: the three guides tested in module 7 -------------------------------
tested$found <- tested$protospacer %in% sites$protospacer
tested$gc <- as.numeric(letterFrequency(DNAStringSet(tested$protospacer), "GC", as.prob = TRUE))
tested$off1 <- vapply(tested$protospacer, count_offtargets, 0L, subject = background, mismatches = 1)
tested$off3 <- vapply(tested$protospacer, count_offtargets, 0L, subject = background, mismatches = 3)
tested$passes_design <- tested$gc >= 0.40 & tested$gc <= 0.60 & tested$off1 == 0
print(tested[, c("guide", "editing_percent", "gc", "found", "off1", "off3", "passes_design")])

cat("guides cutting in the first third:", sum(keep$early_cut), "\n")
best <- keep[keep$early_cut & keep$unique_enough & keep$frameshift_truncates, ]
best <- best[order(abs(best$gc - 0.5)), ]
cat("guides passing every rule:", nrow(best), "\n")
cat("\nbest candidates:\n")
print(head(best[, c("protospacer", "pam", "strand", "cut_after", "gc", "off1", "stop_del1")], 5))

dir.create("results", showWarnings = FALSE)
write.csv(keep[, c("protospacer", "pam", "strand", "proto_start", "cut_after", "gc",
                   "off0", "off1", "off3", "stop_del1", "stop_del3", "early_cut")],
          "results/candidate_guides.csv", row.names = FALSE)
