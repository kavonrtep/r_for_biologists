# R for Biologists — Capstone and course review

19 December 2026 · [Revision b6a94a0](https://github.com/kavonrtep/r_for_biologists/commit/b6a94a04bc9f03868ceee3d35f3a371dd80c48bd) · Five commits and 50 changed files since the [review of 647150c](course-review-2026-12-19-647150c.md)

## Recommendation

**Keep the twelve-module sequence and the new capstone. Correct the calendar and the marker reference before students choose projects in week 6.** A student following the assembly brief would need a package a week before learning to build it. A student following the marker brief could calculate the proposed score correctly and disagree with the instructor's answer.

The strongest improvement is the link between the specification and the defense. Students state a result that would challenge their explanation, write an independent test, let a peer reproduce the analysis and predict what will happen when an assumption changes. The [feedback sheet](../../website/assessment/index.qmd#practice-feedback-sheet) asks for observable evidence at each stage. I would keep these four parts even if the scope of a project has to shrink.

## 1. Give students one calendar they can follow

The [milestone table](../../website/capstone/index.qmd#L108) says to push by the **start of the named class**. The [week 6 plan](../../website/lessons/06-reproducible-projects.qmd#L112) says to push the specification **before week 7**. The first reading makes the specification due before the class that introduces the private repository. It also makes evaluation of the scope due before the instructor's stated reply date.

Use the week number for the week of work. Make the evidence due before the next class, with an explicit date for the last rehearsal. In week 8, distinguish the student's request for approval from the instructor's reply. Set a deadline for the reply that leaves time to revise the analysis.

**The seven weekly plans allocate 16 hours.** The [capstone page](../../website/capstone/index.qmd#L125) allocates 20. The following is one way to account for all 20 hours while protecting the two final assignments.

| Week | Current hours | Suggested hours | Evidence by the next class |
|---|---:|---:|---|
| [6](../../website/lessons/06-reproducible-projects.qmd#L112) | 2 | 2 | Private repository, question, initial specification and a source the student can access |
| [7](../../website/lessons/07-agentic-development.qmd#L112) | 2 | 2 | Provenance, checksum, permitted data or retrieval instructions, first failing test |
| [8](../../website/lessons/08-statistics-reporting.qmd#L116) | 1 | 2 | Approved scope, observation unit, boundary case and a small import trial |
| [9](../../website/lessons/09-sequence-analysis.qmd#L114) | 3 | 4 | Working import, input checks, first passing test and draft methods |
| [10](../../website/lessons/10-genomic-ranges.qmd#L115) | 4 | 4 | Main result, figure, tests and a README a peer can follow |
| [11](../../website/lessons/11-r-packages.qmd#L118) | 1 | 2 | Peer reproduction, first failure or confirmed match, time for a repair |
| [12](../../website/lessons/12-shiny.qmd#L118) | 3 | 4 | Finished report, retry if needed and four-part rehearsal |
| **Total** | **16** | **20** | |

This proposal adds time for review and writing where the current plans leave little room. It brings weeks 9, 10 and 12 to **seven hours of independent work each**, including ordinary preparation and homework. The underlying course still schedules 36 hours of independent work across twelve weeks, plus 20 for the capstone. Within that allowance, weeks 3–10 still leave 105 minutes for assignments described as two hours. Rewording case-study time estimates resolves a discrepancy but gives no evidence yet about beginner pace.

**Remove the late prerequisite.** The [assembly brief](../../website/projects/capstones.qmd#L52) says to use the module 11 package. The main analysis and figure are due in week 10 under either calendar. Allow ordinary tested functions for the first analysis, with the package available for an optional comparison in week 11. For the marker project, point students to the identical data already used in module 8. Shiny adds no prerequisite for this question.

**Make peer access a milestone.** The [GitHub lesson](../../website/lessons/06-reproducible-projects/concepts.qmd#L457) names only the instructor as an invitee. Pair students by week 10 and have each reviewer confirm they can clone the intended repository and record feedback. For restricted projects, arrange a shareable synthetic example before this check. Explicitly allow a week 7 retrieval record in place of committing restricted or oversized raw files. The [data section](../../website/capstone/index.qmd#L104) allows alternatives that the week 7 instructions omit.

## 2. Correct the marker answer before using it for feedback

The [brief](../../website/projects/capstones.qmd#L34) suggests dividing the highest lineage detection fraction by the mean of all nine fractions. For a gene detected anywhere, this ratio runs from **1 to 9**. Equal nonzero detection gives 1. Detection in one lineage alone gives 9. Consequently every defined score exceeds 0.8, the threshold in the [instructor build record](capstone.md#L18).

I matched the starter matrix columns to the cell table by ID, retained cells with mitochondrial percentage at most 5 and calculated the fractions from positive counts before rounding. The 1,871 retained cells give the following checks.

| Marker | Observation | Implication |
|---|---|---|
| MYB36 | 177 of 216 endodermis cells, or 81.9%. Score 8.604. | The published detection check reproduces. |
| WOX5 | 24 of 200 cortex cells and 1 of 213 epidermis cells. Score 8.661. | Detection is concentrated in one lineage even though only 12% of that lineage expresses the marker. |
| FEZ | Zero detections in the original 1,980 cells and in the filtered subset. | The proposed ratio is undefined. This is the actual zero-denominator case. |

The 18 defined scores range from **3.415 to 9.000**. The instructor record gets the count of 18 but names WOX5 as the exception. That conclusion cannot be reproduced with the proposed definition. If the record used a different score, give its formula, scale and treatment of undetected genes.

I would keep the proposed ratio and ask students to report the best lineage, its detection fraction and agreement with the expected lineage alongside it. WOX5 is a particularly good teaching example because concentration, frequency and correct identification answer different questions. Treat the proposed explanation about loss of rare cells as a hypothesis. The subset alone cannot establish the cause.

The [subset construction](../../data-raw/root-atlas/build_subset.R#L62) also matters for the random comparison. It deliberately includes highly variable genes and strong cell-type markers. Ask students to define eligible comparison genes, exclude the known markers, record how they matched expression, and limit their conclusion to this selected gene set. A result from the full atlas need not match the teaching subset.

## 3. Make the other three briefs equally assessable

| Brief | Finding and recommended revision |
|---|---|
| [Assembly contiguity](../../website/projects/capstones.qmd#L44) | Different strains or ecotypes can differ biologically. Ask how much the ranking changes when the same files are measured two ways. A stable ranking can coexist with large changes in N50. Separate that observation from claims about the effect of the assembly method. Define a gap-free file using the chosen threshold so a short ambiguous run does not fail the check. |
| [Proteome composition](../../website/projects/capstones.qmd#L62) | Correct the attribution to [Sato, Okano, Kimura and Honda, 2020](https://www.jstage.jst.go.jp/article/jsme2/35/3/35_ME20074/_article), DOI `10.1264/jsme2.ME20074`, also cited by the [database](https://togodb.org/db/tempura). The paper describes 8,639 strains. Ask students to document how a strain matches a proteome. The five rounded examples give Pearson’s *r* ≈ 0.906. The requested analysis supports a question about association. Prediction would require evaluating unseen observations. Keep association as the core question. |
| [Clade succession](../../website/projects/capstones.qmd#L93) | The warning about sampling effort is strong. Require one reproducible definition of dominance and a rule for incomplete dates. A month-only date can support a monthly analysis but cannot identify a week. When comparing weeks and months, hold the eligible observations constant or report how many were lost. Otherwise the defense changes two assumptions at once. |

The claim of comparable difficulty needs a pilot. One route starts with a small course archive. Another asks for 15–30 separate proteomes and a match to a second source. Time the first successful import and hand check for each route. If acquisition dominates, allow a smaller justified sample and retain the same evidence requirements. Where a browser agreement is required, accept a documented manual download and checksum.

The [build record](capstone.md) also makes a blanket statement that TEMPURA data cannot be redistributed if a project is published. The [CC BY-NC 3.0 terms cited by the course](https://creativecommons.org/licenses/by-nc/3.0/) permit sharing with attribution for noncommercial purposes. Ask students to record the terms presented at download and check the intended use before public release.

## 4. What the previous fixes achieved

| Area | Result of this review |
|---|---|
| Module 11 | The [assignment](../../website/lessons/11-r-packages/assignment.qmd#L117) accepts the committed script and the package route. The revised gap check works. The scaffolded file has 180,000 contig bases plus 25,570 gap bases. Its record N50 is 23,367 bases and its contig N50 is 2,272. This is a useful defense example. Rehearse whether setup and inspection of all four files fit the opening ten minutes. |
| Module 12 | The [reference app](../../tests/fixtures/assignments/cell_explorer/app.R) now shows 1.916 for endodermis and 0.004 for xylem at 5%, matching the CSV. The expanded tests check changes within a session. Clearing all lineages displayed the expected message and yielded no usable file. The download control remained active and Chromium reported a canceled download. Disable the button while the selection is empty. |
| Navigation and class plans | The first two assignment cards and the first nine case-study estimates now agree with their plans. The module 6 card fits at 1,024 pixels. The orientation, course map and optional workshop directions are clearer. |

Four small inconsistencies remain worth fixing together.

- Refresh the [guide screenshot](../../website/lessons/12-shiny/images/explorer.png). At the initial 20% setting it still shows 1.91 and 0.00 where the revised display shows 1.909 and 0.004. At 1,024 pixels the current app also needs horizontal scrolling inside the table card. Test stacking the cards earlier.
- [Task 7](../../website/lessons/12-shiny/assignment.qmd#L125) says at least five checks and lists six. The [starter](../../starters/cell-explorer/TASKS.md#L19) says six. Mark the download and layout criteria as conditional when grading the documented time-limit submission.
- The [inventory](../concept-inventory.md#L404) marks provenance **Write** and the [capstone guide](../../website/capstone/index.qmd#L95) marks it **Read**. Use **Write** for producing the source record. The inventory also mentions two rehearsed defense parts while the student page specifies all four.
- The [defense](../../website/capstone/index.qmd#L154) asks every student to explain a suggestion they checked. Accept an independently considered alternative for students who worked without assistance, consistent with the earlier assignments.

## Verification and limits

I used an isolated checkout. The quick checks passed, including 200 exercises across 13 pages, R examples and assignment references. I also ran starter packaging, the variant report rebuild, package build and installation, Quarto rendering, checks of 121 pages and all twelve slide decks. I extracted and ran setup for `contig-stats` 0.1.2 and `cell-explorer` 0.1.1, checked all twelve overview layouts at four widths and exercised the reference Shiny app in Chromium.

I independently recomputed the bundled marker and assembly results, checked the five displayed temperature pairs and verified the TEMPURA attribution. I did not rebuild the external public datasets, repeat the full webR journey, test the classroom server or time a novice cohort. The proposed timetable is a planning recommendation. The week 6 assessment slot, reviewer pairing and defense duration still require instructor decisions.
