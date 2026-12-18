# Compare two growth curves

Allow 35 minutes. Extract the ZIP, open a terminal in the bacterial-growth directory, and run these commands with base R 4.5 or later. They work offline and use paths relative to this directory.

```sh
Rscript --vanilla scripts/check_setup.R
Rscript --vanilla scripts/explore.R
git init
git add .
git commit -m "Start growth analysis"
```

The check prints “Eight observations are ready.” If Git asks for your identity, configure your name and email for this project. Read TASKS.md, then save your work in this directory: `scripts/explore.R` is a scratch file to try things in, and the finished analysis belongs in `scripts/curves.R`, which you hand in together with `growth.png` and `interpretation.md`. The supplied data are synthetic. Read data/README.md for units and assumptions.
