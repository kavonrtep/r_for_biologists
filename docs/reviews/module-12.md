# Module 12 teaching-depth review

Instructor-facing. Status: **review** (19 December 2026). The last core module. Following [decision 0006](../decisions/0006-genomics-focus-modules-8-12.md), the Shiny module is rebuilt around a single-cell explorer on the real root-tip data of module 8, replacing the 30-minute draft "Connect a filter to assembly metrics". The question is the course's question in interactive form: an app shows a number — how do you know it is right, and that every output describes the same selection?

## What was built

| Part | Source | Notes |
|---|---|---|
| Hub | `website/lessons/12-shiny.qmd` (rewritten) | `11-shiny.html` still redirects here. "A first look": a map that applied the filter and a table that did not, in plain R. |
| Concepts guide | `website/lessons/12-shiny/concepts.qmd` | Twelve sections, runnable in the browser except running an app: UI and server, running an app on the server, inputs and outputs, the reactive graph, one selection one reactive (added, Write), observers and events, validation, downloads, bslib, analysis in `R/` tested without the app, `testServer()` with a manual test plan, deployment. |
| Practice | `website/exercises/shiny-checks.qmd` (new) | Graded browser exercises with a Core path, an investigation and local practice on the server. |
| Case study | `case-study.qmd` | Kim's explorer shows MYB36 scattered over the map while its table says endodermis. Three faults, each found with `testServer()`: counts paired with the cell table by position (the table is shuffled, as in module 8), a mitochondrial filter applied to the map only, and a picker that matches by symbol (RPL16 is a chloroplast and a mitochondrial gene; H3.1 four genes). |
| Assignment | `assignment.qmd` | Build the explorer; starter `cell-explorer-0.1.2`, server repository `12-cell-explorer`. Manual: plan the reactive graph, functions and tests first, the gene picker and map, the server test against a hand-worked number; collaborator: table and filters, download; tutor: bslib layout and a manual test plan; optional agent task: an `eventReactive()` comparison. |
| Summary, slides | `summary.qmd`, `slides.qmd` | Cheat sheets, what to check before believing an app, messages and symptoms; slides with prediction steps. |
| Data | `data-raw/module-12/make_data.R`, `case_study_reference.R` | Browser data: 25 genes (19 markers, the four H3.1 and two RPL16 genes) × 1,980 cells as dense CSV, because webR has no `Matrix`. The starter uses the full sparse files of module 8. |
| Reference solution | `tests/fixtures/assignments/cell_explorer/` | `app.R`, `R/explorer.R`, 38 expectations in `tests/testthat/` (functions on a hand-worked 2 × 3 matrix and the display format; server tests on the real data, including the rendered table and the download after a change of filter, lineage and gene). Run by `scripts/check_assignment_refs.R`, which also checks that the starter app builds as received. |

## What the browser can and cannot do

A webR probe before writing established that `shiny` and `bslib` load in the browser and that `reactiveConsole()`, `reactive()`, `testServer()` (including `downloadHandler`, `validate()` and `req()`) and the bslib page builders all work there. An app cannot be run in the browser, so the pages show `runApp()` as static code and a screenshot of the reference app. webR allows only 400 nested evaluations, and reading outputs stopped by `req()`/`validate()` inside `testServer()` exceeds that; the pages set `options(expressions = 2000)` in their first cell and say that the server never needs it. `Matrix` is not available in webR, hence the dense browser data.

## Reference results

From `data-raw/module-12/case_study_reference.R` and the fixture tests:

- MYB36 (AT5G57620), all 1,980 cells: detected in 81.4% of 220 endodermis cells (mean log expression 1.909), at most 0.9% in any other lineage; 187 expressing cells in all.
- Kim's map (cells paired by position): 6.4–11.8% in every lineage, endodermis 8.2%, the same 187 expressing cells.
- At most 5% mitochondrial reads: 1,871 cells kept; endodermis 216 cells, 81.9% expressing, mean 1.916.
- RPL16: ATCG00790 (chloroplast, 560 expressing cells) and ATMG00080 (mitochondrion, 353); `match()` returns the chloroplast gene. H3.1: four genes with 99 to 287 expressing cells. 430 of the 1,583 genes have no symbol.

## Teaching judgements

- **Real data, one marker with a known pattern.** MYB36 is the test because its biology is unambiguous; a broadly expressed gene looks the same however its cells are shuffled, which is the case study's point about totals.
- **The faults are structural, so the fixes are rules.** Align once at loading, select once in a reactive, key choices by identifier. The assignment states them up front and the starter's `AGENTS.md` repeats them, so an assistant is told the same rules.
- **Tests before interface.** The assignment puts the functions and their tests before any Shiny code (task 2), then pins the app with one server test against a number the student computes outside the app.
- **Server-side selectize.** 1,583 genes trigger Shiny's large-select warning; the assignment gives the `updateSelectizeInput(server = TRUE)` lines rather than leaving students to meet the warning.
- **Assistance.** Collaborator mode for the parts where Shiny syntax is the obstacle (table, filters, download), manual for what the module assesses (reactive graph, functions, tests), agent only for the optional event task.

## Open questions for the instructor

1. **Rehearse running an app on the server.** Not yet checked on a student account: that Positron over Remote SSH forwards the app's port and shows it (Viewer or browser), that Escape stops the app in Positron's console, and that several students running apps at once get separate ports. The pages say to open the printed address if Positron does not.
2. **Seed `12-cell-explorer`** on the server from `starters/cell-explorer` (version 0.1.1).
3. The capstone pages (`capstone/index.qmd`, `projects/capstones.qmd`) are separate from module 12 already, but still at draft status, and their briefs (assembly contiguity, plant trait ordination) predate the genomics focus of modules 8–12. Revise them next?

## Checks run

Listed in the commit messages: quick, full and browser checks, the reference fixture against a fresh copy of the starter, every webR cell run locally, and the case study run in Chromium.
