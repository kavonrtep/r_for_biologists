# Tasks

Work in **manual** mode for tasks 1–7 and 9 (R help and the course pages are allowed; an assistant may explain an error message but not write code). Task 8 is **collaborator** mode: an assistant may write the plotting code, and you check that each plot shows what it claims.

Each task names its **assistance mode**, what an AI assistant may do (R help and the course pages are always allowed):

- **Manual**: you do everything; an assistant may only explain an error message.
- **Tutor**: you write the code; an assistant may explain concepts and errors and give hints, but not write the solution.
- **Collaborator**: you specify and check; an assistant may write functions or tests you asked for.
- **Agent**: a coding agent changes the project under your supervision (module 7).

Put all code in `scripts/cold.R`, so that `Rscript --vanilla scripts/cold.R` runs it from top to bottom. It is the script you hand in, and it is ready for you: it loads the packages, reads the three files and has a section for each task below, with the task, space for your code and a hint. Use `readr`, `dplyr`, `tidyr` and `stringr`. After every step that can change the number of rows, check the number with `stopifnot()` against what the design says it must be.

1. **Read and inspect.** Read the three files with `read_csv()`. For each, write in `notes.md` what one row is and how many rows and columns it has. Count the control probes with `str_detect()` and a pattern anchored at the start of the name.

2. **Tidy the signals and calls.** Remove the control probes. Make one long table of signals (`probe_id`, `sample`, `signal`) and one long table of calls (`probe_id`, `sample`, `call`) with `pivot_longer()`, choosing the columns with `ends_with("_call")`. The call table's sample names must lose their `_call` suffix. Join the two tables with `relationship = "one-to-one"`. Check the row count: 390 probes × 12 samples.

3. **Split the sample names and join the sample sheet.** Split `sample` into `condition`, `time` and `replicate` with `separate_wider_delim()`, keeping the original column. Add a numeric `time_h` (6 or 24). Check with `anti_join()` in both directions that the sample names match `samples.csv`, then join it (many-to-one). Remove the samples with a RIN below 7, and note in `notes.md` which sample that was and how many rows remain.

4. **Look at the calls.** Make a boxplot of `log2(signal)` by call (base R: `boxplot(log2(signal) ~ call, data = ...)`). In `notes.md`, describe in one or two sentences what the calls mean in terms of signal.

5. **Filter by detection.** Keep a probe if it is called `P` in at least 2 replicates of at least one condition and time. (Hint: count the `P` calls per probe, condition and time with `summarise()`, then keep the probes where `any()` count is at least 2.) Use `semi_join()` to keep their rows. How many probes remain?

6. **Fold changes.** Add `log2_signal`. Compute the mean `log2_signal` per probe, condition and time, with the number of replicates behind each mean. Use `pivot_wider()` to put control and cold side by side, and compute `log2fc = cold - control` for each time. Use `pivot_wider()` again to get one row per probe with columns `lfc_6` and `lfc_24`. Classify each probe with `case_when()`: `"up"` if `lfc_24` is at least 1, `"down"` if it is at most -1, otherwise `"unchanged"`. Count the classes.

7. **Join the annotation.** Find the probes with more than one annotation row. Decide how to handle them so that the result keeps exactly one row per probe (for example, combine the gene names into one string with `str_c(gene, collapse = ";")` in a grouped summary), and justify the decision in `notes.md`. Join with `relationship = "one-to-one"` and check that the number of rows has not changed.

8. **Check the markers and plot them (collaborator).** Show the six marker genes with their `lfc_6`, `lfc_24` and class. Make a scatter plot of `lfc_24` against `lfc_6` for all probes, with the six markers highlighted and labelled (`text()`). Find the up-regulated genes whose description contains "kinase". Save the plot to `results/markers.png` with `png()` and `dev.off()`.

9. **Report.** Write the final table (one row per probe: `probe_id`, `gene`, `description`, `lfc_6`, `lfc_24`, `response`) to `results/cold_response.csv`. In `notes.md`, in 150–250 words: how many probes were up and down at 24 h; whether all six markers behaved as expected, and how the CBF genes differ from the COR genes between 6 and 24 hours; and what would have changed if the low-RIN sample had been kept (try it). Restart R, run `Rscript --vanilla scripts/cold.R` in a terminal, commit `scripts/cold.R`, `notes.md` and `results/`, and hand in with `git push`.

## Going further

- Plot the six markers' mean log2 signal over time (0 is not measured; use 6 and 24 hours) for control and cold, one panel per gene with `par(mfrow = c(2, 3))`.
- Translate tasks 2 and 6 into base R (`reshape()` or indexing, `aggregate()`, `merge()`), and check that you get the same fold changes.
