# Tests of the functions in R/explorer.R (module 12 assignment, task 2).
# Run all tests from the project folder:
#   Rscript -e 'library(shiny); testthat::test_dir("tests/testthat")'
# This file is yours: an agent may not change it (see AGENTS.md). Commit the tests
# before the functions; they fail until the functions exist.


# Task 2 (manual): work two values by hand first ------------------------------------
# - A cell with total_counts = 4000 has 2 molecules of a gene. Its expression:
# - A lineage of two cells, one with a count of 2 and one with 0. Its
#   pct_expressing:


# Task 2 (manual): a tiny data set ---------------------------------------------------
# Build a matrix of 2 genes x 3 cells, with row and column names, and a cell table
# with cell_id, lineage (two lineages) and total_counts (different library sizes).
# Write the cell table in a different order from the matrix columns, so you can
# test the alignment.
#
# Hint: matrix(c(...), nrow = 2, dimnames = list(c("g1", "g2"), c("c1", "c2",
# "c3"))) gives a small matrix; the functions should work the same on it as on the
# sparse matrix in data/.


# Task 2 (manual): the tests ----------------------------------------------------------
# In test_that() blocks:
# 1. gene_values() gives the count and the expression you worked out by hand
#    (expect_equal()).
# 2. lineage_summary() gives the cells and the pct_expressing you worked out.
# 3. gene_values() refuses cells in the wrong order (expect_error()).
# 4. Two genes with the same symbol stay two separate choices in gene_choices().
#
# Hint: test_that("a cell with 2 molecules in 4000 has the expected expression", {
# ... }) holds one claim; write the expected numbers into the test, never values
# copied from the function's output.
