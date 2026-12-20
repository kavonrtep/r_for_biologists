# Tasks

Tasks 1, 2, 4 and 7 are **manual** (no assistant writes them; the course pages and R help are allowed). Task 3 is **agent** mode: OpenCode implements, and you review, test and commit. The optional task 5 is **collaborator** mode: an assistant may write the test function; you decide what is tested and explain the result. Task 6 is **tutor** mode: an assistant may explain Quarto syntax with its own examples; you write the report. Work in a terminal on the course server, in this folder. Commit after each task. Keep a log in `notes.md` (create it in task 1).

Each task names its **assistance mode**, what an AI assistant may do (R help and the course pages are always allowed):

- **Manual**: you do everything; an assistant may only explain an error message.
- **Tutor**: you write the code; an assistant may explain concepts and errors and give hints, but not write the solution.
- **Collaborator**: you specify and check; an assistant may write functions or tests you asked for.
- **Agent**: a coding agent changes the project under your supervision (module 7).

The script you hand in is `scripts/cluster_cells.R`. It is ready for you: it loads the three files and has a section for each step of the analysis, with space for the code and a hint. The agent fills in the steps of task 3 under your review, or you write them yourself; the sections for tasks 4 and 5 are yours.

1. **Look at the data.** Run `Rscript --vanilla scripts/check_setup.R` and read `data/README.md`. In R, load the three files and check whether the rows of `root_cells.csv` are in the order of the matrix columns. Plot histograms of `total_counts` (on a log scale) and `pct_mito`. Choose a cutoff for `pct_mito` above which you remove a cell, and write it in `notes.md` with your reason. How many cells does it remove, and from which lineages?

2. **Plan and tests.** In `notes.md`, write the analysis as small steps: align, filter, normalise, choose genes, PCA, cluster, compare with the authors' labels. Work one example by hand: a cell with `total_counts` = 4000 has 2 molecules of a gene. What is its normalised value, `log1p(counts / total_counts * 10000)`? Write `tests/test_normalise.R`, which sources `R/normalise.R` and checks `normalise_log(counts, library_size)` on a matrix of 2 genes × 2 cells whose answers you computed by hand, including one cell with a different library size. Add at least two rules of your own to `AGENTS.md`.

3. **Agent: normalise and cluster.** Start `opencode`. Ask for `R/normalise.R` first; run your test. Then work through the sections of `scripts/cluster_cells.R`, asking for one step at a time and following your plan: align the cell table to the matrix by `cell_id`; remove the cells above your cutoff; normalise with `normalise_log()` and `total_counts`; keep the 500 most variable nuclear genes (variance of the normalised values); PCA with `prcomp(scale. = TRUE)`; Ward clustering (`hclust(method = "ward.D2")`) of the first 15 principal components; 9 clusters with `cutree()`. It writes `results/clusters.csv` (cell, cluster, lineage, PC1, PC2) and `results/pca_clusters.png`. Review every diff: are the cells matched by identifier? Which library size is used? Are mitochondrial genes kept out of the variable genes? With a cutoff of 5%, you should keep 1,871 cells, and PC1 should explain 15.5% of the variance. Log your requests, what you checked and what you rejected.

4. **Which cluster is which?** Make the table of clusters against the authors' `lineage`. Compute the mean normalised expression of the 19 known markers in each cluster, and show it as a heatmap scaled by row. Drop any marker with no detected counts first: its row is constant, so row scaling divides by zero. Name each cluster from its markers, and compare your names with the table. Keep the descriptive evidence for the report: for each marker you use, its mean expression in the cluster against the other clusters and the fraction of the cluster's cells in which it is detected. Which lineages does the clustering separate cleanly, and which does it mix? Write the answers in `notes.md`.

5. **Optional, collaborator: test the markers.** Skip this task if you are short of time; `results/marker_tests.csv` is not required. For each known marker that is detected, compare its normalised expression in the cluster where it is highest with all other cells (`wilcox.test()`), and correct the p-values over the markers with `p.adjust(method = "BH")`. Write `results/marker_tests.csv`. Then answer in `notes.md`: why are the p-values so small? What is *n* in these tests? The clusters were built from these same values and you then picked the cluster where each marker is highest, so the BH correction does not make the comparison fair: say what the tests describe and what they cannot establish from cells of a single sample.

6. **Report (tutor).** Write `report.qmd`: the question, the data and its source, your quality-control decision, the PCA figure coloured by cluster, the cluster-by-lineage table, the marker heatmap, and a paragraph whose numbers come from inline code (cells kept and removed, variance explained by PC1 and PC2, the clusters you could name). Render it with `quarto render report.qmd`.

7. **Wrap up.** In `README.md`, add the commands that rebuild everything, with the numbers to expect, and an **AI-use statement**: which tool and model you used, for which tasks, and how you checked the results. Push.

## Without an agent

If you cannot use an agent, do task 3 yourself in manual mode, with the [Concepts guide](https://kavonrtep.github.io/r_for_biologists/lessons/08-statistics-reporting/concepts.html) of module 8 and R help.

## Going further

- Repeat the clustering with average linkage and with `kmeans(centers = 9, nstart = 25)`. Compare the three clusterings with each other and with the authors' labels.
- Plot the cells on the authors' UMAP coordinates (`umap_1`, `umap_2`), coloured by your clusters. Where do the mixed clusters lie?
- Change the number of variable genes (200, 1000) and the number of principal components (5, 30). Which results change?
