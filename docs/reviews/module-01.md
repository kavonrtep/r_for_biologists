# Module 01 teaching-depth review

Instructor-facing. Status: **written, awaiting instructor review** (B22, 15 December 2026).

## What was built

| Part | Source | Size | Notes |
|---|---|---|---|
| Hub | `website/lessons/01-r-fundamentals.qmd` | ~470 words | Stable URL kept. Parts grid, week plan (75 + 90 + 150 min), objectives, a static example. |
| Concepts guide | `website/lessons/01-r-fundamentals/concepts.qmd` | ~5,300 words, 59 runnable webR cells | Every 01 inventory row, with W/R/A labels, predict prompts, 5 check-yourself callouts and 9 deliberate-error cells. Cells run automatically on load. |
| Practice | `website/exercises/growth-vectors.qmd` (URL kept) | 15 graded exercises + 1 ungraded plot task | Types: write, fill-in, predict, debug (2), audit, investigate. Every W concept has at least one exercise. Local fallback list included. |
| Case study | `website/lessons/01-r-fundamentals/case-study.qmd` | ~1,700 words, 13 cells | WT vs temperature-sensitive *dnaA*: blank correction, crossing intervals, NA in indexing, delay as a range, interpolation, log2 plot and doubling times (36 vs 50 min), technical vs biological replicates. Invented data. |
| Assignment | `website/lessons/01-r-fundamentals/assignment.qmd` | ~800 words | Uses the released `bacterial-growth-0.1.1` starter unchanged. Previews `growth$col[cond]` as a pattern; data frames proper come in 02. |
| Summary | `website/lessons/01-r-fundamentals/summary.qmd` | ~1,260 words | Cheat sheet with levels, error-message table, self-check mapped to objectives, further reading, provenance. |

Legacy L01 (`R_fundamentals`, `Intro_slides`, `Rstudio.md`, `01_Introduction.R`, `Assignment_1`) is about 2,400 words of slides and a 420-line script. Every L01 topic that the inventory assigns to module 01 is covered at the same depth or deeper. Factors, lists, matrices and data frames move to 02, as recorded in the inventory. The RStudio appearance and pane-layout customisation from `Rstudio.md` is replaced by the Positron pane table; customising the editor is not taught.

## Checks run

- `scripts/check_examples.py` now also runs every non-exercise `{webr}` cell of module parts in page order in one clean R session, and requires `#| error: true` cells to fail. Passed.
- All numbers quoted in the case-study text were checked against the R output.
- `validate_content.py`, `quarto render`, `check_site.py`: passed.
- `tests/check_browser.py` (Chromium, Firefox): passed. It now checks the hub parts, the sidebar order, that the Concepts examples run on load, a new practice exercise, the assignment-to-starter route, and the narrow layout of the hub and summary.

## Questions for the reviewer

1. **Length and time.** The Concepts guide is about 60 minutes of reading with examples. Is the before-class load (75 min) acceptable for the first week, when students also need to connect to the server?
2. **Case study level.** Doubling times and the log2 plot go slightly beyond the inventory (they preview module 3's functions and module 8's replication). Keep, or move to "going further"?
3. **Assignment.** It uses `growth$minutes[growth$replicate == "A"]` before data frames are taught, as a supplied pattern. Acceptable, or should the starter provide the vectors?
4. **In-class plan.** The 90-minute plan assumes most students can connect to the server in class. If the server is not ready, the first 20-minute block can use the browser instead.
5. **Status.** After review, change `status: review` to `ready` in the hub and practice front matter.

## Known issues

- Quarto Live sometimes draws the editor's line-number gutter squeezed in multi-line cells that run on load. Cosmetic; upstream extension behaviour.
- No screenshot of the Positron window yet; add one when the server path is tested.
