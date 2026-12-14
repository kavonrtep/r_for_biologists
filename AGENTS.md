# Repository Guidelines

## Project structure

This checkout contains the [course specification](PRD_R_for_Biologists.md) for a Quarto-based R course for biologists. Start with section 16 to identify the current milestone and its acceptance criteria. The legacy course is a read-only reference.

Create directories as their first content lands. The proposed layout places lesson sources in `website/lessons/`, browser exercises in `website/exercises/`, and shared images in `website/assets/`. Keep downloadable student projects in `starters/` so they can run independently of the website. Place packaging and validation scripts in `scripts/` and their test inputs in `tests/fixtures/`.

## Local development and validation

The site, scripts, and test suite have yet to be implemented. Section 12.4 specifies this planned workflow from the repository root:

1. Run `python3 scripts/validate_content.py` to check source metadata and links.
2. Run `python3 scripts/build_projects.py --target pages` to package downloadable starters.
3. Use `quarto preview website` to inspect lessons while editing.
4. Run `quarto render website`, then `python3 scripts/check_site.py --site website/_site` to verify the generated pages and resource paths.

## Authoring conventions

Use the PRD to design each lesson. Consult the original lectures for prerequisite knowledge, conceptual depth, and the level of work students could do in a class. Write the new lesson around a biological question, explain the programming concept with a worked example, and give students a result to predict and verify. Select manual practice and agent-assisted work according to the PRD and the learning objective. Avoid one-to-one migration of legacy slides, prose, or assignments.

Name lessons with a two-digit sequence and a hyphenated topic, such as `01-r-fundamentals.qmd`. Link to other pages using relative `.qmd` paths so navigation works under the GitHub Pages project URL. Follow the two-space YAML indentation in the specification. Keep generated site output out of source control.

## Testing expectations

For student R packages, place behavior-focused tests in `tests/testthat/test-<topic>.R` and run `devtools::test()` from the package root. Use `stopifnot()` for simple script invariants. Test each downloadable starter by extracting it outside the checkout and following its README with the bundled data.

## Commits and pull requests

This checkout has no accessible Git history to establish a commit format. Use small, reviewable commits with an action-oriented subject such as `Add bacterial growth starter`. In a pull request, identify the milestone or requirement, describe the student-facing change, and list the checks run and any checks still pending.

Develop in small local commits and validate course changes locally. Group related changes into a substantial course update before pushing to GitHub. Run the Pages publishing workflow once for the batch.
