# R for Biologists: review of the navigation redesign

- **Site:** <https://kavonrtep.github.io/r_for_biologists/>
- **Reviewed:** 25 December 2026, commit `6fff3b4`
- **Compared with:** `navigation-redesign.md` (the brief)

## 1. Verdict

**The redesign solves the main problem.** Modules, parts and sections now look different, appear in a fixed place and behave predictably. The structure can stay as it is.

**Three display bugs should be fixed first.** One of them makes the course map on the home page unreadable on phones. Each needs a small CSS change. After those, the remaining work is matching numbers and names in the text.

### How it was checked

- Browser: module 1 pages, home, Modules, extension E1, capstone and a project page, at desktop width. Selected pages at 390 px and 800 px.
- All 183 pages reachable from the home page: status, internal links and anchors, header elements, "next" chain, old names.
- Source: `track.lua`, `track.css`, `track.js`.
- Not checked: running the exercises, saved "solved" marks, use without JavaScript, screen readers, and `check_all.sh`.

## 2. What works well

- **One header.** Module tiles and part tabs are in the same place on all core modules, extensions and capstone pages.
- **Tiles are links.** Home, module strip and timeline tiles all open a page.
- **Sections are no longer tiles.** The progress line with "Section 3 of 18" is clear, and the Write/Read/Aware and Core/Extra labels fit well in "On this page".
- **The overview page has one list of parts**, grouped by before, in and after class.
- **"Next" works through the whole course:** 86 pages, from module 1 to the capstone briefs, without a break.
- **No broken links:** no failed pages and no missing anchors.
- **Slides match the site** and have a clear "Back to module" button.
- **On phones**, the tabs are one scrolling row and the Sections menu works well.

## 3. Bugs to fix first

### 3.1 The home page course map is unreadable on small screens (high)

**Seen:** at 390 px, the module tiles are squeezed to a few pixels, and numbers, names and section titles overlap. At 800 px, the names are cut off ("Functi", "Tidyve") and two section titles overlap.

**Cause:** below 992 px, this rule removes the minimum width of the block that holds the capstone row:

```css
.trk-wide:has(> .trk-capstone) { min-width: 0; }
```

The capstone row used to have its own block. It now shares one with the module tiles, so the tiles lose their minimum width too.

**Fix:** put the capstone row back in its own `.trk-scroll > .trk-wide` block in `home()`. Removing the rule also makes the map readable, as a sideways-scrolling row (tried at 390 px), but the capstone bar then scrolls too.

**Test gap:** `check_narrow()` only checks that the page is not wider than 320 px. Squeezed content passes. Add a check that no home page tile is narrower than its text.

### 3.2 The compact bar disappears when scrolling up (high)

**Seen:** on desktop, scrolling down shows `1 Case study › Section 2 of 9`. After scrolling up a little, the main menu slides back and covers the bar, so the module and part are hidden again.

**Cause:** the script sets `--trk-top` on `<html>`, but `track.css` line 108 sets it again on a closer parent, and the closer value wins:

```css
.trk-above { --trk-top: 0px; display: contents; }
```

**Fix:** remove `--trk-top: 0px` from that rule and set the default on `:root`. Letting the value inherit was tried in the browser, and the bar then stays just below the menu.

**Test gap:** add a check that scrolls down, then up, and confirms that the bar is below the main menu.

### 3.3 The breadcrumb touches the text on project and reference pages (medium)

**Seen:** on "From growth curves to a reproducible report", the breadcrumb is below the title and runs into the first paragraph.

**Cause:** `.trk-crumbs` has a negative bottom margin (`-0.5rem`), but it is placed after the title block.

**Fix:** move the breadcrumb above the title, where readers expect it. If it stays where it is, use a positive margin. `1rem` was tried and looks right.

## 4. Smaller navigation issues

### 4.1 The section counter stops too early

At the very end of a page, the bar and "On this page" disagree:

| Page | Bar says | "On this page" says |
|---|---|---|
| Module 1 Summary | 4 of 5: Further reading | Sources |
| Module 1 Case study | 8 of 9: What to report | Check yourself |
| Module 5 Assignment | 11 of 12: Success criteria | Going further |
| Module 9 Summary | 5 of 6: Further reading | Sources |

A short last section never reaches the reading line, so the progress line never fills. **Fix:** in `place()`, select the last section when the page is scrolled to the bottom.

### 4.2 Other points

- **Compact bar:** it shows only the module number. On wide screens there is room for the name: `1 · R, objects and vectors › Concepts › Section 3 of 18`.
- **Module strip:** short pieces of the connecting line stick out after 12 and before E1. Nothing visible explains what "E" means; add a small "Self-study" label.
- **Capstone:** the tab row starts with "Capstone" and "The capstone project", which open the same page. Name the first tab "Overview".
- **Phones:** module pages have an almost empty row under the site title, with only a small sidebar icon. Hide it, or give it the label "All modules".
- **Modules page:** it still has the left sidebar and no module strip. That is acceptable for an index, but the strip would make it consistent.

## 5. Content that does not agree

### 5.1 Number of exercises

The number on the overview page differs from the number on the practice page in modules 1–6:

| Module | Overview | Practice page |
|---|---|---|
| 1 | 15 | 16 |
| 2 | 16 | 17 |
| 3 | 19 | 17 |
| 4 | 20 | 21 |
| 5 | 17 | 18 |
| 6 | 18 | 19 |

**Fix:** let `track.lua` write the number, because it already counts the exercises.

### 5.2 Times

- **Assignment, modules 3–10:** the list says "2 hours", while the timeline on the same page says 1 h 25 min. Two hours is the total for all work after class.
- **Assignment, modules 11 and 12:** the list says "2 hours"; the timeline adds up to 1 h 30 min and 1 h 25 min.
- **Assignment, modules 1 and 2:** 90 min in the list, 1 h 25 min in the timeline.
- **Practice:** the Modules table says 45 min, and most overview pages say "30 min Core". Both may be right, but the table should say "45 min, of which 30 min core".

**Fix:** use the minutes from `_track/course.yml` in both places.

### 5.3 Old names

- **"Concepts guide"** is still in the text of many module, practice and reference pages, and on Start here.
- **"Before this lesson, review…"** is on the overview pages of modules 2–12. It comes from `_lesson-context.lua`, so one change to "Before this module" corrects them all.

### 5.4 Repeated words on the overview page

Each group title is repeated under its parts: "Before class", then "Before class, 60 min". Show only the time, except where it adds something ("In class and after").

## 6. Checklist from the brief

| Item | Result |
|---|---|
| Same tiles and tabs on every module page | Yes |
| Module and part visible after scrolling | **Partly:** not after scrolling up (3.2) |
| Numbered tiles only for modules | Yes |
| Every tile opens a page | Yes |
| One visible list of parts | Yes |
| Module 1 to module 2 using only "next" | Yes |
| "Next" sentences agree with the arrows | Yes, in the endings checked |
| No wrong breadcrumb links | Yes |
| Extensions and capstone use the same header | Yes |
| Names follow the agreed table | **Partly:** old names in the text (5.3) |
| Earlier solved marks are kept | Same storage key in the code; not tested |
| Old URLs, 320 px, no JavaScript | **Partly:** the home map is unreadable on phones (3.1); no JavaScript not tested |
| `check_all.sh` passes | Not run |

## 7. Suggested order

1. Fix 3.1, 3.2 and 3.3, and add the two missing tests.
2. Fix the section counter (4.1).
3. Correct exercise numbers, times and old names (section 5).
4. Finish the small points in 4.2 and 5.4.

## 8. Response (25 December 2026)

All points were done, in the suggested order (commits `2221a5e`, `35ad536`, `5c59833`).

| Point | Done |
|---|---|
| 3.1 Home map on small screens | Capstone row in its own block; the map keeps its width and scrolls sideways; its minimum width fits "Sequences". Test: no course-map tile narrower than its text at 320, 390 and 800 px. |
| 3.2 Bar hidden after scrolling up | `--trk-top` default moved to `:root`. Test: scroll down, then up; the bar is below the site menu. |
| 3.3 Breadcrumb | Moved above the title by the script; a positive margin without it. Test: breadcrumb above the title. |
| 4.1 Section counter | At the bottom of the page the last section is current. Test on the four pages in the table. |
| 4.2 Compact bar | Module name beside the tile from 1200 px. |
| 4.2 Module strip | "Self-study" label in the gap, which also covers the stray line. |
| 4.2 Capstone | First tab is Overview; the pager still says "The capstone project". |
| 4.2 Phones | The row under the title says "All modules" (the sidebar button), not hidden. |
| 4.2 Modules page | Has the module strip; the sidebar stays. |
| 5.1 Exercise counts | The practice page counted the ungraded task: the bar now says "15 exercises, 8 of them core, and an investigation". Module 3 and 12 cards corrected; lint compares the card with the graded exercises. |
| 5.2 Times | Assignment cards from `course.yml` (85 min; 20 + 70 and 20 + 65 in modules 11–12). Practice pages have `core_minutes`; the Modules table shows "45 min, 30 min core". Module 10's practice page said 30 core minutes against 35 in its week; now 35. Lint checks all card times. |
| 5.3 Old names | "Concepts guide" → "Concepts page" in pages and starter tasks, with a lint rule; "Before this module". |
| 5.4 Repeated words | A card shows its group tag only when it adds something ("In class and after"). |

`scripts/check_all.sh browser` passed in Chromium and Firefox before publishing.
