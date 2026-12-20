# Your tests for this assignment (task 3). Run from the project folder:
#   Rscript --vanilla tests/test_editing.R
#
# You write these checks before any code exists, so they say what the code must do
# rather than what it happens to do. The functions come later, from the agent, so the
# script fails at the line below until task 4 is finished: that failure is the point.
# Each section below is one promise from PLAN.md, with space for your code and a
# "Hint" line to use if you get stuck. Name the functions as your plan names them; if
# you chose other names, change them here and keep the two files in step.
#
# The agent never edits this file (AGENTS.md). When a test fails, you decide whether
# the code or the promise was wrong.

suppressPackageStartupMessages(library(dplyr))
if (!file.exists("R/editing.R")) {
  stop("R/editing.R does not exist yet: the functions arrive in task 4. ",
       "Until then this script is meant to fail here.", call. = FALSE)
}
source("R/editing.R")


# Promise 1 (manual): the toy example you worked by hand -------------------------
# One sample, two lanes: 1000 reads of which 600 had an indel, and 3000 reads of which
# 1200 had an indel. Put the expected efficiency from PLAN.md in the check, as a number
# you computed yourself, not one the code produced.

toy <- data.frame(sample = "T1", lane = c("L1", "L2"),
                  total_reads = c(1000, 3000), indel_reads = c(600, 1200))

# Hint: stopifnot() takes named conditions, and the name is what a failure prints:
# stopifnot("toy sample: <your number>%" = isTRUE(all.equal(..., ...))). Use all.equal()
# for numbers with decimals; == compares them too strictly.


# Promise 2 (manual): the cleaned lane table -------------------------------------
# read_counts() returns the lanes after cleaning. Check that every count is a whole
# number and not negative, that no lane has more indel reads than total reads, and that
# all 12 samples are still present. Do not fix the number of rows yet: you do not know
# how many lanes survive cleaning until you have looked at the data in task 4, and a
# test that fixes the answer in advance will push you into inventing one.
#
# Hint: x %% 1 == 0 tests whether a number is whole; length(unique(...)) counts the
# samples that are left.


# Promise 3 (manual): the summary per guide --------------------------------------
# guide_summary() returns one row per guide. Check that there are 4 guides and that
# each has 3 transfections.
#
# Hint: the transfection is the replicate, so a count of 6 here means lanes were
# counted instead of transfections.


cat("All tests passed.\n")
