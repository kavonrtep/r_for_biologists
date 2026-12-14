# Audit the sample labels and contrast in a plant count analysis

The counts are simulated for six hypothetical plants, one sample per plant. Three are labeled `shade` and three `sun`. Each row is an invented feature ID. The fixture was generated using seed 4206 and negative-binomial draws with size 25, different average counts by feature, and a library size multiplier for each sample. Features F001–F003 were given higher expected counts in sun, F004–F006 lower expected counts in sun, and the rest the same condition effect. The final row F121 is all zero. These data represent no real organism or gene.

From this directory, create and activate the separate environment, then run the example. Once installed, the analysis uses only local files.

```bash
conda env create -f environment.yml
conda activate r-course-counts
Rscript --vanilla analyse.R data/counts.tsv data/samples.tsv results.csv
Rscript --vanilla check.R
```

## Trace the analysis

1. Open both TSVs. The columns in `counts.tsv` follow library order. The rows in `samples.tsv` arrive in a different order. Predict which label belongs to L01. Check sample IDs before reordering the annotations, then confirm that the labels still describe the right plants.
2. Read `design = ~ condition` and the contrast `c("condition", "sun", "shade")`. This model estimates a condition difference in normalized counts for each feature. A positive log2 fold change indicates a higher model-estimated count in sun. A log2 fold change of 2 represents a fourfold ratio. Check that the estimated signs for F001 and F004 match their directions in the simulation. [DESeq2 vignette](https://bioconductor.org/packages/release/bioc/vignettes/DESeq2/inst/doc/DESeq2.html)
3. Compare `pvalue` and `padj` in the output. The example disables independent filtering so the adjustment can be compared directly with `p.adjust(results$pvalue, method = "BH")`. Check why F121 has a missing estimate and a missing p-value. Report the contrast direction, the effect estimate, and the adjusted p-value together. [R documentation for p.adjust](https://stat.ethz.ch/R-manual/R-devel/library/stats/html/p.adjust.html)
4. Rerun after changing only the order of the metadata rows. The supplied check also replaces one sample ID and verifies that the analysis stops before fitting. For an extension, reverse `sun` and `shade` in the contrast. Predict the effect on the sign of F001 and F004 before running again.

For an independent review, trace one sample ID through the tables and one feature ID through the result. A collaborator can review the matching and contrast after you have stated those expectations. In a real study, first check whether the experimental design separates the condition from other variables such as the processing batch. Report the DESeq2 version and your filtering choices with the analysis.
