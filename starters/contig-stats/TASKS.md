# Tasks

The full wording, with what each step is for and how much help to use, is on the course website: *Module 11 · Assignment*. This is the short version.

1. **Look at the files first.** For each assembly, count the records and the bases, and find the runs of `N`: how many, how long, and in which files. Say in `notes.md` which files have gaps and which have single ambiguous bases. **Manual.**
2. **Make the package.** `usethis::create_package("contigstats", open = FALSE)` inside this folder; it asks whether to create a project inside a project, and here the answer is yes. Then `setwd("contigstats")` and `usethis::proj_set(".")`, and check that `file.exists("DESCRIPTION")` is `TRUE` before any other package command. Fill in `DESCRIPTION`, add a licence, and make the first commit. **Manual.**
3. **Work one example by hand, then write the test.** Write a tiny FASTA with one scaffold containing a gap and one contig containing a single `N`, work out its contig lengths on paper, and write the test for `contig_lengths()` before the function exists. Watch it fail. **Manual.**
4. **Write `contig_lengths()` and `record_lengths()`** so the test passes. A gap is a run of at least `min_gap` N, with `min_gap = 10` by default; a shorter run stays inside the contig. Test the threshold itself: a run of 9 stays, a run of exactly 10 splits, and `min_gap = 5` splits the run of 9. **Manual.**
5. **Write `assembly_summary()`** returning contigs, total_bp, largest_bp, n50_bp and l50, with tests for a hand-worked case, the exactly-half boundary, a tie and a single contig. **Agent-assisted; you write the expected values.**
6. **Write `gap_summary()` and `compare_assemblies()`**, and produce the table for the four assemblies. **Agent-assisted.** Short of time? Install the package first (task 8) and do the comparison in a short `scripts/compare.R` instead.
7. **Document everything** with roxygen comments, run `devtools::document()`, and write the package README. **Tutor-assisted.**
8. **Check and install.** `devtools::check()` until it is clean, then install, then open a *fresh* R session and call `contigstats::compare_assemblies()` on the four files. **Manual.**
9. **Give the verdict.** Which assembly has the highest contig N50, and which tie? What does ranking by record N50 say instead, and why is it wrong? What did the scaffolding add, and what evidence is still missing for an overall quality verdict? **Manual.**

Optional, if you have time: NG50 against the 200,000 base estimate; a command-line script with `optparse` that takes any number of FASTA files; a cumulative-length plot comparing the assemblies.
