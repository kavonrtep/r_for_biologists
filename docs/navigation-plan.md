# Navigation redesign: implementation plan

Plan for [the navigation brief](navigation-redesign.md), together with the open items left from importing the Track design (25 December 2026, commit `8e1a28d`).

## Decisions (accepted 25 December 2026)

| # | Question | Recommendation |
|---|---|---|
| D1 | What does a module tile on the home page do? (brief, section 5) | **A: open the module.** Every tile then behaves the same. The module page already shows what the preview shows. |
| D2 | Should the original "Herbarium" design stay switchable? | **Retire it as a working alternative.** The redesign changes shared sources: the part order on the module pages, the sidebar and labels. Keeping Herbarium equal to Track would double the work. Its two known faults (card icons shifted by one, two E2 pages 3 px too wide) would then be dropped rather than fixed. `course.css` stays, because Track is built on top of it. |
| D3 | Recolour the Mental models drawings, the gallery figures and the slides to Track's colours? | **Yes, in phase 5.** The design is now published, so it counts as confirmed. The brief already asks for the slides (3.8). |

## Principles for the work

- **One source for structure.** `track.lua` already reads each module's part cards and `_track/course.yml`. The new header, the progress line, previous/next and the extension strip are all built there from the same data. Hard-coded lists are not repeated in pages.
- **Pages keep their content.** Change the order of the part cards and the visible labels only. URLs and section anchors stay.
- **Links first, scripts second.** Every piece of navigation is an ordinary link in the HTML. JavaScript only adds the compact sticky header, the "Section 3 of 18" text and the solved marks.
- **Checks while working:** Chromium only. CSS and JS fixes are tried on a copy of the built site. Both browsers are run once at the end of each phase.

## Phase 0: faster checks (from the "later" list)

Done first, because every later phase depends on them.

1. **Keep the freeze cache for style files.** In `scripts/check_state.py`, leave `.css`, `.scss`, `.js` and `.lua` under `website/` out of the `freeze` inputs. They still trigger a re-render, but the cached R results are reused. A Lua filter that changes R code would need a manual `rm -rf website/_freeze`; say so in the script comment and in `docs/design/track.md`. Measure the render time before and after.
2. **Run both browsers in parallel.** `check_all.sh` starts the Chromium and Firefox journeys, and the two `check_track.py` engines, as parallel jobs with separate logs. It waits for both and reports each result. First check that `site_server.py` picks a free port for each process and that the downloads go to separate folders.

*Done when* a style-only change followed by `check_all.sh browser --resume` takes clearly less than the current 25 minutes, and a deliberately broken test in one engine still fails the run.

## Phase 1: small fixes (brief, priority 3)

1. Add `overflow-y: hidden` to `.trk-week .trk-scroll`, which removes the vertical scrollbar beside the timeline.
2. The "In Positron" note runs into the sentence after it. Find where the label is made (`_lesson-context.lua` or the include) and put it on its own line, or add a separator.
3. On phones, show the part tabs as one row that scrolls sideways, with the current tab scrolled into view. This uses the same code as the module strip.
4. Fix the 0.3 s overlap of the section track and the header (from the import). The compact header in phase 2 replaces this code, so this is only a check that phase 2 does not bring the overlap back.

*Done when* the screenshots show no scrollbar, a separate Positron label and one row of tabs at 390 px.

## Phase 2: one navigation system (brief 3.1–3.3)

Built in general form, but reviewed on module 1 first: screenshots of the overview page, Concepts, Practice, Case study and the phone views. Nothing is published until phase 3 is finished as well.

1. **Shared module header** (`module_strip()`, `part_tabs()`, `Pandoc()`):
   - The module strip and the part tabs appear on the module page and on every part page.
   - **Overview** becomes the first tab.
   - The current module and part get `aria-current="page"` and are marked by more than colour (underline or weight).
   - Each module tile gets its name as `aria-label` and `title`.
   - The breadcrumb is removed on these pages, which also removes the wrong section link (2.4).
2. **Compact sticky header** (`track.css`, `place()` in `track.js`): after scrolling, it shows `[1] Concepts › 3. Arithmetic` with the progress line. The tile and the part name are links. Without JavaScript the full header stays at the top and nothing is sticky.
3. **Sections are not tiles any more** (`guide_track()`, `exercise_track()`):
   - The tile tracks are replaced by a thin progress line and "Section 3 of 18: name" or "Exercise 3 of 16: name".
   - "On this page" is the only full list. Write/Read/Aware, core/extra and solved marks move into it, as text or icons as well as colour.
   - Where Quarto hides "On this page" on small screens, a collapsible "Sections" menu in the header gives the same list.
   - Solved exercises keep the `track-solved:<page>` key, so marks saved before the change still show.
4. **Every tile is a link** (`week_track()`, `hub()`, `home()`, the panel code in `track.js`):
   - Timeline tiles open their part. The panel switching is removed.
   - Under the timeline there is one list of parts, grouped as *Before class*, *In class*, *After class* and *For revision*, with the descriptions from the cards.
   - The "Your week" table moves into a collapsed block, "Week plan in detail". It stays in the source, because `check_track.py` compares its minutes.
   - On the home page, after D1, the tiles open their modules. The preview code is removed.
5. **Tests:**
   - Rewrite `check_track.py`:
     - tiles are links, with the expected `href` and `aria-current`;
     - after scrolling, the compact header names the right part and section;
     - solved marks show in "On this page" and survive a reload, including a key saved in the old format;
     - every page works without JavaScript and fits in 320 px.
   - `check_browser.py` opens parts through `.module-parts` links. Point it at the new part list, or keep that class on it.

## Phase 3: order, previous/next, menu and names (brief 3.4–3.7)

1. **One order of parts:** Overview → Concepts → Slides → Practice → Case study → Mental models → Assignment → Summary.
   - Reorder the cards in all 12 `lessons/NN-*.qmd`. Renumber the "N ·" titles and check that the week-table text still agrees.
   - Reorder the sidebar entries in `_quarto.yml`.
   - The timeline keeps the real class schedule.
2. **Previous and next** are built in `track.lua`, which replaces Quarto's links on module pages only:
   - The chain is the order above without Slides.
   - The last part links to the next module's overview: "Next: Module 2 · Data structures, files and import".
   - A link that crosses into another module carries the module name.
   - Quarto's own links stay on the other pages.
3. **"Next" sentences:**
   - `grep` the endings of case studies, Mental models and summaries.
   - Rewrite every sentence that disagrees with the arrow. Modules 1, 2 and 12 are known to.
   - Add a small check, in `lint_content.py` or `check_track.py`, that the target of a final "Next" link is the page the arrow points to.
4. **Main menu:**
   - Remove *Exercises* from the navbar. `exercises/index.qmd` and all practice URLs stay.
   - Add the time and difficulty of each practice set to the module table on `lessons/index.qmd`.
   - Correct the sentence about modules 8–12 on the Exercises page.
   - Project and reference pages get the right menu item highlighted and a breadcrumb such as "Projects › …". Use a Lua or JS rule keyed on the folder, since these pages are not in a sidebar.
5. **Names** (labels only, URLs unchanged):
   - Lessons → **Modules**, Exercises → **Practice**, Concepts guide → **Concepts**, R fundamentals → **Foundations**.
   - Every module heading shows its number. Modules are numbered the same way in the sidebar.
   - Update the browser tests that look for the old link texts (`how the course works`, `module 1`, the Lessons rows).

*Done when* the brief's checklist items on order, next, menu and names are ticked, and a script can follow "next" from module 1 Overview to module 12 Overview.

**Publish** after phase 3: both browsers, the full check, then `scripts/publish.sh` for the home page, a module page, a part page and a practice page.

## Phase 4: extensions and capstone (brief 3.8)

1. `course.yml` gets an `extensions:` list (E1, E2, E3, E4, E10) and a capstone entry. The strip shows them after tile 12, separated by a gap and a label.
2. Extension pages and capstone pages use the same header. Tabs are shown only for the parts that exist; extensions have no Slides or Mental models.
3. Previous/next for extensions stays inside each extension and does not lead into module 1.
4. Extend `check_track.py` to cover the extension and capstone headers.

## Phase 5: slides and figures in Track colours (D3)

1. **Slides:**
   - Move `slides.scss` to Track's colours and fonts.
   - Make "Back to module" visible on every slide.
   - Run the slide overflow check: the new fonts have different widths, and some slides may need `{.smaller}` or a split.
2. **Figures:**
   - Move the palette in `scripts/figures/svgkit.py` to Track's colours, then redraw all Mental models figures with their scripts and look at the PNGs.
   - Recolour the gallery figures on the home page and the course map in the same way.
   - Check that nothing in the drawings uses magenta, because magenta means "you are here".
3. **Publish.**

## Phase 6: records

- Update `docs/design/track.md`: new behaviour, extension entries, the part order, the freeze rule from phase 0, and Herbarium retired (D2).
- Update the `course-module` skill: the order of the part cards, the Overview tab, the "Next" rule and the "Week plan in detail" block.
- Add an entry to `IMPLEMENTATION_PLAN.md`, and tick the brief's checklist in `navigation-redesign.md`.

## Other open items, not part of this plan

- Mental models for extension modules E1–E4 and E10 (deferred). Better done after phase 4, so the pages are written for the new header.
- The module 1 time budget, raised earlier and not decided.
- Assignment repositories have no `.vscode/settings.json`.
- Whether the classroom server's practice folders need updating after these publishes. This would be done only through the `classroom/` scripts, with a log entry.
- Update `docs/reviews` and `IMPLEMENTATION_PLAN.md` for the Mental models work.

## Order and size

| Phase | Size | Review point |
|---|---|---|
| 0 Faster checks | small | timing before and after |
| 1 Small fixes | small | screenshots |
| 2 One navigation system | **large** | module 1 screenshots before the other modules |
| 3 Order, next, menu, names | medium | "next" walk; then publish |
| 4 Extensions and capstone | medium | screenshots |
| 5 Slides and figures | medium | slide deck and figure PNGs; then publish |
| 6 Records | small | none |
