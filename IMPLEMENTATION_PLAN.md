# R for Biologists implementation plan

The first release should let a student read one lesson, practise R in the browser, and run a downloaded growth-analysis project independently. Build and verify that journey before scaling to the rest of the course. Ticket IDs and milestone names below follow [PRD section 16](PRD_R_for_Biologists.md#16-delivery-roadmap-and-prioritized-implementation-backlog).

## Starting point

The course repository is [kavonrtep/r_for_biologists](https://github.com/kavonrtep/r_for_biologists). The initial commit is `6cd7eca`, and the local `main` branch tracks `origin/main` over SSH.

The local authoring environment uses Conda with R 4.5.3 and Python 3.13, plus Quarto 1.11.9 supplied by Positron. See the [README](README.md) for setup and build commands.

## M0 — Establish the site foundation

| Order | Work and deliverables | Acceptance check |
|---|---|---|
| 1 · B01 | Retain the root PRD and AGENTS.md. Add a README with setup and preview instructions, ignore generated output, and record the tested tool versions and Pages assumptions in `docs/decisions/`. | Follow the README in a clean checkout and confirm the documented tools resolve. |
| 2 · B02 | Create the Quarto project in `website/` with a home page, navigation, search, and clear content status. Use source-relative links. | Run `quarto preview website` and `quarto render website`. Follow core navigation under the expected project path, `/r_for_biologists/`. |
| 3 · B03 | Add PR validation and a Pages workflow that packages the rendered site. Document the deployment procedure and confirm Pages eligibility before enabling publication. | Reproduce the build locally, check internal links and assets, and inspect the artifact for unintended files. Verify CI on the first authorized PR. |
| 4 · B04 | Add lesson and exercise templates, define required metadata, and start `docs/migration.tsv` with legacy source paths, revisions, rights status, and adaptation decisions. | Validate a sample entry and confirm missing required fields are reported. |

**Local implementation status.** B01–B04 are implemented. A clean source copy rendered seven pages, all seven appeared in the search index, and the internal link and asset check passed. The validators caught a missing assistance mode and a broken project-site link. Live preview verification remains open because the sandbox blocks listening on a local port. The foundation build passed in GitHub Actions. Later CI checks exercise the student journey on a server mounted at the project path.

B03 and B04 can proceed independently after B02. Close M0 when the clean render, navigation, and documented build pass (WEB-01, WEB-03, NFR-01, NFR-02).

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

## Delivery record

- **M1.** The first lesson, three checked browser tasks, local fallback, and synthetic growth starter are implemented. The starter is reproducible across successive builds from a reviewed file list and smoke-tested in isolation. Chromium and Firefox completed the exercise and download journey in CI. The [Pages deployment](https://github.com/kavonrtep/r_for_biologists/actions/runs/48991875590) succeeded. The [hosted acceptance run](https://github.com/kavonrtep/r_for_biologists/actions/runs/48992940581) verified correct and incorrect answers for all three tasks in Chromium and Firefox, the local practice text with JavaScript disabled, and the published starter ZIP. The downloaded bytes matched the clean build and published checksum. Both browsers’ downloads passed the two R scripts and initial Git commit in a fresh directory.
- **M2.** Lessons 2–5, six additional browser tasks, metadata-driven listings, and the teaching environment pilot protocol are in the repository. The [reference-machine pilot](docs/student-environment-pilot.md#reference-machine-results) verified setup, Git, and reproducible Quarto plotting on Ubuntu. Positron is the selected IDE. The instructor confirmed that the local Positron setup and rendering work. Continue developing and testing lessons on this local installation. The [five-lesson technical walkthrough and pacing guide](docs/student-environment-pilot.md#foundational-lesson-walkthrough) records verified results and proposed time boxes. Learner timing is deferred until a learner is available. Development can proceed using the original 90-minute lessons and occasional homework as the reference for scope. The project and exercise catalogues filter on the displayed fields. The 12 lessons display goals and prerequisites from metadata and have a grouped sidebar with ordered previous and next links. The student setup and reference guides cover clean-session testing, local dependencies, and independent alternatives to AI assistance. Run the [Debian VPS acceptance pilot](docs/vps-requirements.md) when student hosts are provisioned later.
- **M3.** Lessons 6–9, portable assembly starter, plant trait reference analysis, Bioconductor checks, capstone options, and tagged release workflow are implemented. The lessons 6–9 review added explicit hand checks and a clean-session CLI test that compares habitats and both PCA scores by plant ID after reordering the input rows. Both ZIPs in [course-v0.1.1](https://github.com/kavonrtep/r_for_biologists/releases/tag/course-v0.1.1) match their SHA-256 checksums and the corresponding Pages downloads. Both passed setup from a fresh extraction. The [growth report project](website/projects/growth-report.qmd) extends the released starter with data validation, function tests, a plot, and a Quarto report. Module 6 introduces the specification using the [capstone briefs](website/projects/capstones.qmd). Growth measurements, assembly contiguity, plant trait ordination, and genomic interval auditing each have concrete offline inputs, outputs, and independent checks. A fresh extraction reproduced the report and the expected 90- and 60-minute results for culture B at a cutoff of 0.21. Legacy data requiring redistribution review remain outside the bundles.
- **M4.** Lessons 10–12, the worked assemblyQC package, Shiny application, test suite, and practice defense are available for review. The [local software walkthrough](docs/student-environment-pilot.md#package-app-and-defense-walkthrough) verified the package change from a failing test to a fresh install, the reactive table, and the worked app’s browser downloads. The [assembly comparison driver](examples/assembly-comparison/README.md) uses the installed package to produce a CSV and length plots for multiple assemblies. A fresh run checked the manual results, row reordering, a malformed length, and a filter that empties one assembly. The assessment page provides formative independent R and debugging tasks and a feedback sheet for the practice defense. Assessment weights, private submission route, and teaching readiness require instructor approval.
- **M5.** Select optional enhancements after the pilot and course evaluation. A student-work gallery requires individual publication consent.
