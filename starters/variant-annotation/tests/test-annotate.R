# Tests for R/annotate.R (module 10 assignment, tasks 4 and 5).
# Run from the project folder:
#   Rscript --vanilla tests/test-annotate.R
# This file is yours: an agent may not change it (see AGENTS.md). If a test fails,
# fix the code, never the test. Each check is one stopifnot(); the script stops at
# the first one that fails and says which.

suppressPackageStartupMessages({
  library(GenomicRanges)
  library(Biostrings)
})
source("R/annotate.R")
calls <- read.delim("data/raw/calls.tsv")


# Task 4 (manual): test the placement ----------------------------------------------
# Write the tests before you trust the function. Include at least:
# 1. the variant you worked out by hand in task 2: its gene and its region;
# 2. one variant in a gene on the minus strand;
# 3. one intergenic variant, with a distance you checked by subtraction from the
#    coordinates in annotation.gff3;
# 4. the total: all 38 calls get exactly one region, and the five region counts add
#    up to 38.
#
# Hint: call read_annotation() and place_variants() once at the top, then find a
# variant's row with which(calls$sample == ... & calls$pos == ...). Each expected
# value is a number or a name you worked out yourself, written into the test, never
# one copied from the function's output.


# Task 5 (manual, before the agent writes coding_consequence()) --------------------
# Add the amino-acid change from task 2: the codon number, the reference and the
# alternative amino acid, and the kind of change. If your task 2 gene is on the plus
# strand, add a coding variant in a minus-strand gene as well.
#
# Hint: write the test first and run it: it should fail because the function does
# not exist yet. That failure is the start of the agent's task.


cat("Reached the end: every stopifnot() above passed.\n")
