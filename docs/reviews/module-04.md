# Module 04 teaching-depth review

Instructor-facing. Status: **review** (B25, 16 December 2026).

## What was built

| Part | Source | Size | Notes |
|---|---|---|---|
| Hub | `website/lessons/04-data-wrangling.qmd` | ~710 words | Stable URL kept; retitled "Tidy data and the tidyverse" (was "Join measurements to sample metadata"). Parts grid, week plan (60 + 90 + 120 min, case study in class), 7 objectives, a static example: pivot, many-to-one join with a row-count check, grouped summary with the number of measurements. |
| Concepts guide | `website/lessons/04-data-wrangling/concepts.qmd` | ~4,170 words of prose, 36 runnable webR cells, 3 plots | Every 04 inventory row, with W/R/A labels and 4 check-yourself callouts. Sections: tidy data and wide vs long, tidyverse and tibbles, pipes, `select()`, `filter()` and `NA`, `mutate()`/`if_else()`/`case_when()`, `arrange()`/`distinct()`/`count()`/`slice_*()`, group summaries with `.by` and grouped `mutate()`, `across()`, pivots, `separate_wider_delim()`/`unite()`, joins and `anti_join()`, row counts and `relationship`, `merge()`, stringr, regular expressions, lubridate, base R equivalents, a file-to-results pipeline with checks. One running example (8 plants × 3 days, one missing value) throughout. |
| Practice | `website/exercises/wrangling-checks.qmd` (new) | 20 graded exercises + 1 ungraded investigation | Write, predict and debug types: pipes, helpers, filters with `NA`, `case_when()` order, `count()`, group means and measured counts, grouped `mutate()`, both pivots, splitting names, `anti_join()`, join row count, `distinct()` on a duplicated key, ID cleaning, an anchored regex, dates, a base R translation. Local fallback list included. |
| Case study | `website/lessons/04-data-wrangling/case-study.qmd` | ~1,750 words, 17 cells, 2 plots | Does drought slow growth more in ABA mutants? 48 simulated *Arabidopsis* plants (Col-0, *aba2*, *nced3*, *ost1*; control and drought from day 16), rosette area on 5 dates. Three raw tables with planted problems: three lower-case plant codes (found by `anti_join()` in both directions), *nced3* listed twice for two seed lots (a join gives 300 instead of 240 rows; `relationship` stops it), two dead plants and a blurred image (notes turned into a status with `case_when()`). A 2 × 2 panel plot of every plant before any mean; summary with the number of plants; drought/control comparison with `pivot_wider()` and a bar chart. Shows what the unfixed codes (an `NA` group, groups of 5) and the duplicate (same means, doubled counts) would have done. Data in `data/`, loaded into webR as page resources. |
| Assignment | `website/lessons/04-data-wrangling/assignment.qmd` | ~1,460 words | Cold response in a simulated expression array, modelled on the legacy Golub worked example: 400 probes (10 `AFFX` controls), signal and call columns for 12 samples, sample names packed as `condition_time_replicate`, a sample sheet with one degraded RNA sample (RIN 4.6), an annotation with five probes that match two genes. Tasks: inspect, two pivots and a one-to-one join, split names and join the sample sheet, boxplot by call, detection filter, fold changes with two `pivot_wider()` steps and `case_when()`, annotation join with a decision on multi-gene probes, marker check and a scatter plot (collaborator mode), report. New starter `cold-expression-0.1.0` for the server repository `04-cold-expression`. |
| Summary | `website/lessons/04-data-wrangling/summary.qmd` | ~1,630 words | Cheat sheet with levels, the row-count audit table, messages to recognise, self-check mapped to Concepts sections, further reading, provenance. |
| Slides | `website/lessons/04-data-wrangling/slides.qmd` | 15 content slides in 8 sections, 2 plots | Predict pattern for `filter()` with `NA`, `case_when()` order, grouped `mutate()` and a duplicated key; a panel plot of the case-study plants. |

Legacy L07 (`tidyverse.rmd`, `tidyverse_example.rmd`, `Assignment_4`) is covered at the same depth or deeper:

- Every verb of the legacy lecture (`select` with helpers, `filter`, `mutate`, `group_by`/`summarise`, both pivots, the four joins, the stringr functions and every regular-expression example) is in the Concepts guide, mostly with an exercise. Its eight in-lecture tasks have counterparts in the practice page.
- The legacy worked example and `Assignment_4` (remove call columns, keyword filter, flag control probes, row means, summary by control status, reshape signals and calls, join calls back, join patient annotation) become the assignment pipeline. The awkward legacy step that renumbered sample columns with an arithmetic function is replaced by sample names that `separate_wider_delim()` can split.
- New relative to the legacy: tidy-data principles, `case_when()`, `count()`/`distinct()`/`slice_*()`, `.by` and grouped `mutate()`, `across()`, `pivot_wider()` for comparisons, `separate_wider_delim()`, `anti_join()` and the `relationship` argument, lubridate, base R translations.
- The legacy ggplot2 figures and `pheatmap` heatmaps are left to module 05. Following the instructor's request, this module shows the data with simple base R plots (scatter and line plots, a dot chart, a bar chart, a boxplot).

Reference results. Case study: 240 plant-by-date rows; on day 30 the mean rosette area is reduced by drought by 54% in Col-0, 71% in *aba2*, 66% in *nced3* and 73% in *ost1*. Assignment: 4,680 rows after the signal–call join, 4,290 after removing `cold_24h_r2`, 338 of 390 probes pass the detection filter, 33 up and 9 down at 24 h (36 and 14 if the degraded sample is kept), all six markers up; *CBF1* and *CBF3* have log2 changes of about 4.7 at 6 h and 2.0 at 24 h, the COR genes 1.6–2.7 at 6 h and 2.6–4.5 at 24 h; seven up-regulated kinase genes.

## Other changes

- `environment.yml` (the site build environment) now includes dplyr, tidyr, stringr, lubridate and ggplot2: the module 4 slides and R example checks need them, and module 5 will need ggplot2.
- `scripts/check_exercises.py` grades each exercise page in its own R session with the page's `webr: packages` attached, as the browser does.
- Draft lessons 05 and 06 linked to a section of the old lesson 4 that produced `plant-visits-long.csv`. That preparation step now lives in draft lesson 05 until module 5 is rewritten.
- Module 3 corrections: plotting is module 5 (not 4), and `map()` is in the functional-programming extension, not in module 4.

## Checks run

- `scripts/check_examples.py`: all non-exercise cells of the Concepts guide and case study run in one clean R session with the page resources; the deliberate-error cell fails as intended. Every number quoted in the prose was compared with R output (one percentage in the Concepts draft was corrected).
- `scripts/check_exercises.py`: every reference answer passes its check and every starting snippet fails (69 exercises in 5 pages).
- `build_projects.py` packages and smoke-tests the new starter; the reference solution runs against an extracted copy and reproduces the numbers above.
- `lint_content.py`, `validate_content.py`, `quarto render`, `check_site.py`, `check_slides.py`, and the browser journey: see the commit that records this review.
- `tests/check_browser.py` now follows the module 4 hub, sidebar, Concepts example on load, four practice exercises, the assignment-to-starter download and checksum, the starter's setup check, the practice-catalogue filter, and the narrow layout of the hub and case study. Lesson navigation is now checked from lesson 5.

## Questions for the reviewer

1. **Case study biology.** Rosette growth of *aba2*, *nced3* and *ost1* under drought, with stronger reductions in all three mutants (66–73% against 54% in Col-0). Is the direction and size plausible enough for teaching, and are these the mutants you would choose?
2. **Assignment data.** The assignment imitates an older array platform (detection calls, `AFFX` controls), as the legacy Golub example did. Keep it, or move to RNA-seq counts, which students are more likely to meet? The call columns are what make the two-pivot-and-join step necessary.
3. **Plots before module 5.** The plots use base R graphics, with loops over plants for the line plots. Is that acceptable before ggplot2 is taught, or should the module show a single `ggplot()` call as a preview?
4. **Load time.** The Concepts guide and case study load four or five packages in webR (about 10–20 seconds on first visit). Acceptable, or split stringr and lubridate into a separate page?
5. **Server repository.** The assignment repository `04-cold-expression` must be created from `starters/cold-expression` with `classroom/create-assignment-repos.sh` before the class.

## Known issues

- The Quarto Live line-number gutter issue noted for module 01 also appears here.
- Module numbers in the text follow the planned course order (module 8 statistics, module 10 genomic intervals), which differs from the current numbering of the draft lessons 5–12.
