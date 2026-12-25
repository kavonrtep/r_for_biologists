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
| Every module overview and part page, extensions and the capstone | Module strip; one sticky row with the module's short name, the part tabs (Overview first), the reading position, the Sections menu and *All modules*; previous/next. Below 1050 px the tabs become a module menu and a part menu; below 900 px the strip goes | `course.yml`, the numbered part cards of the module page |
| Module overview | The week as linked blocks; one list of parts grouped by *Before class*, *In class*, *After class*, *For revision*; "Your week" folded into "Week plan in detail" | `course.yml`, the cards and their first `[tag]{.part-tag}` |
| Long part pages (Concepts, Practice, and others with 4 or more `##` sections) | "Section 3 of 18: name", a progress line, a Sections menu on screens without "On this page"; labels in "On this page" | `##` headings; `[Write]{.level-w}` labels on Concepts; the `**Core**` mark on Practice |
| Module overview, modules 1–12 | *Checklist for the week* (folded): one row per activity of `course.yml`, ticked in the browser; *Capstone this week* on modules 6–12 | `course.yml` (`modules`, `capstone`) |
| Concepts, Case study, Practice, Summary | One context line before the pager (Concepts: the slides in class; Case study: finish the core practice, then Mental models; Practice: then Mental models; Summary: the week's checklist). Summary pages of modules 6–12 repeat the capstone box | `context_line()` in `track.lua` |
| Practice pages | *All exercises / Core only*, "N of 8 core exercises solved", a link to the first unsolved core exercise | the `**Core**` mark, `track-solved:<page>` |
| Capstone page | Milestone table with anchors `#week-6` … `#week-12`, `#final-session` | `course.yml` (`capstone`, `capstone_final`), `milestone_table()` |
| Project pages used by an assignment | "Taking the course? … your copy is already on the server as `~/repo`" above the ZIP | the assignment table's Starter row |
| Home page | Course map whose tiles open the modules; *Continue reading* when the browser remembers a page | `course.yml`, `home()` and `reading_pages()` in `track.lua` |
| Project, reference, setup and assessment subpages | Breadcrumb to the menu page, menu item marked | the page's folder |

Previous/next follows the part order without the slides (a reveal.js page has no links of its own). The last part leads to the next module's overview, and module 12 to the capstone. Extensions keep previous/next inside the extension.

Solved exercises are kept in the browser under `track-solved:<page>`. Do not change that key: students would lose their marks.

The reading position, the recent pages and the checklist ticks are kept under `r_for_biologists:progress:v1` (`{version, last, recent, checked}`). Checklist ids are `<module stem>/<phase>/<part>` (a repeated part gets `-2`), and resume entries name a page and an `##` anchor. Renaming a heading anchor, a part or a module stem therefore forgets those marks; the home panel ignores pages it no longer knows. Nothing is sent anywhere, and everything still works with storage blocked.

Search: `scripts/search_aliases.py` runs after every render and puts one entry per module part at the top of `_site/search.json` ("module 1 assignment", "M1 homework", "week 01 concepts"…), so the course page comes before a project page of the same name. Assignment titles start with "Module N assignment:". `check_track.py` types the queries into the real search box.

## Files

| File | Purpose |
|---|---|
| `website/_quarto-track.yml` | The profile. Adds the filter and nothing else. |
| `website/_track/track.lua` | Builds all navigation at render time and links the style and script |
| `website/_track/track.css` | The look. Colours and fonts are variables at the top. |
| `website/_track/track.js` | Reading position, menus, solved exercises and core practice, labels in "On this page", continue reading, checklist |
| `scripts/search_aliases.py` | Direct search matches for module parts (post-render) |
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
- **Capstone milestones:** edit `capstone:` in `course.yml` (week, hours, evidence, who, remind). The render stops unless the hours add up to 20; the capstone table, the module boxes and the summary boxes follow.
- **Where an assignment is worked and when it is due:** the *Where you work* and *Deadline* rows of each assignment table. The repository name in *Starter* also sets the "Taking the course?" box on the project page.
- **A new module or a new kind of part in the week:** add it to `course.yml`, and a new kind also to `KIND` in `track.lua`. A new extension goes under `extensions:`.
- **A module page must open with its question or claim in bold.** The filter shows that sentence under the title.
- **Home page:** the design replaces the introduction, "Start here" and the course map of `index.qmd`, and keeps "Why R?" and "Projects you will build". Text changed in the replaced sections must also be changed in `home()` in `track.lua`.
- **Rendering single pages** (`check_all.sh --resume`) does not refresh the tabs, previous/next or home page of other pages. Render the whole site before publishing.
- **Freeze:** a change to `.css`, `.scss`, `.js`, `.lua` or image files re-renders the site but keeps the frozen R results. A Lua filter that rewrites R code would need `rm -rf website/_freeze`.
