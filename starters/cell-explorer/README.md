# Root-tip cell explorer

Module 12 assignment of R for Biologists. The folder holds real single-cell RNA-seq data from one pooled sample of *Arabidopsis* root tips (the same data as module 8: 1,583 genes in 1,980 cells, 220 taken from each lineage for teaching, with the cell lineages assigned by the authors of the data) and the first lines of a Shiny app. You turn it into an explorer: choose a gene, see where it is expressed on the cell map and in which lineages, filter the cells, and download the numbers shown — with tests that prove the numbers are right. The tasks are in `TASKS.md` and on the course website.

Start in a terminal, in this folder:

```sh
Rscript --vanilla scripts/check_setup.R
```

It should print `The data are present: 1583 genes, 1980 cells.` and the installed versions of Shiny and bslib. Then start R in this folder and run the app with `shiny::runApp()`.

By the end of the assignment, this README says how to run the app and the tests, and what numbers to expect (task 9).

The data are a subset of Oliva and Lister (2025), *Single-cell atlas of the Arabidopsis root tip*, [doi:10.5281/zenodo.17411065](https://doi.org/10.5281/zenodo.17411065), licensed CC BY 4.0. See `data/README.md`.
