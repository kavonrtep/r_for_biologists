# Response to the course review of 18 December 2026

The review was written against commit `0b7abb7`, after module 10 was published. Every factual claim below was rechecked against the source and the data before anything was changed; where the review's recalculation was reproduced exactly, that is said.

Instructor decisions taken on 18 December 2026, which govern several rows: reduce the required load **both** by moving concepts from Write to Read and by making assignment tasks optional; do **not** supply intermediate results; **draft** assessment weights without publishing them; **no** module 0 for now.

## 1. Timing and independent study

| Point | Holds? | Response |
|---|---|---|
| Required study is 42–61 hours against the 40 allowed; weeks 8 and 10 are the worst | Yes | Both levers applied, as decided. Eighteen concepts moved from **W** to **R**, so no module now has more Write sections than Read ones (module 01 went 15 W to 11, 02 13 to 9, 03 9 to 6, 04 13 to 8, 05 10 to 8, 06 9 to 8, 08 7 to 6, 10 8 to 7). Eight assignment tasks are now optional from the outset: module 3 tasks 5 and 6 (the `sapply()` and `cumsum()` implementations), module 5 tasks 5, 6 and 7 (pores, shared styling, combined figure), module 8 task 5 (the marker tests), module 10 task 6 (the EMS signature). Each carries a callout saying what remains required and why. Success criteria and hand-in lists were made conditional to match. |
| Case studies get 30 minutes on the page and 20–25 in class; the figures disagree between pages | Yes, for module 10 | The module 10 slides and overview disagreed (slides: no individual practice, 15 min case study; overview: 15 practice, 20 case study). Both now use the review's shape: 10 questions, 25 key ideas, 20 practice, 25 case study, 10 interpretation. The other modules' plans were not touched; rolling the shape out to modules 1–9 is still open. |
| Specify which result, test and interpretation earn full core credit | Partly | The optional markers and the revised success criteria say what is required. A marking sheet per assignment does not exist and is part of the assessment work below. |
| A workable 270-minute week | Adopted for module 10 | See above. |

## 2–5. Modules

| Point | Holds? | Response |
|---|---|---|
| Module 0 before week 1 | Yes | Deferred by the instructor. Not done. |
| Module 1: 59 examples, mark a short route | Yes | The guide already marked a required path by level, but 15 of its 23 sections were **W**. Atomic types, recycling, summary functions and getting help are now **R**, leaving object creation, coercion, vectors, indexing, comparison, missing values, function calls, error messages and the first plot as the route — the one the review names. |
| Module 1: starter says `scripts/explore.R`, website hands in `scripts/curves.R` | Yes | The starter README and TASKS now say that `explore.R` is the scratch file and the finished analysis goes in `scripts/curves.R`, which is what is handed in. |
| Module 2: keep list operations, RDS and uncommon file settings as reference | Yes | Lists, matrices, text file formats and string basics moved to **R**. |
| Module 3: one tested loop compulsory, the alternatives as challenges | Yes | Tasks 5 and 6 optional; the apply family, vectorised alternatives and running a script from the terminal moved to **R**. |
| Module 4: supply the import and inspection code | Yes | Task 1 now gives the four `read_csv()` calls and the first inspection lines; the student still does the inspecting and all the transformations. Tidy-data principles, `arrange`/`distinct`/`count` and stringr moved to **R**. |
| Module 4: assignment still mentions a field sheet | Yes | The hub opening and the assignment intro now describe the SNP and expression case study. |
| Module 5: pore plot, styling and combined figure optional from the outset | Yes | Done; two figures remain required. |
| Module 5: 10 of 23 quick libraries reached the target; ask about the difference | Yes | Task 4 now asks for the median among the ten, why it is not the median for the method, in which direction it misleads, and names censoring. |
| Module 6: one criterion, advanced recovery as reference | Mostly already | Recovery, remotes, branches, SSH keys, Conda and `renv` were already **R** or **A**. Clean-session reproducibility moved to **R**. |
| Module 7: distinguish documented corrections from plausible guesses | Yes, and it changed a reference solution | The starter now ships `data/raw/ampcount_release_notes.txt`. It documents the 2.0 percentage format (so the S09 conversion is justified) and states that a value above `total_reads` has never been traced to a pipeline fault and cannot be reconstructed. The reference solution used to repair S11 lane L2 by swapping its two columns — a guess that fits lane L1 well but that no record supports. It now excludes the lane. Guide g3 therefore reads about 78% instead of 77%; the conclusion is unchanged, which the assignment now asks the student to notice. Starter bumped to 0.2.0. |
| Modules 8–10: comparable route without an agent, and what counts as evidence | Yes | A **Without an agent** row was added to the module 8, 9 and 10 assignment tables: the work is done by hand, the same evidence is kept (scope, test, result, a line in `notes.md`), and what is assessed is the specification, the verification and the interpretation. |
| Module 8: largest reduction in scope | Partly | Rank and count tests moved to **R**; the marker-test task is optional; the module's guide now has 6 **W** against 13 **R**. Moving the whole clustering workflow into E10 was not done: it is the assignment's spine, and E10 does not exist yet. |
| Modules 9 and 10: supply validated intermediates | — | Declined by the instructor. The stop-point rule stands instead: a student who is blocked commits what works and records where they stopped. |
| Modules 11 and 12 need full plans | Yes | Not started. Module 11 is next in the plan. |

## 6–7. Data checks and scientific corrections

Every recalculation in the review's table that bears on a change below was reproduced. The two statistical corrections were confirmed exactly before the prose was touched.

| Point | Holds? | Response |
|---|---|---|
| The 26 extra discoveries are a net change, not real responders | **Yes, confirmed exactly** | Reproduced from `expression.csv`: 105 and 131 at FDR 5%, with 98 in both, 7 only in the t-test and 33 only in the model. The case study claimed the 26 were real responders and claimed knowledge of which genes truly respond; there is no truth table in the repository and none is derivable. The passage now gives the membership comparison as a runnable chunk with a predict prompt, argues the model from the design rather than the counts, and says that about 5% of each list is expected to be wrong with no way to tell which. |
| The marker tests are circular | Yes | The clusters come from the same expression values and the comparison is chosen by taking each marker's best cluster. Task 5 now makes the descriptive evidence primary, states that the BH correction does not address the selection, and asks what the 220-cells-per-lineage design prevents. |
| FEZ has no counts, so row scaling gives `NaN` | Yes | The reference solution already dropped undetected markers silently. The assignment and the starter now tell the student to check for constant rows before scaling and to record what was dropped. |
| `read.delim()` on the GFF needs `header = FALSE` | **Yes, confirmed** | Without it: 1,569 rows and 196 genes. With it: 1,570 and 197. Only the module 10 assignment hint was wrong; the concepts guide, case study, slides, exercises, setup check and reference solution all passed it already. Fixed, with the reason spelled out. |
| Module 6 has 28 calls, module 10 has 38, nothing shared | Yes | Confirmed (28 data rows). The assignment now says in its second paragraph that the story carries over but the table does not, that no row is shared, and that the module 6 script should not be reused. |
| The five-gene minimum disagrees with the starter's "every gene" | Yes | The starter now asks for five genes, one on each strand, matching the website. |

## 8. Continuity and navigation

| Location | Response |
|---|---|
| Lesson index and orientation | Both now say modules 1 to 10 have full materials and 11 to 12 are drafts. |
| Home page | A new section distinguishes the weekly server assignment, which is assessed and handed in with `git push`, from the downloadable ZIP projects, which are offline practice. |
| Module 4 | Hub and assignment rewritten for the SNP and expression case study. |
| Modules 5 and 6 | The promises that module 8 answers their open questions are now kept: two named tasks in the module 8 local practice return to the γH2AX seedlings and to the ddPCR plant-level table, and the module 5 and 6 pointers link to them. |
| Module 10 slides and overview | Agreed, as above. |
| Modules 8 and 12 | Module 12's reference to "the package from module 10" corrected to module 11. The promised root-cell explorer in module 12 is not built; it belongs to the module 12 rewrite. |
| Capstone page | A callout separates planning from the defense, Shiny is no longer its prerequisite (module 6 is), and the weekly milestone table from section 10 is on the page. |
| Assistance rules | Manual mode said "nothing" in the orientation while modules 3, 4, 5 and 6 let an assistant explain an error message. The narrow allowance is now the single definition in both tables, with the reason. Compare, which module 3 uses, is defined in both tables. |

## 9–10. Practice, assessment and the capstone

| Point | Response |
|---|---|
| Use the exercise bank more deliberately; one task a week revisiting an earlier concept | Not done. The two module 8 local-practice items are a start. Worth doing module by module. |
| Assessment weights | Drafted in [the assessment weights draft](../assessment-weights-draft.md), not published, as decided. It records what each component would require that does not yet exist: the week 6 checkpoint, the code-review exercise, the named list of marked assignments and a defense marking sheet. |
| Capstone milestones in the weekly plans | The table is on the capstone page. It is not yet repeated in each module's week table. |
| Capstone briefs vary in difficulty | Not addressed. |
| Pilot the difficult weeks with three to five students | Instructor task; unchanged. |

## What this response did not do

- No module 0, no intermediate results, no published weights — all by instructor decision.
- The 270-minute week shape was applied to module 10 only, where the pages contradicted each other. Modules 1 to 9 keep their current plans.
- Module 8's clustering workflow stays in module 8.
- The week 6 checkpoint, the code-review exercise and the defense marking sheet are specified but not built.
- Modules 11 and 12 are untouched.

## Checks run

`scripts/check_all.sh` (lint, metadata, exercise solutions, R examples, agent cases, assignment references), `scripts/check_all.sh full` (packaging, render, links, public files, slide overflow) and `scripts/check_all.sh browser` all pass. The crispr-editing archive was republished as 0.2.0 and the superseded 0.1.0 archive removed from `website/downloads/`.
