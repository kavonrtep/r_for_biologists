# Cluster the cells of the root tip and name the clusters from marker genes.
# Module 8 assignment. The full tasks are in TASKS.md and on the course website.
#
# This is the script you hand in. It has a section for each step of the analysis, with
# space for the code and a "Hint" line to use if you get stuck. In task 3 the agent
# writes the code of the first seven sections, one step per request, and you review
# every diff before you accept it; without an agent you write them yourself, which is a
# full answer. The last two sections are yours.
#
# The script must run from the project folder in a clean session:
#   Rscript --vanilla scripts/cluster_cells.R
# Task 1 (looking at the data) belongs in the console and in notes.md; the function
# normalise_log() belongs in R/normalise.R, with your test in tests/test_normalise.R.

library(Matrix)

counts <- readRDS("data/root_counts.rds")
cells <- read.csv("data/root_cells.csv")
genes <- read.csv("data/root_genes.csv")


# Step 1 (agent): align the cell table with the matrix ---------------------------
# The rows of root_cells.csv are not in the order of the matrix columns. Reorder the
# table so that its rows follow colnames(counts), and check the result with
# stopifnot() before anything else uses it.
#
# Hint: match() gives the order; identical(cells$cell_id, colnames(counts)) is the
# check. Matching by position instead of by cell_id is the mistake to look for.


# Step 2 (agent): remove the damaged cells ---------------------------------------
# Remove the cells whose pct_mito is above the cutoff you chose in task 1, from the
# matrix and from the cell table together. Report how many cells were removed.
#
# Hint: one logical vector, used for the columns of the matrix and the rows of the
# table, keeps the two in step. With a cutoff of 5% you keep 1,871 cells.


# Step 3 (agent): normalise ------------------------------------------------------
# Normalise with normalise_log() from R/normalise.R and the library size of each cell.
#
# Hint: the library size is total_counts in the cell table, counted over all 22,179
# genes. The column sums of the matrix cover only the 1,583 selected genes, so searching
# the agent's code for colSums is a quick way to catch that error.


# Step 4 (agent): choose the variable genes --------------------------------------
# Keep the 500 genes with the largest variance of the normalised values, mitochondrial
# genes excluded.
#
# Hint: genes$mitochondrial marks them; apply(..., 1, var) gives one variance per gene,
# and sort(decreasing = TRUE) the ranking.


# Step 5 (agent): principal component analysis -----------------------------------
# PCA of the cells on those genes, with prcomp(scale. = TRUE). Keep the proportion of
# variance explained, which the figure's axis labels need.
#
# Hint: prcomp() expects observations in rows, so the matrix has to be transposed; the
# proportions are pca$sdev^2 / sum(pca$sdev^2). Expect 15.5% for PC1 and 9.5% for PC2.


# Step 6 (agent): cluster the cells ----------------------------------------------
# Ward clustering of the distances between cells on the first 15 principal components,
# cut into 9 clusters.
#
# Hint: dist() on pca$x[, 1:15], then hclust(method = "ward.D2") and cutree(k = 9).


# Step 7 (agent): write the results ----------------------------------------------
# Write results/clusters.csv (cell, cluster, lineage, PC1, PC2) and the figure
# results/pca_clusters.png, coloured by cluster, with the variance explained on the
# axes.
#
# Hint: dir.create("results", showWarnings = FALSE) first; sprintf("PC1 (%.1f%%)", ...)
# puts the percentage in the axis label.


# Task 4 (manual): which cluster is which? ---------------------------------------
# Make the table of clusters against the authors' lineage. Compute the mean normalised
# expression of each known marker in each cluster, drop the markers that are not
# detected in any kept cell, and show the rest as a heatmap scaled by row. Keep the
# evidence that names each cluster: each marker's mean in its cluster against the other
# clusters, and the fraction of the cluster's cells in which it is detected.
#
# Hint: genes$known_marker marks the 19 markers and genes$symbol gives their names;
# table(cluster, cells$lineage) compares the clusters with the labels. A marker with no
# counts has a constant row, so row scaling divides by zero: check for it before you
# scale, not after the plot fails.


# Task 5 (collaborator, optional): test the markers ------------------------------
# For each detected marker, compare its normalised expression in the cluster where its
# mean is highest with all other cells, correct the p-values over the markers, and write
# results/marker_tests.csv. An assistant may write the function; you decide what is
# compared, check one marker by hand, and explain in notes.md what the p-values are
# worth when the clusters were built from these same values.
#
# Hint: wilcox.test(exact = FALSE) and p.adjust(method = "BH"). Skip this section if you
# are short of time; results/marker_tests.csv is not required.
