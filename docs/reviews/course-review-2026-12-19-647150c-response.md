# Response to the review of revision 647150c

19 December 2026. Answers [the review of the complete twelve-module course](course-review-2026-12-19-647150c.md). Each finding was checked against the sources before it was changed.

## The three changes before grading

| Finding | Confirmed? | What changed |
|---|---|---|
| Module 11: the shortcut route fails the success checklist | Yes | The hand-in list names `scripts/compare.R` for the shortcut route. The success criterion accepts either `contigstats::compare_assemblies()` or the committed script run from the home folder against the installed package, and both routes must give both tables (contigs and records) and the verdict. Task 8 points the shortcut route to the script only. |
| Module 11: an independent count of gap bases | Yes | Task 1 now asks students to keep the N-run lengths. Check 1 in task 6 takes the gap bases from those runs (the sum of runs of at least `min_gap`) and says why gap bases computed as record minus contig bases would make the check pass whatever the code does. The success criteria and `TASKS.md` say the same. Starter `contig-stats` is now 0.1.2. |
| Module 12: the screen rounds a small mean to 0.00 | **Yes, reproduced** | `renderTable()` takes a single `digits` for every numeric column; the vector in the reference app was ignored, so the xylem mean (0.004) showed as 0.00 next to 0.5% expressing. The reference now formats the displayed columns with a small tested function, `display_summary()` (one decimal for the percentage, three for the mean), and keeps `summary_table()` and the download numeric. Task 4 tells students why and how. |
| Module 12: the server test does not test what the user sees | Yes | The reference test checks the rendered table for `1.916` and the xylem `0.004`; compares the downloaded CSV with the summary column by column after changing the slider, then a single lineage, then the gene (SCR, 20.8%) in one session; and checks that an empty selection gives the message on the table **and** stops the download. 38 expectations in all (was 13). Tasks 5 and 6 ask students for the same. |
| Week 11: task 1 has no slot | Yes | The first 10 minutes are now: clone, setup check and task 1 (look at the four assemblies and keep the N-run lengths); questions on module 10 go to the discussion. Hub and slides. |
| Week 12: 20 minutes cannot cover task 1 and task 2 | Yes | The in-class goal is the graph and **one** hand-worked test passing; after class students resume at the first unfinished part of task 2 (hub, slides, assignment, `TASKS.md`). The assignment no longer assumes the case study was finished before task 1. Task 7 is now *check* the layout the starter provides and record the manual test plan, which gains a stop-and-restart check. Task 9 is listed as manual in both assistance summaries. |

## Timing

| Finding | What changed |
|---|---|
| Modules 1–2 cards say 2 hours, assignments 90 minutes | The cards now say 90 minutes. |
| Case-study pages say 30 minutes, plans 25 (weeks 1–7) and 20 (weeks 8–9) | The pages now say 25 and 20 minutes, and that in class the last step is finished together if time runs short. |
| Weeks 11–12: credit at the limit | Module 12's Stop point names a good submission at the limit: a working map and table driven by one selection, a passing server test of the filtered result and a short interpretation, with unfinished download or layout checks noted separately. Module 11 already names its minimum submission. |
| Week 6 checkpoint; capstone reproduction and rehearsal slots | Not changed: these are scheduling decisions for the instructor (below). |

## Data and interpretation

| Finding | What changed |
|---|---|
| "One root tip" | The project page and both starter READMEs now say one pooled sample of root tips, with 220 cells taken from each lineage for teaching, so per-lineage numbers reflect the sampling, not the root. The case study's report paragraph says the same. |
| "The 5% cutoff removes damaged cells" | The case study now calls the mitochondrial fraction a quality indicator, not a diagnosis, and gives the measured effect: 109 cells, 33 from the root cap and 4 from the endodermis. |
| Required interpretation | The assignment has a new section, *What the data can and cannot show*, with three questions answered in `notes.md`: what one pooled, equally sampled set can and cannot show; what else is needed to call cells damaged; and why the endodermis fraction rises (179/220 → 177/216) while the count falls. The last is also a Check-yourself box in the case study. |
| Summary rows at a lower level than the guide | Module 9's summary already matched its guide. In module 10 the two rows (`pintersect()`, `type =`/`minoverlap =`) are now marked Read inside the guide's Write overlap section, so guide and summary agree without adding work. |

## Navigation

| Finding | What changed |
|---|---|
| Module 6 assignment card overflows at 1,024 px | Cards may shrink below their content width, and inline code in a card may break anywhere (`course.css`), which fixes the long file name and any future one. |
| Home page describes single-page drafts | Replaced: every module has the full set of parts. |
| Start here describes local homework | The Assignment row now describes the repository on the course server, Positron and `git push`, with the downloadable projects as an option for practice. |
| Workshop page sends weeks 11 and 12 to the archive, labelled 0.1.0 | Labelled optional extra practice alongside module 11; module 12 points to the cell explorer; the label says 0.1.1. |

## For the instructor

1. **Seed the server repositories** from the current starters: the six at 0.1.1 from the previous response, `contig-stats` 0.1.2 (`11-contig-stats`) and `cell-explorer` 0.1.1 (`12-cell-explorer`).
2. **Rehearse on a real student account.** Week 11: the nested-project prompt, `devtools::install()` and the personal library, and the fresh-session call from the home folder. Week 12 (replacing the earlier `assemblyQC` install check): open the app through Positron's remote viewer, change a filter, download a CSV, stop and restart the app, and two students running apps at once.
3. **Decide** the week 6 checkpoint slot, and where peer reproduction (week 11) and rehearsal (week 12) of the capstone fit within the capstone allowance, with a reviewer and a retry window.
4. **Pilot timing** with three to five beginners on weeks 1, 3, 8, 10, 11 and 12, recording preparation, start-up, practice, assignment work and submission separately, and for weeks 11–12 what works after the 20-minute class block and after 90 minutes of independent work, including an unassisted route.
5. Still open from earlier: the module 1–3 levels and the module 10 and 11 review questions; whether to revise the capstone pages next.

## Checks run

Quick, full and browser checks; the module 11 and 12 reference solutions against fresh copies of the starters.
