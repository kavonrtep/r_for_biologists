# Compare four draft assemblies

Module 11 assignment of R for Biologists. The group sequenced the same small genome four ways and wants to know which draft to carry forward. Flow cytometry puts the genome at about **200,000 bases**.

In this assignment you build an R package, `contigstats`, around the calculation that answers the question: how contiguous is each assembly, and how much of each one is actually sequence. You write the tests before the code, document the functions, check and install the package, and then use it from a fresh R session the way a colleague would.

The tasks are in `TASKS.md` and, in full, on the course website.

Start in a terminal, in this folder, with the `r-course` environment active:

```sh
conda activate r-course
Rscript --vanilla scripts/check_setup.R
```

It should print: `The data are present: 4 assemblies, 141 records, 745,570 bases.`

By the end of the assignment, this README describes the commands that rebuild every result, including how to install the package.

The assemblies are simulated. See `data/README.md`.
