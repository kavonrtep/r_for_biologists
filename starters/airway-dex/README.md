# Dexamethasone in airway smooth muscle cells

Optional assignment of extension module E1 (differential expression with DESeq2) in R for Biologists. The folder holds real RNA-seq counts from primary human airway smooth muscle cells of four donors, each grown with and without the glucocorticoid dexamethasone (1 µM, 18 hours): eight samples. Your job is to find the genes that respond to dexamethasone, with a design that accounts for the donors, and to check the result against genes the authors confirmed independently. The tasks are in `TASKS.md` and on the course website.

You need DESeq2. On the course server, in a terminal in this folder:

```sh
conda activate r-course-bioc
Rscript --vanilla scripts/check_setup.R
```

It should print: `The data are present: 22369 genes, 8 samples.`

By the end of the assignment, this README describes the commands that rebuild every result.

The data are from Himes et al. (2014), *RNA-Seq transcriptome profiling identifies CRISPLD2 as a glucocorticoid responsive gene that modulates cytokine function in airway smooth muscle cells*, PLoS ONE 9: e99625, [doi:10.1371/journal.pone.0099625](https://doi.org/10.1371/journal.pone.0099625) (CC BY 4.0), as packaged in the Bioconductor data package `airway` 1.34.0 by Michael Love (LGPL). See `data/README.md`.
