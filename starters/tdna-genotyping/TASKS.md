# Tasks

Work in **manual** mode for tasks 1–5 (R help and the course pages are allowed). Task 6 is **tutor** mode: an assistant may question your reasoning or explain an error, but you write the text.

Your code goes in `scripts/clean_genotypes.R`, the script you hand in. It is ready for you: it has a section for each task below, with the task, space for your code and a hint.

Each task names its **assistance mode**, what an AI assistant may do (R help and the course pages are always allowed):

- **Manual**: you do everything; an assistant may only explain an error message.
- **Tutor**: you write the code; an assistant may explain concepts and errors and give hints, but not write the solution.
- **Collaborator**: you specify and check; an assistant may write functions or tests you asked for.
- **Agent**: a coding agent changes the project under your supervision (module 7).

1. **Look before importing.** Print the first lines of both raw files with `readLines()`. In `notes.md`, write for each file: the separator, whether there is a header, which lines to skip, how missing values are written, and which columns must stay text.
2. **Import.** In `scripts/clean_genotypes.R`, read both files with every relevant setting stated. Check each with `str()`, and make sure that family identifiers are text and counts are numbers.
3. **Check and fix the identifiers.** Family identifiers are two-character text, `"01"` to `"12"`. Tabulate the alleles in the family table, find duplicated families in the scores, and compare the family identifiers of the two files with `setdiff()` in both directions. Fix each problem in code with a comment saying why; follow `data/README.md` where it tells you how. Finish with `stopifnot()` checks that both tables have 12 unique, matching family identifiers.
4. **Combine and calculate.** Add the allele and the number of seedlings genotyped to the scores table. Now that both tables use the same family identifiers, you can look up each family's row in the family table with `match()`:

   ```r
   row <- match(scores$family_id, families$family_id)
   scores$allele <- families$allele[row]
   ```

   Make `allele` a factor with the levels `ess1-1`, `ess1-2`, `ess1-3`. Check with `stopifnot()` that, in every scored family, the wild-type, heterozygous and homozygous counts add up to the number genotyped. Calculate the percentage of each genotype class in each family. Then calculate the mean percentage for each allele and class, and store the nine means in a **matrix** with alleles as rows and the classes `wt`, `het`, `hom` as columns.
5. **Write the results.** Create the folders with `dir.create("data/derived", showWarnings = FALSE)` and `dir.create("results", showWarnings = FALSE)`. Write the per-family table to `data/derived/genotypes_clean.tsv` (tab-separated, no row names) and to `data/derived/genotypes_clean.rds`. Read both back and check with `stopifnot()` that the family identifiers survived unchanged. Write the matrix of means to `results/segregation.csv`.
6. **Interpret (tutor mode).** In `notes.md`, in 150–250 words: which families you changed or excluded and why; which alleles give homozygous plants and what that suggests; and one limitation of this experiment.
7. Restart R, run the script from the top, and commit `scripts/clean_genotypes.R`, `notes.md`, `data/derived/` and `results/`. Hand in with `git push`.
