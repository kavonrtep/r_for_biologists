# Root cell types in shr and scr mutants

Optional assignment of extension module E10 (single-cell RNA-seq) in R for Biologists. The folder holds real single-cell RNA-seq data from *Arabidopsis* roots: five wild-type samples and two samples each of the *shr-2* and *scr-4* mutants, which lack the normal two-layered ground tissue. Your job is to find out what is left of the ground tissue in *scr-4*: which cell types change in proportion, and which genes change within a cell type, with the sample, not the cell, as the replicate. The tasks are in `TASKS.md` and on the course website.

You need SingleCellExperiment, scuttle, scran, scater and edgeR. On the course server, in a terminal in this folder:

```sh
conda activate r-course-bioc
Rscript --vanilla scripts/check_setup.R
```

It should print: `The data are present: 3600 cells, 2181 genes, 9 samples.`

By the end of the assignment, this README describes the commands that rebuild every result.

The data are from Shahan et al. (2022), *A single-cell Arabidopsis root atlas reveals developmental trajectories in wild-type and cell identity mutants*, Developmental Cell 57: 543–560, GEO series [GSE152766](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE152766). See `data/README.md`.
