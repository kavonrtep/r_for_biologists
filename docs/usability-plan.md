# Plan: student usability (Codex brief) and a more compact desktop design

Sources: [the Codex brief](R_for_Biologists_Navigation_Codex.md) (25 December 2026, packages A–I) and the instructor's request to make the desktop design more compact. Written 25 December 2026 against commit `5c59833` plus the review record.

## 1. Where the brief stands against the current site

The brief was written against an older build (`fd1d2ea`). Since then the navigation redesign and its review fixes have shipped. Checked in the source today:

| Package | Still needed? | Notes |
|---|---|---|
| A · Starting point | **Yes** | *Start here* says students clone each assignment; Assignment 1 says it is already cloned. `classroom/create-assignment-repos.sh` pre-clones into `~/<assignment>`, so the assignment pages are right and *Start here* is wrong. The home button "Start here" jumps to `#start-here` while the menu opens `start-here.html`. Project pages have no link back to their assignment. The assignment table already has Starter, Assistance, You hand in and Stop point; it lacks a "where you work" line and the deadline source. |
| B · Search | **Yes** | Not yet reproduced; to be measured first. Assignment titles are "Assignment: plastid DNA…" with the module only in the subtitle. |
| C · Capstone this week | **Yes** | The milestone table in `capstone/index.qmd` (weeks 6–12, 20 h) is the only record. Nothing appears on the module pages. |
| D · Weekly sequence | **Partly** | The Next chain and its lint exist. Missing: contextual "In class: open the slides" and "Finish core practice" links. |
| E · Navigation beside Positron | **Partly** | The 320 px width and home map are fixed. Missing: an "All modules" menu with parts (jump from module 4 Practice to module 2 Concepts), and compact controls instead of two scrolling strips at 700–900 px. The home map should wrap on phones rather than scroll sideways. |
| F · Resume reading | **Yes** | New. |
| G · Weekly checklist | **Yes** | New. |
| H · Core practice filter | **Yes** | The solved marks and Core/Extra labels exist; no filter, core count or "continue". |
| I · Labels | **Yes** | Module 12 mentions E9 as if it existed; the E4→E10 jump is unexplained; assessment rules awaiting approval are not marked as such. |

## 2. Compact desktop design (instructor request)

At 1920 × 1080 (the typical student laptop; also checked at 1536 × 864, i.e. 125 % scaling) the first screen of a part page is almost all navigation and title:

| Element | Now | Proposed |
|---|---|---|
| Header rows above the text | 4: site menu, module strip, part tabs, a bar that only says "19 sections" | 3: the section count and Sections menu move into the right end of the tab row; the separate bar appears only once the tabs scroll away |
| Module strip | 40 px tiles, 12 px padding (≈ 64 px) | 30 px tiles, 6 px padding (≈ 42 px) |
| Part tabs | 44 px line height | 36 px |
| Page title (h1) | ≈ 70 px Extra Condensed, often two lines, large top margin | ≈ 44 px, smaller top margin; subtitle beside or tight under it |
| Section headings (h2) | ≈ 40 px | ≈ 30 px |
| Module page | Title, question, "Parts of this module" heading and week diagram fill the first screen | Smaller title and question; no separate heading above the diagram; tighter diagram |
| Home page | Hero title three lines of ≈ 70 px | One or two lines of ≈ 48 px; the course map visible without scrolling |

Body text size, line length and colours stay. Target: on a part page at 1920 × 1080 the text starts in the upper third of the screen; on a module page the week diagram and the first group of parts are visible.

This goes together with E: the header is reworked once, for compactness and for the "All modules" menu and the narrow-screen controls.

## 3. Order of work

Each step ends with the quick checks and a Chromium run; modules 1, 6 and 11 are the worked examples before a rule is applied to all modules, as the brief asks.

1. **Header and compactness (§2 + E).** Smaller strip, tabs and titles; section count in the tab row; an "All modules" disclosure (native `<details>` with real links: every module with its parts, the extensions and the capstone; current module open, current part marked). Below about 900 px the strip and tabs are replaced by two compact controls ("4 · Tidyverse ▾", "Practice ▾"). Home map: wrapping grid on phones, the timeline on desktop. Tests at 320, 390, 760, 800, 900, 1366 px and 200 % zoom; keyboard and Escape.
2. **A · Starting point.** Correct *Start here* (server repositories are pre-cloned; what works at once, what needs a server key, when to register for the AI service, when GitHub is needed; Mental models in the parts table; ends with "Start module 1"). Home button becomes "First steps"; the menu keeps "Start here". "Projects" becomes "Project library", with "For the course assignment: Module N assignment" above each ZIP that belongs to one (a list where several do). Assignment table gains **Where you work** (`~/01-growth`) and **Deadline** (from the instructor, before the next class) rows.
3. **C · Capstone this week.** Milestones move into `course.yml` (week, hours, what, who); the capstone table and a short "Capstone this week" box on module pages 6–12 and above the Summary pager are generated from it. Check: hours sum to 20; `#milestones` and new `#week-6`… anchors stay.
4. **D · Contextual links.** One shared list of activities per module (from the cards and `course.yml`) feeds the tabs, the week diagram, the Next chain and the checklist. End of Concepts: "In class: open the slides"; end of Case study, where practice continues after class: "Finish core practice", returning to Mental models. Next stays slide-free and acyclic.
5. **B · Search.** Reproduce the queries first. Then titles such as "Module 1 assignment · Compare two growth curves", and, if ranking stays unreliable, a small direct-match entry at the top of Quarto's search results for "module N assignment/concepts/practice/summary" (also "M1", "week 01"), added from `track.js` without changing Quarto's files. Playwright tests type into the real search box for all 12 modules.
6. **H · Core practice.** "All / Core only" switch, "3 of 8 core exercises solved", "Continue core practice" (first unsolved core in page order), the warm-up marked optional. Hides sections only; editors and answers are kept.
7. **F · Resume reading.** Home panel "Continue reading: Module 1 · Concepts · Missing values" with up to three recent pages; key `r_for_biologists:progress:v1`; never navigates by itself; works with storage blocked; reset with confirmation, solved marks kept.
8. **G · Weekly checklist.** Checkboxes on the week plan rows of the module page (setup and discussion included, repeated practice and assignment rows distinct), "4 of 9 done", reset this week. Without JavaScript, the plain linked plan.
9. **I · Labels.** Assessment page separates published requirements from rules awaiting approval; E9 and the other planned extensions shown as planned, not links; one sentence on E4 → E10.
10. **Records and full check.** Author notes in `docs/design/track.md` (adding a module, practice links, milestones, search names, stable IDs), the skill, the plan; both browsers.

## 4. Decisions (25 December 2026)

1. **Compact sizes:** accepted; the reference screen is full HD (1920 × 1080), not 1366 × 768.
2. **Publishing:** once, when everything is complete and both browsers pass.
3. **Checklist and resume:** both kept, each one line until opened.
4. **Capstone data:** milestones in `course.yml`; the capstone table and the weekly reminders are generated from it, wording kept.

## 5. What was done (25 December 2026)

All ten steps, in that order. Changes from the plan:

- **Breakpoints:** tabs become menus below 1050 px (not 900), because at 1050 px the longest module's tabs, the short name and *All modules* only just fit; the strip goes below 900 px. Full HD and 1536 × 864 keep everything on one row.
- **Search:** retitling alone did not help, because Quarto's search matches the whole query fuzzily and a starter project mentioning "assignment" ranked first. The direct matches are added to the search index after rendering (`scripts/search_aliases.py`), not from `track.js`; Quarto's own files are unchanged. Enter already opens the first result.
- **Capstone box** is a plain block, not an `<aside>`: Quarto moves asides into the margin.
- **Checklist rows** follow `course.yml` (setup and discussion included); optional rows have no box and are not counted.
- **Labels:** the assessment page starts with *What the course requires* and a *Not yet final* callout; the planned extensions E5–E9 are named as planned under the home map, with the reason E10 follows E4; module 12 calls E9 planned.
