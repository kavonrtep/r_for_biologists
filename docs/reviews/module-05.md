# Module 05 teaching-depth review

Instructor-facing. Status: **review** (B26, 16 December 2026).

## What was built

| Part | Source | Size | Notes |
|---|---|---|---|
| Hub | `website/lessons/05-visualization.qmd` | ~1,380 words | Stable URL kept; retitled "Scientific graphics" (was "Plot the observations behind a mean"). Parts grid, week plan (60 + 90 + 120 min, case study in class), 6 objectives, a static example (individual points with the group means, saved at 8.5 cm). The first draft's visit-data section is kept at the end as extra practice, because lesson 6 links to its anchor. |
| Concepts guide | `website/lessons/05-visualization/concepts.qmd` | ~5,000 words, 30 runnable webR cells, most of them plots | Every 05 inventory row, with W/R/A labels and 4 check-yourself callouts. Sections: choosing a plot, base points/lines/annotations, base distributions and groups, `par()` and log axes, the grammar of graphics, mapped vs fixed aesthetics, geoms (lines need `group`, distributions, `geom_col()` vs `geom_bar()`), statistical layers and error bars, scales (log, Okabe–Ito, dates), facets and free scales, `coord_cartesian()` vs scale limits, labels and themes, patchwork, saving (bitmap vs vector, journal sizes, devices), heatmaps, plotly (aware), honest figures, figures in a project and checking an assistant's figure. Data: the module 4 case-study table (48 plants × 5 days) and a new seed-size table (4 accessions × 3 mothers × 40 seeds) in which one Ler-1 mother has large seeds, visible only when every seed is plotted. |
| Practice | `website/exercises/graphics-checks.qmd` (new) | 17 graded exercises + 1 ungraded investigation | Checks inspect the built plot (`ggplot_build()`): point counts, groups, colours, medians after zooming, facet layout, log-transformed values, patchwork tags, and the page size of a saved PDF. Base graphics exercises check the values that `hist()` and `boxplot()` return. Local fallback list included. |
| Case study | `website/lessons/05-visualization/case-study.qmd` | ~1,930 words, 11 cells | Does ABA close the stomata of *ost1*? 25 stomata on each of 4 plants per genotype × treatment (400 rows, simulated). Starts from a bar chart with SE from n = 100 stomata, and the same bar chart with a truncated axis; then every stoma, coloured by plant; plant means; SE from n = 4 plants (2–3 times larger); a three-level figure (stomata, plant means, mean ± SE); the reviewer's zoom with scale limits that drops 73 stomata and moves the medians; closure of 47% in Col-0 and 11% in *ost1*; saving at 8.5 cm; a model figure caption. |
| Assignment | `website/lessons/05-visualization/assignment.qmd` | ~1,580 words | Flowering time of Col-0, FRI, FRI *flc-3* and *ft-10* (96 plants, simulated) with daily greenhouse temperatures. Tasks: dates to days; base histogram and box plot with strip chart saved with `png()`; leaves against days with one trend line (the aesthetic-inheritance trap); cumulative fraction flowered against date so that the 4 FRI plants still vegetative at the end are included; temperature as three lines after `pivot_longer()` and as a ribbon; consistent palette and theme (collaborator); patchwork figure with aligned date axes saved as PDF and PNG at 17 cm (collaborator); caption and report. New starter `flowering-time-0.1.0` for the server repository `05-flowering-time`. |
| Summary | `website/lessons/05-visualization/summary.qmd` | ~1,680 words | Cheat sheet with levels, a checklist for honest figures, messages to recognise (checked against ggplot2 4.0), self-check mapped to Concepts sections, further reading, provenance. |
| Slides | `website/lessons/05-visualization/slides.qmd` | 15 content slides in 6 sections | Opens with the case study's misleading bar chart. Predict pattern for the colour that is not blue, lines without `group`, and the two zooms; the Ler-1 seeds; the stomata coloured by plant. |

Legacy L04 (`base_graphics.rmd`, `04_Assignment_1`, `chip_seq_exercise.R`) and L05 (`ggplot2_graphics.rmd`, `Assignment_5_ggplot2`) are covered at the same depth or deeper:

- Base graphics: every plot type and argument of the legacy lecture (`type`, points and lines, formula box plots, strip charts with jitter, bar plots vs box plots, histogram breaks, `col`/`pch`/`cex`, `abline`, `grid`-like reference lines, `xlim` and log axes, `legend`, `par(mfrow)`, `layout`, `png`/`pdf` export). The legacy ChickWeight assignment (growth curves with `plot(NA)` and `lines()`, colour by diet with a legend, box plot with a mean line, PDF export) is reflected in the rosette curves with `type = "n"` and the assignment's base-graphics task. The ChIP-seq signal with `type = "h"` is named in the Concepts guide.
- ggplot2: data/mapping/layers, mapped vs fixed aesthetics, `geom_smooth` with lm and loess, viridis and manual colour scales, log scales, `facet_wrap`/`facet_grid` with free scales, `coord_flip`, `coord_cartesian` vs scale limits, complete themes and `theme()`, `geom_bar` vs `geom_col`, dodged positions, line plots, box plots and violins with jitter, histograms and densities, combining plots (patchwork instead of `grid.arrange`, which is named), `ggsave`.
- Legacy ggplot2 assignment (outbreak counts with dates, `geom_col` vs `geom_bar`, `scale_x_date`, `pivot_longer` for overlaid lines, reordered bars, violin with jitter, multi-line time series, `ggsave`): dates, `pivot_longer()` for several lines, `geom_col()`/`geom_bar()`, violins with jitter and `ggsave()` all appear in the assignment or the Concepts guide. Reordering bars with `coord_flip()` is covered by factor levels and `coord_flip()`; there is no dedicated forcats section.
- Legacy final exercise (gene density along chromosomes from a BED file) is left to module 10, where genomic intervals are read and binned.
- New relative to the legacy: choosing a plot for a question, error bars (SD, SE, CI) and pseudoreplication, colour-vision accessibility, honest-figure rules, journal sizes, heatmaps with `geom_tile()`, cumulative curves for censored events.

Reference results. Concepts guide: 236 measured rosette rows, 46 plants on day 30; scale limits of 100–900 mm² remove 13 of them. Case study: mean aperture (µm) Col-0 mock 3.05, ABA 1.63; *ost1* mock 3.00, ABA 2.66; SE from 100 stomata 0.057–0.066, from 4 plants 0.13–0.19; limits of 1–3.5 µm remove 73 stomata (Col-0 mock median 3.12 → 2.95); closure 47% and 11%. Assignment: 89 plants flowered, 4 did not (all FRI), 3 died; median days to flowering Col-0 38, FRI *flc-3* 43, *ft-10* 63, FRI 110 among those that flowered; half of the plants had flowered by 22 April, 27 April, 17 May and 4 July; 0.83 of living FRI plants had flowered by 15 July; about 0.44 leaves per day (r = 0.98).

## Other changes

- `environment.yml` (the site build environment) now includes patchwork, pheatmap and forcats.
- `scripts/check_exercises.py` opens a null graphics device, so exercise pages with base plots no longer leave `Rplots.pdf` in the repository root.
- Projects catalogue: `flowering-time` is entry 5; assembly-qc, growth-report and capstones move to 6–8.
- Navigation: an explicit module 5 sidebar section; the automatic Data analysis list now starts at lesson 6.

## Checks run

- `scripts/check_examples.py`: every cell of the Concepts guide and case study runs in one clean R session with the page data. Every number quoted in the prose was compared with R output (the scale-limit count in the Concepts draft was corrected from 15 to 13 after removing missing values once at the start of the ggplot2 sections).
- `scripts/check_exercises.py`: every reference answer passes its check and every starting snippet fails.
- `build_projects.py` packages the new starter; the reference solution runs against an extracted copy and writes the three figures.
- `lint_content.py`, `validate_content.py`, `quarto render`, `check_site.py`, `check_slides.py` and the browser journey: see the commit that records this review.
- `tests/check_browser.py` now follows the module 5 hub, sidebar, a Concepts example on load, four practice exercises, the assignment-to-starter download and checksum, the starter's setup check, the practice-catalogue filter, and the narrow layout of the hub and case study. Lesson navigation is now checked from lesson 6.

## Questions for the reviewer

1. **Base graphics vs ggplot2.** The module teaches both, as the legacy course did in two lectures, but with ggplot2 taking more space and all later modules using it. Is the base graphics depth (write level for plot, hist, boxplot, stripchart, barplot and devices) right, or should base graphics become read level?
2. **Pseudoreplication.** The case study introduces the idea before module 8 explains standard errors formally. Is the treatment (average within plants first, SE from plant means) clear enough without statistics, and is the stomatal-aperture example familiar to your students?
3. **Censored flowering times.** The assignment's cumulative-curve task needs a small wrangling step (`count()`, a join, `cumsum()` by group). Is it the right difficulty for week 5, or should the starter give the table and ask only for the plot?
4. **Load time.** The Concepts guide loads readr, dplyr, ggplot2 and patchwork in webR (about 20–30 seconds on first visit). Acceptable?
5. **Server repository.** The assignment repository `05-flowering-time` must be created from `starters/flowering-time` with `classroom/create-assignment-repos.sh` before the class.

## Known issues

- The Quarto Live line-number gutter issue noted for module 01 also appears here.
- Module numbers in the text follow the planned course order (module 6 projects and reports, module 8 statistics, module 10 genomic intervals, module 12 Shiny), which differs from the current numbering of the draft lessons 6–12.
