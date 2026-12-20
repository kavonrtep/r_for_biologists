# Functions that place the variants on the annotation (module 10 assignment).
# scripts/annotate.R and tests/test-annotate.R load this file with source(), so it
# only defines functions: no library() calls, no reading files, no printing.
#
# Tasks 3 and 5 are agent tasks: OpenCode writes the code, in small steps, inside
# the scope you give it. You review every diff, run tests/test-annotate.R after
# each step, and commit. Without an agent, write the functions yourself (and say so
# in notes.md).


# Task 3 (agent): read_annotation() and place_variants() ---------------------------
# Before you start: add your own rules to AGENTS.md, at least one about the
# coordinate convention and one about the strand.
#
# Ask for, one step at a time:
# - read_annotation(path): the gene, exon and CDS rows of the GFF3 as GRanges, each
#   with a gene_id metadata column.
# - place_variants(calls, annotation): one row per call, with gene_id, region
#   (coding, UTR, intron, promoter, intergenic), nearest_gene and distance. The
#   promoter is the 1000 bases upstream of the gene, strand-aware; say so in a
#   comment in the code.
#
# Check in every diff:
# - Are the GFF coordinates used unchanged, with no stray + 1?
# - Is a variant inside an exon but outside the CDS called UTR, not coding?
# - Does a variant outside every gene get a nearest_gene and a distance, and a
#   variant inside a gene NA for both?
# - Is ignore.strand set on purpose everywhere it appears?


# Task 5 (agent): coding_consequence() and splice sites ----------------------------
# First extend tests/test-annotate.R with the amino-acid change you worked out by
# hand in task 2. Then ask for:
# - coding_consequence(): for each coding variant, the codon number, the reference
#   and alternative amino acids, and one of synonymous, missense or stop_gained.
# - a column for the intronic variants: TRUE when the variant is in the first two or
#   the last two bases of an intron (a splice site).
#
# Check in every diff, because both mistakes are about the minus strand:
# - Are the exons put in transcription order and reverse-complemented for a gene on
#   the minus strand?
# - Is the alt base complemented before it goes into the codon of such a gene?
# Your test from task 4 is what catches them: run it after every change.
