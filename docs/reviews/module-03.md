# Module 03 teaching-depth review

Instructor-facing. Status: **review** (B24, 15 December 2026).

## What was built

| Part | Source | Size | Notes |
|---|---|---|---|
| Hub | `website/lessons/03-functions-testing.qmd` | ~630 words | Stable URL kept; retitled "Control flow, functions, iteration and testing" (was "Turn a calculation into a tested function"). Parts grid, week plan (60 + 90 + 120 min, case study in class), 7 objectives, a static example: a filter function, three boundary tests and `apply()` over three genes. |
| Concepts guide | `website/lessons/03-functions-testing/concepts.qmd` | ~4,150 words of prose, 39 runnable webR cells | Every 03 inventory row, with W/R/A labels, 4 check-yourself callouts and 7 deliberate-error cells. Sections: `if`/`else if`, `ifelse()`, `&&` vs `&`, `for`, `while`/`repeat`/`break`/`next`, nested loops (CpG sliding window), vectorisation and `system.time()`, functions, scope, input checks (`stopifnot`, `stop`, `warning`, `match.arg`), `tryCatch()`, the apply family, per-gene statistics, testing, debugging, `Rscript`, comparing two implementations. |
| Practice | `website/exercises/function-checks.qmd` (URL kept) | 19 graded exercises + 1 ungraded timing task | The three earlier exercises (boundary, empty input, per-culture count) are kept unchanged. New ones cover branches, `any()`, `ifelse()`, loops, `next`, `while`, functions, defaults, input checks, scope, `sapply()`, `apply()`, `tapply()` and choosing a test that can fail. Local fallback list included. |
| Case study | `website/lessons/03-functions-testing/case-study.qmd` | ~1,900 words, 18 cells | Which genes respond to salt? 300 simulated *Arabidopsis* root genes, 4 control and 4 pools after 150 mM NaCl for 6 h, salt libraries about twice as deep. Tested `cpm()`, `is_expressed()` tested at both boundaries, log2 change as a loop and vectorised, `welch_p()` with `apply()`, `classify()` with nested `ifelse()` and boundary tests, six stress markers as positive controls. Shows what skipping normalisation (86 "up" instead of 20) and the filter (input check stops on `NA` p-values) would do, and the expected number of false positives. Data in `data/salt_counts.csv`, loaded into webR as a page resource. |
| Assignment | `website/lessons/03-functions-testing/assignment.qmd` | ~1,450 words | CpG islands in a simulated 10 kb contig (FASTA). `gc_content()` and `cpg_obs_exp()` with hand-worked tests, a 200-base sliding-window scan as a loop and with `sapply()`, a third `cumsum()` implementation in compare mode, timings, island regions from runs of windows, interpretation, `Rscript --vanilla`. New starter `cpg-islands-0.1.0` for the server repository `03-cpg-islands`. |
| Summary | `website/lessons/03-functions-testing/summary.qmd` | ~1,600 words | Cheat sheet with levels, which tool for repetition, what to test, messages to recognise, self-check mapped to Concepts sections, further reading, provenance. |
| Slides | `website/lessons/03-functions-testing/slides.qmd` | 18 content slides in 7 sections | Predict pattern for a vector in `if`, `NA` in a decision, `1:length()` on empty input, a global variable in a function, and which test catches `>` instead of `>=`. All slides fit at 1280 × 760. |

Legacy L03 (`control_structures`, `03_control_apply.R`, `03_cpg_solution.R`, `Assignment_2`, `Assignment_3`) is covered at the same depth or deeper:

- `Assignment_2` (per-gene statistics on an expression table, `apply()` for mean and SD, a loop alternative, a t-test per gene, fold-change filter) becomes the case study, with normalisation, filtering and testing added.
- The CpG island exercise and `Assignment_3` (loop, `sapply()`, vectorised, a reusable function, `system.time()`) become the assignment, with the observed/expected ratio and island regions added. `stringi` is not needed: counting uses base R.
- The legacy heatmap and histogram of expression values are left to module 05 (graphics).

Reference solution of the assignment: two islands, 2003–2973 (971 bp) and 6297–7612 (1316 bp); the simulated islands are 2101–2900 and 6401–7550, and windows that overlap an island edge widen the reported regions. The background (bases 1–2000) has GC 0.35 and obs/exp 0.36; the islands have GC 0.61 and 0.60, and obs/exp 0.99 and 0.98. The whole contig has obs/exp 0.62, a point for the "going further" question. Timings: loop (both values) about 0.35 s, `sapply()` (GC) about 0.13 s, `cumsum()` under 0.01 s.

## Checks run

- `scripts/check_examples.py`: all non-exercise cells of the Concepts guide and case study run in one clean R session, with the case-study data copied in from the page's `resources` (new in the checker); all error cells fail as intended. It found one wrong test input in the Concepts draft, which was fixed.
- `scripts/check_exercises.py`: every reference answer passes its check and every starting snippet fails (49 exercises in 4 pages).
- All numbers quoted in the case study, slides and assignment were checked against R output, and the case study was checked in the browser (webR gives the same values).
- `build_projects.py` packages and smoke-tests the new starter; the reference solution runs against an extracted copy.
- `lint_content.py`, `validate_content.py`, `quarto render` (no warnings), `check_site.py`, `check_slides.py`: passed. `check_site.py` now allows data files in a module folder's `data/` directory, for webR resources.
- `tests/check_browser.py` now follows the module 3 hub, sidebar, Concepts example on load, four practice exercises, the assignment-to-starter download and checksum, the starter's setup check, the practice-catalogue filter, and the narrow layout of the hub and case study. Lesson navigation is now checked from lesson 4.

## Questions for the reviewer

1. **Case study biology.** 150 mM NaCl for 6 h in hydroponics with *RD29A*, *RD29B*, *P5CS1*, *RAB18*, *COR15A* and *KIN1* as positive controls. Are these the markers you would choose, and is a Welch t-test on log2 CPM acceptable as a stand-in before module 8 and the DESeq2 extension?
2. **CpG islands in a plant course.** The legacy assignment used CpG islands, which are a vertebrate concept; the assignment frames the contig as generic simulated genomic DNA. Keep it, or switch to a plant-relevant window scan (for example GC skew or a repeat-rich region)?
3. **Assignment scope.** Two functions with tests, two scans, a compare-mode third implementation and run detection with `diff()`. Is 2 hours realistic, or should task 6 become optional?
4. **Debugging tools.** `traceback()`, `browser()` and breakpoints are described but not exercised in the browser (they need an IDE). Add a short in-class Positron demonstration to the slides?
5. **Server repository.** The assignment repository `03-cpg-islands` must be created from `starters/cpg-islands` with `classroom/create-assignment-repos.sh` before the class.

## Known issues

- The Quarto Live line-number gutter issue noted for module 01 also appears here.
- Module numbers in the text follow the planned course order (module 8 statistics, module 11 R packages), which differs from the current numbering of the draft lessons 4–12.
