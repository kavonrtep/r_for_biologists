# Compare two growth curves

Allow 35 minutes. Open a terminal in this folder and run these commands with base R 4.5 or later. They work offline and use paths relative to this folder.

```sh
Rscript --vanilla scripts/check_setup.R
Rscript --vanilla scripts/explore.R
```

The check prints “Eight observations are ready.” On the course server, this folder is your assignment repository: it already holds these files as its first commit, so there is nothing to initialise. If you downloaded the ZIP instead, run `git init`, `git add .` and `git commit -m "Add the files as received"` once. Read TASKS.md, then save your work in this directory: `scripts/explore.R` is a scratch file to try things in, and the finished analysis belongs in `scripts/curves.R`, which you hand in together with `growth.png` and `interpretation.md`. The supplied data are synthetic. Read data/README.md for units and assumptions.
