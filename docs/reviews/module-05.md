# Module 05 teaching-depth review

Instructor-facing. Status: **review** (B26, 16 December 2026; examples changed to molecular biology and genomics on 17 December 2026).

## What was built

| Part | Source | Size | Notes |
|---|---|---|---|
| Hub | `website/lessons/05-visualization.qmd` | ~1,380 words | Stable URL kept; retitled "Scientific graphics" (was "Plot the observations behind a mean"). Parts grid, week plan (60 + 90 + 120 min, case study in class), 6 objectives, a static example (individual points with the group means, saved at 8.5 cm). The first draft's visit-data section is kept at the end as extra practice, because lesson 6 links to its anchor. |
| Concepts guide | `website/lessons/05-visualization/concepts.qmd` | ~5,000 words, 30 runnable webR cells, most of them plots | Every 05 inventory row, with W/R/A labels and 4 check-yourself callouts. Sections: choosing a plot, base points/lines/annotations, base distributions and groups, `par()` and log axes, the grammar of graphics, mapped vs fixed aesthetics, geoms (lines need `group`, distributions, `geom_col()` vs `geom_bar()`), statistical layers and error bars, scales (log, Okabe–Ito, dates), facets and free scales, `coord_cartesian()` vs scale limits, labels and themes, patchwork, saving (bitmap vs vector, journal sizes, devices), heatmaps, plotly (aware), honest figures, figures in a project and checking an assistant's figure. Data (since 17 December 2026): yeast growth curves (`cultures.csv`: 48 cultures of WT, *rad51*, *rad52* and *mre11*, with or without MMS, OD₆₀₀ every 3 hours as date-times, 4 missing values) and colony sizes (`colonies.csv`: 4 strains × 3 isolates × 40 colonies) in which one *rad52* isolate forms small, petite-like colonies, visible only when every colony is plotted. |
| Practice | `website/exercises/graphics-checks.qmd` (new) | 17 graded exercises + 1 ungraded investigation | Checks inspect the built plot (`ggplot_build()`): point counts, groups, colours, medians after zooming, facet layout, log-transformed values, patchwork tags, and the page size of a saved PDF. Base graphics exercises check the values that `hist()` and `boxplot()` return. Local fallback list included. |
| Case study | `website/lessons/05-visualization/case-study.qmd` | ~2,000 words, 11 cells | Does *atm* block the DNA-damage signal? γH2AX immunofluorescence in 25 root-tip nuclei of each of 4 seedlings per genotype (Col-0, *atm*) × treatment (mock, zeocin): 400 rows, simulated. Starts from a bar chart with SE from n = 100 nuclei, and the same bar chart with a truncated axis; then every nucleus, coloured by seedling; seedling means; SE from n = 4 seedlings (about 2 times larger); a three-level figure (nuclei, seedling means, mean ± SE); the reviewer's zoom with scale limits that drops 52 nuclei and moves the medians; an increase of 161% in Col-0 and 11% in *atm*; saving at 8.5 cm; a model figure caption. |
| Assignment | `website/lessons/05-visualization/assignment.qmd` | ~1,870 words | DNA extraction and a nanopore run: 96 barcoded libraries from four extraction methods (CTAB + beads, column, CTAB, quick prep) on one 72-hour run, with the time each library reached 10× coverage, read N50 and an hourly log of active pores (simulated). Tasks: date-times to hours; base histogram and box plot with strip chart saved with `png()`; hours against read N50 with one trend line (the aesthetic-inheritance trap); cumulative fraction of sequenced libraries at 10× against time, so that the 13 quick-prep libraries that never reached it are included; pores as three lines after `pivot_longer()` and as a ribbon; consistent palette and theme (collaborator); patchwork figure with aligned time axes saved as PDF and PNG at 17 cm (collaborator); caption and report. Starter `nanopore-run-0.1.0` for the server repository `05-nanopore-run`. |
| Summary | `website/lessons/05-visualization/summary.qmd` | ~1,680 words | Cheat sheet with levels, a checklist for honest figures, messages to recognise (checked against ggplot2 4.0), self-check mapped to Concepts sections, further reading, provenance. |
| Slides | `website/lessons/05-visualization/slides.qmd` | 15 content slides in 6 sections | Opens with the case study's misleading bar chart. Predict pattern for the colour that is not blue, lines without `group`, and the two zooms; the *rad52* colonies; the nuclei coloured by seedling. |

Legacy L04 (`base_graphics.rmd`, `04_Assignment_1`, `chip_seq_exercise.R`) and L05 (`ggplot2_graphics.rmd`, `Assignment_5_ggplot2`) are covered at the same depth or deeper:

- Base graphics: every plot type and argument of the legacy lecture (`type`, points and lines, formula box plots, strip charts with jitter, bar plots vs box plots, histogram breaks, `col`/`pch`/`cex`, `abline`, `grid`-like reference lines, `xlim` and log axes, `legend`, `par(mfrow)`, `layout`, `png`/`pdf` export). The legacy ChickWeight assignment (growth curves with `plot(NA)` and `lines()`, colour by diet with a legend, box plot with a mean line, PDF export) is reflected in the yeast growth curves with `type = "n"` and the assignment's base-graphics task. The ChIP-seq signal with `type = "h"` is named in the Concepts guide.
- ggplot2: data/mapping/layers, mapped vs fixed aesthetics, `geom_smooth` with lm and loess, viridis and manual colour scales, log scales, `facet_wrap`/`facet_grid` with free scales, `coord_flip`, `coord_cartesian` vs scale limits, complete themes and `theme()`, `geom_bar` vs `geom_col`, dodged positions, line plots, box plots and violins with jitter, histograms and densities, combining plots (patchwork instead of `grid.arrange`, which is named), `ggsave`.
- Legacy ggplot2 assignment (outbreak counts with dates, `geom_col` vs `geom_bar`, `scale_x_date`, `pivot_longer` for overlaid lines, reordered bars, violin with jitter, multi-line time series, `ggsave`): dates, `pivot_longer()` for several lines, `geom_col()`/`geom_bar()`, violins with jitter and `ggsave()` all appear in the assignment or the Concepts guide. Reordering bars with `coord_flip()` is covered by factor levels and `coord_flip()`; there is no dedicated forcats section.
- Legacy final exercise (gene density along chromosomes from a BED file) is left to module 10, where genomic intervals are read and binned.
- New relative to the legacy: choosing a plot for a question, error bars (SD, SE, CI) and pseudoreplication, colour-vision accessibility, honest-figure rules, journal sizes, heatmaps with `geom_tile()`, cumulative curves for censored events.

Reference results. Concepts guide: 236 measured culture rows, 46 cultures at 12 hours; scale limits of OD 0.3–5 remove 10 of them; hour-12 mean OD control/MMS: WT 5.78/2.94, *rad51* 4.82/0.40, *rad52* 3.80/0.29, *mre11* 2.35/0.55. Case study: mean γH2AX (a.u.) Col-0 mock 99.0, zeocin 258.3; *atm* mock 104.1, zeocin 115.1; SE from 100 nuclei 2.8–7.2, from 4 seedlings 5.7–14.2; limits of 50–250 a.u. remove 52 nuclei (Col-0 zeocin median 246.9 → 204.8); increase 161% and 11%. Assignment (checked by `scripts/check_assignment_refs.R`): 80 libraries reached 10×, 13 did not (all quick prep), 3 failed; median hours to 10× among those that reached it 18.9 (CTAB + beads), 26.4 (column), 50.0 (CTAB), 65.8 (quick prep); about −1.78 h per kb of read N50; final fractions 1, 1, 1 and 0.435, so the quick prep never reaches half.

## Other changes

- `environment.yml` (the site build environment) now includes patchwork, pheatmap and forcats.
- `scripts/check_exercises.py` opens a null graphics device, so exercise pages with base plots no longer leave `Rplots.pdf` in the repository root.
- Projects catalogue: `nanopore-run` (formerly `flowering-time`) is entry 5; assembly-qc, growth-report and capstones move to 6–8.
- Navigation: an explicit module 5 sidebar section; the automatic Data analysis list now starts at lesson 6.

## Checks run

- `scripts/check_examples.py`: every cell of the Concepts guide and case study runs in one clean R session with the page data. Every number quoted in the prose was compared with R output (the scale-limit count in the Concepts draft was corrected from 15 to 13 after removing missing values once at the start of the ggplot2 sections).
- `scripts/check_exercises.py`: every reference answer passes its check and every starting snippet fails.
- `build_projects.py` packages the new starter; the reference solution runs against an extracted copy and writes the three figures.
- `lint_content.py`, `validate_content.py`, `quarto render`, `check_site.py`, `check_slides.py` and the browser journey: see the commit that records this review.
- `tests/check_browser.py` now follows the module 5 hub, sidebar, a Concepts example on load, four practice exercises, the assignment-to-starter download and checksum, the starter's setup check, the practice-catalogue filter, and the narrow layout of the hub and case study. Lesson navigation is now checked from lesson 6.

## Questions for the reviewer

1. **Base graphics vs ggplot2.** The module teaches both, as the legacy course did in two lectures, but with ggplot2 taking more space and all later modules using it. Is the base graphics depth (write level for plot, hist, boxplot, stripchart, barplot and devices) right, or should base graphics become read level?
2. **Pseudoreplication.** The case study introduces the idea before module 8 explains standard errors formally. Is the treatment (average within seedlings first, SE from seedling means) clear enough without statistics, and is the γH2AX example familiar to your students?
3. **Libraries that never reached 10×.** The assignment's cumulative-curve task needs a small wrangling step (`count()`, a join, `cumsum()` by group). Is it the right difficulty for week 5, or should the starter give the table and ask only for the plot?
4. **Load time.** The Concepts guide loads readr, dplyr, ggplot2 and patchwork in webR (about 20–30 seconds on first visit). Acceptable?
5. **Server repository.** The assignment repository `05-nanopore-run` must be created from `starters/nanopore-run` with `classroom/create-assignment-repos.sh` before the class.

## Known issues

- The Quarto Live line-number gutter issue noted for module 01 also appears here.
- Module numbers in the text follow the planned course order (module 6 projects and reports, module 8 statistics, module 10 genomic intervals, module 12 Shiny), which differs from the current numbering of the draft lessons 6–12.
