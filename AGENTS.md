# Repository Guidelines

## Project structure

This checkout contains the [course specification](PRD_R_for_Biologists.md) for a Quarto-based R course for biologists. Start with section 16 to identify the current milestone and its acceptance criteria. The current phase is M2R, content depth (see section 20.1). The legacy course is a read-only reference.

Create directories as their first content lands. The proposed layout places lesson sources in `website/lessons/`, browser exercises in `website/exercises/`, and shared images in `website/assets/`. Keep downloadable student projects in `starters/` so they can run independently of the website. Place packaging and validation scripts in `scripts/` and their test inputs in `tests/fixtures/`.

## Local development and validation

Follow the build contract in section 12.4. Run these commands from the repository root:

1. `scripts/check_all.sh` takes a few seconds. It lints the sources (`scripts/lint_content.py`), validates metadata, checks every exercise's hidden solution against its check (`scripts/check_exercises.py`), and runs the R examples.
2. `scripts/check_all.sh full` also packages the starters, renders the site, and checks links, anchors, archives and slide overflow.
3. `scripts/check_all.sh browser` also runs the student-journey browser test. Run `scripts/setup_test_env.sh` once to create `.venv-test`.
   Add `--engine chromium` while working; run both browsers (the default) before publishing. Add `--resume` to skip every step that already passed on the same inputs: after a fix, only the steps that depend on the changed files run again, and if only page text changed, only those pages are rendered. Step state is kept in `.check-state/`; the site renders with Quarto's freeze (`website/_freeze/`), which is discarded when data or settings under `website/` change.
4. Use `quarto preview website` to inspect lessons while editing. Use `.venv-test/bin/python tests/screenshot.py` to capture rendered sections or slides for review.
5. Run `scripts/publish.sh [site paths]` to push `main`, run the Pages deploy, and check the published pages.

Claude Code hooks in `.claude/settings.json` do three things:
- lint each edited page;
- block edits to the legacy course;
- block bare `git push`.

The `course-module` skill in `.claude/skills/` describes how to build a module.

## Classroom server

Change the classroom server only by running scripts from `classroom/` in its checkout (`/srv/r-course/course`), and add an entry for every change to [the server log](docs/server-log.md). If a change needs a command that no script contains, add it to a script first. After changing an R environment on the server, export its lock file to `classroom/locks/`.

## Authoring conventions

Design each module from the module contract in PRD section 6.3 and its concept list in [the concept inventory](docs/concept-inventory.md). Read the legacy lectures and assignments listed there (read-only). Cover every concept they teach, at the same depth or deeper. Write the Concepts guide for a student learning alone: explain what, why, when and how each concept fails, with small runnable examples. Keep audit-style reasoning for the case study and exercises. Label concepts as write, read or aware, and choose manual or agent-assisted practice according to the PRD. Rewrite legacy prose, examples and data rather than copying them, but do not drop legacy topics without recording the reason in the inventory.

Name lessons with a two-digit sequence and a hyphenated topic, such as `01-r-fundamentals.qmd`. Link to other pages using relative `.qmd` paths so navigation works under the GitHub Pages project URL. Follow the two-space YAML indentation in the specification. Keep generated site output out of source control.

## Testing expectations

For student R packages, place behavior-focused tests in `tests/testthat/test-<topic>.R` and run `devtools::test()` from the package root. Use `stopifnot()` for simple script invariants. Test each downloadable starter by extracting it outside the checkout and following its README with the bundled data.

## Commits and pull requests

Use small, reviewable commits with an action-oriented subject such as `Add bacterial growth starter`. In a pull request, identify the milestone or requirement, describe the student-facing change, and list the checks run and any checks still pending.

Develop in small local commits and validate course changes locally. Group related changes into a substantial course update before pushing to GitHub. Run the Pages publishing workflow once for the batch.
