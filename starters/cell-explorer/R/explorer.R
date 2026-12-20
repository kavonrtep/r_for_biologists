# Analysis functions for the explorer (module 12 assignment, task 2).
# Shiny loads every file in R/ before app.R, and the tests load this file with
# source() without starting the app. So it only defines functions: no library()
# calls, no reading files outside a function, no printing.
#
# Write the tests in tests/testthat/test-explorer.R first, then the functions here
# until they pass. A "Hint" line is there if you get stuck; try without it first.


# Task 2 (manual): load_explorer_data(dir = "data") --------------------------------
# Reads the three files in dir, puts the cell table in the order of the matrix
# columns with match(), checks with stopifnot(identical(...)) that the cells and the
# genes are in the order of the matrix, and returns a list with counts, cells and
# genes.
#
# Hint: colnames(counts) is the order you want; match(colnames(counts),
# cells$cell_id) gives, for each column, the row of the cell table that belongs
# there. The genes are checked against rownames(counts).


# Task 2 (manual): gene_values(counts, cells, gene_id) -----------------------------
# Returns the cell table with two new columns: count, the raw count of that gene in
# each cell, and expression, log1p(count / total_counts * 10000). Stops if the cells
# are not in the order of the matrix columns.
#
# Hint: counts[gene_id, ] is one row of a sparse matrix; as.numeric() makes it a
# plain vector. The library size is cells$total_counts, never colSums(counts).


# Task 2 (manual): lineage_summary(values) -----------------------------------------
# One row per lineage: lineage, cells, pct_expressing (percentage of cells with a
# count above zero, rounded to one decimal) and mean_expression (rounded to three).
#
# Hint: split(values, values$lineage) gives one data frame per lineage; the mean of
# a logical vector such as count > 0 is the fraction of TRUE.


# Task 2 (manual): gene_choices(genes) ---------------------------------------------
# A named vector: the values are the gene identifiers, the names are labels such as
# "MYB36 (AT5G57620)", or the identifier alone for a gene without a symbol.
#
# Hint: setNames(values, names). Check what an empty symbol looks like in
# data/root_genes.csv: NA, "" or both.


# Task 4 (collaborator): a display helper for the table -----------------------------
# renderTable() has one digits setting for all columns, so the table on screen needs
# the percentage formatted to one decimal and the mean to three, as text. Specify a
# small function that does this to a copy of summary_table(), and keep
# summary_table() itself numeric (the download uses it). Check the xylem mean: it
# must show as 0.004, not 0.
