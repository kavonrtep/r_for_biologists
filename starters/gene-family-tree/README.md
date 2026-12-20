# A gene-family tree: the NTL family

Optional assignment of extension module E2 (phylogenetic trees in R) in R for Biologists. The folder holds an alignment of 18 coding sequences of an invented nitrate-responsive gene family, *NTL*, from eight land plants, and a table of how strongly each gene responds to nitrate. Your job is to build and root the family tree, decide which genes are orthologs and which are paralogs, measure how well the tree is supported, and draw it with the nitrate response beside it. The tasks are in `TASKS.md` and on the course website.

You need ape, phangorn and ggtree. On the course server, in a terminal in this folder:

```sh
conda activate r-course-bioc
Rscript --vanilla scripts/check_setup.R
```

It should print: `The data are present: 18 sequences of 900 sites, 17 rows of gene data.`

By the end of the assignment, this README describes the commands that rebuild every result.

The sequences and responses are simulated along a known tree, so the course can check the answers; the gene family and its names are invented. See `data/README.md`.
