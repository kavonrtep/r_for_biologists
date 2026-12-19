# Response to the course review of 19 December 2026

The review was written against commit `46f5d36`, after module 11 was built and before it was published. Every number below that bears on a change was recomputed before the prose was touched; where the review's figure was reproduced exactly, that is said. The instructor decisions of 18 December still apply: required work is reduced by levels and by optional tasks, no intermediate results are supplied, assessment weights stay an unpublished draft, and there is no module 0.

## 1. The required work

### Assignments against their starters

| Module | Holds? | Response |
|---|---|---|
| 3 | Yes | The starter's `TASKS.md` now marks tasks 5 and 6 optional with the same reason as the website, says tasks 7–9 do not depend on them, and points to module 5 (not 4) for plotting. README, project page and assignment description no longer promise the `sapply()` scan. |
| 5 | Yes | Three required files are now named together, in the hand-in row, the optional callout, the success criteria and the starter: `results/hours_base.png` (task 2), `results/length_time.png` (task 3) and `results/reached_fraction.png` (task 4). The base box plot stays a required file; it is the module's base-graphics practice. The save instruction is now inside tasks 3 and 4, not inside optional task 7. The reference solution writes and the check asserts all three. |
| 8 | Yes | The descriptive evidence (mean expression, fraction of cells detected, agreement with the published annotation) moved into task 4 and the success criteria. Task 5 and `results/marker_tests.csv` are optional on the website and in the starter. |
| 10 | Yes | Task 8 asks for the EMS signature only if task 6 was done. The starter marks task 6 optional. |

Starters whose files changed were bumped to 0.1.1: `cpg-islands`, `nanopore-run`, `root-cells`, `guide-design`, `variant-annotation`, `contig-stats`. **The server repositories must be seeded from these versions.**

### Levels

| Point | Holds? | Response |
|---|---|---|
| Modules 2, 3, 8 summaries and practice disagree with the guides | Yes, and more widely | The 18 December change moved 18 concepts from Write to Read in the guides and the inventory, but not in the summaries or practice labels. The summaries and practice pages of modules 1–8 and 10 now follow their guides: 47 summary rows and 26 exercise labels moved from Write to Read. Each Core exercise that is now Read says "This is a Read concept: you may look at the Concepts guide while you do it." No exercise id, check or message changed. Rows whose code is taught in both a Write and a Read section were left alone, and so were three rows labelled Read where the guide says Write (raising them would add work). |
| Module 11 guide against the inventory | Yes | Package anatomy and Imports against Suggests are now Write in the guide, versions Read, and finding help Read. The inventory's exports row was split: exports and namespaces Read (`@export` is written under roxygen; `NAMESPACE` is generated), Imports against Suggests Write. The guide has 8 Write and 8 Read sections. |
| When may students look things up? | Yes | The orientation's Read row now says a Read concept may be looked up in R help, the Concepts guide and the summary; the assessment sentence says Write is produced unaided in the practical exam and Read is assessed with references; and practice that asks students to write a Read concept is practice, with looking things up expected. |

## 2. Connections between lectures

| Point | Holds? | Response |
|---|---|---|
| Microscopy follow-up: wrong project, `intensity` column, no reference levels | **Yes, reproduced exactly** | *atm* zeocin − mock = +10.98 a.u., 95% CI −17.74 to 39.70 over 16 seedling means; −1.54 to 23.50 over 400 nuclei. The practice item now loads the raw table from the module 5 case study, asks for the 16 seedling means of `gh2ax_au`, sets `atm` and `mock` as reference levels so that one coefficient is the asked contrast, and asks which interval is wrong and why. Module 5's pointers say "experiment" and "case study", not "project". |
| ddPCR follow-up: "the two accessions", 12 summaries | **Yes, reproduced exactly** | C24 − Col-0 at day 14 = +370.3 copies, 95% CI 225.0 to 515.6, with an additive plate term (225.5 to 515.1 without; plate F = 1.03, p = 0.37). The item now has students rerun to the plant-mean step, keep or rejoin `plate`, set reference levels, name the pair and direction, and tabulate accession against plate. |
| Module 9 carries 77.4% from the old policy | **Yes** | The module 7 reference gives g3 77.7354%, g1 59.7%, g2 37.9%. Fixed in the module 9 opening, the bundled `guides_tested.csv`, `data-raw/module-09/make_sequences.R` and the module 9 review. `scripts/check_agent_cases.R` now fails if the module 9 table or page differs from the module 7 reference to one decimal place. |
| Module 7 still entertains the speculative repair | Yes | The success criterion makes the documented exclusion the primary result (77.7%) and allows the repair only as a labelled sensitivity comparison. |
| Module 8: "some of the seven will be false positives" | Yes | Rewritten: FDR is a property of the procedure over repeated analyses, not the realised fraction in this list; the status of the seven is unknown; a Predict prompt asks what independent evidence would settle it. |

## 3. Module 11

| Point | Holds? | Response |
|---|---|---|
| `R CMD check` on `asmqc` gives a warning, not nothing | **Yes, reproduced** | One warning: `assembly_summary`, `compare_assemblies`, `fasta_lengths` undocumented. The case study now says so, says that after `roxygenise()` the check is clean with the calculation unchanged, and makes the distinction between a documentation warning and a scientific error the point. The slides carry the same contrast. |
| `asmqc` claims tie tests it does not have | Yes | The sentence claiming ties was removed. |
| "Worst" overclaims; equal lengths do not prove identity | Yes | The title is now "the package ranks the scaffolds first". The case study compares the contig **sequences** (identical, checked for both the case study and the assignment data), says the two assemblies tie on contig N50, and says contiguity does not measure misassemblies, accuracy or completeness. The assignment verdict asks for the highest contig N50, the tie, what scaffolding added and what evidence is missing. |
| Reference tests miss the `min_gap` boundary | **Yes, reproduced** | Default 10 → 11 left all 23 expectations passing. A threshold test (runs of 9 and exactly 10, and `min_gap = 5`) now fails three expectations under that change; 27 pass on the reference. The assignment and starter ask for the same test, and the success criteria name it. |
| Nested `create_package()` prompts | **Yes, and worse** | Reproduced the prompt. Further: with `open = FALSE`, usethis keeps the outer repository as the active project, so `use_mit_license()` and `use_testthat()` write into the repository root without an error. The assignment, starter and a new slide give `open = FALSE`, the yes answer, `setwd("contigstats")`, `usethis::proj_set(".")` and a `DESCRIPTION` check; verified in a temporary Git repository. |
| Installation into the default library on a student account | Not testable here | The assignment now says to accept R's offer of a personal library. **Needs a rehearsal on a real student account** (see below). |
| `assemblyQC` is a hidden prerequisite of module 12 | Yes | Module 12 now opens with "Before you start: install `assemblyQC`": download, `install.packages(..., repos = NULL)`, and a one-line fresh-session check with its expected output. The instruction to find a column added in module 11 is gone. The single-cell rewrite is still to come. |
| Nine tasks, not eight | Yes | The module review now says nine. |
| Slides and overview describe different classes | Yes | Both now say: setup and questions 10, key ideas 25, start the package (assignment tasks 2–3, up to the first failing test) 20, case study 25, discussion and scientific verdict 10. The Core exercises move after class (about 30 min); the assignment continues from task 4. |
| Name a minimum submission at the time limit | Yes | The Stop point names it: a tested, documented, checked and installed package with `contig_lengths()`, `record_lengths()` and `assembly_summary()`, and the verdict, with the comparison done in a short script instead of task 6. Task 6 describes the shortcut. |
| Agent-specific evidence | Yes | Module 7 no longer requires a rejected change: a step that passed review is acceptable if the student says what convinced them, and the route without an agent records scope, test, result and decision. Module 11's "agent log" became the same four-part log for either route. |
| Exercises that forbid all assistance against the Manual rule | Yes | Ten practice pages said "manual mode: no assistant", contradicting the Manual definition. They now repeat the definition. Module 7's practice, which deliberately allows nothing, says it is stricter than manual mode and why. |

## 4. Timing and assessment

| Point | Response |
|---|---|
| Week 6 checkpoint against a full class | Recorded in the [assessment draft](../assessment-weights-draft.md): the checkpoint replaces a named part of week 6 or needs its own slot. **Instructor decision.** |
| Weeks 1–2: which examples are essential | Not done. Marking the essential examples in two 50-example guides is a teaching decision worth making with the pilot's evidence. |
| Weeks 1–9: last case-study step to finish in class | Not done for modules 1–9; module 10 and now 11 have the agreed shape. Rolling it out is the same open item as on 18 December. |
| Capstone milestones in week 11 and 12 schedules | Not done. Who reviews a failed peer reproduction, and when a student may retry, are **instructor decisions**. |
| Pilot | Instructor task. The review's protocol (three to five beginners, weeks 1, 3, 8, 10 and 11; time by activity; which module 11 task is reached at 105 minutes) is the one to use. |

## For the instructor

1. Seed the server repositories from the 0.1.1 starters listed above.
2. On a real student account: run module 11 tasks 2 and 8 — the nested-project prompt, `devtools::install()` and whether R offers a personal library, and the fresh-session `Rscript` call from the home folder — and module 12's `assemblyQC` installation.
3. Decide the week 6 checkpoint slot and the capstone reproduction slots.
4. Still open from earlier: the module 1–3 levels, the module 10 and 11 review questions.

## Checks run

Listed in the commit messages; quick, full and browser checks were run before publishing.
