# Response to the course review of 16 December 2026

The review (instructor-facing PDF, not in the repository) was written against commit `6d5ff8c`, before modules 4 and 5 were built. Each point was checked against the current source on 16 December 2026.

| Point | Holds? | Response |
|---|---|---|
| 1. Module numbers of draft lessons disagree with the planned order; capstone start given as module 6 and module 8 | Yes | Draft lessons renamed to their module numbers (`08-statistics-reporting`, `08-statistics-several-variables`, `09-sequence-analysis`, `10-genomic-ranges`, `11-r-packages`, `12-shiny`), with Quarto `aliases` redirects from the old addresses. The defense page moved to `capstone/index.qmd` with its own sidebar section. Capstone timeline everywhere: specification in 6, one requirement checked with an agent in 7, scope agreed in 8. The browser test checks the lesson labels and one redirect. Lesson IDs are unchanged. (e390be7) |
| 2. Finish the data-analysis spine; carry the plant visits into 6 and 8 | Partly | Modules 4 and 5 keep their richer datasets (drought rosettes, stomata, flowering). The plant-visits chain becomes the module 6 project (raw TSVs to CSV, figure and report from a fresh clone) and stays the paired example for module 8. |
| 3. Mark the required path; after-class load exceeds 2 hours; module 1 setup inside the study time | Yes | Each practice page marks 8–9 **Core** exercises (about 30 minutes); week plans give a 2-hour stop point with a note of where the student stopped; module 1 has a separate one-off setup row; each Concepts guide says to work through the Write sections first. All legacy topics stay in the guides, so coverage is unchanged. Module 5's patchwork task is optional at the stop point. A pilot with one novice is still needed (instructor). |
| 4. Separate preview from release readiness | Yes | The course map now says what "full module" means and that the server, hand-in and assessment rules are not yet confirmed. Assessment weights were already not published on the student site. |
| Module 1: threshold proxy; interval assumption; interpolation optional | Yes / already | Wording added; interpolation and doubling time were already optional in the assignment. (94a98b0) |
| Module 2: "six measured"; case of SOS1; plate as experimental unit | Yes | Fixed; SOS1 resolved from the sowing plan; plate note in "What to report". (94a98b0) |
| Module 3: cpm() with zero totals; positive control misses normalisation; "not called" | Yes | All three fixed; the raw-count run now shows that the markers still pass (86 up, 6 down). (94a98b0) |
| Module 4/5 suggestions | Mostly already | `case_when`, `across`, dates, regex, `anti_join`, `pivot_wider` already in module 4; module 5 has a group-the-lines exercise. Themes, patchwork and heatmaps remain, at read level or in collaborator tasks. |
| Module 6 outline | Yes | Built ([module 06 review](module-06.md)): fresh copy, wrong relative path, diff, restore, `.gitignore`, rebuild from the README; Conda as the boundary, `renv` with one clear example; paired inference stays in module 8. |
| Modules 7–12 and capstone floor | Not yet | Inputs for those modules when they are rewritten. |
| Hand-in integrity: deadline from commit times; stale export files | Yes | `--record` at the cutoff and `--accepted` later; exports refuse an existing directory. Tested with two dummy repositories. (eb76f8f) |
| Fallback server recipe omits Quarto | Yes | Recipe adds `--quarto`; installer warns when Quarto is missing. (eb76f8f) |
| Automated checks: plant chain from TSVs; workshop ZIP beyond setup | Yes | `scripts/check_plant_chain.R` runs the plant-visits project from a clean copy in every check and verifies each plant's change, the counts and the report. Full workshop check (install, tests, app parity, CLI) deferred to the rewrite of modules 11–12. |
| Classroom delivery test with a Windows learner | — | Deferred with the server testing. |
