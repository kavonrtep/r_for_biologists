# Tasks

Work in **manual** mode for tasks 1–5 and 7–9 (R help and the course pages are allowed; an assistant may explain an error message but not write code). Task 6 is **compare** mode: an assistant may write a second implementation of a function you have already written and tested, and your tests decide whether it is right.

Each task names its **assistance mode**, what an AI assistant may do (R help and the course pages are always allowed):

- **Manual**: you do everything; an assistant may only explain an error message.
- **Tutor**: you write the code; an assistant may explain concepts and errors and give hints, but not write the solution.
- **Collaborator**: you specify and check; an assistant may write functions or tests you asked for.
- **Compare**: you write your own version and its tests first; an assistant then writes a second, independent version, and your tests judge both.
- **Agent**: a coding agent changes the project under your supervision (module 7).

Put all code in `scripts/cpg.R`, so that `Rscript --vanilla scripts/cpg.R` runs it from top to bottom. It is the script you hand in, and it is ready for you: it reads the sequence and has a section for each task below, with the task, space for your code and a hint.

**Tasks 5 and 6 are optional.** One correct, preallocated, tested loop (task 4) and its interpretation are what is required. Skip tasks 5 and 6 if you are short of time; tasks 7–9 do not depend on them.

1. **Read the sequence.** Read `data/raw/contig_7.fa` as described in `data/README.md`. Check with `stopifnot()` that the sequence has 10,000 characters and contains only A, C, G and T (hint: `strsplit(dna, "")[[1]]` gives single letters, and `%in%` compares them with a set).

2. **GC content.** Write `gc_content(x)`, which returns the fraction of the letters in the string `x` that are G or C. It must stop with a clear message if `x` is not a single string or is empty. Before using it, write tests with answers you worked out by hand: `"GGCC"` is 1, `"ATAT"` is 0, `"ACGT"` is 0.5, and `""` gives an error (check with `try()`, as in the Concepts guide).

3. **Observed/expected CpG.** If C and G were placed at random, a sequence of length *n* with *c* C's and *g* G's would contain about *c* × *g* / *n* CG dinucleotides. The **observed/expected ratio** is the number of CG dinucleotides divided by that expectation, (number of CG × *n*) / (*c* × *g*). Write `cpg_obs_exp(x)`. It returns `NA` when the sequence has no C or no G, because the ratio is then undefined. Work out by hand and test at least: `"CGCG"`, `"CCGG"`, `"GCGC"` and `"AAAA"`. Write in `notes.md` how you worked out each expected value.

4. **Scan with a loop.** For every window of 200 bases (starts 1, 2, ..., 9801), calculate the GC content and the observed/expected ratio with a `for` loop. Preallocate the result vectors. Store the result in a data frame `windows` with columns `start`, `end`, `gc` and `obs_exp`. Check its number of rows and that the first window's values equal those of `substr(dna, 1, 200)`.

5. **Optional: scan with `sapply()`.** Make a character vector of all windows at once with `substring(dna, starts, starts + 199)` and calculate the GC content of every window with `sapply()`. Check with `stopifnot(isTRUE(all.equal(...)))` that the result equals the loop's. Time both versions with `system.time()` and write the elapsed times in `notes.md`.

6. **Optional: compare an independent implementation (compare mode).** Ask an assistant, or write yourself, a third way to compute the GC content of all windows without calling `gc_content()` once per window (for example with `cumsum()` over a logical vector of G/C positions). Before you accept it, it must pass the same comparison as in task 5. Time it. In `notes.md`, explain in two or three sentences why it is faster.

7. **Find the islands.** Call a window an island window if its GC content is above 0.5 **and** its observed/expected ratio is above 0.6 (the classic Gardiner-Garden and Frommer criteria). Find the runs of consecutive island windows. This code finds where runs start and end in a logical vector:

   ```r
   change <- diff(c(FALSE, is_island, FALSE))
   run_start <- which(change == 1)
   run_end <- which(change == -1) - 1
   ```

   Turn each run into a region from the start of its first window to the end of its last window, and keep regions of at least 200 bases. Write a table with columns `start`, `end` and `length` to `results/cpg_islands.csv` and the full window table to `results/windows.csv`. Make the folder with `dir.create("results", showWarnings = FALSE)`.

8. **Interpret.** In `notes.md`, in 100–200 words: how many islands you found and where; the GC content and observed/expected ratio of the background compared with the islands; and why the region boundaries you report are not exact (think about what a 200-base window that overlaps an island edge contains).

9. Restart R, run `Rscript --vanilla scripts/cpg.R` in a terminal, and fix anything that fails. Commit `scripts/cpg.R`, `notes.md` and `results/`. Hand in with `git push`.

## Going further

- Wrap tasks 4 and 7 into one function `find_islands(dna, window = 200, min_gc = 0.5, min_obs_exp = 0.6)` and compare the regions for windows of 100 and 400 bases.
- Plot the profile: `plot(windows$start, windows$obs_exp, type = "l")`, and mark the islands with `abline(v = ...)`. Plotting is the topic of module 5.
