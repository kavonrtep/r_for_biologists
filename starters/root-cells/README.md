# Cell types in the Arabidopsis root tip

Module 8 assignment of R for Biologists. The folder holds real single-cell RNA-seq data from one *Arabidopsis* root-tip sample: the counts of 1,583 genes in 1,980 cells, a table of the cells and a table of the genes. Your job is to cluster the cells, decide which cluster is which cell type from known marker genes, and report how well the clusters agree with the cell types assigned by the authors of the data. The tasks are in `TASKS.md` and on the course website.

Start in a terminal, in this folder:

```sh
Rscript --vanilla scripts/check_setup.R
```

It should print: `The data are present: 1583 genes, 1980 cells.`

By the end of the assignment, this README describes the commands that rebuild every result (task 7).

The data are a subset of Oliva and Lister (2025), *Single-cell atlas of the Arabidopsis root tip*, [doi:10.5281/zenodo.17411065](https://doi.org/10.5281/zenodo.17411065), licensed CC BY 4.0. See `data/README.md`.
