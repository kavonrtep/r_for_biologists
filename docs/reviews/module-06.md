# Module 06 teaching-depth review

Instructor-facing. Status: **review** (B27, 16 December 2026). Built to the outline in the [course review](course-review-2026-12-16.md): a fresh copy turns the raw plant-visit TSVs into a CSV, a figure and a report from documented commands.

## What was built

| Part | Source | Notes |
|---|---|---|
| Hub | `website/lessons/06-reproducible-projects.qmd` (new) | `lesson_id: reproducible-projects`, prerequisite `visualization`. Parts grid, week plan with the Core path and 2-hour stop point, 6 objectives, a static example of a script with checked command-line arguments. |
| Concepts guide | `website/lessons/06-reproducible-projects/concepts.qmd` | 19 sections, one per inventory row, with W/R/A labels and 7 check-yourself callouts. R parts run in webR (paths in a small virtual project, a deliberate wrong-path error, argument checking as a function, `message()` vs `cat()`, `glob2rx()` for `.gitignore` patterns, floating-point tails and `round()`, `knitr::kable()`, `.libPaths()`, `sessionInfo()`). Shell and Git appear as terminal transcripts; a Mermaid diagram shows working tree, staging area and history. |
| Practice | `website/exercises/project-checks.qmd` (new) | 18 graded exercises (8 Core) + 1 investigation + a terminal-based Local practice list. Shell and Git items are prediction questions, because they cannot run in the browser. |
| Case study | `website/lessons/06-reproducible-projects/case-study.qmd` | Downloads the new `plant-visits-0.1.0` project, `git init`, runs the README commands, meets a planted wrong path (`data/heights.tsv`), fixes it and reads the diff, checks the derived table row by row in webR (9 heights, 4 pairs, P05 without a change, mean 2 cm), renders the report, damages a raw file (P03 day 7 11 → 1 would make the mean −0.5 cm with no error) and restores it, ignores outputs, and rebuilds from the README alone. Terminal output was captured from a real run. |
| Assignment | `website/lessons/06-reproducible-projects/assignment.qmd` | Nitrogen × wheat line SPAD trial (36 plots × 5 plants, simulated). Starter `nitrogen-spad-0.1.0` is a messy folder: `analysis_FINAL_v2.R` with `setwd()`, `rm(list = ls())`, `save.image()`, an implicit merge, an NA-producing filter and plants as replicates, plus a stale `summary.csv` with an all-NA row. Tasks: inspect; `git mv` into a layout; clean-session script with plot means; `commandArgs()` with checks and exit status; `.gitignore`; Quarto report with rounded inline numbers (tutor mode); README and fresh-clone check. Server repository `06-nitrogen-spad`. |
| Summary, slides | `summary.qmd`, `slides.qmd` | Cheat sheet, reproducibility checklist, messages table, self-check; 22 slides, opening with the plant-visit figure. |

Legacy coverage. L08 `rmarkdown_quarto` (why reproducible, structure, YAML, Markdown, editors, chunks and options, side-by-side figures, inline code, `kable`, caching, rendering from the terminal and to PDF) and `command_line_scripts` (shebang, `chmod`, `commandArgs()`, `optparse` with defaults, help and positional arguments, comparison table, output files, progress messages with `message()` on stderr, running from the repository root) are covered at the same depth or deeper. The legacy assignment (an assembly-statistics CLI with Biostrings and optparse) stays in module 11's assembly workshop, as the inventory says. LP `agentic_coding_intro` (project anatomy, read-only raw data and `chmod -w`, README audiences, Git in 90 seconds, commit before agent sessions) is covered here; the agent-specific parts belong to module 7.

Reference results. Case study: 10 scheduled measurements, 9 heights, changes P01 2, P02 1, P03 3, P04 2, P05 NA; mean 2 cm. Assignment: 180 readings, 3 excluded (2 zeros, 1 missing), 36 plots, 12 groups of 3 plots; WL-101 at 0 kg N/ha 32.5; change 0 → 120 kg N/ha WL-101 10.0, WL-204 10.5, WL-317 5.4, WL-422 9.4; the stale `summary.csv` has n = 15 readings per group and one all-NA row.

## Other changes

- `scripts/check_plant_chain.R` (new, in quick and full checks): copies `starters/plant-visits` to a temporary folder, confirms that the shipped `prepare.R` fails, applies the documented one-line fix, runs the scripts, and checks every plant's change, the counts and the mean; the full check also renders `report.qmd` and checks its three key sentences.
- `scripts/check_exercises.py` discards what exercise code prints, so that printed output cannot corrupt the grading lines.
- Slides of all modules: `history: false`, so that the browser's Back button leaves the deck in one step (instructor note, 16 December 2026), and the footer link reads "← Back to module N". The browser test checks this on the module 6 deck.
- Projects catalogue: `nitrogen-spad` is entry 6; assembly-qc, growth-report and capstones move to 7–9. `plant-visits` is a downloadable case-study project without a catalogue page.
- `environment.yml` gains r-optparse and r-renv (both already in the course environment).

## Checks run

- `scripts/check_all.sh browser`: lint, metadata, 104 exercises, R examples, the plant chain, starters, render, site links and anchors, slide overflow (6 decks), and the browser journey in Chromium and Firefox, which now follows the module 6 hub, a Concepts example, the slides' history, two practice exercises, and the assignment-to-starter download with its setup check.
- The reference solution of the assignment (script with arguments and a report) ran against an extracted starter in a scratch folder; a missing input gives exit status 1.

## Questions for the reviewer

1. **Terminal versus browser.** Shell and Git cannot run in webR, so the practice uses prediction questions and the case study runs in a terminal. Is the in-class case study (25 min in pairs) realistic for students who have never used a terminal? *Answered 2026-12-17:* yes; students have already had an introduction to the command line and bash, so 25 minutes is fine and the timing stays.
2. **Case-study download.** Students download the ZIP with `curl` from the published site and run `git init` themselves. Alternatively the instructor could provide a server repository to clone; which do you prefer?
3. **Assignment size.** Seven tasks in 2 hours, most of them short. Should task 4 (arguments) or task 6 (report) become optional at the stop point?
4. **SSH keys.** The guide tells students to replace the instructor-issued key with their own; the setup page needs a matching step when the server is tested.
5. **Server repository.** Create `06-nitrogen-spad` from `starters/nitrogen-spad` with `classroom/create-assignment-repos.sh`; its first commit should be the files as received.
