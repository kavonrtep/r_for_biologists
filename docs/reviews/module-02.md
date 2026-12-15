# Module 02 teaching-depth review

Instructor-facing. Status: **review** (B23, 15 December 2026).

## What was built

| Part | Source | Size | Notes |
|---|---|---|---|
| Hub | `website/lessons/02-data-structures.qmd` | ~680 words | Stable URL kept; retitled "Data structures, files and import". Parts grid, week plan (60 + 90 + 120 min, case study in class), 7 objectives, a static import example. |
| Concepts guide | `website/lessons/02-data-structures/concepts.qmd` | ~4,250 words of prose, 48 runnable webR cells | Every 02 inventory row, with W/R/A labels, predict prompts, 3 check-yourself callouts and 2 deliberate-error cells. Loads `readr` in the browser (about 30 s extra on first load). |
| Practice | `website/exercises/data-checks.qmd` (URL kept) | 16 graded exercises + 1 ungraded round-trip task | The three earlier exercises are kept unchanged. Covers factors, matrices, lists, data frames, sorting, keys, text, import settings and missing values. Local fallback list included. |
| Case study | `website/lessons/02-data-structures/case-study.qmd` | ~1,500 words, 14 cells | Col-0 vs *sos1* root length on 100 mM NaCl. Raw semicolon file with comment lines, decimal commas, `n.d.` and an empty field, a duplicated row, a trailing space in an ID and a capitalisation variant. Relative root length 0.80 vs 0.35. Shows what each uncorrected problem would have changed, then writes CSV and RDS and checks the round trip. Invented data. |
| Assignment | `website/lessons/02-data-structures/assignment.qmd` | ~1,300 words | Germination of Col-0, *abi1-1* and *aba2-1* on 1 µM ABA. Two raw files that must agree: a TSV layout (misspelled line name, trailing space in a plate ID) and a CSV export (three description lines, plate numbers without zeros, `-` for an unscored plate, a recount row). Uses `match()` to combine and a matrix for the six means. New starter `seed-germination-0.1.0` for the server repository `02-germination`. |
| Summary | `website/lessons/02-data-structures/summary.qmd` | ~1,600 words | Cheat sheet with levels, import settings at a glance, a messages-and-symptoms table, self-check mapped to Concepts sections, further reading, provenance. |
| Slides | `website/lessons/02-data-structures/slides.qmd` | 21 content slides | Predict pattern for factor codes, matrix recycling, missing import settings and the CSV round trip. All slides fit at 1280 × 760. |

Legacy L02 (`data_import_export`, `02_Data_Import_Export.R`, `Assignment_1`) and the L01 parts on factors, lists, matrices and data frames are covered at the same depth or deeper. Legacy data sets (DNase, ChickWeight, genes.bed, sunspots) are replaced by invented plant data. The legacy base-plot examples (scatter, box plot, histogram) are reduced to one box plot in the case study, since base graphics are taught in module 05.

The reference solution of the assignment gives these day-5 means: Col-0 93.0 % (mock) and 16.0 % (ABA); *abi1-1* 94.8 % and 86.0 % (one plate, the other unscored); *aba2-1* 99.0 % and 13.0 %.

## Checks run

- `scripts/check_examples.py`: all non-exercise cells of the Concepts guide and case study run in one clean R session; both error cells fail as intended. Passed.
- Every exercise's reference answer passes its check, and every starting snippet fails it.
- All numbers quoted in the case study and the assignment notes were checked against R output.
- `build_projects.py` packages and smoke-tests the new starter.
- `validate_content.py`, `quarto render` (no warnings), `check_site.py`: passed.
- `tests/check_browser.py` (Chromium, Firefox): passed. It now checks the module 2 hub, the sidebar order, that the Concepts examples run on load, four practice exercises, the assignment-to-starter download and checksum, the starter's setup check, the practice-catalogue filter and the narrow layout of the hub and summary.
- `readr` installs and runs in the browser (checked by hand with screenshots).
- `r-readr` was added to `environment.yml` for the authoring checks.

## Questions for the reviewer

1. **Case study biology.** *sos1* hypersensitivity to NaCl is well established; are 100 mM NaCl and 7 days realistic for your plates, or would you prefer a different stress or organism?
2. **Assignment scope.** Two files, a lookup with `match()` and a matrix of means is the most demanding assignment so far. Is 90 minutes realistic, or should `match()` be given as a complete line?
3. **readr level.** `readr` is taught at the Read level with live examples, which adds about 30 seconds to the first load of the Concepts guide. Acceptable, or move the examples to static code?
4. **Matrices.** `apply()` is only previewed by name (module 03 teaches it); the CPM example uses `t(t(x) / totals)`. Keep this, or replace it with `sweep()` now?
5. **Server repository.** The assignment repository `02-germination` must be created from `starters/seed-germination` with `classroom/create-assignment-repos.sh` before the class.

## Known issues

- The first `readr` cell's output appears up to 30 seconds after the rest of the page, while webR installs the package.
- The Quarto Live line-number gutter issue noted for module 01 also appears here.
