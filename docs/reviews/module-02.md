# Module 02 teaching-depth review

Instructor-facing. Status: **review** (B23, 15 December 2026; examples changed to molecular biology on 17 December 2026 at the instructor's request: the case study and the assignment use new data with the same teaching problems).

## What was built

| Part | Source | Size | Notes |
|---|---|---|---|
| Hub | `website/lessons/02-data-structures.qmd` | ~680 words | Stable URL kept; retitled "Data structures, files and import". Parts grid, week plan (60 + 90 + 120 min, case study in class), 7 objectives, a static import example. |
| Concepts guide | `website/lessons/02-data-structures/concepts.qmd` | ~4,250 words of prose, 48 runnable webR cells | Every 02 inventory row, with W/R/A labels, predict prompts, 3 check-yourself callouts and 2 deliberate-error cells. Loads `readr` in the browser (about 30 s extra on first load). |
| Practice | `website/exercises/data-checks.qmd` (URL kept) | 16 graded exercises + 1 ungraded round-trip task | The three earlier exercises are kept unchanged. Covers factors, matrices, lists, data frames, sorting, keys, text, import settings and missing values. Local fallback list included. |
| Case study | `website/lessons/02-data-structures/case-study.qmd` | ~1,600 words, 14 cells | *RD29B::LUC* reporter in Ler and *abi1-1* protoplasts, mock or 10 µM ABA (firefly/Renilla ratio). Raw semicolon file with comment lines, decimal commas, `n.d.` and an empty field, a duplicated row, a trailing space in an ID and a capitalisation variant (`ABI1` for *abi1-1*, with the nomenclature question). Fold induction 10.5 vs 1.5. Shows what each uncorrected problem would have changed, then writes CSV and RDS and checks the round trip. Invented data. |
| Assignment | `website/lessons/02-data-structures/assignment.qmd` | ~1,500 words | PCR genotyping of the self-pollinated progeny of heterozygous T-DNA plants: three alleles of an invented gene *ESS1*, four families each. Two raw files that must agree: a TSV family table (misspelled allele name, trailing space in a family ID) and a CSV export of gel scores (three description lines, family numbers without zeros, `-` for an unscored family, a repeated-PCR row). Uses `match()` to combine, a sum check against the number genotyped, and a matrix of nine mean percentages. Starter `tdna-genotyping-0.1.0` for the server repository `02-genotyping` (replaces `seed-germination`). |
| Summary | `website/lessons/02-data-structures/summary.qmd` | ~1,600 words | Cheat sheet with levels, import settings at a glance, a messages-and-symptoms table, self-check mapped to Concepts sections, further reading, provenance. |
| Slides | `website/lessons/02-data-structures/slides.qmd` | 21 content slides | Predict pattern for factor codes, matrix recycling, missing import settings and the CSV round trip. All slides fit at 1280 × 760. |

Legacy L02 (`data_import_export`, `02_Data_Import_Export.R`, `Assignment_1`) and the L01 parts on factors, lists, matrices and data frames are covered at the same depth or deeper. Legacy data sets (DNase, ChickWeight, genes.bed, sunspots) are replaced by invented molecular data. The legacy base-plot examples (scatter, box plot, histogram) are reduced to one box plot in the case study, since base graphics are taught in module 05.

The reference solution (`tests/fixtures/assignments/clean_genotypes.R`, run by `scripts/check_assignment_refs.R`) gives these mean percentages wt : het : hom: *ess1-1* 32.3 : 67.7 : 0 (4 families); *ess1-2* 34.2 : 65.8 : 0 (3 families, one unscored); *ess1-3* 22.9 : 50.0 : 27.1 (4 families). The two exon alleles fit 1 : 2 (homozygous lethal); the 3′ UTR allele fits 1 : 2 : 1, as expected for an insertion that leaves the coding sequence intact.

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

1. **Case study biology.** ABA induction of *RD29B::LUC* in protoplasts and its block by *abi1-1* are well established; are 10 µM ABA for 6 hours and the ratios (about 0.4 without ABA, 10-fold induction) realistic for your protoplast system?
2. **Assignment scope.** Two files, a lookup with `match()` and a matrix of means is the most demanding assignment so far. Is 90 minutes realistic, or should `match()` be given as a complete line?
3. **readr level.** `readr` is taught at the Read level with live examples, which adds about 30 seconds to the first load of the Concepts guide. Acceptable, or move the examples to static code?
4. **Matrices.** `apply()` is only previewed by name (module 03 teaches it); the CPM example uses `t(t(x) / totals)`. Keep this, or replace it with `sweep()` now?
5. **Server repository.** The assignment repository `02-genotyping` must be created from `starters/tdna-genotyping` with `classroom/create-assignment-repos.sh` before the class.

## Known issues

- The first `readr` cell's output appears up to 30 seconds after the rest of the page, while webR installs the package.
- The Quarto Live line-number gutter issue noted for module 01 also appears here.
