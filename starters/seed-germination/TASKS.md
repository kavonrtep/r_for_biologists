# Tasks

Work in **manual** mode for tasks 1–5 (R help and the course pages are allowed). Task 6 is **tutor** mode: an assistant may question your reasoning or explain an error, but you write the text.

1. **Look before importing.** Print the first lines of both raw files with `readLines()`. In `notes.md`, write for each file: the separator, whether there is a header, which lines to skip, how missing values are written, and which columns must stay text.
2. **Import.** In `scripts/clean_germination.R`, read both files with every relevant setting stated. Check each with `str()`, and make sure that plate identifiers are text and counts are numbers.
3. **Check and fix the identifiers.** Plate identifiers are two-character text, `"01"` to `"12"`. Tabulate the line and treatment design, find duplicated plates, and compare the plate identifiers of the two files with `setdiff()` in both directions. Fix each problem in code with a comment saying why; follow `data/README.md` where it tells you how. Finish with `stopifnot()` checks that both tables have 12 unique, matching plate identifiers.
4. **Combine and calculate.** Add the line, treatment and number of seeds sown to the counts table. Now that both tables use the same plate identifiers, you can look up each plate's row in the layout with `match()`:

   ```r
   row <- match(counts$plate_id, layout$plate_id)
   counts$line <- layout$line[row]
   ```

   Make `line` a factor with Col-0 as the reference level and `treatment` a factor with mock as the reference. Calculate the percentage of sown seeds germinated by day 5 for each plate. Then calculate the mean percentage for each line and treatment, and store the six means in a **matrix** with lines as rows and treatments as columns, with row and column names.
5. **Write the results.** Create the folders with `dir.create("data/derived", showWarnings = FALSE)` and `dir.create("results", showWarnings = FALSE)`. Write the per-plate table to `data/derived/germination_clean.tsv` (tab-separated, no row names) and to `data/derived/germination_clean.rds`. Read both back and check with `stopifnot()` that the plate identifiers survived unchanged. Write the matrix of means to `results/germination_day5.csv`.
6. **Interpret (tutor mode).** In `notes.md`, in 150–250 words: which plates you changed or excluded and why; which line germinates on ABA and what that suggests about its ABA response; and one limitation of this experiment.
7. Restart R, run the script from the top, and commit `scripts/clean_germination.R`, `notes.md`, `data/derived/` and `results/`. Hand in with `git push`.
