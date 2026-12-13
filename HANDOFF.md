# R for Biologists handoff

Updated 13 December 2026. **Use the local Positron installation for current work.** The instructor has deferred learner timing and student VPS provisioning.

## Resume here

Open the prepared growth starter from the repository root with `positron .pilot/bacterial-growth`. This folder is local to the reference host. On a fresh checkout, extract the 0.1.1 growth starter and open its project folder. The instructor confirmed Positron and Quarto rendering on Ubuntu with Conda R 4.5.3. See the [local pilot record](docs/student-environment-pilot.md) and [setup commands](README.md).

The lessons 6–9 review added checks for pairing, ambiguity, interval boundaries, and plant IDs after PCA. Next, review lessons 10–12 alongside the worked assemblyQC package, the Shiny example, and the practice defense. Learner timing remains deferred. [Implementation plan](IMPLEMENTATION_PLAN.md)

## Verified work

- **Lecture content.** Each module introduces its programming or analysis concepts with an example before the main task. The [lecture guide](website/reference/original-lessons.qmd) maps the current sequence to the original classroom presentations. Review the expanded lessons against the original 90-minute class scope when planning instruction.

- **Published course.** Chromium and Firefox ran the three introductory exercises on GitHub Pages. The downloaded growth ZIP matched its checksum and passed setup and Git checks outside the repository. Publishing from `main` uses manual workflow dispatch. [Course site](https://kavonrtep.github.io/r_for_biologists/) · [Hosted test run](https://github.com/kavonrtep/r_for_biologists/actions/runs/48992940581)
- **Foundations.** Lessons 1–5 rendered locally. The walkthrough checked threshold selection, a CSV round trip, boundary tests, the effect of a duplicated join key, and PNG export. All nine foundational exercise graders accepted a correct answer and rejected an incorrect value in R. [Walkthrough and proposed time boxes](docs/student-environment-pilot.md#foundational-lesson-walkthrough)
- **Advanced materials.** Lessons 6–12 are drafted. Both starter archives are at 0.1.1. CI has checked the Bioconductor examples, assemblyQC package, and Shiny server behavior. Original code uses MIT. Original lessons and synthetic data use CC BY 4.0. [Release status](IMPLEMENTATION_PLAN.md#delivery-record) · [License scope](LICENSE.md)

## Decisions to revisit

| Item | When to resume |
|---|---|
| Learner timing | Deferred until a learner is available. Course development can proceed. Use the original course as the planning reference for the expected student level. Each lesson occupied a 90-minute class, with occasional homework. |
| Student VPS | After provisioning, repeat the pilot over Positron Remote SSH. The planned Debian baseline is 4 vCPU, 8 GiB RAM, and about 80 GB free SSD. [VPS acceptance guide](docs/vps-requirements.md) |
| Teaching release | Instructor review remains open for pacing, grading, and private submission. The first tagged starter release also awaits approval. [Release procedure](README.md#teaching-materials-and-releases) |
