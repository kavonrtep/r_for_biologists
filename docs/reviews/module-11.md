# Module 11 teaching-depth review

Instructor-facing. Status: **review** (19 December 2026). The research-software module: the functions students have been rewriting all term become an installable, documented, tested package. The worked problem is assembly contiguity, which the legacy CLI lecture (L08) used for N50; here it carries the module's argument, because the metric has a measurement error in it that tests alone cannot find.

## What was built

| Part | Source | Notes |
|---|---|---|
| Hub | `website/lessons/11-r-packages.qmd` (rewritten) | Replaces the 30-minute draft "Package assembly statistics"; `10-r-packages.html` still redirects here. "A first look": one scaffold measured two ways, 35 bases or 10 + 5. |
| Concepts guide | `website/lessons/11-r-packages/concepts.qmd` | Fifteen runnable cells that build a package from nothing **in the browser**: why a package, anatomy, DESCRIPTION, the rules `R/` code must follow, roxygen2, NAMESPACE and exports, Imports against Suggests, the development loop, testthat, the assembly metrics and their boundary cases, `R CMD check`, example data and README, versions and NEWS, an `optparse` wrapper, pkgdown, packages with an assistant. |
| Practice | `website/exercises/package-checks.qmd` (new) | 16 graded exercises (9 Core), from package layout and Imports/Suggests to N50 at the exact half, splitting a scaffold at its gaps, the conservation invariant, roxygen tags, a hand-worked expected value, `cumsum()` overflow, NG50 and the version after a rename; one investigation (a GC-content function whose passing test hides a bug) and local practice on the server. Base R only, so the page loads at once. |
| Case study | `case-study.qmd` | A colleague's package, `asmqc`, shipped as a lesson resource under `data/asmqc/`. Twelve passing tests, three assemblies of one genome, and the wrong winner. |
| Assignment | `assignment.qmd` | Build `contigstats` from nothing; starter `contig-stats-0.1.1`, server repository `11-contig-stats`. Manual: look at the files, make the package, hand-work the example, write the failing test, `contig_lengths()`; agent: `assembly_summary()` and `compare_assemblies()` with student-supplied expected values; tutor: the roxygen documentation; manual: `check()`, `install()`, a fresh session, the verdict. Task 10 (NG50) and *going further* are optional. |
| Summary, slides | `summary.qmd`, `slides.qmd` | Cheat sheets for anatomy, DESCRIPTION, roxygen, the loop, testthat and the metrics; what to check before believing a package result; an eleven-row messages-and-symptoms table. 24 slides with prediction steps. |
| Data | `data-raw/module-11/make_assemblies.R`, `case_study_reference.R` | Case study: a 100,000 bp genome assembled three ways. Assignment: a 180,000 bp genome against a 200,000 bp estimate, assembled four ways. All simulated; the scripts are the record. |
| Reference solution | `tests/fixtures/assignments/contigstats/` | A **real package**, not a script: `R/`, roxygen, generated `man/`, 27 expectations, including the `min_gap` threshold (a run of 9 N, a run of exactly 10, and an override). |
| Checks | `scripts/check_package.R` (new, full mode) | `R CMD build`, `R CMD check`, `R CMD INSTALL` into a temporary library, then a call from a fresh session outside the package. Takes 13 seconds. |

Legacy coverage: L08's N50/L50 and CLI material is covered deeper. Every inventory row that was `—` or `◐` is now `✓`. Two levels were raised: package anatomy R → W, versions and NEWS A → R, because the assignment asks students to make those judgements rather than recognise them. One row was added: contig against FASTA record, gaps, ambiguous bases, NG50 and the conservation invariant.

## The browser finding that shaped the module

A throwaway webR probe before the design settled established that `roxygen2` (8.1.1), `pkgload` (1.5.3), `testthat` (3.3.2) and `desc` (1.4.3) all have WebAssembly builds on `repo.r-wasm.org`. So in the browser students can write package files, run `roxygen2::roxygenise()` and watch `NAMESPACE` and `man/*.Rd` appear, `pkgload::load_all()`, and `testthat::test_local()` — the whole development loop except `R CMD build`, `check` and `INSTALL`, which need a shell and are done on the server. The Concepts guide says this on its first page so that nobody waits for a command that cannot run there.

## Reference results

- **Case study** (`data-raw/module-11/case_study_reference.R`). A 100,000 bp genome. As the FASTA files come, ranked by N50: `scaffolds` 5 records, 111,450 bp, N50 24,722, L50 2; `long_reads` 8 records, 100,000 bp, N50 16,400, L50 3; `short_reads` 36 records, 100,000 bp, N50 3,878, L50 11. The scaffolded assembly wins, and all twelve of the package's tests pass. The external fact that breaks it: the genome is about 100,000 bases and that assembly claims 111,450. N content: `scaffolds` 11,450 N in 31 runs, longest 620, every run ≥ 10; `long_reads` 29 N in 29 runs of length 1; `short_reads` none. Splitting at runs of ≥ 10 N: `long_reads` unchanged at 16,400 and now first; `short_reads` and `scaffolds` **identical** at 36 contigs, 100,000 bp, N50 3,878, L50 11. Splitting at *every* N instead shatters `long_reads` into 37 records and loses 29 determined bases (99,971 bp) — the total length is the check that catches it.
- **Assignment** (`tests/fixtures/assignments/contigstats`, checked by `scripts/check_assignment_refs.R`). Four assemblies of a 180,000 bp genome, estimated at 200,000. By record N50: `asm_scaffolded` 23,367 (205,570 bp total), `asm_hifi` 21,967, `asm_nanopore` 9,347, `asm_illumina` 2,272. By contig N50: `asm_hifi` 21,967 (L50 3), `asm_nanopore` 9,347 (L50 7), then `asm_illumina` and `asm_scaffolded` **both** 2,272 (L50 32, 101 contigs) — the scaffolded assembly holds exactly the short-read contigs. 25,570 gap bases in 92 runs, all in the scaffolded file; 30 and 73 ambiguous bases in the HiFi and nanopore files. NG50 against 200,000: 21,967, 8,321, 2,071, 2,071 — it separates three of the four from their N50.

## Teaching judgements

**The case study is about reading someone else's code, not writing your own.** Every other module's case study starts from data. This one starts from software: the student is handed a package that looks finished — a licence, a README, roxygen comments, twelve green tests — and has to decide whether to trust it. That is the situation students will actually be in, far more often than the situation of writing a package from scratch, and it is where the module's argument lands: tests check the promises somebody thought to write down, and nobody wrote down "a gap is not sequence".

**The fault is found from outside the software.** Nothing inside `asmqc` is inconsistent. The fault becomes visible only when a number from the biology — the genome is about 100,000 bases — is put next to a number from the code. The course has made this move in modules 5, 8 and 10; here it is made against code rather than data.

**The second plausible rule is also wrong.** Splitting at every `N` is the obvious fix and it is a trap: it shatters contigs at single ambiguous bases and silently discards those bases. Students meet it as a comparison, and the test that separates the two rules is the conservation invariant, not a bigger example.

**The reference solution is a package, and the course checks it as one.** The earlier modules' reference solutions are scripts. Here `scripts/check_package.R` runs the full `R CMD build` → `check` → `INSTALL` → fresh-session chain in 13 seconds, so the assignment's claim that `check()` comes back clean is tested on every full run rather than asserted. Writing it found a genuine bug in my own code — `tapply()` returns a one-dimensional array, so `record_lengths()` came back with a `dim` and failed `expect_equal()` against a plain named vector — which is the module's argument demonstrated on the module's own materials.

**Workload.** Per the 18 December review decision, NG50, the `optparse` wrapper and the cumulative-length plot are optional from the outset; nine tasks are required. Building a package from nothing in two hours is the module's single biggest ask, so the Stop point row is explicit and task 2 is reduced to `usethis::create_package()` plus DESCRIPTION rather than a hand-built skeleton.

## Open questions for the instructor

1. **Is two hours enough for nine tasks?** Tasks 2 to 8 are the whole development loop. Since the 19 December review, tasks 2 and 3 start in class (the 20-minute practice block), and the Stop point names a minimum submission: a tested, documented, checked and installed package with the comparison done in a short script instead of task 6. A timed pilot should record which task students reach after 105 minutes.
2. **`asmqc` carries an invented author**, Jana Horakova, with an `example.org` address. The case study refers to her by name throughout. If you would rather the package were anonymous ("a colleague in the group"), it is a small change to `DESCRIPTION` and about eight sentences.
3. **The assignment does not ask for `pkgdown`.** It is shown in the Concepts guide and left at [Aware]{.level-a}. A published package website would be a good capstone extra; it needs the GitHub Pages setup the course does not otherwise teach.
4. **Module 12 still depends on `assemblyQC`**, the earlier teaching package, which now lives on as optional extra practice linked from the hub (and keeps the browser test's workshop download working). When module 12 is rewritten as the single-cell explorer, decide whether `assemblyQC` goes entirely or stays as a second worked package.

## Revised after the course review of 19 December 2026

- `R CMD check` on `asmqc` as shipped gives one warning (three exports without help pages); the case study used to say it would report nothing. It now says so, and that after `roxygenise()` the check is clean while the N50 is as wrong as before.
- The case study and assignment no longer call one assembly "the worst": on contig N50 the short-read and scaffolded assemblies tie. The claim that they hold the same contigs now rests on comparing the sequences, not only the lengths (verified for both the case study and the assignment data). The verdict asks what evidence is still missing for an overall quality judgement. The case study no longer says `asmqc` tests ties; it does not.
- The reference tests did not pin the `min_gap` boundary: changing the default from 10 to 11 left all 23 expectations passing. A threshold test now fails three expectations under that change; the assignment and starter ask students for the same test.
- `usethis::create_package()` inside the Git repository prompts about a nested project, and with `open = FALSE` the outer repository stays the active project, so `use_mit_license()` and `use_testthat()` silently write into the repository root. Reproduced; the assignment, starter and slides now give `setwd("contigstats")` and `usethis::proj_set(".")` with a `DESCRIPTION` check.
- Levels aligned with the inventory: package anatomy and Imports against Suggests are Write, versions Read, finding help Read; the inventory's exports row is split (exports and namespaces Read, Imports against Suggests Write). The guide has 8 Write and 8 Read sections.
- Slides and overview now describe the same class: setup, key ideas, starting the package (tasks 2 and 3), case study, verdict.
- Module 12 now installs `assemblyQC` itself, with a one-line check, instead of assuming the optional workshop.

## Checks run

`scripts/check_all.sh full`: lint, metadata, 184 exercise solutions, every webR cell of both module-11 pages run in R, the assignment reference, 114 pages rendered without warnings, links, anchors and downloads verified, all slides fit in 11 decks, and the package built, checked (`Status: OK`), installed and called from a fresh session. `scripts/check_all.sh browser`: the student journey now walks module 11 as well — hub, Concepts, case study, two practice exercises, and the starter download extracted and its setup check run.
