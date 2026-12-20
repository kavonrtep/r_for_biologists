# Where are the CpG islands in contig 7?
# Module 3 assignment. The full tasks are in TASKS.md and on the course website.
#
# Work through the tasks in order, writing your code under each one. A "Hint" line
# is there if you get stuck; try without it first. Your tests live in this script
# too, so a failing test stops it. When you have finished, run
# Rscript --vanilla scripts/cpg.R in a terminal: it must run from top to bottom and
# recreate both files in results/.


# Task 1 (manual): read the sequence -----------------------------------------------
# These two lines come from data/README.md: they drop the FASTA header and paste the
# sequence lines into one string.
lines <- readLines("data/raw/contig_7.fa")
dna <- paste(lines[-1], collapse = "")
# Check with stopifnot() that dna has 10,000 characters and contains only A, C, G
# and T.
#
# Hint: strsplit(dna, "")[[1]] gives single letters, and %in% compares each of them
# with a set of allowed letters; all() turns the answer into one TRUE or FALSE.


# Task 2 (manual): GC content ------------------------------------------------------
# Write gc_content(x): the fraction of the letters in the string x that are G or C.
# It must stop with a clear message if x is not a single string or is empty. Then
# test it with answers worked out by hand: "GGCC" is 1, "ATAT" is 0, "ACGT" is 0.5,
# and "" gives an error. The error test from the assignment page (remove the # once
# gc_content() exists):
# stopifnot(inherits(try(gc_content(""), silent = TRUE), "try-error"))
#
# Hint: check the input first, with is.character(), length() and nchar(), and call
# stop() if it is wrong. Then split the string into letters as in Task 1.


# Task 3 (manual): observed/expected CpG -------------------------------------------
# Write cpg_obs_exp(x) = (number of CG pairs * n) / (c * g), where n is the length,
# c the number of C's and g the number of G's. Return NA when there is no C or no G.
# Work out by hand, write in notes.md and test: "CGCG", "CCGG", "GCGC" and "AAAA".
#
# Hint: a CG pair is a C followed by a G. Compare the letters without the last one
# with the letters without the first one; in "CGCG" the middle GC does not count.


# Task 4 (manual): scan with a loop ------------------------------------------------
# For every 200-base window (starts 1, 2, ..., 9801), calculate gc_content() and
# cpg_obs_exp() in a for loop, with both result vectors preallocated. Store them in
# a data frame windows with columns start, end, gc and obs_exp. Check with
# stopifnot() that it has 9,801 rows and that its first row agrees with
# gc_content(substr(dna, 1, 200)).
#
# Hint: numeric(length(starts)) preallocates a vector; inside the loop, fill element
# i from substr(dna, starts[i], starts[i] + 199). Work out the last start from
# nchar(dna) and the window size.


# Task 5 (manual, optional): scan with sapply() ------------------------------------
# Make all windows at once with substring(dna, starts, starts + 199), get their GC
# content with sapply(), compare with the loop's result using
# stopifnot(isTRUE(all.equal(...))), and time both with system.time().
#
# Hint: wrap the loop in system.time({ ... }) to time it; write the elapsed times in
# notes.md.


# Task 6 (compare, optional): an independent implementation ------------------------
# A third way to get the GC content of every window without calling gc_content()
# once per window, for example with cumsum(). It must pass the same comparison as in
# Task 5 before you accept it. Time it, and say in notes.md why it is faster and
# whether the code is yours or an assistant's.
#
# Hint: if cs is the cumulative count of G/C up to each position, the count in the
# window from s to e is cs[e] minus the count just before s.


# Task 7 (manual): find the islands ------------------------------------------------
# An island window has GC content above 0.5 and observed/expected ratio above 0.6.
# Make a logical vector is_island, one value per window, then find the runs of
# consecutive island windows with this code from the assignment (remove the # once
# is_island exists, and try it on a short vector first):
# change <- diff(c(FALSE, is_island, FALSE))
# run_start <- which(change == 1)
# run_end <- which(change == -1) - 1
#
# Turn each run into a region from the start of its first window to the end of its
# last window, keep regions of at least 200 bases, and write a table with columns
# start, end and length to results/cpg_islands.csv and the window table to
# results/windows.csv.
dir.create("results", showWarnings = FALSE)
#
# Hint: run_start and run_end are window numbers, not positions in the contig; use
# them to index the start and end columns of windows.


# Task 8 (manual): interpret -------------------------------------------------------
# Not code to hand in, but you may calculate here: in notes.md, in 100-200 words,
# say how many islands you found and where, compare the GC content and
# observed/expected ratio of the background (the first 2,000 bases) with each
# island, and explain why the reported edges are not exact.


# Task 9 (manual): run it like a pipeline and hand in ------------------------------
# In a terminal, run Rscript --vanilla scripts/cpg.R and fix anything that fails.
# Then:
#   git add scripts/cpg.R notes.md results
#   git commit -m "Scan contig 7 for CpG islands"
#   git push
