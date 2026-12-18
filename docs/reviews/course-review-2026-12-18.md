# R for Biologists — Course review

*18 December 2026, reviewed revision `0b7abb7`*

**Keep the twelve-module sequence and reduce the compulsory workload.** The course teaches beginning programmers to question an analysis even when the code runs successfully. Its strongest examples show how a missing observation, a duplicated identifier or a mistaken experimental unit changes the biological conclusion.

The main risk is that students spend the time reserved for reasoning on implementation and troubleshooting. This is most likely in weeks 8–10, just as their capstones need sustained attention. Modules 11 and 12 still need full teaching plans.

## Overall assessment

| Area | Score | Main observation |
| --- | ---: | --- |
| Curriculum design | 9/10 | Clear progression from basic R to research software. |
| Biological relevance | 9/10 | Well suited to molecular biology and genomics students. |
| Concept explanations | 9/10 | The guides support independent study and revision. |
| Practical exercises | 9/10 | Students predict, debug and verify the answers. |
| Data quality | 8/10 | Realistic problems and reproducible reference results. |
| Scientific reasoning | 8/10 | Strong on replication. Some statistical claims need revision. |
| Lecture continuity | 7/10 | Several promises refer to earlier versions of lessons. |
| Timing and workload | 5/10 | The required work can exceed the weekly time limit. |
| Assessment design | 6/10 | Students need clearer criteria for a passing submission. |
| Teaching readiness | 7/10 | Ten substantial modules and two shorter drafts. |

**Overall judgement** is 8/10 for educational design and 7/10 for current classroom readiness. These scores reflect a reviewer’s judgement. Student outcomes have yet to be measured.

## Scope of the review

I reviewed the twelve lessons, slides, exercises, assignments, starter projects, assessment materials and [course specification][]. I recalculated selected results from the supplied data in R and Python. Links point to the source files at the reviewed revision.

I did not run a timed learner pilot, test the classroom server, render the course website or run its complete build and browser test suite. Timing estimates below are provisional.

## 1. Timing and independent study

The [student orientation][] allows 40 hours of independent study, 20 for the capstone and twelve 90-minute classes plus a defense. That is about 78–80 hours overall.

| Module | Prep (min) | Class (min) | Work after class (min) | Difficulty |
| --- | ---: | ---: | ---: | --- |
| 1. R fundamentals | 75–90 | 90 | 90–120 | Moderate |
| 2. Structures and import | 60–90 | 90 | 120–150 | Moderate |
| 3. Functions and testing | 75–105 | 90 | 150–210 | High |
| 4. Data wrangling | 75–105 | 90 | 150–210 | High |
| 5. Graphics | 60–90 | 90 | 150–210 | High |
| 6. Reproducible projects | 75–105 | 90 | 150–210 | High |
| 7. Coding agents | 60–90 | 90 | 120–180 | Moderate to high |
| 8. Statistics and PCA | 120–180 | 90 | 180–300 | Very high |
| 9. Biological sequences | 75–105 | 90 | 150–240 | High |
| 10. Genomic ranges | 90–120 | 90 | 210–300 | Very high |
| 11. R packages | 45–60 | 90 | 90–150 | Draft |
| 12. Shiny | 45–60 | 90 | 90–150 | Draft |

**Estimated independent study totals 42–61 hours**, excluding the capstone. Week 8 alone could take five to eight hours. Weeks 11–12 assume full classes based on the drafts.

### Where the published schedule falls short

Case studies in weeks 1–7 allow 30 minutes on the page and 25 minutes in class. Weeks 8 and 9 allow only 20 minutes in class. Most assignments in weeks 3–10 already claim the entire two-hour homework period, leaving no room for the remaining 15 minutes of core practice.

Keep the two-hour stop rule. Specify which result, test and interpretation earn full core credit.

### A workable 270-minute week

**Before class, 60 minutes.** Assign selected readings and 5–10 essential examples for 45 minutes, followed by three self-check questions for 15 minutes.

**In class, 90 minutes.** Use 10 minutes for questions, 25 for interactive teaching, 20 for individual practice, 25 for a guided case study and 10 for interpretation.

**After class, 120 minutes.** Allow 15 minutes for remaining exercises, 90 for the assignment and 15 for a clean rerun, verification and submission.

## 2. Foundations and the first programming project

### Module 0 — Getting ready

Separate initial setup from the first programming class. Students need Positron, server access, SSH credentials, Git, browser R and access to the course AI service at different times. The [setup guide][] already covers most of the technical work.

Before week 1, ask students to connect to the server, open R and run one command. Offer a short troubleshooting session. Start any registration requiring approval early, and defer GitHub-specific tasks until students need them.

### Module 1 — R, objects and vectors

The [growth assignment][] gives indexing and logical conditions a biological purpose. Students learn to distinguish the first observed reading above a threshold from the unknown instant when the culture crossed it. Keep the saved figure and short interpretation.

The guide contains 59 runnable browser examples. A beginner who experiments with all of them has little time to read. Mark a short route through object creation, indexing, missing values, plotting and interpretation. Keep the remaining examples for revision.

The [starter instructions][] point students to `scripts/explore.R` while the website requires `scripts/curves.R`. Explain whether one is a starting point for the other, and identify the exact file to submit.

### Module 2 — Data structures, files and import

The reporter assay and [T-DNA genotyping assignment][] give students good reasons to preserve leading zeroes, investigate repeated records and distinguish missing scores from zero counts. These skills prepare students for joins and statistical analysis.

Require students to import, inspect, preserve identifiers, resolve documented errors and produce a checked summary. Keep detailed list operations, RDS and less common file settings as reference material. Revisit the cleaned genotype counts in module 8 when discussing segregation ratios.

### Module 3 — Control flow, functions, iteration and testing

The salt-response case study introduces reusable functions. The [CpG assignment][] then asks students to read a sequence, write and test two functions, scan 9,801 windows, compare implementations, identify regions and explain their boundaries. This is the first major increase in programming difficulty.

Make one correct, tested loop and its biological interpretation compulsory. Give students the alternative `sapply()` and cumulative-sum implementations to compare, or offer those as challenges. Keep this vertebrate example for variety and as preparation for sequence analysis.

## 3. From data wrangling to reproducible research

### Module 4 — Tidy data and the tidyverse

Teaching tidy data before graphics works well. The [cold-expression assignment][] shows why conclusions about a gene depend on sample quality, table layout, filtering and annotation. Checking row counts after reshaping and joining is particularly effective.

Students must perform two pivots, parse names, join samples, exclude a degraded sample, filter detections, calculate fold changes, handle ambiguous annotations and draw a plot. For a beginner, recalling syntax may take most of the time.

Supply the initial import and inspection code. Require students to write the transformations and explain the consequences of sample exclusion. Open module 5 with a scatter plot of their results. The transition gives students a reason to keep the cleaned table.

### Module 5 — Scientific graphics

This is one of the strongest modules. The microscopy example distinguishes individual nuclei from independent seedlings. The [nanopore assignment][] asks what a figure hides when some libraries never reach the target.

Require two figures. One should show the relationship between read length and sequencing performance. The second should show the cumulative fraction reaching the target, retaining libraries that were sequenced but did not reach it.

Only 10 of 23 sequenced quick-preparation libraries reached the target. Students can calculate the median time among those ten, but the run ended before half of the 23 had reached it. Ask students to explain the difference. This introduces censoring through an actual plotting decision.

Make the pore plot, shared styling and combined publication figure optional from the outset. The current allowance to skip patchwork at the stop point addresses only part of the workload.

### Module 6 — Reproducible projects, Git and reports

The [fresh-clone case study][] arrives at the right moment. Students have enough experience with scripts and figures to understand why another person might struggle to reproduce them.

Use one criterion for success. A colleague can clone the project and rebuild its figure and report from the README. Teach the shell, Git, paths and Quarto commands needed to achieve that result. Keep advanced recovery operations and environment management as reference material.

The [ddPCR assignment][] introduces another important distinction between wells and plants. Reuse its plant-level table in module 8 to discuss accession, age and plate. Reserve time in week 6 for students to write their capstone question.

## 4. Coding agents and statistical judgement

### Module 7 — Working with coding agents

The [agent assignment][] is a distinctive strength. Students write a specification, calculate expected results, design tests, review changes and account for scientific decisions. A misleading instruction in the sample metadata gives them a concrete reason to treat data as evidence and inspect what the agent does.

Work through one complete interaction in class. Start with a clear request, inspect a plausible mistake, expose it with an independent test and check the correction. Finish by asking a student to explain the scientific conclusion without assistance.

The project also asks for planning files, agent rules, tests, multiple commits, notes, summaries and a report. Assess the quality of verification. Allow a student to justify accepting a correct suggestion instead of requiring a rejection to satisfy a quota.

Keep the supplied draft implementation for anyone without agent access. Provide comparable alternatives for modules 8–10 and specify which records count as evidence for students working independently.

### Module 8 — Statistics and exploratory multivariate analysis

**This module needs the largest reduction in scope.** It spans replication, uncertainty, hypothesis tests, linear models, diagnostics, correlation, multiple testing, normalisation, distances, clustering and PCA. Students then complete a substantial analysis of real single-cell data.

Organise the class around three questions. What is the independent biological replicate? How large is the effect and how uncertain is it? Could technical variation explain the strongest pattern in an expression matrix? The [heat-response case study][] connects these questions well.

| Required in the core class | Guided examples or later study |
| --- | --- |
| Experimental units, descriptive statistics, effects and intervals | Detailed simulation, rank tests and contingency tables |
| Paired and unpaired comparisons, reading a simple model | Interactions and detailed model diagnostics |
| Multiple testing and interpreting PCA | K-means, MDS and marker hypothesis tests |

Keep the [root atlas assignment][]. Supply intermediate results so everyone can verify cell identities, explain the normalisation denominator, interpret a PCA and compare clusters with lineage labels. Move the complete clustering workflow into the planned E10 extension. If another teaching session becomes available, use it for statistics first.

## 5. Bioinformatics and research software

### Module 9 — Bioconductor and biological sequences

The [transcription-start-site case study][] connects sequence manipulation to biological interpretation. Revisiting the experiment from module 7 also lets students approach a familiar scientific system from a different angle.

Students face a new package ecosystem and unfamiliar conventions. Focus on inspecting files, checking coordinates and strands, and interpreting results. Provide intermediate data so a coding error need not prevent interpretation.

### Module 10 — Genomic ranges and annotation

The [peak annotation case study][] shows how two plausible implementations can reverse a conclusion about where most peaks occur. It is an excellent follow-up to the sequence lecture.

The assignment combines annotation import, range operations, exon structure, coding consequences, tests and a reproducible report. This is a substantial bioinformatics project in the middle of capstone development.

Supply a validated intermediate annotation table. Require students to inspect inputs, check conventions, independently verify selected results and write a short interpretation. Offer the complete implementation as an advanced project. The import hint also needs a correction, described in section 7.

### Module 11 — R packages

The [package workshop][] uses N50 and L50 well. A small input gives a hand-calculated answer, and the exact-half boundary makes a useful test. The existing 30-minute draft needs a full weekly plan.

Build the class around one development cycle. Trace a function, specify an improvement, write a failing test, implement the change, update documentation, check and install the package, then use it in a fresh session. Students should see how a tested function becomes reusable scientific software.

### Module 12 — Shiny

The [current Shiny lesson][] follows the package workshop closely. The [curriculum decision][] and module 8 promise a single-cell explorer. Use the small assembly app to demonstrate reactive inputs and outputs, then let students explore precomputed root-cell results in the main application.

With precomputed results, students can focus on the interface as they select a gene, inspect a cluster map and download a summary.

## 6. Independent checks of the course data

The supplied datasets are carefully constructed. I recalculated the following results from the reviewed files. These checks cover selected calculations and consistency between lessons. They do not establish that a novice can complete each workflow within the stated time.

| Dataset | Result from the supplied data |
| --- | --- |
| [Growth curves][] | Both cultures first exceeded 0.20 at the 60-minute observation. The preceding measurement was at 30 minutes. |
| [Genotyping][] | After resolving the repeated record, the three alleles had 0, 0 and 26 observed homozygotes. The unscored family remains missing. |
| [CpG contig][] | 9,801 windows. The two reported regions span bases 2,003–2,973 and 6,297–7,612. |
| [Cold expression][] | 390 non-control probes. After sample and detection filtering, 338 remained. At 24 hours, 33 were up and 9 down. |
| [Nanopore run][] | 80 libraries reached the target, 13 did not and 3 failed. All 13 incomplete libraries used quick preparation. |
| [Plastid ddPCR][] | 141 usable wells, 36 plants and 12 group summaries. The 14-day Col-0 mean was about 1,090. |
| [Module 7 counts][] | Under the intended data corrections, the control and three group means reproduce the percentages used in the later lesson. |
| [Heat response][] | 105 discoveries in the simple comparison and 131 with batch adjustment. The difference in membership matters. |
| [Root atlas][] | 1,583 genes × 1,980 cells. A 5% mitochondrial cutoff retained 1,871 cells. PC1 and PC2 explained 15.53% and 9.49% of the variance. |
| [GC profiles][] | Across 38 genes per species, the peaks were approximately 0.43 and 0.66. Both agree with the reported profiles. |
| [Genomic ranges][] | 135 of 200 peaks overlapped a strand-aware promoter, compared with 81 under the alternative rule. The latter missed 59 and added 5. |
| [Variant annotation][] | The reference bases of all 38 calls matched the supplied assembly. |

### Distinguish documented corrections from plausible guesses

The module 7 count anomalies are good teaching material. The [data dictionary][] alone does not establish every intended correction. Give students a simulated laboratory record or export note that distinguishes a format change from a transcription error. Accept documented exclusion or an unresolved finding when the available evidence cannot justify a repair.

## 7. Scientific and instructional corrections

### Compare gene lists before interpreting the difference

The module 8 case study describes the 26 extra discoveries after batch adjustment as real responders. I compared the two sets of genes at the stated threshold.

| Membership at the 5% adjusted threshold | Genes |
| --- | ---: |
| Significant in both analyses | 98 |
| Significant only in the simple comparison | 7 |
| Significant only in the batch-adjusted model | 33 |
| Significant in neither analysis | 1,862 |

**The increase of 26 is a net change.** The adjusted model gains 33 genes and loses seven. The counts alone cannot identify true positives. Ask students to use `intersect()` and `setdiff()` and compare both lists with the simulated truth. This reinforces the course’s emphasis on checking the meaning of a result.

### Treat the marker tests as exploratory

Module 8 selects the cluster with the highest mean for each marker and tests it against the rest using the same data. The expression measurements also contributed to defining the clusters. Selecting comparisons this way can produce very small p-values. Adjusting across markers does not address the selection step.

Use descriptive marker patterns, effect sizes and comparison with existing annotations for the core analysis. Keep the tests as an example of how selection affects interpretation. All cells come from one pooled biological sample. Taking 220 cells per lineage also means that the subset cannot estimate natural lineage frequencies.

### Check the heatmap before scaling

FEZ has no detected counts in the 1,871 retained cells. Its cluster means have zero variance, so row standardisation produces undefined values. The [reference solution][] already excludes undetected markers. Ask students to check for constant rows before scaling and explain what they excluded.

### Correct the annotation import and clarify data continuity

The [module 10 assignment][] suggests `read.delim(..., comment.char = "#")`. With the default header setting, R treats the first gene as column names. I obtained 196 genes. Adding **`header = FALSE`** preserved all 197, as in the case study.

The [module 6 table][] has 28 calls and module 10 has 38. No complete sample, chromosome, position and allele record is shared. Explain at the outset that the second dataset is a new simulation following the same story. Also align the website’s five-gene minimum with the [starter’s request][] to check every gene.

## 8. Continuity, navigation and teaching materials

Keep the order of the lectures. Vectors become tables, repeated calculations become functions, tidy data become figures, and figures become reproducible reports. Git and independent tests prepare students to supervise agents. The last four lectures take them from specialised data objects to reusable software and interactive applications.

### Reuse familiar experiments across lectures

The variety of experiments is a strength. It also makes students learn new terminology, variables, units and sources of error almost twice a week. Reuse familiar datasets in lectures and use fresh examples in homework to check whether the skill transfers.

| Scientific theme | Modules | Suggested progression |
| --- | --- | --- |
| Growth | 1, 3, 5, 6 | Index a threshold, write a function, plot and report. |
| Gene expression | 3, 4, 5, 8 | Filter, reshape, visualise and compare groups. |
| Replication | 2, 5, 6, 8 | Identify the unit, aggregate and fit a model. |
| Genomics | 6, 7, 9, 10 | Inspect data, verify results and interpret annotations. |
| Single-cell atlas | 8, 12, E10 | Explore, build an interface and revisit the full analysis. |
| Research software | 3, 6, 7, 11, 12 | Test functions, run scripts, review changes, package and display results. |

### Resolve inconsistent guidance before teaching

| Location | What students should see |
| --- | --- |
| [Lesson index][] and orientation | The index alternates between nine and ten expanded modules. State that modules 1–10 have full materials and 11–12 are drafts. |
| [Home page][] | Explain weekly server assignments as well as the two longer downloadable projects. Distinguish hand-in from offline practice. |
| Module 4 | The assignment still mentions a field sheet. Refer to the current SNP and expression case study. |
| [Module 5][] and [module 6][] | Both promise follow-up analyses in module 8. Revisit the microscopy and plant-visit examples or revise the promises. |
| [Module 10 slides][] and [overview][] | Agree on the case-study duration and whether individual practice happens in class. The slides and weekly plan currently differ. |
| Modules 8 and 12 | Fulfil the promised root-cell explorer and correct the reference to package development in module 10. The package is in module 11. |
| [Capstone page][] | Separate planning from the defense. Shiny appears as a prerequisite even though planning begins in week 6. |

## 9. Practice, AI assistance and assessment

### Use the existing exercise bank more deliberately

The first ten modules contain **168 automatically checked exercises, including 83 core exercises**. Module 3 also provides an investigation alongside its 18 graded exercises. More exercises are a lower priority than making the required route easy to follow.

| Module | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Checked | 15 | 16 | 18 | 20 | 17 | 18 | 14 | 17 | 17 | 16 |
| Core | 8 | 8 | 8 | 8 | 9 | 8 | 7 | 9 | 9 | 9 |

Identify which exercises students will do in class. Include one short task each week that revisits an earlier concept. Ask students to write some solutions from a blank editor and to explain the biological meaning of the output. End with a clear readiness check for the next topic.

### Make assistance rules consistent

The [assistance guide][] defines Manual, Tutor, Collaborator and Agent. Module 3 adds Compare. Modules 3–6 allow explanations from an assistant in some Manual tasks, while the orientation excludes assistant use in Manual mode. Resolve this before assessing work.

| Modules | Primary mode | Students should be able to |
| --- | --- | --- |
| 1–2 | Manual and tutor | Write elementary R independently. |
| 3–4 | Manual, then compare | Write functions and transformations, then check an alternative implementation. |
| 5–6 | Limited collaboration | Produce and reproduce a scientific analysis. |
| 7 | Supervised agent use | Specify, test and review a change. |
| 8–10 | Mixed | Verify results and scientific interpretations. |
| 11–12 | Collaborator and agent | Develop and review reusable software. |
| Capstone | Student-directed | Defend the decisions and modify the work live. |

### Suggested assessment weights

Use a week 6 independent checkpoint covering import, inspection, filtering, missing values, a function, a plot, a meaningful test and a clean run. This gives students feedback before agent-assisted work becomes more demanding.

For the [assessment plan][], consider **25%** independent R programming, **20%** scientific code review and debugging, **20%** selected assignments, **25%** capstone project and **10%** individual defense. Require a minimum standard in both independent programming and the defense. These are proposals for instructor approval.

## 10. Capstone and priorities for the next semester

The [capstone briefs][] vary in difficulty. A growth-threshold question can be addressed with early skills. An ordination or genomic interval project needs later material. Treat each brief as a starting point and agree on a comparable level of scientific and technical challenge.

For the 20-hour project, require a question, data provenance, units and assumptions, a reusable function with independent tests, reproducible commands, a figure and an interpreted Quarto report. Students should disclose assistance and modify one assumption live.

### Put milestones in the weekly plans

| Week | Evidence of progress |
| ---: | --- |
| 6 | Choose a question and dataset. Write an initial specification. |
| 7 | Provide an independent test and implementation plan. |
| 8 | Agree on scope and scientific approach with the instructor. |
| 9 | Demonstrate working import and one verified result. |
| 10 | Complete the main analysis. |
| 11 | Have a peer reproduce the result from a fresh copy. |
| 12 | Finish the report and rehearse the defense. |
| 13 | Present, explain and modify the analysis. |

A 90-minute session with twelve students allows 7½ minutes each before transitions. For larger groups, arrange additional defense time or parallel assessment.

### Priorities before teaching

**First, protect the core outcomes.** Reduce compulsory work in weeks 3–6 and 8–10. Correct the statistical and import issues, align starter files and schedules, finish modules 11 and 12, and publish assessment criteria.

**Then pilot the difficult weeks.** Recruit three to five students with different backgrounds to try modules 1, 3, 4, 8 and 10. Include Windows users and slower connections. Record reading, examples, practice, biological interpretation, coding, debugging, setup and submission time separately.

Check whether most students can complete the required work within three hours outside class and explain their result independently. If more teaching time becomes available after statistics, add a supervised programming workshop after module 3.

**Later improvements** include another real dataset early in the course, an instructor guide, cumulative revision and a wider bank of independent assessment questions. Develop the RNA-seq, single-cell and genomic visualisation extensions after validating the core workload.

The course’s strongest habit is asking what a result means even when the code runs. Preserve that habit by giving students time to predict, verify and explain each week’s central result.

[course specification]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/PRD_R_for_Biologists.md
[student orientation]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/website/start-here.qmd
[setup guide]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/website/setup/index.qmd
[growth assignment]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/website/lessons/01-r-fundamentals/assignment.qmd
[starter instructions]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/starters/bacterial-growth/TASKS.md
[T-DNA genotyping assignment]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/website/lessons/02-data-structures/assignment.qmd
[CpG assignment]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/website/lessons/03-functions-testing/assignment.qmd
[cold-expression assignment]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/website/lessons/04-data-wrangling/assignment.qmd
[nanopore assignment]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/website/lessons/05-visualization/assignment.qmd
[fresh-clone case study]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/website/lessons/06-reproducible-projects/case-study.qmd
[ddPCR assignment]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/website/lessons/06-reproducible-projects/assignment.qmd
[agent assignment]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/website/lessons/07-agentic-development/assignment.qmd
[heat-response case study]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/website/lessons/08-statistics-reporting/case-study.qmd
[root atlas assignment]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/website/lessons/08-statistics-reporting/assignment.qmd
[transcription-start-site case study]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/website/lessons/09-sequence-analysis/case-study.qmd
[peak annotation case study]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/website/lessons/10-genomic-ranges/case-study.qmd
[package workshop]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/website/lessons/11-r-packages.qmd
[current Shiny lesson]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/website/lessons/12-shiny.qmd
[curriculum decision]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/docs/decisions/0006-genomics-focus-modules-8-12.md
[Growth curves]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/starters/bacterial-growth/data/growth.tsv
[Genotyping]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/starters/tdna-genotyping/data/raw/pcr_scores.csv
[CpG contig]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/starters/cpg-islands/data/raw/contig_7.fa
[Cold expression]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/starters/cold-expression/data/raw/cold_array.csv
[Nanopore run]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/starters/nanopore-run/data/raw/barcodes.csv
[Plastid ddPCR]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/starters/plastid-ddpcr/wells.csv
[Module 7 counts]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/starters/crispr-editing/data/raw/amplicon_counts.csv
[Heat response]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/website/lessons/08-statistics-reporting/data/expression.csv
[Root atlas]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/data-raw/root-atlas/README.md
[GC profiles]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/website/lessons/09-sequence-analysis/data/species1_tss.csv
[Genomic ranges]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/website/lessons/10-genomic-ranges/data/peaks.bed
[Variant annotation]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/starters/variant-annotation/data/raw/calls.tsv
[data dictionary]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/starters/crispr-editing/data/README.md
[reference solution]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/tests/fixtures/assignments/root_cells.R
[module 10 assignment]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/website/lessons/10-genomic-ranges/assignment.qmd#L46
[module 6 table]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/starters/variant-report/data/raw/calls.tsv
[starter’s request]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/starters/variant-annotation/TASKS.md
[Lesson index]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/website/lessons/index.qmd
[Home page]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/website/index.qmd
[Module 5]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/website/lessons/05-visualization.qmd
[module 6]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/website/lessons/06-reproducible-projects.qmd
[Module 10 slides]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/website/lessons/10-genomic-ranges/slides.qmd#L50
[overview]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/website/lessons/10-genomic-ranges.qmd#L66
[Capstone page]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/website/capstone/index.qmd
[assistance guide]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/website/reference/review-assistance.qmd
[assessment plan]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/website/assessment/index.qmd
[capstone briefs]: https://github.com/kavonrtep/r_for_biologists/blob/0b7abb749c9af79415a584642bc15513cf666a2a/website/projects/capstones.qmd
