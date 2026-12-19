# R for Biologists — Follow-up course review

19 December 2026  
Reviewed revision [46f5d36](https://github.com/kavonrtep/r_for_biologists/commit/46f5d36d49841f62ad14ca75b75f1023d223a924), compared with [the 18 December review](course-review-2026-12-18.md) of `0b7abb7`.

## Recommendation

**Keep the teaching sequence and pilot the revised assignments. Resolve the handoff from R packages to Shiny before asking a class to complete the whole course.** A student who finishes every required task in module 11 installs `contigstats`. Module 12 calls `assemblyQC`, which that student may never have installed.

The strongest improvement is in scientific reasoning. Students now have documentary evidence for one repair in module 7, compare the actual membership of two gene lists in module 8, and see an apparently well-tested package answer the wrong scientific question in module 11. These examples belong together. Each gives students a reason to challenge an output that looks plausible.

The biggest remaining risk is inconsistent guidance about what students must do. Several reductions in workload disappear when a student follows the starter instructions or revises from the summary. I would resolve those differences before assigning grades or using the new materials to estimate workload.

I followed the [instructor decisions recorded on 18 December](course-review-2026-12-18-response.md). The recommendations below keep the present course entry point, leave students responsible for producing their own intermediate results, retain clustering in module 8 and treat assessment weights as an unpublished draft.

## What changed since the first review

| Area | Finding at this revision |
|---|---|
| Structure | [Modules 1–11](../../website/lessons/index.qmd) now have full teaching materials. Shiny is the remaining single-page draft. The orientation distinguishes weekly submissions from downloadable practice. |
| Practice | 184 automatically checked exercises across 12 pages. The eleven main practice pages mark 92 as Core. Module 11 adds 16 checked exercises, nine Core. |
| Preparation | Counting lines beginning with a Write label in the first ten Concepts guides gives 97 before the revision and 76 now. This measures labels, not minutes saved or distinct inventory concepts. |
| Assignments | Seven numbered tasks became optional on the website across modules 3, 5, 8 and 10. The review response says eight but enumerates seven. Module 4 now gives the import code. |
| Data interpretation | The revised gene-list comparison, marker scaling instructions, GFF import and distinction between the two simulated variant tables address the principal factual issues from the first review. |
| Progression | The capstone now has weekly milestones. Module 8 returns to the microscopy and ddPCR experiments, although both return visits need clearer instructions. |
| Assessment | The internal draft identifies what still needs to be built. There is no evidence yet from timed student work that the required path fits the available hours. |

## 1. Make the required work unambiguous

### Follow the assignment from the server repository

A student who reads the website and a student who opens only the assigned repository can reasonably produce different submissions.

| Module | What conflicts | Recommended correction |
|---|---|---|
| 3 | The [assignment](../../website/lessons/03-functions-testing/assignment.qmd) makes tasks 5–6 optional. The [starter](../../starters/cpg-islands/TASKS.md) still directs students through all three implementations and points to module 4 for plotting. | Mark the alternatives optional in the starter and point to graphics in module 5. Retain one tested loop as the required result. |
| 5 | The [assignment](../../website/lessons/05-visualization/assignment.qmd) says two figures are required, but the hand-in list also requires `hours_base.png`. Instructions for saving separate panels sit inside optional task 7. The [starter](../../starters/nanopore-run/TASKS.md) still assigns tasks 5–6 and makes task 7 conditional on time. | List the exact required files together. Decide whether the base plot is a practice plot or a third file. Put the save instructions before the optional work. |
| 8 | [Task 5](../../website/lessons/08-statistics-reporting/assignment.qmd) makes marker testing optional. The [starter](../../starters/root-cells/TASKS.md) still asks everyone for the test table. The website also places a request for descriptive report evidence inside that optional task. | Put the descriptive evidence in task 4 or the report checklist. Mark the formal test and its CSV optional in both places. |
| 10 | [Task 6](../../website/lessons/10-genomic-ranges/assignment.qmd) is optional, yet task 8 explicitly asks for its result. The [starter](../../starters/variant-annotation/TASKS.md) still presents task 6 as standard work. | Make the report item conditional and mirror that decision in the starter. |

**Acceptance check:** read each assignment with the optional sections hidden. A student should still know how to produce every required file, run every required check and earn full core credit. Apply the same check to the extracted ZIP.

### Match the exam promise to the teaching labels

The [orientation](../../website/start-here.qmd) tells students to use Write and Read to prepare for different kinds of assessment. The [concept inventory](../concept-inventory.md) and the materials students actually revise from disagree in specific places.

- **Module 2.** Matrices are Read in the inventory. The [summary](../../website/lessons/02-data-structures/summary.qmd#L19) marks construction and indexing Write, [core practice](../../website/exercises/data-checks.qmd#L120) says Write, and the assignment requires a named matrix.
- **Module 3.** The [guide](../../website/lessons/03-functions-testing/concepts.qmd#L427) explicitly limits the apply family to recognition and prediction. The [summary](../../website/lessons/03-functions-testing/summary.qmd#L51) and [core exercise](../../website/exercises/function-checks.qmd#L458) still require writing `sapply()`.
- **Module 8.** Rank and count tests moved to Read, while the [summary](../../website/lessons/08-statistics-reporting/summary.qmd#L30) still labels the segregation test Write.
- **Module 11.** The inventory expects package anatomy and dependency declarations at Write and versioning at Read. The [guide](../../website/lessons/11-r-packages/concepts.qmd) marks anatomy and Imports versus Suggests Read, and versions Aware.

Students can practise a Read skill using references. Make clear when they may look it up and when they must produce it unaided. Use one agreed level for each assessed action across the guide, summary, practice and marking sheet.

## 2. Repair the new connections between lectures

### Modules 5 and 6 into module 8

The two new [local practice questions](../../website/exercises/statistics-checks.qmd#L597) are worth keeping. Both let students revisit an earlier experiment with a new statistical question. I tried them against the actual data.

**Microscopy.** Students are told to open their microscopy project. The [module 5 microscopy analysis](../../website/lessons/05-visualization/case-study.qmd) runs in the browser, and their saved assignment concerns nanopore sequencing. The suggested model uses `intensity`, but [the file](../../website/lessons/05-visualization/data/nuclei.csv) and the seedling means use `gh2ax_au`. Link directly to the raw table, ask students to recreate the seedling means, and specify the reference levels and the requested contrast.

For the zeocin-minus-mock difference in *atm*, I obtained **+10.98 a.u.** with a 95% interval of **−17.74 to 39.70** using 16 seedling means in the interaction model. Treating all 400 nuclei as independent gives **−1.54 to 23.50**. Both intervals include zero. The teaching opportunity is that the wrong unit produces unjustified precision even when the yes/no conclusion stays the same.

**ddPCR.** The exercise asks for a difference between “the two accessions”. The [sample sheet](../../starters/plastid-ddpcr/samples.csv) has four. The [module 6 deliverable](../../website/lessons/06-reproducible-projects/assignment.qmd#L49) contains 12 group summaries. The analysis needs 36 plant-level observations and a plate identifier. Ask students to rerun their script to the plant-mean step, retain or rejoin plate by sample ID, and name the pair and direction of comparison.

For example, fitting accession by categorical age with an additive plate term gives **C24 minus Col-0 at day 14 of +370.3 copies per nuclear genome**, with a 95% interval of **225.0 to 515.6**. Each accession occurs on every plate. This is an instructor check for one explicit question, not a result students need to be given.

### Modules 7 and 9

The [facility record](../../starters/crispr-editing/data/raw/ampcount_release_notes.txt) now distinguishes a documented format change from an impossible observation whose original value cannot be recovered. The revised reference excludes the affected lane and retains the sample. This is a substantial improvement.

I reproduced **77.7355%**, or **77.7%** to one decimal place, for the group labelled g3. The [module 9 opening](../../website/lessons/09-sequence-analysis/assignment.qmd#L7), [bundled table](../../starters/guide-design/data/raw/guides_tested.csv) and [data-generation script](../../data-raw/module-09/make_sequences.R#L140) still carry **77.4%** from the earlier policy. The ranking is unchanged, but students following the revised instructions will see their own correct result contradicted. Use one documented analysis version across both lessons and check the handoff automatically.

The [module 7 success criteria](../../website/lessons/07-agentic-development/assignment.qmd#L97) still entertain the speculative repair. If retained for discussion, label it a sensitivity comparison and keep the documented exclusion as the primary result.

### Statistical interpretation in module 8

I reproduced **98 shared discoveries, 7 unique to the simple test, 33 unique to the adjusted model and 1,862 in neither list**. The [revised comparison](../../website/lessons/08-statistics-reporting/case-study.qmd) now teaches the difference between membership and a net increase of 26. Keep it.

One sentence still implies that some of the seven must be false positives. Their status is unknown. A 5% false discovery rate target concerns the expected false discovery proportion across repeated analyses under the procedure’s assumptions. It does not specify the realised fraction in either particular list. Ask what independent evidence would help resolve the disagreement.

The root-cell assignment now explains selection of the best cluster, the limitations of a single sample and the need to check constant marker rows. The reference run retained 1,871 cells and reproduced 15.5% and 9.5% variance explained by PC1 and PC2. Keep descriptive evidence central.

## 3. Module 11 is a strong addition, with three packages to distinguish

The new [package lesson](../../website/lessons/11-r-packages.qmd) now gives a scientific reason to learn package development. Students have to explain why an apparently successful test suite can coexist with a misleading comparison. The browser work, hand calculation, failing test and fresh-session installation form a coherent progression.

| Package | Student experience | What needs attention |
|---|---|---|
| `asmqc` | Read and repair the colleague’s package in the [case study](../../website/lessons/11-r-packages/case-study.qmd). | Separate the package as supplied from the version after documentation is generated. |
| `contigstats` | Build and install the [required assignment](../../website/lessons/11-r-packages/assignment.qmd). | Rehearse project creation, installation and the first test on a student account. |
| `assemblyQC` | Optional [workshop](../../website/lessons/11-r-packages.qmd#optional-extra-practice) and current [Shiny prerequisite](../../website/lessons/12-shiny.qmd#L64). | Remove the hidden prerequisite. The package and exported function names differ from those in the required assignment. |

### Independent numerical check

I recomputed the metrics from the four [starter assemblies](../../starters/contig-stats/data/README.md), joining wrapped lines within each record and applying the stated gap convention. All lengths are in bases.

| Assembly | Records | Record span | Record N50 | Contigs | Contig N50 | L50 |
|---|---:|---:|---:|---:|---:|---:|
| HiFi | 9 | 180,000 | 21,967 | 9 | 21,967 | 3 |
| Nanopore | 22 | 180,000 | 9,347 | 22 | 9,347 | 7 |
| Illumina | 101 | 180,000 | 2,272 | 101 | 2,272 | 32 |
| Scaffolded | 9 | 205,570 | 23,367 | 101 | 2,272 | 32 |

The ranking change is real and the assignment is well designed. The scaffolded file contains 25,570 gap bases. Removing those gaps leaves the same contig lengths as the short-read file. The separate classroom example also reproduces correctly. Its scaffold N50 falls from 24,722 to a contig N50 of 3,878, while the long-read result stays at 16,400.

**Refine the claim students are asked to make.** The short-read and scaffolded assemblies tie for lowest contig N50. Calling one the “worst” implies more than the calculation establishes. A larger span than an approximate genome-size estimate is a reason to investigate. The file contents explain the excess in this simulation. Equal length vectors alone cannot establish sequence identity. Ask which assembly has the highest contig N50, what information scaffolding added and what evidence is still missing for an overall quality judgement.

### Three findings from running the package workflow

1. **The colleague’s package produces a real warning.** The [case study](../../website/lessons/11-r-packages/case-study.qmd#L308) says `R CMD check` would have reported nothing. Building the supplied `asmqc` directory and checking it produced one warning for undocumented `assembly_summary`, `compare_assemblies` and `fasta_lengths`. Running `roxygen2::roxygenise()` alone, rebuilding and checking returned `Status: OK` while the original calculation remained unchanged. This makes the lesson stronger. Have students distinguish a documentation warning from a scientific error the check cannot detect. The original suite has six test blocks and twelve expectations, with no explicit tie input despite the description.
2. **The reference tests miss the stated boundary.** The [contig tests](../../tests/fixtures/assignments/contigstats/tests/testthat/test-contigs.R) distinguish a single ambiguous base from a gap of length 20. In a disposable copy I changed the default threshold from 10 to 11. All 23 package expectations still passed. Ask students to test lengths immediately below and exactly at the documented boundary, and to verify that an explicit override changes the expected behaviour. This is a useful extension of the exact-half test already taught for N50.
3. **Creating a package inside a Git repository prompts for confirmation.** I reproduced the nested-project warning from `usethis::create_package("contigstats")` in a temporary Git repository. The non-interactive run stopped for input. Students using Positron can answer the prompt. Explain that nesting is intentional here and ask them to verify that `DESCRIPTION` is in their active package directory before running package tools. The [automated check](../../scripts/check_package.R) installs into an explicit temporary library. The assignment uses the student’s default library. Verify write access and discovery from a fresh session on an actual student account.

### Module 12 and the transition to the capstone

For the present draft, put the `assemblyQC` setup and a one-line installation check at the start of module 12. Remove the instruction to find a column added in module 11, since that exercise belonged to the previous package workshop. For the planned rewrite, follow the [single-cell explorer decision](../decisions/0006-genomics-focus-modules-8-12.md). Students could reuse the results they produced in module 8 and apply module 11’s separation of tested functions from the interface.

A useful readiness test is to start module 12 with a fresh account that completed only compulsory work. The student should be able to launch the app, change an input and reconcile its downloaded data with the displayed result.

## 4. Timing and assessment

**The first review’s 42–61 hours was an estimate for a different version.** Several assignments are lighter, module 11 is now a substantial project, and the optional work is inconsistently labelled. There is no sound basis yet for claiming a particular number of hours saved. The following conflicts can be resolved before timing a cohort.

| Week | Scheduling issue | Recommendation |
|---|---|---|
| 1–2 | The first two guides still offer 59 and 49 runnable examples. Changing a level label does not specify which examples to run. | Identify the essential examples and one question students should bring to class. Keep setup in the existing orientation. |
| 1–9 | The first seven case studies allow 30 minutes on the page and 25 in class. Weeks 8–9 allocate only 20. | Mark the last step to complete in class and reserve time to interpret the result. |
| 6 | The [draft assessment](../assessment-weights-draft.md) proposes a supervised 60–90 minute checkpoint. The [week plan](../../website/lessons/06-reproducible-projects.qmd#L63) already uses all 90 minutes, and capstone planning starts here. | Identify what the checkpoint would replace or book a separate assessment slot before adopting it. Keep the weights internal. |
| 8–10 | Weeks 8 and 10 still include substantial analysis and reporting. Week 9 adds a second R environment. The updated module 10 slides and overview now agree. | Time the required route in both assisted and independent modes. Preserve the stop rule and define which evidence is assessed when students reach it. |
| 11 | The [slides](../../website/lessons/11-r-packages/slides.qmd#L74) and overview both total 90 minutes but describe different activities. The slides omit the explicit setup and independent practice blocks. | Use the 20-minute practice block for a student-created package and first failing test. Keep the 25-minute case study and protect time for the scientific verdict. |
| 11–12 | The [capstone milestones](../../website/capstone/index.qmd#L68) require peer reproduction in week 11 and rehearsal in week 12. These activities are absent from the weekly schedules. | Give each milestone a named slot or a clear out-of-class deadline. State who reviews a failed reproduction and when the student can retry. |

Module 11 merits its own timed pilot. The website requires **nine tasks** before optional task 10, while the [module review](module-11.md) counts eight. With 15 minutes reserved for remaining practice, students have 105 minutes for the package, tests, documentation, installation, two tables, verdict and submission. A late installation failure could leave a student with no time to explain the result. If the pilot runs long, keep a tested installable package compulsory and let students perform the cross-file comparison in their own analysis script before requiring a reusable comparison function.

**Assistance and grading.** The new independent routes in modules 8–11 are welcome. Several checklists still ask for agent-specific evidence. Module 7 requires a rejected or corrected change, and module 11 asks for an agent log. Accept a scope statement, independent test, result and decision for either route. Allow a student to explain why a proposed change passed review. Distinguish exercises that prohibit all assistance from the general Manual rule allowing explanations of errors.

## 5. Priorities before the next class

1. **Fix the handoffs first.** Reconcile compulsory tasks with starter files, make the two module 8 follow-ups runnable, update the module 7 result carried into module 9, and remove the hidden Shiny prerequisite.
2. **Protect fair assessment.** Align competency labels, name the minimum submission at the time limit and resolve the week 6 scheduling conflict. Keep the capstone and defense criteria comparable across project choices.
3. **Use module 11 to teach what checks miss.** Distinguish documentation from scientific correctness, add a boundary test, and rehearse the nested package workflow on the server.
4. **Pilot the revised path.** Observe three to five beginning R users in weeks 1, 3, 8, 10 and 11. Record preparation, independent coding, tool setup, debugging and explanation time separately. Track which required task students reach after 105 minutes of assignment time. Ask them to explain one result without assistance.

## Verification and limits

I reviewed the five commits since the prior report and tested an isolated copy of the current revision using the local course environments and Quarto Live extension. The quick checks passed, including all 184 exercise solutions, R examples and assignment reference checks. Starter packaging and setup checks passed. After retrying the report render with a writable temporary home, I completed the remaining full-check stages separately. The rendered site passed link, public-file and download checks across 114 pages. All slides fit in 11 decks. The reference `contigstats` package built, checked cleanly, installed and reproduced the expected table in a fresh session.

The independent calculations and package experiments above used temporary copies. I did not repeat the full interactive browser journey, verify a live classroom account, publish the site or time real students. The scheduling findings distinguish published allocations from proposed changes. The only addition to the checkout is this review.
