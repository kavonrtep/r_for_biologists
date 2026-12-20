# Tasks

This assignment is optional. Work in **collaborator** mode: an assistant may write code you have specified, but you decide what it must do, check it and explain it. Work on the course server with `conda activate r-course-bioc`. Write your analysis in `scripts/analysis.R` (it must run with `Rscript --vanilla scripts/analysis.R` from this folder) and your answers in `notes.md`. Use the five wild-type samples and the two *scr-4* samples (`sc_25`, `sc_36`). Commit after each task. Allow about 2 hours; if you reach them, stop and write in `notes.md` where you stopped.

1. **Load, check and filter.** Build a `SingleCellExperiment` of the wild-type and *scr-4* cells, after checking with `stopifnot()` that the count columns and the cell table are in the same order. Flag outliers with `perCellQCFilters()` per sample (`batch = sample`) and remove them. In `notes.md`: how many cells did each sample lose, and would one set of thresholds for all samples have treated them differently?

2. **Map the cells.** Normalise with the library sizes in `total_counts`, choose 1,000 variable genes within samples, compute 20 principal components and a UMAP, and save the UMAP coloured by `ref_lineage`, one panel per genotype, as `results/umap.png`. In `notes.md`: which parts of the map are missing or thinner in *scr-4*?

3. **Composition with replicates.** From `data/pseudobulk_samples.csv`, compute the percentage of each lineage in each sample and plot it with one point per sample (`results/composition.png`). In `notes.md`: which lineages differ by more than the wild-type samples differ among themselves? Is the endodermis gone, or reduced?

4. **Pseudobulk within cell types.** Test *scr-4* against the wild type with edgeR in the cortex and in the endodermis, using only pseudobulk columns with at least 20 cells. Save the cortex table as `results/cortex_scr4_vs_wt.csv`. Look up MYB36, CASP1, SCR, SCL3 and MGP. In `notes.md`: what happens to MYB36 and CASP1 in the *scr-4* cortex, and to SCR in the cells labelled endodermis? Does this support a single layer with mixed identity?

5. **Cells against samples.** Run a Wilcoxon test of *scr-4* against wild-type cortex cells in the cell-level file and count the genes with an adjusted p-value under 0.05. In `notes.md`: how does it compare with task 4, and which count would you trust, and why?

6. **Signs of a batch, and the report.** Test the five largest cell types and count the genes significant in all five; compute the correlations between whole-sample profiles. In `notes.md`: which findings would survive if the genotype were confounded with a batch? Finish with a "What to report" paragraph. Write in `README.md` the command that rebuilds everything, and add an **AI-use statement**: which tools you used, for which tasks, and how you checked the results.

## Without an assistant

Do every task yourself with the Concepts guide, the case study and the OSCA book. Write in your AI-use statement that you worked without assistance.
