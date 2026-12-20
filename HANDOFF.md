# R for Biologists handoff

Updated 20 December 2026. The current phase is M2R, content depth ([PRD section 16](PRD_R_for_Biologists.md#m2r--content-depth-and-orientation-p1-added-in-v11)). The [implementation plan](IMPLEMENTATION_PLAN.md#current-phase-m2r--content-depth-and-orientation) has one row per ticket with its review status.

## Resume here

- **Core course.** Twelve modules in the full module contract: hub, Concepts guide with runnable webR examples, practice, case study, assignment with a starter, summary and slides. Modules 1–7 are the foundations, data analysis and research computing. Modules 8–12 follow the genomics thread of [decision 0006](docs/decisions/0006-genomics-focus-modules-8-12.md): real root-tip single-cell data in 8 and 12, Biostrings and GenomicRanges in webR in 9 and 10, and a package in 11. Module 01 is approved; 02–12 wait for the instructor's review.
- **Capstone.** A [separate page](website/capstone/index.qmd) with one calendar (weeks 6–12, 20 hours, evidence due before the next class) and four [briefs](website/projects/capstones.qmd) on real public data: root-tip markers, NCBI assemblies, UniProt proteomes with TEMPURA temperatures, and Nextstrain clades. Corrected on 20 December after the [review of b6a94a0](docs/reviews/course-review-2026-12-19-b6a94a0-response.md).
- **Extension modules.** E1 (DESeq2), E2 (phylogenetic trees) and E3 (genome tracks) were written on 20 December (ticket B27) and are at review: self-study, no slides, optional assignments with starters (`airway-dex`, `gene-family-tree`, `locus-figure`). DESeq2, phangorn, Gviz and trackViewer do not run in webR, so their examples run when the site is built; the site environment includes them. E4–E10 follow on demand (B28).
- **Releases.** Starters are versioned in `manifests/projects.yml` and released with a `course-vX.Y.Z` tag and the **Release versioned student projects** workflow. `course-v0.2.0` held modules 1–11; later releases are listed on [GitHub](https://github.com/kavonrtep/r_for_biologists/releases).
- **Checks.** `scripts/check_all.sh` (quick), `full` (render, links, slides, package) and `browser` (student journey). Publish with `scripts/publish.sh`.

## Classroom server

One shared university OpenStack instance, reachable only over the university VPN. It is configured only from scripts in `classroom/` run from `/srv/r-course/course`, and every change is logged in the [server log](docs/server-log.md). Students connect with Positron Remote SSH and hand in through Git repositories on the server, then GitHub from module 6 ([decision 0003](docs/decisions/0003-assignment-hand-in.md)). OpenCode is the coding agent ([decision 0005](docs/decisions/0005-coding-agent.md)).

Tested from the command line on 18 December: the student journey, hand-in, a load test with 20 students, per-user limits and OpenCode. On 20 December: assignment repositories for modules 9–12, phangorn, Gviz and trackViewer in `r-course-bioc`, and Shiny port forwarding (`classroom/tests/shiny-forward.sh`; other accounts can reach a running app on 127.0.0.1). Still to do, by the instructor: the Positron and Windows client tests, a snapshot restore, the backup server, and the real student list (which also removes the test accounts and the instructor's e-INFRA key).

## Decisions to revisit

| Item | State |
|---|---|
| Module sign-off | Modules 02–12, the capstone and E1–E3 are at `review`. Each review note in `docs/reviews/` ends with questions for the instructor. |
| Assessment | Weights, the week 6 checkpoint and its slot, defense length, reviewer pairing, accommodations and private submission: [draft weights](docs/assessment-weights-draft.md), [teaching release review](docs/teaching-release-review.md). |
| Learner timing | No learner has been timed. The 2-hour stop points and the capstone hours are design targets. |
| Classroom release | Waits for module sign-off, the student environment pilot and the assessment decisions. |
