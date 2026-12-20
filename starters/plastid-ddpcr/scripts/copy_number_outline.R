# Outline for the analysis script of this assignment.
#
# The script you hand in is scripts/copy_number.R, which does not exist yet: in task 2
# you move the colleague's analysis_FINAL_v2.R there with git mv, so that Git keeps its
# history, and in tasks 3 and 4 you rewrite it. This file is the outline of that rewrite:
# one section per requirement, with space for your code and a "Hint" line to use if you
# get stuck. Copy the sections you need into scripts/copy_number.R as you work, in this
# order, and write your code under each one. This outline is not marked; delete it when
# you are done (git rm scripts/copy_number_outline.R).
#
# When you have finished, the whole script must run in a clean session, from the project
# folder: Rscript --vanilla scripts/copy_number.R


# Packages and inputs (task 3) ---------------------------------------------------
# Load the packages you use, then read the two files from data/raw/. No setwd(), no
# rm(list = ls()), no save.image(): every path is relative to the project folder.
#
# Hint: readr::read_csv() or read.csv() both work; what matters is that the path reads
# data/raw/wells.csv, the place the files have after task 2.


# Task 3 (manual): exclude the wells that were not measured -----------------------
# One nuclear value is missing and the failed wells were written as 0 in both columns.
# Drop them so that no row of missing values survives, and report how many wells you
# dropped with message(). Expect 3 of 144.
#
# Hint: is.na() finds the missing value; a comparison such as nuclear > 0 drops the
# failed wells. message() writes to the terminal without becoming part of a result.


# Task 3 (manual): join the sample table ------------------------------------------
# Join the wells to the samples by sample, naming the column explicitly, and check with
# stopifnot() that the join kept the number of wells and that no accession is missing.
#
# Hint: a join that silently multiplies rows is the mistake this check catches; compare
# the row count before and after.


# Task 3 (manual): copy number per well, per plant, per group ---------------------
# The copy number of a well is plastid / nuclear. The plant is the replicate, so average
# the four wells of each sample first, and only then summarise each accession and leaf
# age: mean of the plant means, their standard deviation, and the number of plants.
# Check with stopifnot() that there are 12 groups of 3 plants.
#
# Hint: two summaries in a row, the first grouped by sample, the second by accession and
# age_days. For Col-0 at 14 days the mean of the plant means is about 1090.


# Task 3 (manual): write the results ----------------------------------------------
# Write results/copy_number.csv and the figure results/copies_by_age.png, 17 cm wide
# with ggsave(), showing every plant against leaf age, one panel per accession.
#
# Hint: dir.create(..., showWarnings = FALSE, recursive = TRUE) before writing; ggsave()
# takes width, height and units = "cm".


# Task 4 (manual): arguments from the command line --------------------------------
# Let the script take three arguments: the wells file, the samples file and the output
# folder. With no arguments it uses the paths of task 3. With a wrong number of
# arguments, or an input file that does not exist, it stops with a message saying what
# was expected. Put this block above the code that reads the files.
#
#   args <- commandArgs(trailingOnly = TRUE)
#
# Then check the arguments and stop() when they are wrong, and try it out:
#
#   Rscript --vanilla scripts/copy_number.R data/raw/well.csv data/raw/samples.csv results
#   echo $?
#
# Hint: stop(..., call. = FALSE) ends the script with status 1, which is what a pipeline
# reads; file.exists() tells you whether an input is really there.


# Tasks 5 to 7: not in this script ------------------------------------------------
# Task 5 is .gitignore, task 6 is report.qmd, and task 7 is the README and the check in
# a fresh clone. The answers of tasks 1, 4 and 7 go in notes.md.
