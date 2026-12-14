# R for Biologists handoff

Updated 14 December 2026. **Use the local Positron installation for current work.** The instructor has deferred learner timing and student VPS provisioning.

## Resume here

The [capstone briefs](website/projects/capstones.qmd) are linked from modules 6 and 12. The [assembly comparison](examples/assembly-comparison/README.md) runs offline with the installed teaching package and supplies hand-checked results and a plot for two minimum lengths. The [growth project](website/projects/growth-report.qmd) continues from the released starter to a Quarto report. Learner timing and student VPS provisioning remain deferred. The [implementation plan](IMPLEMENTATION_PLAN.md#delivery-record) records outstanding classroom decisions.

The student-facing update brings searchable project and exercise catalogues, direct starter pages, and student setup and debugging guides. Lessons show their objectives, prerequisites, review status, and activity estimates. The lesson sidebar groups all 12 modules and provides previous and next links. Lessons 6–9 pair optional tutor or collaborator work with independent checks. Modules 4–6 share a five-plant exercise that goes from two TSV downloads to an audited join, a faceted figure, and a paired Quarto report. [Lessons](website/lessons/index.qmd) · [Projects](website/projects/index.qmd) · [Student setup](website/setup/index.qmd) · [Reference](website/reference/index.qmd)

The next publishing batch adds model checks and a multiple-testing example in module 6 and a separate, optional DESeq2 walkthrough in module 9. Clean-session checks reproduced the adjusted p-values, verified the direction of two effects in a synthetic count table, and caught mismatched sample IDs. [Model checks](website/lessons/06-statistics-reporting.qmd#check-how-much-one-plant-influences-the-estimate) · [Count example](examples/plant-counts/README.md)

## Verified work

- **Lecture content.** Each module introduces its programming or analysis concepts with an example before the main task. The [lecture guide](website/reference/original-lessons.qmd) maps the current sequence to the original classroom presentations. Review the expanded lessons against the original 90-minute class scope when planning instruction.

- **Published course.** Chromium and Firefox ran the three introductory exercises on GitHub Pages. The downloaded growth ZIP matched its checksum and passed setup and Git checks outside the repository. Publishing from `main` uses manual workflow dispatch. [Course site](https://kavonrtep.github.io/r_for_biologists/) · [Hosted test run](https://github.com/kavonrtep/r_for_biologists/actions/runs/48992940581)
- **Foundations.** Lessons 1–5 rendered locally. The walkthrough checked threshold selection, a CSV round trip, boundary tests, the effect of a duplicated join key, and PNG export. All nine foundational exercise graders accepted a correct answer and rejected an incorrect value in R. [Walkthrough and proposed time boxes](docs/student-environment-pilot.md#foundational-lesson-walkthrough)
- **Advanced materials.** Lessons 6–12 are drafted. Both starter archives are at 0.1.1. The published release ZIPs match their Pages copies and checksums, and both passed setup after fresh extraction. [Starter release](https://github.com/kavonrtep/r_for_biologists/releases/tag/course-v0.1.1) CI has checked the Bioconductor examples, assemblyQC package, and Shiny server behavior. Original code uses MIT. Original lessons and synthetic data use CC BY 4.0. [Release status](IMPLEMENTATION_PLAN.md#delivery-record) · [License scope](LICENSE.md)

## Decisions to revisit

| Item | When to resume |
|---|---|
| Learner timing | Deferred until a learner is available. Course development can proceed. Use the original course as the planning reference for the expected student level. Each lesson occupied a 90-minute class, with occasional homework. |
| Student VPS | After provisioning, repeat the pilot over Positron Remote SSH. The planned Debian baseline is 4 vCPU, 8 GiB RAM, and about 80 GB free SSD. [VPS acceptance guide](docs/vps-requirements.md) |
| Teaching release | Instructor review remains open for pacing, grading, and private submission. [Assessment practice](website/assessment/index.qmd) |
