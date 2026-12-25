# R for Biologists implementation plan

The first release should let a student read one lesson, practise R in the browser, and run a downloaded growth-analysis project independently. Build and verify that journey before scaling to the rest of the course. Ticket IDs and milestone names below follow [PRD section 16](PRD_R_for_Biologists.md#16-delivery-roadmap-and-prioritized-implementation-backlog).

## Starting point

The course repository is [kavonrtep/r_for_biologists](https://github.com/kavonrtep/r_for_biologists). The initial commit is `6cd7eca`, and the local `main` branch tracks `origin/main` over SSH.

The local authoring environment uses Conda with R 4.5.3 and Python 3.13, plus Quarto 1.11.9 supplied by Positron. See the [README](README.md) for setup and build commands.

## Current phase: M2R — content depth and orientation

PRD v1.1 (14 December 2026) reopened the teaching readiness of M2–M4: the lessons were short audit vignettes and students had no orientation page. The [concept inventory](docs/concept-inventory.md) lists the required concepts per module and their levels. Ticket numbers follow [PRD section 16](PRD_R_for_Biologists.md#m2r--content-depth-and-orientation-p1-added-in-v11). Each module's review note in `docs/reviews/` records what was built, the checks run and the open questions.

**State on 20 December 2026.** All twelve core modules and the capstone are written to the module contract. The inventory shows no Write or Read concept missing from a core module. Module 01 is approved (`ready`); modules 02–12 and the capstone are at `review` until the instructor signs them off. **M2R is therefore not complete:** its exit criterion is that every core module passes the teaching-depth review.

| Ticket | Deliverable | Written | Instructor review |
|---|---|---|---|
| B20 | Concept inventory and curriculum | 14 Dec | Approved 14 Dec; the 18 Dec move of 18 concepts from W to R in modules 01–03 still needs confirmation |
| B21 | Start-here page, course map, glossary, one setup route | 14 Dec | Done |
| B22 | Module 01 pilot | 15 Dec | Approved 15 Dec ([note](docs/reviews/module-01.md)) |
| B23 | Modules 02–05 | 15–16 Dec, molecular examples 17 Dec | Open ([02](docs/reviews/module-02.md), [03](docs/reviews/module-03.md), [04](docs/reviews/module-04.md), [05](docs/reviews/module-05.md)) |
| B24 | Modules 06 (projects, Git, CLI, reports) and 07 (coding agents, OpenCode) | 16–17 Dec | Open ([06](docs/reviews/module-06.md), [07](docs/reviews/module-07.md)) |
| B25 | Modules 08–10 (statistics on real single-cell data; Biostrings and GenomicRanges in webR) | 17–18 Dec | Open ([08](docs/reviews/module-08.md), [09](docs/reviews/module-09.md), [10](docs/reviews/module-10.md)) |
| B26 | Modules 11–12 (packages; Shiny single-cell explorer) and the separate capstone | 19 Dec; capstone corrected 20 Dec | Open ([11](docs/reviews/module-11.md), [12](docs/reviews/module-12.md), [capstone](docs/reviews/capstone.md)) |
| B27 | Extension modules E1–E3 (RNA-seq, phylogenetics, genomic visualisation) | Written 20 December 2026, at review ([E1](docs/reviews/module-e1.md), [E2](docs/reviews/module-e2.md), [E3](docs/reviews/module-e3.md)) | Instructor review |
| B28 | Extension modules E4–E10, as the instructor prioritises | In progress: E4 and E10 written 20 December 2026, at review ([E4](docs/reviews/module-e4.md), [E10](docs/reviews/module-e10.md)); E5–E9 next. | Instructor review |
| B29 | Mental models part in modules 1–12; the Track design, then the navigation redesign ([brief](docs/navigation-redesign.md), [plan](docs/navigation-plan.md), [design notes](docs/design/track.md)) | Mental models 24–25 Dec; Track design published 25 Dec; navigation redesign 25 Dec | Instructor review of the navigation on the published site |

**Course reviews and responses.** [16 December](docs/reviews/course-review-2026-12-16.md); [18 December](docs/reviews/course-review-2026-12-18.md) ([response](docs/reviews/course-review-2026-12-18-response.md): statistical corrections, 18 concepts from W to R, eight tasks optional to fit the 40 hours); [19 December](docs/reviews/course-review-2026-12-19.md) ([response](docs/reviews/course-review-2026-12-19-response.md)); [revision 647150c](docs/reviews/course-review-2026-12-19-647150c.md) ([response](docs/reviews/course-review-2026-12-19-647150c-response.md)); [revision b6a94a0](docs/reviews/course-review-2026-12-19-b6a94a0.md) ([response](docs/reviews/course-review-2026-12-19-b6a94a0-response.md), 20 December: one capstone calendar of 20 hours, corrected marker score, assessable briefs).

**Waiting for the instructor.** Sign-off of modules 02–12 and the capstone; the assessment decisions in the [draft weights](docs/assessment-weights-draft.md) and the [teaching release review](docs/teaching-release-review.md) (weights, the week 6 checkpoint and its slot, defense length, reviewer pairing, accommodations, private submission); the Positron and Windows tests, snapshot, backup server and student list for the [classroom server](docs/vps-requirements.md); a learner to time the modules and the capstone briefs.

Classroom access changed on 14 December 2026 from remote desktop to Positron Remote SSH with instructor-issued keys ([decision](docs/decisions/0002-classroom-server-ssh.md), [server guide](docs/vps-requirements.md)). The setup page now leads with the server connection. Server testing is deferred by the instructor until later in the term preparation. Until then, the instructor's Linux workstation is the fallback server. A Linux client test, a Windows test after the university installs Positron, and the open checks in the server guide remain pending.

On 15 December 2026 the instructor set the student time budget (about 3 hours a week of self-study, about 20 hours for the capstone), added class slides to the module contract, and chose assignment hand-in through Git repositories on the course server with GitHub from module 06 ([decision](docs/decisions/0003-assignment-hand-in.md)).

The infrastructure freeze ended when module 05 was complete; infrastructure still changes only for fixes and for what the content needs. The M0–M5 sections below describe the technical state before v1.1 and are kept for history.

On 19 December 2026 the course content was released as [`course-v0.2.0`](https://github.com/kavonrtep/r_for_biologists/releases/tag/course-v0.2.0) (modules 1–11, 14 starters and the workshop archive). This is a content snapshot, not the classroom release, which waits for the student environment pilot and the teaching release review. The same day the check of the published site (two browsers, about 35 minutes on a runner) was moved from every deploy to releases and manual runs; the deploy run still tests the built site in both browsers before publishing.

## M0 — Establish the site foundation

| Order | Work and deliverables | Acceptance check |
|---|---|---|
| 1 · B01 | Retain the root PRD and AGENTS.md. Add a README with setup and preview instructions, ignore generated output, and record the tested tool versions and Pages assumptions in `docs/decisions/`. | Follow the README in a clean checkout and confirm the documented tools resolve. |
| 2 · B02 | Create the Quarto project in `website/` with a home page, navigation, search, and clear content status. Use source-relative links. | Run `quarto preview website` and `quarto render website`. Follow core navigation under the expected project path, `/r_for_biologists/`. |
| 3 · B03 | Add PR validation and a Pages workflow that packages the rendered site. Document the deployment procedure and confirm Pages eligibility before enabling publication. | Reproduce the build locally, check internal links and assets, and inspect the artifact for unintended files. Verify CI on the first authorized PR. |
| 4 · B04 | Add lesson and exercise templates, define required metadata, and start `docs/migration.tsv` with legacy source paths, revisions, rights status, and adaptation decisions. | Validate a sample entry and confirm missing required fields are reported. |

**Implementation status.** B01–B04 are implemented. The documented workflow builds the course from a clean source snapshot. The site checker verifies links and anchors, allowed public files, archive checksums, and the published artifact size. GitHub Actions serves the site at the project path for browser checks and publishes only the rendered artifact on manual dispatch. The legacy course remains read-only.

## M1 — Deliver the first student journey

1. **Lesson and exercises (B05–B06).** Review the legacy introduction and growth dataset for attribution and redistribution. Adapt one lesson with objectives and a flawed example to debug. Add three Quarto Live/webR exercises on assignment, vector operations, and subsetting, each with a hint, a value-based check, and a local fallback.
2. **Portable starter (B07–B08).** Package the reviewed data, tasks, setup check, and student agent instructions in a manifest-driven ZIP. Verify the checksum, extract into a fresh directory outside the checkout, and run the README steps in a clean R session.
3. **End-to-end verification (B09–B10).** Link the starter from the project page. In Chromium and Firefox, verify correct and incorrect answers, reset, fallback, download, and independent project setup. After authorized deployment, repeat on the actual Pages URL. Until then, record local results and leave hosted verification open.

## Teaching releases

| Milestone | Build | Exit evidence |
|---|---|---|
| M2 · B11–B13 | Adapt lessons 2–5, build catalogues and references, and pilot IDE and agent setup. | First five lessons reviewed for pacing, links tested, and setup reproduced in a student environment. |
| M3 · B14–B15 | Add lessons 6–9, reproducible analyses, the assemblyQC starter, versioned project archives, and capstone specifications. | Clean-session reference analyses pass and downloaded release assets match their checksums. |
| M4 · B16–B18 | Build the assemblyQC package, reuse its tested functions in a Shiny app, and prepare the final defense and rubric. | Package checks pass, app outputs match known examples, and the instructor approves the assessment and scope of all 12 modules. |
| M5 · B19 | Select optional enhancements using teaching feedback. Candidates include Shinylive demos and randomized exercises. | Validate each chosen addition in the student environment. Obtain consent before publishing student work. |

The instructor approved MIT for original code and CC BY 4.0 for original lessons and synthetic data. Review third-party data rights before including new inputs. Confirm teaching hours, prerequisites, and student tool access before expanding the curriculum. Set assessment and submission policy with the instructor before collecting student work.

## Milestone acceptance

| Milestone | Implementation evidence | Remaining condition |
|---|---|---|
| M0 · B01–B04 | Clean Quarto build, grouped lesson navigation, source validation, and deployment artifact checks. | Repeat these checks when changing the build. |
| M1 · B05–B10 | End-to-end browser exercises and growth starter passed on GitHub Pages. | Repeat the hosted check after publishing. |
| M2 · B11–B13 | Foundations, catalogues, setup guides, formative work, and local Positron checks are available. | Instructor review of lesson scope and pacing. Representative learner timing and the student VPS check are deferred. |
| M3 · B14–B15 | Reproducible statistics, Bioconductor and tree examples, published starter assets, and capstone briefs. New teaching examples use independently invented data. | Review the optional exercise scope with the class. Review terms and provenance before redistributing any legacy dataset. |
| M4 · B16–B18 | Downloadable package and Shiny workshop, tested package and app, and capstone defense. The [instructor review](docs/teaching-release-review.md) includes the proposed rubric and a trial grading case. | Approve grading, the independent pass threshold, accommodations, and private submission. |
| M5 · B19 | Accessibility and artifact checks are in place for the teaching preview. | Choose optional enhancements using learner evidence. Obtain permission for any student work selected for publication. |

## Delivery record

- **M1.** The first lesson, three checked browser tasks, local fallback, and synthetic growth starter are implemented. The starter is reproducible across successive builds from a reviewed file list and smoke-tested in isolation. Chromium and Firefox completed the exercise and download journey in CI. The [Pages deployment](https://github.com/kavonrtep/r_for_biologists/actions/runs/48991875590) succeeded. The [hosted acceptance run](https://github.com/kavonrtep/r_for_biologists/actions/runs/48992940581) verified correct and incorrect answers for all three tasks in Chromium and Firefox, the local practice text with JavaScript disabled, and the published starter ZIP. The downloaded bytes matched the clean build and published checksum. Both browsers’ downloads passed the two R scripts and initial Git commit in a fresh directory.
- **M2.** Lessons 2–5, six additional browser tasks, metadata-driven listings, and the teaching environment pilot protocol are in the repository. The [reference-machine pilot](docs/student-environment-pilot.md#reference-machine-results) verified setup, Git, and reproducible Quarto plotting on Ubuntu. Positron is the selected IDE. The instructor confirmed that the local Positron setup and rendering work. Continue developing and testing lessons on this local installation. The [five-lesson technical walkthrough and pacing guide](docs/student-environment-pilot.md#foundational-lesson-walkthrough) records verified results and proposed time boxes. Learner timing is deferred until a learner is available. Development can proceed using the original 90-minute lessons and occasional homework as the reference for scope. The project and exercise catalogues filter on the displayed fields. The 12 lessons display goals and prerequisites from metadata and have a grouped sidebar with ordered previous and next links. The student setup and reference guides cover clean-session testing, local dependencies, and independent alternatives to AI assistance. Modules 4–6 walk through tidying and joining invented plant visits, plotting the same plants across visits, and reproducing a paired estimate from the CSV. The local walkthrough reproduced nine plotted readings and a 2 cm mean change across four complete pairs. Run the [Debian VPS acceptance pilot](docs/vps-requirements.md) when student hosts are provisioned later.
- **M3.** Lessons 6–9, portable assembly starter, plant trait reference analysis, Bioconductor checks, capstone options, and tagged release workflow are implemented. The lessons 6–9 review added explicit hand checks and a clean-session CLI test that compares habitats and both PCA scores by plant ID after reordering the input rows. Both ZIPs in [course-v0.1.1](https://github.com/kavonrtep/r_for_biologists/releases/tag/course-v0.1.1) match their SHA-256 checksums and the corresponding Pages downloads. Both passed setup from a fresh extraction. The [growth report project](website/projects/growth-report.qmd) extends the released starter with data validation, function tests, a plot, and a Quarto report. Module 6 introduces the specification using the [capstone briefs](website/projects/capstones.qmd). Growth measurements, assembly contiguity, plant trait ordination, and genomic interval auditing each have concrete offline inputs, outputs, and independent checks. A fresh extraction reproduced the report and the expected 90- and 60-minute results for culture B at a cutoff of 0.21. Modules 6 and 9 now connect model diagnostics and multiple testing to a simulated DESeq2 count analysis. The separate count environment verified ID alignment after metadata reordering, contrast direction, and the adjustment for the available tests. [Count example](examples/plant-counts/README.md) Legacy data requiring redistribution review remain outside the bundles.
- **M4.** Lessons 10–12, the worked assemblyQC package, Shiny application, test suite, and practice defense are available for review. The self-contained workshop archive includes the package source, app, command-line comparison, dependency environment, and setup check. The [local software walkthrough](docs/student-environment-pilot.md#package-app-and-defense-walkthrough) verified the package change from a failing test to a fresh install, the reactive table, and the worked app’s browser downloads. The [assembly comparison driver](examples/assembly-comparison/README.md) uses the installed package to produce a CSV and length plots for multiple assemblies. A fresh run checked the manual results, row reordering, a malformed length, and a filter that empties one assembly. The assessment page provides formative independent R and debugging tasks and a feedback sheet for the practice defense. Assessment weights, private submission route, and teaching readiness require instructor approval.
- **M5.** Select optional enhancements after the pilot and course evaluation. A student-work gallery requires individual publication consent.
