# A locus figure: root length on chromosome 5

Optional assignment of extension module E3 (genome tracks in R) in R for Biologists. An association study of root length in *Arabidopsis* found a signal on chromosome 5. The folder holds the genes of the 80-kb region around it, ATAC-seq and RNA-seq signal from roots and leaves, and the association results. Your job is to build a track figure of the locus and use it to decide which gene the lead variant most likely acts on. The tasks are in `TASKS.md` and on the course website.

You need ggplot2 and patchwork; Gviz is optional. On the course server, in a terminal in this folder:

```sh
conda activate r-course-bioc
Rscript --vanilla scripts/check_setup.R
```

It should print: `The data are present: 6 genes, 1600 bins per signal track, 420 variants.`

By the end of the assignment, this README describes the commands that rebuild every result.

The genes, signals and association results are simulated for the course; the gene names and identifiers are invented. See `data/README.md`.
