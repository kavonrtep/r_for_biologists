# Where are the N, and how long are the runs? An independent count for the package.
# Module 11 assignment. The full tasks are in TASKS.md and on the course website.
#
# Most of this assignment happens in the contigstats/ package, which you create in
# task 2 (its folder does not exist yet: making it is the task). This script holds
# the two parts that stay outside the package: the count of N runs from task 1, and
# the task 6 checks that compare the package's results with that count. Because the
# count does not use your package, it can catch a mistake in it.
#
# Write your code under each task. A "Hint" line is there if you get stuck; try
# without it first. Run it from the project folder:
#   Rscript --vanilla scripts/n_runs.R

files <- sort(list.files("data/raw", pattern = "\\.fasta$", full.names = TRUE))


# Task 1 (manual): look at the files, and find the N --------------------------------
# For each of the four assemblies, find:
# - the number of records and the total number of bases;
# - the number of runs of N, the length of the longest run, and how many runs are
#   10 bases or longer;
# - whether the file has gaps or only ambiguous bases.
# Keep the run lengths of each file in a list, one element per file: task 6 below
# uses them. Write the numbers, and which file is longer than the 200,000-base
# genome estimate, in notes.md.
#
# Hint: read a file with readLines(); the lines starting with ">" are headers and
# the others are sequence. Paste the sequence lines of a record together before you
# look for runs, or a run that crosses a line break counts as two. For one long
# string x, the runs are
#   regmatches(x, gregexpr("[Nn]+", x))
# and nchar() of the result gives their lengths.


# Task 6 (agent, or the shortcut by hand): check the package against this count ----
# After task 6 (or task 8 on the shortcut route), load your package here and add
# three checks, each one line of stopifnot():
# 1. For every assembly, contig bases plus gap bases equal record bases, with the
#    gap bases summed from the run lengths above (the runs of at least min_gap = 10),
#    not computed by the package.
# 2. Only one of the four files contains gaps.
# 3. Two of the four assemblies have exactly the same multiset of contig lengths.
#
# Hint: library(contigstats) once the package is installed (task 8), or
# pkgload::load_all("contigstats") before that. sum() of contig_lengths(path) and
# of record_lengths(path) give the two totals; sort() two length vectors before you
# compare them with identical().
