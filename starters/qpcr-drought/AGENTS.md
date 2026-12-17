# Rules for coding agents in this project

This is the module 7 case study of an introductory R course: a small qPCR analysis. The student specifies, reviews and tests; you implement, in small steps.

## Workflow

- Read `PLAN.md` before you write code. Before each change, say in two or three sentences what you understood and which files you will change.
- Work on one step at a time and stop after it, so that the student can review the diff.
- Never change the tests in `tests/` or the expected values in them. If a test fails, report it and explain why; do not make it pass by editing it.
- Do not run `git commit` or `git push`; the student commits after reviewing.
- If you need a package that is not loaded in the project, ask first.

## Data

- `data/raw/` is read-only. Never edit, move or overwrite these files.
- Outputs go to `results/`.
- The unit of replication is the plant, not the qPCR well.

## Code style

- R 4.5 and `dplyr`; the native pipe `|>`.
- Functions go in `R/`, scripts in `scripts/`. Every script runs from the project folder with `Rscript --vanilla scripts/NAME.R`.
- Short functions, clear names, a comment only where a step is not obvious.
