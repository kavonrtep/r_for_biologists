# Repository Guidelines

## Project structure

This checkout contains the [course specification](PRD_R_for_Biologists.md) for a Quarto-based R course for biologists. Start with section 16 to identify the current milestone and its acceptance criteria. The current phase is M2R, content depth (see section 20.1). The legacy course is a read-only reference.

Create directories as their first content lands. The proposed layout places lesson sources in `website/lessons/`, browser exercises in `website/exercises/`, and shared images in `website/assets/`. Keep downloadable student projects in `starters/` so they can run independently of the website. Place packaging and validation scripts in `scripts/` and their test inputs in `tests/fixtures/`.

## Local development and validation

Follow the build contract in section 12.4 and run these commands from the repository root:

1. Run `python3 scripts/validate_content.py` to check source metadata and links.
2. Run `python3 scripts/build_projects.py --target pages` to package downloadable starters.
3. Use `quarto preview website` to inspect lessons while editing.
4. Run `quarto render website`, then `python3 scripts/check_site.py --site website/_site` to verify links and anchors, the public artifact, and archive checksums.

## Authoring conventions

Design each module from the module contract in PRD section 6.3 and its concept list in [the concept inventory](docs/concept-inventory.md). Read the legacy lectures and assignments listed there (read-only). Cover every concept they teach, at the same depth or deeper. Write the Concepts guide for a student learning alone: explain what, why, when and how each concept fails, with small runnable examples. Keep audit-style reasoning for the case study and exercises. Label concepts as write, read or aware, and choose manual or agent-assisted practice according to the PRD. Rewrite legacy prose, examples and data rather than copying them, but do not drop legacy topics without recording the reason in the inventory.

Name lessons with a two-digit sequence and a hyphenated topic, such as `01-r-fundamentals.qmd`. Link to other pages using relative `.qmd` paths so navigation works under the GitHub Pages project URL. Follow the two-space YAML indentation in the specification. Keep generated site output out of source control.

## Testing expectations

For student R packages, place behavior-focused tests in `tests/testthat/test-<topic>.R` and run `devtools::test()` from the package root. Use `stopifnot()` for simple script invariants. Test each downloadable starter by extracting it outside the checkout and following its README with the bundled data.

## Commits and pull requests

Use small, reviewable commits with an action-oriented subject such as `Add bacterial growth starter`. In a pull request, identify the milestone or requirement, describe the student-facing change, and list the checks run and any checks still pending.

Develop in small local commits and validate course changes locally. Group related changes into a substantial course update before pushing to GitHub. Run the Pages publishing workflow once for the batch.
