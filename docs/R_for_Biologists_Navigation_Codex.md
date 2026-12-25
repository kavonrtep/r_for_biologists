# R for Biologists · Student navigation and usability

**Implementation brief for Codex** · 25 December 2026  
[Course repository](https://github.com/kavonrtep/r_for_biologists) · [Published site](https://kavonrtep.github.io/r_for_biologists/) · [Course map](https://kavonrtep.github.io/r_for_biologists/#course-map)

## 1. Assignment for Codex

Work in the existing `kavonrtep/r_for_biologists` checkout. Implement the changes below in small, reviewable increments. Start by reading the current repository instructions and comparing the checkout with this brief. Reproduce the reported problems on a local render. Where a problem is already fixed, keep the fix and establish regression coverage. Continue through all work packages, run the checks, and report the resulting student journeys and any outstanding issues. Keep implementation and validation local unless separately asked to publish.

**Primary outcome.** A student who opens the site at any point in the semester can find the right week, identify the next required activity, find the files to work on, and return to unfinished work. Optimise for students using a browser beside Positron on a laptop. Support phone use for orientation, reading and revision.

Use these five questions when making a design decision.

1. Where am I in the course, module and page?
2. What should I do before, during or after class?
3. What have I already done, and how can I continue?
4. Which files do I submit, where and by when?
5. What follows this activity, including any parallel capstone work?

Preserve the visual identity, biological questions, desktop course map, consistent module parts, time estimates, Read/Write/Aware labels, Core/Extra labels, compact reading position, browser exercises, downloadable materials and assignment stop points. Keep GitHub Pages deployment, the Quarto authoring workflow and existing URLs. No accounts, backend, analytics service or LMS integration are needed. Do not change assessment policy, scientific content, exercise solutions, assistance rules, server configuration or deployment settings as part of this work.

## 2. Evidence and priorities

The baseline is a walkthrough of the published site at desktop width, 760 px split-screen width and 390 px phone width, followed by inspection of the repository. The reviewed website footer showed `fd1d2ea`. Check the current branch for subsequent changes. Ratings below are reviewer judgements, without a student study or analytics.

| Area | Rating / 10 | Observation |
| --- | ---: | --- |
| Visual design and readability | 9 | Clear hierarchy, strong typography and meaningful colour |
| Course overview | 9 | All 12 weeks and the parallel capstone are visible together on desktop |
| First visit | 8 | Prominent entry points lead to different versions of “Start here” |
| Within a module | 8 | Active tabs, section menu and progress bar help on long pages |
| Between activities | 7 | The timetable and Next links serve different purposes without explaining them |
| Finding assignments | 6 | Server work and offline starters can look interchangeable |
| Returning to work | 5 | Solved marks exist, but the homepage offers no direct way back to a section |
| Split-screen and phone | 6 | Two independently scrolling strips conceal useful destinations |
| Search | 4 | Common module-number queries missed the requested assignments |

### Delivery order

| Order | Work package | Priority | Relative effort | Student outcome |
| --- | --- | --- | --- | --- |
| 1 | A · Course entry and assignment files | P0 | Small | Open the correct working folder |
| 2 | B · Assignment search | P0 | Medium | Find the right assignment by number or title |
| 3 | C · Weekly capstone reminders | P0 | Small–medium | See deadlines before leaving the week |
| 4 | D · Weekly sequence and Next links | P0 | Medium | Follow class or independent study without a dead end |
| 5 | E · Responsive menus and direct navigation | P1 | Medium | Reach any activity alongside Positron |
| 6 | F · Resume reading | P1 | Medium | Return to a section in one action |
| 7 | G · Weekly checklist | P1 | Medium | Track required work without double-counting |
| 8 | H · Practice filtering and continuation | P1 | Medium | Find unfinished core exercises |
| 9 | I · Assessment and extension labels | P2 | Small | Distinguish available, planned and provisional material |

P0 covers wrong destinations and missed work. P1 covers repeated friction during the term. P2 covers remaining clarity issues. All nine packages are in scope. Implement shared data and routing once. Build a working example with Modules 1, 6 and 11 before applying the same rules across the course.

## 3. Repository guide

Read `AGENTS.md`, the relevant sections of `PRD_R_for_Biologists.md`, the current plan and any instructions for the directories being edited. Inspect `git status --short` and preserve unrelated changes. Paths below are relative to the repository root.

| Source | Responsibility and intended change |
| --- | --- |
| `website/_quarto.yml` | Active profile, navbar, lesson hierarchy, sidebar, search and page navigation. Keep the existing project base URL. |
| `website/_quarto-track.yml` | Loads the Track filter over the original design. Keep the profile switch functional. |
| `website/_track/course.yml` | Module order, short labels, groups, extensions and timed class/after-class activities. Reuse these values. |
| `website/_track/track.lua` | Generates homepage, module strip, parts, weekly diagrams, compact bar, breadcrumbs and pager. Inspect `home`, `overview`, `tabs_of`, `week_track`, `hub`, `sections`, `chain_of` and `module_pager`. |
| `website/_track/track.css` and `website/_track/track.js` | Responsive layout, current item, reading position and solved exercises. Keep enhancements independent of one another. |
| `website/_lesson-context.lua` | Existing lesson context. Check interactions with generated titles, headings and links. |
| `website/index.qmd`, `website/start-here.qmd`, `website/setup/index.qmd` | Entry, preparation, account and server instructions. Track also generates homepage copy in Lua. |
| `website/lessons/index.qmd`, `website/lessons/<stem>.qmd` and `website/lessons/<stem>/` | Module index, numbered part cards, detailed week plan and individual pages. Preserve the full “Your week” information. |
| `website/exercises/`, `website/projects/`, `website/capstone/index.qmd`, `website/assessment/index.qmd` | Browser practice, offline starters, milestone rules and assessment information. |
| `tests/check_track.py`, `tests/check_browser.py`, `tests/site_server.py` | Existing Playwright coverage and project-subpath server. Extend these tests. |
| `scripts/check_all.sh`, `scripts/check_state.py`, `scripts/check_site.py` | Validation, cached input dependencies and rendered-site checks. |

### Implementation constraints

- Generate navigation and links at build time. Keep real anchors available without JavaScript. Use relative `.qmd` links in authored pages and the existing root calculation for generated HTML. Test under `/r_for_biologists/` and from deeply nested pages.
- Preserve `lesson_id`, file stems, exercise identifiers, existing anchors, download URLs and stored solved marks. Avoid committing rendered files, caches, downloaded dependencies or modified starter archives.
- Use the existing module data and numbered part cards to resolve each activity URL. Practice URLs live outside the lesson directory. Do not manufacture them from the module stem. Validate all targets and provide a clear error naming the module and missing part.
- Treat the order of tabs, the timed weekly plan and the linear self-study path as three views with different purposes. Derive them from shared activity records. Avoid three separately maintained lists of URLs.
- Extend the existing render and test machinery. If a new data file, script or test affects cached steps, update the dependencies used by `--resume`. Maintain two-space YAML indentation.

## 4. Work packages

### A. Give students one unambiguous starting point

**Problem.** The homepage button links to `#start-here` while the navbar opens `start-here.html`. The guide asks students to clone a repository, [Assignment 1](https://kavonrtep.github.io/r_for_biologists/lessons/01-r-fundamentals/assignment.html) says it is already present, and the [linked starter](https://kavonrtep.github.io/r_for_biologists/projects/bacterial-growth.html) tells them to download a ZIP.

1. Keep the fast homepage jump and label it **First steps**. Keep **Start here** for the full guide. Preserve the existing fragment for bookmarks. Keep **Try R in your browser** available without setup.
2. Align the short checklist and guide. Explain what can start immediately, what requires a server key, when to register for the AI service and when GitHub is needed. Retain the early registration warning. Add **Mental models** to the guide's module-parts table. End the guide with **Start Module 1** and a secondary setup link.
3. Check current provisioning in the repository's classroom documentation and scripts, without modifying a server. Verify each assignment path. Correct all contradictory first-step, module-parts, setup and “Where you work” text. Distinguish the course server from the private GitHub capstone. Preserve places where cloning is itself a taught task.
4. Rename the main **Projects** entry to **Project library**. Explain that downloadable starters support independent practice. Where a starter corresponds to an assignment, place a link back to its course assignment above the ZIP. Keep checksums, versions and standalone instructions. Some projects span several modules, so support multiple relevant links.
5. On each assignment, show the verified working location, files to hand in, submission method, deadline source, allowed assistance and stop point near the top. Improve the existing table where available. Do not add a competing summary with different instructions.

Suggested Module 1 copy, subject to the provisioning check:

> **Taking the course?** In Positron, connect to the course server and open `~/01-growth`. Read `README.md`, `TASKS.md` and `data/README.md`. Work in this folder and submit with `git push`. If the folder is missing, follow the course support instructions before creating another copy.
>
> **Practising independently?** Download the ZIP and open the extracted folder on your computer. This copy is for practice and has no course submission.

**Pass when** a new student can reach Module 1 from either entry route, distinguish `~/practice/01-r-fundamentals` from `~/01-growth`, identify `scripts/curves.R`, `growth.png` and `interpretation.md` as deliverables, and get from the offline starter back to the course assignment in one click.

### B. Make module-number searches reliable

Reproduce the following in the rendered search UI. Capture the selected result and its URL before changing anything.

| Query | Observed baseline | Required result |
| --- | --- | --- |
| `module 1 assignment` | 12 matches, first was a Module 3 project, requested page absent | Module 1 assignment first |
| `module 6 assignment` | 9 matches, requested page absent | Module 6 assignment first |
| `compare two growth curves` | Project ZIP page first, assignment second | Course assignment first, practice project still discoverable |
| `M1 homework`, `week 01 assignment` | Additional regression cases | Module 1 assignment first |
| `module 10 assignment`, `module 11 assignment`, `module 12 assignment` | Additional regression cases | Correct two-digit module first |

1. Inspect the built search index and actual query handling. Determine whether subtitles, single digits and punctuation contribute to matching. Do not assume changing a subtitle fixes ranking.
2. Give assignment pages a searchable, visible title such as **Module 1 assignment · Compare two growth curves**. Keep the biological title, avoid duplicate headings and label project results clearly. Check the impact on navigation generated from titles.
3. Prefer a small index or title change if it passes the tests. If ranking remains unreliable, generate deterministic direct matches for recognised module and activity queries from existing metadata. Normalise case, spaces, zero padding and common aliases. Match whole module numbers. Include Concepts, Practice, Assignment and Summary. Do not redirect while the student types.
4. Integrate with the existing search interaction. A direct match must be visible and keyboard-selectable first. Preserve general search, Escape, arrow keys, Enter, keyboard focus and useful results for topic searches. Avoid patching generated or vendored Quarto files.

**Pass when** Playwright opens the real search box, enters each query, waits for current results, presses Enter and verifies the canonical destination, ignoring search parameters. Test `module N assignment` for all 12 modules, plus at least one topic query and an unknown module number. No result for Module 1 may be inferred from Module 10, 11 or 12.

### C. Show capstone work in the week it is due

A student can currently follow Module 6 through its assignment and summary to Module 7 without seeing the first required deliverable. The [milestone table](https://kavonrtep.github.io/r_for_biologists/capstone/#milestones) specifies work for each week from 6 to 12.

Add a concise **Capstone this week** block to each relevant module overview and a reminder immediately before the summary pager. Link directly to the relevant instructions. Keep the capstone separate from the regular weekly time budget. Preserve the final Module 12 link to the capstone and the subsequent link to briefs.

| Week | Extra time | Action to surface |
| --- | ---: | --- |
| 6 | 2 h | Share a private repository with the instructor. Add the question, accessible data source and first README specification before the Week 7 class. |
| 7 | 2 h | Record raw data or retrieval details and provenance. Add a failing test for the first result. |
| 8 | 2 h | Open **Scope for approval** within three days of class. State the observation unit, record a boundary case and try a small import before Week 9. |
| 9 | 4 h | Check imports, pass the first test and draft methods. Identify the assigned reviewer. |
| 10 | 4 h | Prepare the main result, figure, tests and README. Invite the reviewer and obtain access confirmation. |
| 11 | 2 h | Arrange an independent rerun from a fresh clone. Have the reviewer record the outcome in an issue and allow time for repairs. |
| 12 | 4 h | Finish the report, repeat failed reproduction if necessary and rehearse the defense with the reviewer at least two days before the final session. |

Regular evidence is due before the next class as described in the current capstone guide. Preserve the special timing in Weeks 8 and 12. Do not invent calendar dates. If the guide changes, follow the current approved wording.

**Data ownership.** Keep one authoritative record of each week's time, evidence, reviewer and timing. Prefer generating both the full table and the short reminders from shared structured data if that preserves the guide under both profiles. Otherwise retain the authored table and validate reminder records against it. Preserve `#milestones` and provide stable week targets. Include the final defense outside the seven timed records.

**Pass when** Weeks 6–12 each show the correct additional work, hours sum to 20, and a student following Next can see each deadline before advancing. Weeks 1–5 must not show a current capstone task. A reminder must never force the student away from the core sequence.

### D. Explain the weekly sequence without breaking self-study

The existing `chain_of` deliberately excludes Reveal.js slides. The regression test `check_next_walk` enforces this because slides have no course pager. Keep the existing linear Next path and identify it as the independent reading route. Use contextual links for class work.

| Student location | Next or primary action | Contextual action |
| --- | --- | --- |
| Overview | Start Concepts | Open the relevant class or homework task directly |
| End of Concepts | Continue to Practice | **In class · Open slides** and a link back to the week plan |
| Practice | Continue to Case study | For returning students, offer the next unfinished Core exercise and the correct after-class destination |
| End of Case study | Continue to Mental models | Show **Finish core practice** where assigned, with a direct return to Mental models |
| Mental models | Open Assignment | Link to the verified folder instructions |
| End of Assignment | Review Summary | Show the existing hand-in check and stop point |
| Summary | Next module or capstone | Surface any current capstone deadline and a link to this week's checklist |

- Keep the tab bar as an index, with all available parts. Make the timed diagram and checklist the authoritative *weekly* order. Label Slides as classroom material and a revision resource. Avoid adding a second competing primary Next link.
- Use the actual `class` and `after` blocks for each module. Module 10 has 20 minutes of class practice. Modules 11 and 12 start the assignment in class and schedule practice after class. Show the appropriate classroom action in each case.
- Give repeated activities distinct destinations or context. In-class Practice can begin at the first core task. After-class Practice should resume unfinished work. If the continuation cannot be resolved, land on a useful section with a visible way to continue to Mental models. Preserve a deterministic default when entering through a bookmark.
- Use existing fragments or stable activity IDs. Keep the normal Next chain acyclic. Do not route an after-class student in a loop from Practice to Case study and back to Practice.
- Keep the detailed week plan accessible. It contains setup tasks, class discussions and stop rules that the diagram alone does not communicate.

**Pass when** a student can complete the independent route from Module 1 to 12 and reach the capstone and briefs without opening a slide deck, while a classroom student can find the slide deck and both phases of a repeated activity. Test browser Back and direct entry.

### E. Make navigation work beside Positron

At 760 px the module numbers and part tabs scroll independently. At 390 px the homepage map initially shows about three weeks. A page can pass a document-width test while important controls are still off-screen.

**Wide screens**

- Keep the numbered strip, active module, tab underline and compact reading bar. Add a visible **All modules** control with descriptive names. Reuse Quarto's hierarchy where practical. Show the current module expanded and mark the active activity.
- Let a student navigate directly from Module 4 Practice to Module 2 Concepts without loading the Module 2 overview first. Include the capstone and available self-study modules. Show module names on focus as well as hover.
- Keep the control reachable from deep in a long page. Avoid adding another permanently expanded row.

**Split-screen and phone**

- When both strips no longer fit, replace them with two compact controls such as **01 · Vectors** and **Concepts**. Provide the full module and activity names in the menus. Use available width to choose the breakpoint and explicitly test 700–900 px.
- Retain the section or exercise picker and reading position. Consolidate duplicate menu controls. Neither Assignment nor Summary should require a horizontal swipe. On the homepage, switch to a wrapping list or grid that preserves module order and names, with a separate capstone link showing Weeks 6–12. Keep the wide timeline on desktop.
- Prefer native disclosures with real links for the fallback. Support keyboard navigation, visible focus, Escape to close and focus return. Use meaningful accessible names and `aria-current`. Avoid hidden duplicate focus targets. Keep controls comfortably tappable.
- Verify that sticky elements do not obscure anchors, focused controls or code editors when the header reappears. Respect reduced motion. Do not force scroll to an active tile on a hidden strip or change the page's vertical scroll during layout changes.

**Pass when** modules and their activities can be reached with keyboard and touch-sized controls. Test 320, 390, 760, 800, 900 and 1366 px, plus 200% zoom. At 760 px and 390 px, Assignment and Summary must be visible when the activity menu opens without any sideways scrolling. Preserve normal horizontal overflow inside large code or data examples when necessary.

### F. Resume at the last meaningful section

Add a small homepage panel for returning students near the main controls. Keep the course map prominent.

> **Continue reading**  
> Module 1 · Concepts · Missing values  
> [Resume this section](https://kavonrtep.github.io/r_for_biologists/lessons/01-r-fundamentals/concepts.html#missing-values-na-nan-inf-and-null) · [Open module overview](https://kavonrtep.github.io/r_for_biologists/lessons/01-r-fundamentals.html)

1. Reuse the section detection in `track.js`. Initialise homepage and overview features before existing early returns such as `if (!bar) return;`. Save a stable section ID when the current section settles. An explicit link or browser Back must take priority over a saved position.
2. Keep the last meaningful lesson or practice location and up to three distinct recent learning pages. Visiting Home, Search, Setup, Reference or a ZIP page must not displace the lesson. Show recent links compactly, with duplicates removed.
3. Save module, part and section identifiers. Resolve URLs and labels from the current course data. Ignore unknown destinations. If an anchor disappears, fall back to the part, then the overview. Never navigate automatically on homepage load.
4. Handle delayed Quarto Live editor layout so a deep link still lands on the requested heading. Do not repeatedly recenter the page once the student starts scrolling.
5. Explain that progress belongs to this browser and device. Provide a clear local reset with confirmation and a way to dismiss the panel. Keep solved marks unless the student explicitly chooses to clear those too.

**Pass when** after reading the Missing values section, visiting Reference and returning home, one action restores the correct heading below the sticky bar. New visitors see no empty panel. A blocked storage API, invalid JSON, removed section or stale course ID must not break navigation.

### G. Turn the weekly plan into a usable checklist

Extend the existing overview instead of adding another full copy of the timeline and part descriptions. Let students open a task by its descriptive link and toggle a separate labelled checkbox. Show a short text count of required tasks completed. Provide **Reset this week** with confirmation.

Use the current Module 1 schedule as the first fixture.

| Phase | Activity | Minutes | Behaviour |
| --- | --- | ---: | --- |
| Before class | Concepts | 60 | Open guide or last section |
| In class | Setup and open the assignment folder | 15 | Show the verified instructions |
| In class | Slides and discussion | 25 | Open slide deck |
| In class | Start core practice | 15 | Open first core exercise |
| In class | Case study | 25 | Open worked analysis |
| In class | Closing discussion | 10 | Show the discussion prompt |
| After class | Finish core practice | 15 | Open next unfinished core task |
| After class | Mental models | 20 | Open reading and optional design note |
| After class | Assignment | 85 | Open hand-in instructions |
| Revision | Summary | — | Keep available without adding time |

- Generate each row from the shared schedule and part metadata. Preserve 60 minutes before class, 90 in class and at most 120 after class. The total is 270 minutes. One-time onboarding, optional extras and parallel capstone hours remain separate.
- Keep setup and discussion visible even if they have no standalone page. Link only to genuine content or show the prompt inline. Do not create empty placeholders or duplicate the displayed 30-minute practice total.
- Identify tasks by module stem, phase and explicit activity ID. Distinguish the two practice rows in Module 1 and both assignment rows in Modules 11–12. Keep progress stable if text or time changes.
- Use manual completion for reading, attendance and assignments. A visit, scroll, download or local checkbox never establishes submission. Keep automatically detected practice success distinct from manual checks.
- With JavaScript disabled, show the full linked schedule and omit nonfunctional persistent controls. Keep authored assignment checklists independent.

**Pass when** a checked row survives reload, remains distinct from other phases and weeks, can be unchecked and can be reset without affecting unrelated marks. The checklist, diagram and authored weekly table agree for all 12 modules.

### H. Help students finish core practice

[Module 1 Practice](https://kavonrtep.github.io/r_for_biologists/exercises/growth-vectors.html) contains 15 exercises, eight marked Core, plus an investigation. The first exercise is Extra. The existing script already remembers successful exercises.

1. Add **All exercises** and **Core only** controls and a visible count such as **3 of 8 core exercises solved**. Provide **Continue core practice**. Keep the introductory exercise as an explicitly optional warm-up and offer **Start with the first core exercise**.
2. Use the existing classification from `exercise_kind` and stable section IDs. Keep hints, feedback, explanations, local practice and necessary context accessible. Filter by hiding existing sections without re-creating editors, losing answers or executing student code.
3. Keep the body, section menu, desktop contents list, compact counter and next-unsolved link consistent. If an explicit URL targets a hidden extra, reveal it and update the filter state. Keep keyboard focus predictable.
4. Use the first unsolved core exercise in authored order. In Module 1 this is **Subtract the blank** for a fresh student. If all core work is solved, show completion and the appropriate next activity. Never count the investigation as a required exercise unless metadata says so.
5. On reload, preserve prior success marks. A failed check or an unrun editor never creates a success mark. Distinguish an exercise solved in the browser from work completed independently in Positron. Keep manual continuation available for off-browser students.

**Pass when** the first-visit count is 0 of 8, completing one core exercise changes it to 1 of 8 after reload, extra work does not change the core denominator, and switching filters preserves edits. Test a real exercise with the existing browser suite as well as a fast simulated grade in Track tests.

### I. Make assessment and self-study status clear

- At the top of [Assessment](https://kavonrtep.github.io/r_for_biologists/assessment/), separate published course requirements from practice questions. Link to assignment instructions, capstone milestones, defense rehearsal and peer feedback. Where grading weights or dates await approval, say so plainly and point to the existing announcement source if one is known.
- Explain the jump from E4 to E10 once in the extension list. Keep existing codes and links. Mark planned material as planned, including the Advanced Shiny E9 mention in Module 12 if it is still unavailable. Avoid links to nonexistent pages.
- Make the distinction between the compulsory capstone and optional project downloads explicit in the project library and module index.

**Pass when** no provisional rule appears as a final requirement, no planned module looks clickable, and E10 remains reachable through existing links.

## 5. Shared implementation details

### Use one resolver for activity links

Extend existing Lua helpers as needed. The following is conceptual pseudocode. Preserve the current YAML format where possible.

```text
for each module in course order
    resolve overview and named parts from existing cards
    create the before-class Concepts row
    for each phase in [class, after]
        for each scheduled block in authored order
            resolve its part, local instructions or discussion text
            attach a stable task ID, time and phase-specific action
    attach Summary as revision
    attach this week's capstone reminder separately, when applicable
    validate targets, IDs and minutes before emitting HTML
```

Use these records for weekly blocks, menus, assignment shortcuts, search matches and checklists. Keep each module's case-specific prose in the authored page. When a project has several destinations, represent that relationship explicitly. Do not copy all lesson content into a client-side navigation file.

### Keep progress local and reversible

The following example illustrates a proposed format for new data. Adapt it to existing naming conventions. Keep it entirely in the browser.

```json
{
  "version": 1,
  "last": {
    "module": "01-r-fundamentals",
    "part": "concepts",
    "section": "missing-values-na-nan-inf-and-null"
  },
  "recent": [
    {"module": "01-r-fundamentals", "part": "concepts"}
  ],
  "checked": {
    "01-r-fundamentals/class/practice": true,
    "01-r-fundamentals/after/practice": false
  }
}
```

- Namespace new keys by course and schema version, for example `r_for_biologists:progress:v1`. GitHub Pages projects can share an origin. Only touch this course's keys. Never use `localStorage.clear()` in application code.
- The legacy key is `track-solved:<exercise-filename.html>`. Existing values map section IDs to success marks. Retain the reader and successful-grade observer. Do not create a second independently writable source of exercise success.
- Keep visited, manually checked and machine-verified states distinct. Do not store code, student answers, credentials, personal information or arbitrary query strings. Render labels as text and resolve destinations against known course routes.
- Limit writes to changed state. Catch malformed data, storage denial and quota failures. In memory, keep the current session usable and disclose when persistence is unavailable. Reset only the requested scope. Avoid suggesting that local marks sync across devices or count toward grades.

## 6. Verification plan

### Local workflow

Run commands from the repository root using the configured authoring environment. Follow the current README for dependencies and pinned versions. Use the existing test environment if available. The final browser command includes the full checks.

```bash
git status --short
quarto --version
scripts/check_all.sh

# Once, if the browser test environment is missing
scripts/setup_test_env.sh

# Interactive review in a separate terminal
quarto preview website --profile track

# Iterate with the repository's cache and one browser
scripts/check_all.sh browser --engine chromium --resume

# Final validation with both Chromium and Firefox
scripts/check_all.sh browser --engine both
git diff --check
git status --short
```

Run `scripts/check_all.sh full` separately when diagnosing rendering, slide overflow, link, archive or packaging failures. If the repository has changed, use its current equivalents and document the substitution. Do not run deployment scripts as part of validation.

### Extend tests where they already live

| Existing area | Coverage to add |
| --- | --- |
| `tests/check_track.py` · `check_minutes` | Include checklist totals, phase order, repeated activities and the independent capstone total. Compare with the authored table. |
| `check_headers` and `check_tiles_are_links` | Assert active and accessible module and part names. Verify every generated link and milestone fragment. |
| `check_next_walk` | Preserve the complete independent walk and exclusion of slides. Exercise contextual slide links and after-class re-entry separately. Detect loops and unintended extension detours. |
| `check_reading_position` | Resume from a middle section, verify the heading clears the sticky header after layout settles and exercise browser Back. |
| `check_solved` | Retain legacy marks and check failed grades, Core counts, filter state, separate checklist IDs and scoped reset. |
| `check_narrow` and `check_without_script` | Retain the 320 px whole-site width check. Add actual menu interactions at 390 and 760 px. Replace assumptions about visible tab-strip geometry where a compact menu replaces it. Assert that equivalent destinations remain reachable. |
| `tests/check_browser.py` | Add real search selection, the server-versus-ZIP journey, direct navigation between modules and at least one real exercise through filtering and reload. Keep existing exercise and download checks. |

Use isolated browser contexts with fresh and pre-populated storage. Wait for a visible result, correct URL, updated count or stable heading position instead of relying on fixed sleeps. Ensure the test server includes the GitHub Pages subpath. Do not weaken existing tests simply to pass the new layout.

### Student journeys for manual review

| ID | Starting point and task | Observable success |
| --- | --- | --- |
| J1 | First visit, no server credentials | Try browser R, find the guide and open Module 1 without signing in |
| J2 | Returning to a module after a week | Resume at the correct section in one action from Home |
| J3 | Module 4 Practice at 760 px | Open Module 2 Concepts directly through the named module menu, without going through its overview |
| J4 | Student remembers only “week 6 assignment” | Search opens the assignment before any starter |
| J5 | First homework, starting at the ZIP page | Find the course assignment in one link and identify the correct server folder and deliverables |
| J6 | Core exercises interrupted by the end of class | Resume unfinished Core practice and proceed to Mental models without repeating the case study |
| J7 | Week 6, 8, 11 or 12 summary | Identify the parallel deliverable, timing and next module or defense |
| J8 | No storage, no JavaScript or a removed bookmark target | Core reading and links work. Browser exercises have a visible local alternative where available. |
| J9 | Keyboard-only navigation and zoom | Visible focus, meaningful labels, no focus trap, reachable sections and unobscured headings |

Capture representative before-and-after views of the homepage, an overview, a long Concepts page and Practice at desktop and split-screen widths. Include a phone view of the expanded activity menu. Keep review images out of generated site output. Check a real editor beside the preview if available.

## 7. Definition of done and handoff

- [ ] A–I are implemented or individually identified as blocked, with the exact dependency and remaining work.
- [ ] All 12 core modules share navigation behaviour while retaining their actual weekly schedules. Extensions and capstone pages remain accessible.
- [ ] Search regressions, contextual routes, acceptance journeys, progress migration and storage fallbacks have explicit test coverage.
- [ ] The course still renders as a static site with the Track profile and no new service dependency. Existing stable links, browser practice, downloads and the non-script reading path work.
- [ ] Both browser engines have been exercised. Any skipped or failed checks are reported separately from passes.
- [ ] Author documentation explains how to add a module, assign practice links, change a milestone, maintain search names and preserve stable IDs.
- [ ] The final diff contains only intentional source, documentation and test changes. No classroom, publication or remote repository actions were taken.

In the final implementation report, list the changed files by responsibility, student-visible changes, validation commands and results, remaining risks and any choices needing instructor review. Include the tested revision and clearly distinguish local verification from a published deployment. The reviewer ratings are a baseline only. A later student pilot can validate actual improvements by observing task completion, wrong destinations and requests for help on J1–J7.

