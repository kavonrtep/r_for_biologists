# R for Biologists: navigation redesign brief

- **Site:** <https://kavonrtep.github.io/r_for_biologists/>
- **Source:** <https://github.com/kavonrtep/r_for_biologists> (Quarto website in `website/`)
- **Reviewed:** 25 December 2026, commit `8e1a28d`
- **Basis:** module 1 in full, a sample of the other page types, and the source of the Track design

## 1. Goal

A student should be able to answer three questions on any page, without scrolling back up:

1. Which module am I in?
2. Which part of the module is this?
3. What comes next?

The visual style (blue tiles, magenta for "you are here", typography) is good and stays. This brief changes how the navigation behaves, not how the site looks.

### Design rules

- **One look, one meaning.** Numbered tiles always stand for modules.
- **One action.** A tile is always a link to a page.
- **One position.** Modules, parts and sections always appear in the same order in the same place.
- **One name.** Each thing has the same name in menus, headings and text.

## 2. Problems

### 2.1 The same tile does different things

| Where | What the tiles mean | What a click does |
|---|---|---|
| Home page | modules 1–12 | opens a preview below |
| Module page, top strip | modules 1–12 | opens the module |
| Module page, timeline | parts of the module | changes the panel below |
| Concepts | sections (1–18 in module 1) | scrolls the page |
| Practice | exercises (1–16 in module 1) | scrolls the page |

A magenta "1" means module 1 on the module page and section 1 on Concepts. On the module page, the "Case study" tile changes a panel, while the "Case study" link below it opens the page.

### 2.2 Navigation changes between levels

- The module page has the module strip but no part tabs.
- Part pages have tabs but no module strip.
- On Concepts and Practice, only the section tiles are sticky. After scrolling, the module and part are no longer visible.
- The Lessons index, extension overviews and capstone pages use a left sidebar instead.
- Slides use the older green theme (`slides.scss`) and have no part tabs.

### 2.3 Repeated content

- The module page lists its parts three times: timeline, numbered list and "Your week" table. Slides are 7th in the list but second in the module 1 timeline.
- The section tiles on Concepts and Practice repeat "On this page".
- Exercises is nearly the same table as Lessons. Opening a practice set from it moves the menu highlight to Lessons.

### 2.4 Wrong or missing signposts

- The section breadcrumb opens the first module of the section. In module 12, "Research software" opens module 11.
- The previous/next chain leads to Slides, which has no next link, so it stops before the next module.
- In modules 1, 2 and 12, the case study text sends the reader to the assignment, but the next arrow goes to Mental models.
- Individual project pages and the glossary have no breadcrumb and no highlighted menu item.
- The Exercises introduction sends modules 8–12 to the Lessons guide, although their practice sets now exist.

## 3. Required changes

### Priority 1: one consistent navigation system

#### 3.1 Shared module header

Show the same header on every module overview and every part page.

```text
[1] [2] [3] [4] [5] [6] [7] [8] [9] [10] [11] [12]      modules
Module 1: R, objects and vectors
Overview  Concepts  Slides  Practice  Case study  Mental models  Assignment  Summary
=====-----------------------------  Section 3 of 18: Arithmetic   (long pages only)
```

- Add **Overview** as the first tab. It links to the module page.
- Mark the current module and the current part in magenta, with `aria-current="page"`.
- Give each module tile its name as an accessible label and a tooltip.
- After scrolling, keep a compact version on screen: `[1] Concepts › 3. Arithmetic`, plus the progress line. The module tile and part name in it are links.
- Remove the breadcrumb from these pages, because the header replaces it. This also removes the wrong section link.

*Where:* `module_strip()`, `part_tabs()` and `Pandoc()` in `website/_track/track.lua`; sticky rules in `track.css`; `place()` in `track.js`.

#### 3.2 Sections are no longer numbered tiles

- Replace the section and exercise tiles with a thin progress line and the text "Section 3 of 18: name" or "Exercise 3 of 16: name".
- Use "On this page" as the only full list of sections.
- Move the information the tiles carried into that list: Write/Read/Aware on Concepts; core/extra and solved on Practice.
- Where "On this page" is hidden on small screens, provide the same list in a collapsible menu.
- Keep the existing `localStorage` key (`track-solved:<page>`), so students do not lose their progress.

*Where:* `guide_track()` and `exercise_track()` in `track.lua`; the section code in `track.js`.

#### 3.3 Every tile is a link

- **Module page:** keep the timeline, but each tile opens its part. Remove the panel switching.
- Below the timeline, show one list of parts grouped as *Before class*, *In class*, *After class* and *For revision*, with the descriptions now in the panel.
- Move the "Your week" table into a collapsed block, "Week plan in detail". It has instructions that appear nowhere else, so do not delete it.
- **Home page:** each module tile opens its module. See the open decision in section 5.

*Where:* `week_track()`, `hub()` and `home()` in `track.lua`; the panel code in `track.js`.

### Priority 2: structure and names

#### 3.4 One order of parts

Use this order in the tabs, lists and sidebar:

**Overview → Concepts → Slides → Practice → Case study → Mental models → Assignment → Summary**

- The timeline still follows the real class schedule, so a part can appear there twice. In modules 11 and 12 the assignment starts in class.
- The tab order comes from the numbered cards in `lessons/*.qmd`. The previous/next order comes from the sidebar in `_quarto.yml`. Change both.

#### 3.5 Previous and next

- Keep Slides in the tabs, but leave it out of the previous/next chain, because a reveal.js page has no such links.
- The last part leads to the next module: "Next: Module 2 · Data structures, files and import".
- Include the module name whenever a previous/next link crosses into another module.
- Make "Next" sentences at the end of pages agree with the arrow.

#### 3.6 Main menu

- Remove **Exercises** from the menu. Keep `/exercises/` and all practice addresses working.
- Move the time and difficulty of each practice set to the module table.
- Correct the outdated sentence about modules 8–12.
- Highlight the parent menu item on individual project and reference pages, and add a breadcrumb such as "Projects › From growth curves to a reproducible report".

#### 3.7 Names

| Now | Use |
|---|---|
| Lessons / modules | **Modules** |
| Exercises / Practice | **Practice** |
| Concepts guide / Concepts | **Concepts** |
| R fundamentals / Foundations | **Foundations** |

- Show the module number in the heading of each module page.
- Number all modules the same way. In the sidebar, 9–12 have numbers and 1–8 do not.
- Change visible labels only. Keep the existing URLs.

#### 3.8 Extensions, capstone and slides

- Give extension modules and capstone pages the same header. Add `E1`, `E2`, `E3`, `E4`, `E10` and `Capstone` after tile 12, visually separated.
- Extensions have no Slides or Mental models. Show only the tabs that exist.
- Update the slides to the Track colours and fonts, and make "Back to module" easy to see.

### Priority 3: small fixes

| Problem | Fix |
|---|---|
| Vertical scrollbar beside the module timeline | The content is 1 px taller than its box, and `overflow-x: auto` makes the vertical axis scrollable too. Add `overflow-y: hidden` to `.trk-week .trk-scroll`. |
| "In Positron This page's code is…" | The label runs into the sentence. Add a separator or put the label on its own line. |
| Navigation fills about half of the first phone screen on Concepts | Show the part tabs as one horizontally scrolling row, with the current tab in view. |

## 4. Technical constraints

- **Tests:** `tests/check_track.py` and `tests/check_browser.py` test the current behaviour. Update them together with the design. In particular:
  - `check_track.py` expects home and timeline tiles to open panels, and `.trk-sections` tiles to mark the reading position.
  - `check_track.py` compares the minutes in `_track/course.yml` with the "Your week" table, so keep that table in the source.
  - `check_browser.py` opens parts through links in `.module-parts`.
- **Source of the part list:** `overview()` in `track.lua` reads the numbered cards in each module page. Keep their format, or change the parser too.
- **Without JavaScript:** all navigation must still work as ordinary links.
- **Small screens:** no page may be wider than 320 px. An existing test checks this.
- **Accessibility:** keep `aria-current`, visible keyboard focus and descriptive labels. Do not show state by colour alone.
- **Old links:** existing page addresses must keep working. Section anchors in the text must not change.

## 5. Open decision

**What should a module tile on the home page do?**

- **A (recommended):** open the module directly. All tiles then behave the same. The preview is lost, but the module page shows the same information.
- **B:** keep the preview. The tiles must then look clearly different from the linking tiles.

Please confirm with the site owner before starting 3.3.

## 6. Acceptance checklist

Done on 25 December 2026; the items are tested in `tests/check_track.py`, `tests/check_browser.py` and `scripts/lint_content.py`.

- [x] Every module overview and part page shows the module tiles and part tabs in the same place (Slides excepted).
- [x] The module and part are visible after scrolling on Concepts and Practice.
- [x] Numbered tiles are used only for modules, and extensions in the same strip.
- [x] Clicking any tile opens a page (home page: according to section 5).
- [x] The module page has one visible list of its parts.
- [x] A reader can go from module 1 Overview to module 2 Overview using only "next".
- [x] No "Next" sentence contradicts its arrow.
- [x] No breadcrumb or section link opens an unrelated module.
- [x] Extension and capstone pages use the same header as core modules.
- [x] Menu and page names follow the table in 3.7.
- [x] Solved exercises saved before the change are still marked.
- [x] Old URLs work, and the site is usable at 320 px and without JavaScript.
- [x] `scripts/check_all.sh` passes with the updated tests.

## 7. Suggested order of work

1. Small fixes (priority 3).
2. Shared header, progress line and linking tiles (3.1–3.3), first on module 1 for review.
3. The same on modules 2–12, with updated tests.
4. Order, previous/next, menu and names (3.4–3.7).
5. Extensions, capstone and slides (3.8).
