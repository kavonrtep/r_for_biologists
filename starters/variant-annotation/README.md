# Annotate the EMS variants

Module 10 assignment of R for Biologists. In module 6 you tidied the variant calls from the lab's EMS screen and rebuilt the report from them. The calls told you *where* the mutations are. They did not tell you what any of them does.

This folder holds the same screen called against the group's annotated draft assembly: five short chromosomes, 197 annotated genes, and 38 variants in the parent line and three mutants. Your job is to place every variant on the annotation, work out what the coding ones do to the protein, and give a verdict on the three candidate genes in `data/raw/candidates.csv`.

The tasks are in `TASKS.md` and on the course website.

Start in a terminal, in this folder:

```sh
Rscript --vanilla scripts/check_setup.R
```

It should print: `The data are present: 5 chromosomes, 700,000 bp, 197 genes, 38 calls, 3 candidates.`

By the end of the assignment, this README describes the commands that rebuild every result.

The assembly, the annotation and the variants are simulated. See `data/README.md`.
