# Tasks

Tasks 1–5 and 7 are **manual** (the course pages and R help are allowed; an assistant may explain an error message or a command, but not write code, commands or commit messages for you). Task 6 is **tutor** mode: an assistant may explain Quarto syntax with its own examples, but you write the report.

Work in a terminal on the course server, in this folder. Commit after each task with a message that says what the commit does. Write your answers in `notes.md` (create it in task 1).

1. **Look before you change anything.** Run `pwd`, `ls -l`, `git status` and `git log --oneline`. Run `Rscript --vanilla analysis_FINAL_v2.R`. In `notes.md`, copy the error message, and list three lines of the script that would make it fail or behave differently on another computer, with the reason for each. Open `summary.csv`: what is wrong with its last row, and what is `n`?

2. **Lay out the project.** Create `data/raw/`, `scripts/` and `results/`. Move the two data files into `data/raw/` and the script to `scripts/spad_summary.R`, with `git mv` so that Git records the moves. Remove the stale `summary.csv` with `git rm`. Check with `git status` before you commit.

3. **Make the script run from a clean session.** Edit `scripts/spad_summary.R` so that `Rscript --vanilla scripts/spad_summary.R`, run from the project folder, works:
   - no `setwd()`, `rm(list = ls())` or `save.image()`; paths relative to the project folder;
   - exclude missing readings and zeros so that no row of missing values appears, and print how many readings were excluded with `message()`;
   - join the plots by `plot` explicitly and check with `stopifnot()` that the join keeps the number of readings;
   - average the five plants of each plot first, then summarise the plots for each line and nitrogen rate (mean, standard deviation and number of plots); check that there are 12 groups of 3 plots;
   - write `results/spad_summary.csv` and a figure `results/spad_by_nitrogen.png` (17 cm wide, with `ggsave()`) that shows every plot.
   Before you commit, look at your change with `git diff`.

4. **Arguments from the command line.** Let the script take three arguments: the readings file, the plots file and the output folder (`commandArgs(trailingOnly = TRUE)`). Without arguments it uses the paths of task 3. With a wrong number of arguments, or an input file that does not exist, it stops with a message that says what was expected. Run it with a misspelt file name and check the exit status with `echo $?`; write both results in `notes.md`.

5. **Decide what Git tracks.** The results can be rebuilt from the data and the code. Add `results/` and the files that R and Quarto create (`.RData`, `report.html`, `report_files/`) to `.gitignore`. Check that `git status` no longer lists them.

6. **Report (tutor).** Write `report.qmd`: a title, two or three sentences on the trial, the table of `results/spad_summary.csv` with `knitr::kable()`, the figure, and a paragraph whose numbers come from inline R code: the numbers of readings, of excluded readings and of plots, and the change in mean SPAD from 0 to 120 kg N/ha in each line, rounded with `round()` (why does an unrounded change print as `9.40000000000001`?). Say which line responded least. End with `sessionInfo()`. Render it with `quarto render report.qmd`.

7. **Prove it works for someone else.** Write the README: what the project is, the folder layout, and the exact commands, in order, that rebuild the results and the report. Commit and push. Then clone your own repository into a new folder (`git clone /srv/r-course/git/$USER/06-nitrogen-spad.git /tmp/$USER-check`), run the commands from your README there, and note in `notes.md` whether everything worked the first time. Fix the README if it did not, then push again.

## Going further

- Rewrite the argument handling with the `optparse` package: options `--readings`, `--plots` and `--outdir`, with defaults and a `--help` message.
- Give the report a parameter (`params: line: WL-317`) and render one report per line from the terminal with `quarto render report.qmd -P line:WL-101`.
