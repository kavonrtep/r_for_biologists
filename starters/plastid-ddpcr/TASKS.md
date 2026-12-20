# Tasks

Tasks 1–5 and 7 are **manual** (the course pages and R help are allowed; an assistant may explain an error message or a command, but not write code, commands or commit messages for you). Task 6 is **tutor** mode: an assistant may explain Quarto syntax with its own examples, but you write the report.

Each task names its **assistance mode**, what an AI assistant may do (R help and the course pages are always allowed):

- **Manual**: you do everything; an assistant may only explain an error message.
- **Tutor**: you write the code; an assistant may explain concepts and errors and give hints, but not write the solution.
- **Collaborator**: you specify and check; an assistant may write functions or tests you asked for.
- **Agent**: a coding agent changes the project under your supervision (module 7).

The script you hand in is `scripts/copy_number.R`, the colleague's script after you have moved it (task 2) and rewritten it (tasks 3 and 4). `scripts/copy_number_outline.R` is the outline of that rewrite: a section for each requirement, with space for your code and a hint. Copy its sections into `scripts/copy_number.R` as you work, and delete the outline when you are done; it is not marked.

Work in a terminal on the course server, in this folder. Commit after each task with a message that says what the commit does. Write your answers in `notes.md` (create it in task 1).

1. **Look before you change anything.** Run `pwd`, `ls -l`, `git status` and `git log --oneline`. Run `Rscript --vanilla analysis_FINAL_v2.R`. In `notes.md`, copy the error message, and list three lines of the script that would make it fail or behave differently on another computer, with the reason for each. Open `summary.csv`: what is wrong with its last row, and what is `n`?

2. **Lay out the project.** Create `data/raw/`, `scripts/` and `results/`. Move the two data files into `data/raw/` and the script to `scripts/copy_number.R`, with `git mv` so that Git records the moves. Remove the stale `summary.csv` with `git rm`. Check with `git status` before you commit.

3. **Make the script run from a clean session.** Edit `scripts/copy_number.R`, following the sections of `scripts/copy_number_outline.R`, so that `Rscript --vanilla scripts/copy_number.R`, run from the project folder, works:
   - no `setwd()`, `rm(list = ls())` or `save.image()`; paths relative to the project folder;
   - exclude the well with a missing value and the failed wells (zeros) so that no row of missing values appears, and print how many wells were excluded with `message()`;
   - join the samples by `sample` explicitly and check with `stopifnot()` that the join keeps the number of wells;
   - compute the copy number of each well (plastid divided by nuclear), average the wells of each sample first, then summarise the samples for each accession and leaf age (mean, standard deviation and number of plants); check that there are 12 groups of 3 plants;
   - write `results/copy_number.csv` and a figure `results/copies_by_age.png` (17 cm wide, with `ggsave()`) that shows every plant.
   Before you commit, look at your change with `git diff`.

4. **Arguments from the command line.** Let the script take three arguments: the wells file, the samples file and the output folder (`commandArgs(trailingOnly = TRUE)`). Without arguments it uses the paths of task 3. With a wrong number of arguments, or an input file that does not exist, it stops with a message that says what was expected. Run it with a misspelt file name and check the exit status with `echo $?`; write both results in `notes.md`.

5. **Decide what Git tracks.** The results can be rebuilt from the data and the code. Add `results/` and the files that R and Quarto create (`.RData`, `report.html`, `report_files/`) to `.gitignore`. Check that `git status` no longer lists them.

6. **Report (tutor).** Write `report.qmd`: a title, two or three sentences on the experiment, the table of `results/copy_number.csv` with `knitr::kable()`, the figure, and a paragraph whose numbers come from inline R code: the numbers of wells, of excluded wells and of plants, and the change in mean copy number from 14 to 28 days in each accession, rounded with `round()`. Say which accession changed least. End with `sessionInfo()`. Render it with `quarto render report.qmd`.

7. **Prove it works for someone else.** Write the README: what the project is, the folder layout, and the exact commands, in order, that rebuild the results and the report. Commit and push. Then clone your own repository into a new folder (`git clone /srv/r-course/git/$USER/06-plastid-ddpcr.git /tmp/$USER-check`), run the commands from your README there, and note in `notes.md` whether everything worked the first time. Fix the README if it did not, then push again.

## Going further

- Rewrite the argument handling with the `optparse` package: options `--wells`, `--samples` and `--outdir`, with defaults and a `--help` message.
- Give the report a parameter (`params: accession: Cvi-0`) and render one report per accession from the terminal with `quarto render report.qmd -P accession:Col-0`.
