# Steps of the case study

The module 6 case study on the course website walks through these steps, with the commands and what to expect. Work in a terminal in this folder.

1. Put the folder under version control: `git init`, `git add .`, `git commit -m "Add the variant-report project as received"`.
2. Follow the README: run `scripts/check_setup.R`, then `scripts/prepare.R`. Read the error message and find the wrong path.
3. Fix the path, look at the change with `git diff`, rerun, and commit.
4. Run `scripts/figure.R` and render the report. Check its numbers against the calls.
5. Damage a raw file on purpose, see it with `git status` and `git diff`, and restore it with `git restore`.
6. Add `data/derived/`, `results/` and the rendered report to `.gitignore`.
7. Delete everything that the scripts made and rebuild it with the README commands alone.
