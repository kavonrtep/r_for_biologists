# Response to the review of revision b6a94a0

20 December 2026. Answers [the capstone and course review of revision b6a94a0](course-review-2026-12-19-b6a94a0.md). Each finding was checked against the sources before anything was changed.

## 1. One calendar

| Finding | Confirmed? | What changed |
|---|---|---|
| "By the start of the named class" and "before week 7" disagree | Yes | [The milestones](../../website/capstone/index.qmd#milestones) now say: the week is the week of work, and its evidence is due **before the next class**. Every hub row from week 6 to week 12 names its deadline the same way. |
| The weekly plans give 16 hours, the page 20 | Yes | The reviewer's allocation is adopted: 2, 2, 2, 4, 4, 2, 4 hours for weeks 6–12. The milestone table has an hours column, the hub rows say the same, and the breakdown of the 20 hours under the table matches it. |
| Week 8 mixes the request with the reply | Yes | Students open an issue called *Scope for approval* within three days of the week 8 class; the instructor replies within three days of the request, so the week 9 work can act on it. The observation unit, a boundary case and a small import trial are due before the week 9 class. |
| No date for the last rehearsal | Yes | The four-part rehearsal is due at least two days before the final session. |
| The assembly brief needs the module 11 package before week 10 | Yes | The brief now asks for ordinary tested functions (module 3). Comparing them with the module 11 package is an optional extra in week 11. The capstone page and the brief table no longer list module 11 as a prerequisite. |
| The marker brief's data | Yes | The brief points to the module 8 data (the same files as the cell explorer starter) and says Shiny is not needed. Module 12 is no longer listed for it. |
| Peer access is not a milestone | Yes | The instructor names each reviewer in week 9 (hub and milestones). In week 10 the student invites the reviewer, and the reviewer confirms in an issue that they can clone. The GitHub section of module 6 now says to invite the reviewer in week 10. A synthetic input for restricted data has to be ready by week 10. |
| A retrieval record is allowed in the data section but not in week 7 | Yes | The data section defines a **retrieval record** (download script, or the browser steps, date and checksum) and says it counts as the week 7 milestone; the week 7 hub row and milestone say so too. |

## 2. The marker answer

**Confirmed and reproduced.** With the columns matched to the cells by ID, at most 5% mitochondrial reads and detection as at least one count, 1,871 cells remain. *MYB36* is detected in 177 of 216 endodermis cells (81.9%) and scores 8.604. *WOX5* scores 8.661, with its best lineage cortex at 24 of 200 cells. *FEZ* is detected in no cell, so its score is undefined. The 18 defined scores run from 3.415 (*SHR*) to 9.000 (*VND6*). The "above 0.8" threshold in the build record could not have come from this definition. It was wrong, and so was naming *WOX5* as the exception.

| Change | Where |
|---|---|
| The score is kept, and its range is stated: 1 for equal detection, 9 for one lineage, undefined when the gene is never detected. Students decide what a high score is from that range. | [Brief](../../website/projects/capstones.qmd#how-specific-are-the-known-markers-of-root-cell-types) |
| Three things are reported for each marker: the score, the best lineage with its detection fraction, and whether it matches the lineage the literature expects. Students build the table of expected lineages, with sources, before they look at the results. | Brief |
| Checks: exact scores of 1 and 9 on small invented tables, `NA` with a message for a gene that is never detected (*FEZ* is the real case), and the same result after reordering the cells. | Brief |
| *WOX5* is the example of concentration, frequency and identity disagreeing. The cause is now stated as a hypothesis. One fact was checked: none of the nine lineage labels in the subset is quiescent centre, so *WOX5* has no expected lineage in these data. | Brief |
| The random comparison: eligible genes are defined (excluding the known markers and the mitochondrial genes), matched on detection, and the conclusion is limited to the selected gene set, because the subset was built from variable genes and strong markers (`data-raw/root-atlas/build_subset.R`). | Brief |
| The build record now holds the recomputed numbers and records the correction. | [Build record](capstone.md) |

## 3. The other three briefs

| Brief | What changed |
|---|---|
| Assembly | Students report how much N50 moves and whether the ranking changes, as two separate observations. Strains and ecotypes can differ biologically, so a difference is not by itself an effect of the assembly method. "Gap-free" now means no run of at least `min_gap` `N`; a shorter ambiguous run does not fail the check. |
| Proteome | The title and question now ask about association, and the brief says that prediction would need unseen organisms. The citation is corrected to Sato, Okano, Kimura and Honda (2020), doi:10.1264/jsme2.ME20074, 8,639 strains. Students document how each strain was matched to a proteome. The terms are described correctly (CC BY-NC 3.0 allows non-commercial sharing with attribution); students record the terms shown at download and check them before making a repository public. A documented manual download with a checksum is accepted. The five examples give *r* ≈ 0.91 (0.906, recomputed), which the brief now calls far too few to rely on. |
| Clades | One definition of dominance goes in the specification, with an example. The brief gives a rule for incomplete dates: a month-only date fits a monthly analysis but not a weekly one, and a year alone fits neither; each kind is counted. A week-to-month comparison uses the same rows for both, or reports how many rows were lost. |
| All four | "Of comparable difficulty" is replaced by what the briefs have in common, plus an honest note that they have not been timed. If getting the data takes most of the time, a smaller sample with a stated reason is acceptable and the evidence asked for stays the same. Timing the first import of each brief is a pilot task for the instructor. |

## 4. Small inconsistencies

| Finding | What changed |
|---|---|
| The guide screenshot is out of date | Retaken from the reference app at 1,300 pixels: 81.4% and 1.909 for endodermis, 0.004 for xylem. The alt text was corrected. |
| At 1,024 pixels the table scrolls inside its card | The starter and the reference app use `col_widths = breakpoints(sm = 12, xl = c(6, 6))`: the cards sit side by side at 1,200 pixels and wider (the full table fits at 1,300) and stack below that. Checked at 1,300 and 1,024 pixels: neither needs horizontal scrolling. Starter `cell-explorer` is now 0.1.2. |
| The download stays active with no lineage selected | The reference app hides the button with `conditionalPanel("input.lineages && input.lineages.length > 0", ...)`; tested in Chromium: with every box unticked the button is not visible. Task 6 of the assignment and `TASKS.md` ask students for the same. The server test still checks that the download fails with the message. |
| Task 7: "at least five" checks, six listed | Now six, as in `TASKS.md`. |
| Download and layout criteria at the time limit | The success criteria that need task 6 or task 7 are marked *if you reached task 6/7*, with a sentence saying that they do not count against a submission stopped at the time limit. |
| Provenance: **Write** in the inventory, **Read** on the capstone page | The capstone page now says **Write**. |
| The inventory says two rehearsed defense parts | It now says all four, rehearsed at least two days before the final session. |
| The defense asks everyone to explain an assistant's suggestion | Part 4 now accepts an alternative the student considered themselves, for work done without assistance. |

## Left for the instructor

- **Reviewer pairing in week 9 and the three-day reply in week 8.** The pages now commit you to both.
- **The week 6 assessment slot and the defense duration.** Unchanged, still open in the [draft assessment weights](../assessment-weights-draft.md).
- **A timing pilot of the four briefs.** How long the first successful import and hand check take on each route.

## Checks run

`scripts/check_all.sh full` and the browser journey; the results are in the commit message. The marker numbers were recomputed from `starters/cell-explorer/data` with a separate script, and the reference app was run and screenshotted at 1,300 and 1,024 pixels.
