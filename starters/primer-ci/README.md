# Primer checks: a lab project on GitHub

Optional assignment of extension module E4 (collaborating with Git and GitHub) in R for Biologists. The root lab keeps its qPCR primers in a table, with R functions that compute their GC content and melting temperature. Two colleagues have each pushed a branch with a new feature, nobody has reviewed them, and the tests have never run anywhere but on Kim's laptop. Your job is to put the project on GitHub, make GitHub run the tests, fix the bug they find through an issue and a pull request, review both branches, resolve the conflict between them and protect `main`. The tasks are in `TASKS.md` and on the course website.

You need Git, R with testthat, and a GitHub account with your SSH key (module 6). On the course server, in a terminal in this folder:

```sh
Rscript --vanilla scripts/check_setup.R
bash scripts/make_history.sh
```

The first should print: `The data are present: 8 primers, 4 tests.` The second turns the folder into a Git repository with three branches; run it once.

Run the tests with `Rscript -e 'testthat::test_dir("tests/testthat")'`, and the primer report with `Rscript -e 'source("R/primers.R"); print(primer_report(read.csv("data/primers.csv")))'`.

The primer sequences are invented for the course. See `data/README.md`.
