# Annotate the EMS variants: from data/raw/ to results/variant_annotation.csv
# Module 10 assignment. The full tasks are in TASKS.md and on the course website.
#
# This is the script that rebuilds the results. The functions it calls live in
# R/annotate.R (tasks 3 and 5) and are tested by tests/test-annotate.R (task 4).
# Work through the tasks in order, writing your code under each one. A "Hint" line
# is there if you get stuck; try without it first. When you have finished, delete
# results/ and run, from the project folder:
#   Rscript --vanilla scripts/annotate.R
# It must write results/variant_annotation.csv with 38 rows.

suppressPackageStartupMessages({
  library(GenomicRanges)
  library(Biostrings)
})

genome <- readDNAStringSet("data/raw/genome.fa")
gff <- read.delim("data/raw/annotation.gff3", header = FALSE, comment.char = "#",
                  col.names = c("seqid", "source", "type", "start", "end",
                                "score", "strand", "phase", "attributes"))
calls <- read.delim("data/raw/calls.tsv")
candidates <- read.csv("data/raw/candidates.csv")


# Task 1 (manual): look at the files, and check them ------------------------------
# 1. Count the rows of each type in the annotation (genes, mRNAs, exons, CDS), and
#    the calls in each sample.
# 2. Check that every call's ref base matches the assembly at its position.
# 3. Check that every gene lies inside its chromosome.
# 4. For at least five genes, one on each strand, assemble the coding sequence from
#    the CDS rows and check that it starts with ATG, ends with a stop codon, has a
#    length divisible by three and has no stop codon in the middle.
# Write each check as stopifnot(), so the script stops if the data change, and
# write the counts and the results in notes.md.
#
# Hint: table() counts the types. scripts/check_setup.R already compares the ref
# bases; read how it uses subseq(). For a CDS, take the gene's CDS rows in
# transcription order (on the minus strand, highest coordinate first), paste their
# sequences together, use reverseComplement() on the minus strand, then translate().


# Task 2 (manual): place one variant by hand ---------------------------------------
# Not in code: work it out on paper or in notes.md before you write any code. It
# becomes the first test in tests/test-annotate.R.


# Task 3 (agent): place every variant ----------------------------------------------
# The functions come from R/annotate.R. Once read_annotation() and place_variants()
# exist, call them here on the files read above.
source("R/annotate.R")

# Hint: keep this part short: two or three lines that call your functions. If you
# find yourself writing overlaps here, that code belongs in R/annotate.R.


# Task 5 (agent): the protein consequence, and the results table -------------------
# Add the output of coding_consequence() and the splice-site column to the table of
# placed variants, one row per call, and write it with write.csv() to
# results/variant_annotation.csv.
#
# Hint: dir.create("results", showWarnings = FALSE) first; write.csv(...,
# row.names = FALSE). Then check: 38 rows, and every call has exactly one region.


# Task 6 (manual, optional): the EMS signature -------------------------------------
# Count the G>A and C>T calls by sample, and the calls that are neither.
#
# Hint: paste(calls$ref, calls$alt, sep = ">") gives one label per call; a logical
# vector "is EMS type" and table() with the sample do the rest.


# Tasks 7 to 9 are not in this script: the verdicts and report.qmd, then README.md
# (the commands that rebuild results/ from data/raw/) and the commit:
#   git add scripts/annotate.R R/annotate.R tests/test-annotate.R report.qmd \
#     README.md notes.md
#   git commit -m "..."
#   git push
