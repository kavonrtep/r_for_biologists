---
name: course-module
description: Build or revise a module of the R for Biologists course in the full module contract (hub, Concepts guide, practice, case study, assignment with starter, summary, slides), with its navigation, tests and records. Use when asked to start, write, expand or review a course module (for example "start module 3"), or to add exercises, a case study or slides to one.
---

# Build a course module

The canonical example is module 02: `website/lessons/02-data-structures.qmd` and the files in `website/lessons/02-data-structures/`, `website/exercises/data-checks.qmd`, `starters/seed-germination/`, `docs/reviews/module-02.md`. Copy its structure and front matter; do not reinvent them.

## 1. Read first

- `docs/concept-inventory.md`, the module's section: every row must be covered at its level (W write, R read, A aware). Add rows here, never silently drop them.
- The legacy material listed in that section, in `/home/petr/workspace/r_intro` (read-only; a hook blocks edits). Cover every legacy topic at the same depth or deeper, in rewritten prose with new, invented data.
- The current draft lesson and its exercise page, and what `tests/check_browser.py` expects from them (`grep -n` the page title, exercise ids and link texts).
- PRD section 6.3 (module contract and time budget): 60 min before class, 90 min class, 2 hours after.

## 2. Order of work

1. **Design the data in R first.** Write the case-study and assignment data and the full analysis as a scratch R script and run it. Every number that will appear in prose comes from this output. Make the data produce the intended teaching problems (and realistic biology).
2. **Concepts guide** `lessons/NN-topic/concepts.qmd`: one `##` section per concept, a level badge under each heading, what / why / when it fails / how, runnable `{webr}` cells, predict prompts, `#| error: true` cells for deliberate errors, 3-5 "Check yourself" collapsed callouts.
3. **Case study** `case-study.qmd`: list data files under `resources:` and show each one with a collapsed preview right after the files are introduced (an `{r}` chunk with `#| echo: false`, `#| output: asis`, `source("../../_R/data_preview.R")`, `preview_csv("data/file.csv")`); one biological question, steps with Predict prompts, checks with `stopifnot()`, what-if-uncorrected, a "What to report" paragraph, 3 check-yourself callouts.
4. **Starter** `starters/<id>/` (README.md, TASKS.md, AGENTS.md, .gitignore, data/README.md, data files, scripts/check_setup.R, `.vscode/settings.json` choosing the course R; no other dot-files), registered in `manifests/projects.yml`, with a project page `website/projects/<id>.qmd` (renumber `catalogue_order`). Run the reference solution against it.
5. **Assignment** `assignment.qmd`, titled `Module N assignment: <task>`: table (starter repo `NN-name` on the server, **Where you work** `~/NN-name`, **Deadline**, assistance modes, hand-in files, a 2-hour **Stop point** row), tasks, success criteria, going further. Hand-in is `git push` to `/srv/r-course/git/ACCOUNT/NN-name.git`.
6. **Practice** `exercises/<id>.qmd`: about 15 graded exercises plus one ungraded investigate task and a Local practice list. Mark 8–9 of them as the required path by starting their label line with `**Core** · ` (about 30 minutes in total), say so in the intro paragraph, and put the same minutes in `core_minutes:` (it must equal the week's practice time in `course.yml`). Every exercise starts with a label line; the ungraded one with `*Investigate · topic. Not graded.*`. The hub's Practice card names the number of graded exercises in words (lint checks it). Every exercise has its code, a hint, a check and a hidden solution cell. Keep existing exercise ids and messages that the browser test uses.
7. **Mental models** `lessons/NN-topic/mental-models.qmd` (copy module 04 and module 10): 3–5 ideas behind the code that hold in any language, each one schematic in the style of the Posit cheatsheets plus one or two lines of text or bullets; at most two short `{webr}` cells; 4–5 pen-and-paper "Practise the thinking" callouts with short answers; an optional design note for the assignment; a "Further" line. Draw the figures with a script `scripts/figures/mental_models_NN.py` that imports `scripts/figures/svgkit.py` and writes `lessons/NN-topic/figures/*.svg`; take every number from R output of the module's own data. Hub card 5 · Mental models (After class, 20 min), a week-table line, a pointer in the assignment intro, a slide or two reusing the figures, and a row in `reference/mental-models.qmd`.
8. **Summary** `summary.qmd`: cheat-sheet tables with levels, messages-and-symptoms table, "Can you…?" list linking Concepts anchors, further reading, Sources.
9. **Slides** `slides.qmd`: revealjs, about 20-25 slides: question, plan with minutes, key ideas with the predict pattern, case-study prompts, discussion, before next week.
10. **Hub** `lessons/NN-topic.qmd` (URL stays; files are numbered by module, old addresses keep a redirect via `aliases:`): `module: true`, `minutes: 270`, objectives, `status: review`, parts grid, week table, "A first look" with a static ```r block (run by check_examples), "Where this leads". The page opens with its question or claim in **bold**: the Track design shows it under the title.
11. **Navigation and records**: run `python3 scripts/build_sidebar.py` (the sidebar follows the cards), add the module to `website/_track/course.yml` (short label, question, minutes of the week; a capstone week under `capstone:` if it runs alongside), check its checklist, search (`module N assignment`) and context lines as described in `docs/design/track.md`, `website/lessons/index.qmd` text, `website/reference/original-lessons.qmd` title, inventory Now marks and note, `docs/reviews/module-NN.md`, `IMPLEMENTATION_PLAN.md`, browser-test journey for the module.

## 3. Conventions that prevent known problems

- **webR pages** need this front matter (live-html does not inherit site options), plus `{{< include ../../_extensions/r-wasm/live/_knitr.qmd >}}` after it (adjust `../` to depth):
  ```yaml
  format:
    live-html:
      theme: cosmo
      css: ../../course.css
      toc: true
      code-copy: true
      code-overflow: wrap
  engine: knitr
  webr:
    packages: [readr]   # only if needed; adds load time
    cell-options:
      autorun: true
  ```
  Exercise pages also set `live: show-solutions: false`.
- **Exercise blocks**: code cell `#| exercise: id`; `::: {.hint exercise="id"}`; check cell `#| check: true` returning `list(correct =, message =)` from `.result` / `.envir_result`; solution cell `#| solution: true` with the complete answer. Messages must not contain unescaped double quotes inside R strings.
- **Badges**: `[Write]{.level-w}`, `[Read]{.level-r}`, `[Aware]{.level-a}`. **Parts**: `::: {.module-parts}` with seven nested `::: {}` cards in this order: 1 · Concepts, 2 · Slides, 3 · Practice, 4 · Case study, 5 · Mental models, 6 · Assignment, 7 · Summary (copy module 11's hub). The order sets the part tabs and previous/next (Slides is skipped there). Each card: the title line `**N · [Title](link)**`; `[When]{.part-tag} [Time]{.part-tag}` taken from the week table (the first tag groups the card: Before class, In class…, After class, For revision); `[One sentence.]{.part-lead}`; 3–6 short topic bullets; an optional `[footnote]{.part-foot}`. The card titles are the only links in the block (the browser test counts them).
- **Names**: Modules, Practice, Concepts; in running text "the Concepts page" (never "Concepts guide"). A sentence that starts with "Next" at the end of a page must point where the next arrow points (lint checks it).
- **Tables**: a pipe inside table code is `<code>&#124;</code>`, never `\|`.
- **Links**: relative `.qmd` paths only; never `.html` or the published URL.
- **Design**: the site style ("Herbarium") lives in `website/course.css`; slides use `theme: [default, ../../slides.scss]` under `format: revealjs`. Do not add page-level colours or fonts.
- **Slides**: predict pattern = chunk with `#| eval: false`, then `. . .`, then the same code with `#| echo: false`. Crowded slide: add `{.smaller}` or split. Slides use `{r}` chunks; no files outside `tempfile()`.
- **Writing generated content**: write pages with the Write tool. If a script must generate text, save it as a file in the scratchpad first; never nest heredocs or put R strings with escaped quotes inside Python string literals.
- **webR differs from desktop R**: it sorts text in the C locale (capitals first: `NaCl` before `control`, `SOS1` before `sos1`). Never let prose depend on the default order of strings, factor levels or `table()` rows; set levels explicitly, or check the browser output with `tests/screenshot.py`.
- **Regexes over qmd**: with `re.S`, use `[^\n]*` for option lines. Prefer `scripts/course_qmd.py` (`cells`, `exercises`, `front_matter`).
- **Prose**: British spelling, plain words, short paragraphs; a student learning alone must be able to follow the Concepts guide.

## 4. Checks

- After edits a hook lints each page automatically; fix what it reports.
- While writing: `scripts/check_all.sh` (seconds: lint, metadata, exercise solutions, R examples).
- Before committing a part: `scripts/check_all.sh full` (render, site links, slide overflow).
- Before publishing: `scripts/check_all.sh browser` (adds the student journey, about 6 minutes per browser, in Chromium and Firefox).
- After fixing a failure, add `--resume`: steps whose inputs did not change are skipped, and a text-only page edit renders only that page. While iterating, `--engine chromium` halves the browser step.
- Visual review: `.venv-test/bin/python tests/screenshot.py OUTDIR lessons/NN-topic/case-study.html#section-id lessons/NN-topic/slides.html@5`, then Read the PNGs.
- Check that every number quoted in prose matches the R output.

## 5. Commit and publish

Small local commits with action-oriented subjects (starter; Concepts and case study; remaining parts with navigation and tests; records). Publish once per finished module with `scripts/publish.sh lessons/NN-topic.html lessons/NN-topic/slides.html` (pushes, runs the Pages dispatch deploy, waits and checks the URLs). End commit messages with the attribution trailer from the system reminder.
