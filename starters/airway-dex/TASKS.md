# Tasks

This assignment is optional. Work in **collaborator** mode: an assistant may write code you have specified, but you decide what it must do, check it and explain it. Work on the course server with `conda activate r-course-bioc`. Write your analysis in `scripts/analysis.R` (it must run with `Rscript --vanilla scripts/analysis.R` from this folder) and your answers in `notes.md`. Commit after each task. Allow about 2 hours; if you reach them, stop and write in `notes.md` where you stopped.

1. **Line up and set the reference.** Read the three files. Put the sample sheet in the order of the count columns by `run`, set the row names, and check the order with `stopifnot()`. Make `treatment` a factor with `untrt` as the reference. In `notes.md`: what would the default reference have been, and what would that have done to the fold changes?

2. **Two designs.** Build a `DESeqDataSet` with `~ treatment` and one with `~ cell_line + treatment`, run `DESeq()` on both, and count the genes with `padj < 0.05`. Check with `resultsNames()` that both test treated against untreated. In `notes.md`: which design finds more genes, and why does the pairing of samples by cell line make the difference?

3. **Look at the samples.** Compute `vst(dds, blind = TRUE)` and plot the PCA with colour for treatment and shape for cell line; save it as `results/pca.png`. In `notes.md`: what separates the samples on PC1, and what on PC2?

4. **Check against independent evidence.** Join the symbols from `genes.csv` to the results (count the rows before and after) and look up DUSP1, FKBP5, KLF15, TSC22D3 and PER1, which the authors confirmed by qPCR, and CRISPLD2, the gene the paper is about. Save the annotated results as `results/dex_results.csv`, sorted by `padj`. In `notes.md`: are all six significant and up? What would it mean if one were not?

5. **Effect size.** Of the significant genes, how many change at least twofold? Then run `results(dds, lfcThreshold = 1, alpha = 0.05)` and count again. In `notes.md`: why are the two numbers so different, and which one would you report as "genes that change more than twofold"?

6. **Figures and wrap-up.** Make a volcano plot (`results/volcano.png`) with the six genes labelled, and a heatmap of the 30 most significant genes with row scaling (`results/heatmap.png`). Write in `README.md` the command that rebuilds everything, and add an **AI-use statement**: which tools you used, for which tasks, and how you checked the results. Push.

## Without an assistant

Do every task yourself with the Concepts guide and the DESeq2 vignette. Write in your AI-use statement that you worked without assistance.
