# The Track design

The website's design, layered over the original stylesheet (`website/course.css`). It is switched on by the `track` profile at the top of `website/_quarto.yml`. The original "Herbarium" design is retired as a working alternative (decision D2 in [the navigation plan](../navigation-plan.md)): `course.css` stays because Track builds on it, but pages are no longer checked without Track.

To look at a page while editing: `quarto preview website`.

## The idea

The course is drawn the way a genome browser draws a gene. Magenta (`--trk-here`) always means "you are here". Blue is a block, ink is text and the capstone. Do not use magenta for decoration, in the pages or in figures.

Four rules from [the navigation brief](../navigation-redesign.md):

- **One look, one meaning.** Numbered tiles are modules (and E1–E10 extensions after a gap).
- **One action.** Every tile and block is a link to a page.
- **One position.** The module strip, the part tabs and the compact bar are in the same place on every module page.
- **One name.** Modules, Practice, Concepts, Foundations; module pages are titled "Module 1 · title", extensions "E1 · title".

## What each page gets

| Page | Navigation | Built from |
|---|---|---|
| Every module overview and part page, extensions and the capstone | Module strip, part tabs (Overview first), compact bar, previous/next | `course.yml`, the numbered part cards of the module page |
| Module overview | The week as linked blocks; one list of parts grouped by *Before class*, *In class*, *After class*, *For revision*; "Your week" folded into "Week plan in detail" | `course.yml`, the cards and their first `[tag]{.part-tag}` |
| Long part pages (Concepts, Practice, and others with 4 or more `##` sections) | "Section 3 of 18: name", a progress line, a Sections menu on screens without "On this page"; labels in "On this page" | `##` headings; `[Write]{.level-w}` labels on Concepts; the `**Core**` mark on Practice |
| Home page | Course map whose tiles open the modules | `course.yml`, `home()` in `track.lua` |
| Project, reference, setup and assessment subpages | Breadcrumb to the menu page, menu item marked | the page's folder |

Previous/next follows the part order without the slides (a reveal.js page has no links of its own). The last part leads to the next module's overview, and module 12 to the capstone. Extensions keep previous/next inside the extension.

Solved exercises are kept in the browser under `track-solved:<page>`. Do not change that key: students would lose their marks.

## Files

| File | Purpose |
|---|---|
| `website/_quarto-track.yml` | The profile. Adds the filter and nothing else. |
| `website/_track/track.lua` | Builds all navigation at render time and links the style and script |
| `website/_track/track.css` | The look. Colours and fonts are variables at the top. |
| `website/_track/track.js` | Reading position in the compact bar, solved exercises, labels in "On this page" |
| `website/_track/course.yml` | Short labels, home page questions, minutes of each week, the extension tiles |
| `website/slides.scss` | The class slides in Track colours and fonts |
| `scripts/figures/svgkit.py` | Track colours for the Mental models figures |
| `tests/check_track.py` | Checks all of the above without webR |

## When you edit the course

- **A page's sections, exercises, parts or titles:** nothing to do. The navigation follows the page.
- **The order, names or titles of parts:** the numbered cards of the module page set the tabs and previous/next. Then run `python3 scripts/build_sidebar.py` so that the sidebar follows.
- **A "Next" sentence at the end of a page** must point where the next arrow points. `scripts/lint_content.py` checks it.
- **Number of exercises or the core time of a practice set:** the module page's Practice card says how many graded exercises there are ("Fifteen exercises…"), and the practice page's `core_minutes` must equal the card's "N min Core". Lint checks both, and the card times against `course.yml`. An ungraded task starts its label with *Investigate ·*, *Not graded* or *Ungraded*; the bar counts it apart.
- **Minutes in a "Your week" table:** change `course.yml` too. The render stops if a class does not add up to 90 minutes or the time after class to 120, and `check_track.py` compares the numbers with the table.
- **A new module or a new kind of part in the week:** add it to `course.yml`, and a new kind also to `KIND` in `track.lua`. A new extension goes under `extensions:`.
- **A module page must open with its question or claim in bold.** The filter shows that sentence under the title.
- **Home page:** the design replaces the introduction, "Start here" and the course map of `index.qmd`, and keeps "Why R?" and "Projects you will build". Text changed in the replaced sections must also be changed in `home()` in `track.lua`.
- **Rendering single pages** (`check_all.sh --resume`) does not refresh the tabs, previous/next or home page of other pages. Render the whole site before publishing.
- **Freeze:** a change to `.css`, `.scss`, `.js`, `.lua` or image files re-renders the site but keeps the frozen R results. A Lua filter that rewrites R code would need `rm -rf website/_freeze`.
