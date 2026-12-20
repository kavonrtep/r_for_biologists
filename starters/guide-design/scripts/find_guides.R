# Design guide RNAs for the simulated PDS3 locus.
# Module 9 assignment. The full tasks are in TASKS.md and on the course website.
#
# This is the script you hand in. It has a section for each task, with space for the
# code and a "Hint" line to use if you get stuck. In task 3 the agent writes the first
# section, one step per request, and you review every diff; without an agent you write
# it yourself, which is a full answer. The later sections are yours.
#
# The script must run from the project folder in a clean session, with the Bioconductor
# environment active (conda activate r-course-bioc):
#   Rscript --vanilla scripts/find_guides.R
# Task 1 (reading and translating the sequence) belongs in the console and in notes.md;
# pam_sites() belongs in R/find_guides.R, with your test in tests/test_guides.R.

suppressPackageStartupMessages(library(Biostrings))
source("R/find_guides.R")

locus <- readDNAStringSet("data/raw/pds3_locus.fa")
cds <- read.csv("data/raw/pds3_cds.csv")
background <- readDNAStringSet("data/raw/background_genome.fa")
tested <- read.csv("data/raw/guides_tested.csv")
dna <- locus[[1]]


# Task 3 (agent): the candidate table --------------------------------------------
# Use pam_sites() on both strands and keep only the sites whose protospacer lies
# entirely inside the coding sequence. Write every protospacer and PAM on the guide's
# own strand, add the GC content of the protospacer and a flag for TTTT, which ends
# transcription of the guide early, and write results/candidate_guides.csv.
# Expect 160 sites: 77 on the plus strand and 83 on the minus strand.
#
# Hint: rbind() joins the two strands; reverseComplement() turns a minus-strand
# protospacer into the letters the guide reads; letterFrequency(..., "GC",
# as.prob = TRUE) gives the GC content and grepl("TTTT", ...) the flag. Check that each
# protospacer appears once, and that no site runs past cds_end.


# Task 4 (manual): filter the candidates -----------------------------------------
# Keep the guides with GC between 40% and 60% and without TTTT; 107 of the 160 remain.
# Then count, for each of them, the matches in the background genome with at most 0, 1
# and 3 mismatches, on both strands, and add the three counts to the table.
#
# Hint: vcountPattern(pattern, background, max.mismatch = n) counts the matches in every
# scaffold at once; run it a second time on the reverse complement of the protospacer to
# cover the other strand. Three guides have a match within one mismatch, eight within
# three.


# Task 5 (collaborator): does the cut break the protein? -------------------------
# For each remaining guide, delete 1 base and then 3 bases at the cut site, translate
# the coding sequence again, and record the position of the first stop codon. Then keep
# only the guides that cut in the first third of the coding sequence. An assistant may
# write the function; you decide what it must return and check one guide by hand.
#
# Hint: build the edited locus from the two pieces around the deleted bases, then cut
# the coding sequence out again: it is n bases shorter. translate() needs a length that
# is a multiple of three. The codon of a cut is (cut_after - cds_start + 1) / 3, rounded
# up.


# Task 6 (manual): the three guides tested in module 7 ---------------------------
# Are all three protospacers of guides_tested.csv among your 160 sites? Compute the GC
# content and the off-target counts of each, and decide whether your rules would have
# accepted it. Compare the verdicts with the editing measured in module 7.
#
# Hint: the tested protospacers are written on their own strand, as yours are, so %in%
# compares them directly. One of the three fails the rules; what that does and does not
# show goes in notes.md.
