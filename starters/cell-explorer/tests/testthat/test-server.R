# Tests of the running server (module 12 assignment, tasks 5, 6 and 8).
# Run all tests from the project folder:
#   Rscript -e 'library(shiny); testthat::test_dir("tests/testthat")'
# shinyAppDir("../..") loads app.R from two folders up.


# Task 5 (manual): pin the numbers with testServer() --------------------------------
# First, outside the app and without Shiny, compute with your own functions for MYB36
# (AT5G57620) at a maximum of 5% mitochondrial reads: the cells kept, the endodermis
# cells and the percentage of them expressing. Then test the server for the same
# numbers, starting from this outline (remove the # signs and fill in the dots):
#
# test_that("MYB36 at most 5% mitochondrial reads matches the hand check", {
#   testServer(shinyAppDir("../.."), {
#     session$setInputs(gene = "AT5G57620", lineages = c("cortex", "endodermis", ...),
#                       max_mito = 5)
#     expect_equal(nrow(selected()), 1871)
#     # ... the endodermis row of summary_table()
#   })
# })
#
# Write out all nine lineage names. Check the screen too: expect_match(output$summary,
# "0.004") (the xylem mean). Add a second test that no lineage selected gives your
# message: expect_error(output$summary, "your message").
#
# Hint: unique(cells$lineage) lists the names once; copy them into the test rather
# than computing them there. summary_table()[summary_table()$lineage == "endodermis", ]
# picks one row.


# Task 6 (collaborator): the download matches the table -----------------------------
# In one testServer() session: change the slider, then select a single lineage, then
# change the gene, and after each step compare read.csv(output$download) with
# summary_table() column by column (lineage, cells, percentage, mean). With no
# lineage selected, expect_error(output$download, ...) with your message.
#
# Hint: a small function inside the testServer() block that does the four
# comparisons saves writing them three times.


# Task 8 (agent, optional): the comparison -------------------------------------------
# Test the Compare button yourself, in a new test_that() block, with
# session$setInputs(compare = 1). What must the table hold, and what must not happen
# before the button is pressed?
