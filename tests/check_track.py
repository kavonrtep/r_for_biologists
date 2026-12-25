"""Check the "Track" design's navigation on a site rendered with the `track` profile.

    python tests/check_track.py [--engine chromium|firefox|both]

Needs no webR, so it takes a few minutes. It checks that:
- course.yml agrees with each module page's "Your week" table;
- every module page and part page has the module strip and the part tabs,
  with the current module and part marked;
- every tile and block is a link to a page;
- the compact bar names the module, the part and the section being read;
- solved exercises are remembered, including marks saved before the redesign;
- "next" leads from module 1 to module 12 without leaving the module order;
- the pages work without JavaScript, and none is wider than a 320-pixel screen.
"""
import argparse
import re
import sys
from pathlib import Path

import yaml
from playwright.sync_api import sync_playwright

sys.path.insert(0, str(Path(__file__).parent))
from site_server import serve_site  # noqa: E402

SITE = Path("website/_site")
COURSE = yaml.safe_load(Path("website/_track/course.yml").read_text())
CORE = [m["stem"] for m in COURSE["modules"]]
EXTENSIONS = [e["stem"] for e in COURSE["extensions"]]
PART = re.compile(r"\*\*\d+ · \[([^\]]+)\]\(([^)]+)\)\*\*")


def parts_of(stem):
    """(name, site path) of each part, in the order of the module page's cards."""
    out = []
    for name, href in PART.findall(Path(f"website/lessons/{stem}.qmd").read_text()):
        target = href[3:] if href.startswith("../") else f"lessons/{href}"
        out.append((name, target.replace(".qmd", ".html")))
    return out


def check_minutes():
    """The minutes in course.yml are those of the page's own table."""
    for module in COURSE["modules"]:
        page = Path(f"website/lessons/{module['stem']}.qmd").read_text()
        row = next(line for line in page.splitlines() if line.startswith("| **In class**"))
        table = [int(m) for m in re.findall(r"\((\d+) min", row)]
        track = [int(m) for m in re.findall(r"\d+", module["class"])]
        assert table == track, f"{module['stem']}: the page says {table}, course.yml says {track}"
        row = next(line for line in page.splitlines() if line.startswith("| **After class**"))
        table = [int(m) for m in re.findall(r"\(about (\d+) min", row)]
        track = [int(m) for m in re.findall(r"\d+", module["after"])]
        assert table + [120 - sum(table)] == track, f"{module['stem']}: the page says {table}, course.yml says {track}"


def check_headers(page, base):
    """The same header on every module page: strip, tabs, current module and part marked."""
    for number, stem in enumerate(CORE + EXTENSIONS, 1):
        pages = [("Overview", f"lessons/{stem}.html")] + [p for p in parts_of(stem) if p[0] != "Slides"]
        for name, path in pages:
            page.goto(base + path, wait_until="domcontentloaded")
            strip = page.locator(".trk-strip .trk-line > a")
            assert strip.count() == len(CORE) + len(EXTENSIONS) + 1, page.url
            current = page.locator(".trk-strip a[aria-current='page']")
            assert current.count() == 1, page.url
            assert current.get_attribute("href").endswith(f"lessons/{stem}.html"), page.url
            tabs = page.locator(".trk-tabs > div > span > a")
            assert tabs.first.inner_text() == "Overview", page.url
            assert page.locator(".trk-tabs a[aria-current='page']").inner_text() == name, page.url
            assert page.locator(".quarto-page-breadcrumbs:visible").count() == 0, page.url
            assert page.locator(".trk-pager").count() == 1, page.url
    for path in ("capstone/index.html", "projects/capstones.html"):
        page.goto(base + path, wait_until="domcontentloaded")
        assert page.locator(".trk-strip a.is-cap[aria-current='page']").count() == 1, page.url
        assert page.locator(".trk-tabs > div > span > a").first.inner_text() == "Overview", page.url
    page.goto(base + "lessons/index.html", wait_until="domcontentloaded")
    assert page.locator(".trk-strip .trk-line > a").count() == len(CORE) + len(EXTENSIONS) + 1, "no module strip on Modules"
    page.goto(base + "projects/bacterial-growth.html", wait_until="domcontentloaded")
    assert page.locator(".trk-crumbs a").inner_text() == "Project library"
    crumb, title = page.locator(".trk-crumbs").bounding_box(), page.locator("#title-block-header h1").bounding_box()
    assert crumb["y"] + crumb["height"] <= title["y"], "the breadcrumb should be above the title"
    assert page.locator("#quarto-header .nav-link.active").inner_text().strip() == "Project library"


def check_tiles_are_links(page, base):
    """Every tile on the home page and every block of a week opens a page."""
    page.goto(base)
    tiles = page.locator(".trk-modules > a")
    assert tiles.count() == len(CORE)
    for i in range(tiles.count()):
        assert tiles.nth(i).get_attribute("href").endswith(f"lessons/{CORE[i]}.html")
    tiles.nth(2).click()
    assert page.url.endswith(f"lessons/{CORE[2]}.html"), page.url
    for stem in CORE:
        page.goto(base + f"lessons/{stem}.html", wait_until="domcontentloaded")
        blocks = page.locator(".trk-week .trk-line > a")
        targets = {p for _, p in parts_of(stem)}
        for i in range(blocks.count()):
            href = blocks.nth(i).get_attribute("href")
            assert any(href.endswith(t) for t in targets), f"{page.url}: {href}"
        assert page.locator("details#your-week").count() == 1, page.url
    page.locator(".trk-week .trk-line > a", has_text="Case study").first.click()
    assert page.url.endswith("/case-study.html"), page.url


def check_reading_position(page, base):
    """After scrolling, the compact bar names the module, the part and the section."""
    pages = sorted(SITE.glob("lessons/*/concepts.html")) + sorted(SITE.glob("exercises/*-*.html"))
    for path in pages:
        page.goto(base + path.relative_to(SITE).as_posix(), wait_until="domcontentloaded")
        items = page.locator(".trk-menu a")
        n = items.count()
        assert n, f"{page.url} has no sections"
        middle = n // 2
        target = items.nth(middle).get_attribute("href").split("#")[-1]
        page.wait_for_timeout(200)
        page.evaluate("(id) => document.getElementById(id).scrollIntoView()", target)
        page.wait_for_timeout(500)
        bar = page.locator(".trk-compact")
        assert "is-stuck" in bar.get_attribute("class"), page.url
        assert page.locator(".trk-compact .trk-tabs a[aria-current]").is_visible(), page.url
        noun = "Exercise" if "exercises/" in page.url else "Section"
        text = page.locator(".trk-compact .trk-here").inner_text()
        assert text.startswith(f"{noun} {middle + 1} of {n}:"), f"{page.url}: {text}"
        bar_box, heading = bar.bounding_box(), page.locator(f"[id=\"{target}\"]").bounding_box()
        assert heading["y"] >= bar_box["y"] + bar_box["height"] - 2, f"{page.url}: the heading is under the bar"
    # At the very bottom the last section is the current one, even when it is short.
    for path in ("lessons/01-r-fundamentals/summary.html", "lessons/01-r-fundamentals/case-study.html",
                 "lessons/05-visualization/assignment.html", "exercises/growth-vectors.html"):
        page.goto(base + path, wait_until="domcontentloaded")
        n = page.locator(".trk-menu a").count()
        page.wait_for_timeout(200)
        page.evaluate("window.scrollTo(0, document.documentElement.scrollHeight)")
        page.wait_for_timeout(500)
        text = page.locator(".trk-compact .trk-here").inner_text()
        assert f" {n} of {n}:" in text, f"{page.url}: at the bottom the bar says {text!r}"
    # Scrolling back up brings the site menu back: the bar must stay below it, not under it.
    page.goto(base + "lessons/01-r-fundamentals/concepts.html", wait_until="domcontentloaded")
    page.wait_for_timeout(200)
    page.mouse.move(640, 400)
    for _ in range(12):
        page.mouse.wheel(0, 600)
        page.wait_for_timeout(60)
    page.wait_for_timeout(500)
    for _ in range(2):
        page.mouse.wheel(0, -150)
        page.wait_for_timeout(100)
    page.wait_for_timeout(800)
    header, bar = page.locator("#quarto-header").bounding_box(), page.locator(".trk-compact").bounding_box()
    assert header["y"] + header["height"] > 0, "the site menu did not come back when scrolling up"
    assert bar["y"] >= header["y"] + header["height"] - 1, \
        f"after scrolling up the bar (top {bar['y']}) is under the site menu (bottom {header['y'] + header['height']})"


def check_solved(page, base):
    """Marks saved before the redesign still show; a new grade is remembered."""
    page.goto(base + "exercises/sequence-checks.html")
    page.evaluate("localStorage.setItem('track-solved:sequence-checks.html', JSON.stringify({'the-other-strand': 1}))")
    page.reload()
    toc = page.locator("#TOC a[href$='#the-other-strand']")
    assert "is-solved" in toc.get_attribute("class"), "a mark saved before the redesign was lost"
    page.evaluate("""() => {
        for (const [id, kind] of [['keep-the-frame', 'success'], ['which-frame-is-open', 'danger']]) {
            const grade = document.createElement('div');
            grade.className = 'alert exercise-grade alert-' + kind;
            document.getElementById(id).append(grade);
        }
    }""")
    page.wait_for_timeout(300)
    page.reload()
    solved = page.locator(".trk-menu a.is-solved")
    assert solved.count() == 2, f"{solved.count()} solved exercises remembered, expected 2"
    page.evaluate("localStorage.clear()")


def check_next_walk(page, base):
    """Next leads from module 1's overview through every module to the capstone."""
    page.goto(base + f"lessons/{CORE[0]}.html")
    seen = []
    for _ in range(200):
        path = page.url.split("/r_for_biologists/")[1]
        seen.append(path)
        assert not path.endswith("slides.html"), "next opened the slides"
        nxt = page.locator(".trk-pager .trk-next")
        if not nxt.count():
            break
        nxt.click()
        page.wait_for_load_state("domcontentloaded")
    overviews = [p for p in seen if re.fullmatch(r"lessons/\d\d-[^/]+\.html", p)]
    assert overviews == [f"lessons/{s}.html" for s in CORE], overviews
    assert seen[-2:] == ["capstone/index.html", "projects/capstones.html"], seen[-2:]


def check_without_script(browser, base):
    page = browser.new_context(java_script_enabled=False).new_page()
    page.goto(base)
    assert page.locator(".trk-modules > a:visible").count() == len(CORE)
    page.goto(base + "lessons/09-sequence-analysis.html")
    assert page.locator(".trk-tabs a:visible").count() >= 8
    assert page.locator(".trk-parts .trk-card:visible").count() == len(parts_of("09-sequence-analysis"))
    page.goto(base + "lessons/09-sequence-analysis/concepts.html")
    assert page.locator(".trk-menu li").count() > 5
    page.close()


def check_narrow(browser, base):
    page = browser.new_page(viewport={"width": 320, "height": 720})
    wide = []
    for path in sorted(SITE.rglob("*.html")):
        name = path.relative_to(SITE).as_posix()
        if name.startswith("site_libs/") or name.endswith("slides.html"):
            continue
        page.goto(base + name, wait_until="domcontentloaded")
        page.wait_for_timeout(200)
        if page.evaluate("document.documentElement.scrollWidth") > 320:
            wide.append(name)
    # Every course-map tile on the home page shows its whole number and name.
    for width in (320, 390, 800):
        page.set_viewport_size({"width": width, "height": 720})
        page.goto(base, wait_until="domcontentloaded")
        squeezed = page.evaluate("""() => [...document.querySelectorAll('.trk-map .trk-modules > a > *')]
          .filter(e => e.scrollWidth > e.clientWidth + 1 || e.getBoundingClientRect().width < 8)
          .map(e => e.textContent)""")
        assert not squeezed, f"home page tiles squeezed at {width} px: {squeezed}"
    page.close()
    assert not wide, "Wider than 320 px: " + ", ".join(wide)


def check_menus(browser, base):
    """At every width a student reaches any module's part directly, e.g. from module 4
    Practice to module 2 Concepts, and every part of the module without scrolling sideways."""
    for width, height in ((390, 844), (760, 900), (900, 900), (1366, 768), (1920, 1080)):
        page = browser.new_page(viewport={"width": width, "height": height})
        page.goto(base + "exercises/wrangling-checks.html", wait_until="domcontentloaded")
        if width < 1050:
            assert not page.locator(".trk-tabs").is_visible(), f"{width} px: tabs and part menu at once"
            page.locator(".trk-partmenu > summary").click()
            for name in ("Assignment", "Summary"):
                box = page.locator(".trk-partmenu .trk-panel a", has_text=name).bounding_box()
                assert box and box["x"] >= 0 and box["x"] + box["width"] <= width, f"{width} px: {name} is off screen"
            page.keyboard.press("Escape")
            assert page.locator("details.trk-pop[open]").count() == 0, f"{width} px: Escape left a menu open"
        else:
            tabs = page.locator(".trk-tabs .trk-scroll")
            assert tabs.is_visible() and tabs.evaluate("e => e.scrollWidth <= e.clientWidth + 1"), f"{width} px: tabs cut off"
        page.locator(".trk-all > summary").click()
        module2 = page.locator(".trk-all .trk-mod", has_text="2 · Data structures")
        module2.locator("summary").click()
        module2.locator("a", has_text="Concepts").click()
        page.wait_for_url("**/lessons/02-data-structures/concepts.html")
        # Keyboard: the menu opens with Enter, closes with Escape, and the focus goes back to its button.
        summary = page.locator(".trk-all > summary")
        summary.focus()
        page.keyboard.press("Enter")
        assert page.locator(".trk-all[open]").count() == 1, f"{width} px: Enter did not open All modules"
        page.keyboard.press("Escape")
        assert page.locator(".trk-all[open]").count() == 0
        assert page.evaluate("document.activeElement.parentElement.classList.contains('trk-all')"), "focus not returned"
        page.close()
    # Where the tabs are shown, they fit on every module (the narrowest such screen is 1050 px).
    page = browser.new_page(viewport={"width": 1050, "height": 800})
    for stem in CORE + EXTENSIONS:
        page.goto(base + f"lessons/{stem}.html", wait_until="domcontentloaded")
        assert page.locator(".trk-tabs .trk-scroll").evaluate("e => e.scrollWidth <= e.clientWidth + 1"), \
            f"{stem}: the part tabs are cut off at 1050 px"
    page.close()


def check_search(page, base):
    """The real search box: a module number and a part open that page first (Enter
    selects the first result); a course assignment comes before its starter project."""
    def search(query):
        page.goto(base + "index.html", wait_until="domcontentloaded")
        page.locator("#quarto-search .aa-DetachedSearchButton, #quarto-search button").first.click()
        page.locator(".aa-Input").fill(query)
        page.locator(".aa-Item").first.wait_for()
        page.keyboard.press("Enter")
        try:
            page.wait_for_url(lambda url: "/index.html" not in url, timeout=5000)
        except Exception:
            pass
        return page.url.split("?")[0].split("#")[0]
    cases = [(f"module {n} assignment", f"lessons/{stem}/assignment.html") for n, stem in enumerate(CORE, 1)]
    cases += [("M1 homework", "lessons/01-r-fundamentals/assignment.html"),
              ("week 01 assignment", "lessons/01-r-fundamentals/assignment.html"),
              ("week 6 assignment", "lessons/06-reproducible-projects/assignment.html"),
              ("compare two growth curves", "lessons/01-r-fundamentals/assignment.html"),
              ("module 2 concepts", "lessons/02-data-structures/concepts.html"),
              ("module 4 practice", "exercises/wrangling-checks.html")]
    for query, target in cases:
        url = search(query)
        assert url.endswith(target), f"search {query!r} opened {url}, not {target}"
    # A topic still finds its pages, and the starter project is still found by its name.
    page.goto(base + "index.html")
    page.locator("#quarto-search .aa-DetachedSearchButton, #quarto-search button").first.click()
    page.locator(".aa-Input").fill("compare two growth curves")
    page.locator(".aa-Item").first.wait_for()
    hrefs = page.locator(".aa-Item a").evaluate_all("links => links.map(a => a.getAttribute('href'))")
    assert any("projects/bacterial-growth.html" in h for h in hrefs), "the starter project is no longer found"
    page.keyboard.press("Escape")
    assert search("left_join").split("/")[-1] in {"slides.html", "summary.html", "concepts.html", "case-study.html"}


def check_capstone_weeks(page, base):
    """Modules 6-12 show the week's capstone milestone on the overview and before the
    summary's pager; modules 1-5 do not; the milestone table adds up to 20 hours."""
    for n, stem in enumerate(CORE, 1):
        for path in (f"lessons/{stem}.html", f"lessons/{stem}/summary.html"):
            page.goto(base + path, wait_until="domcontentloaded")
            box = page.locator(".trk-capstone-week")
            if n < 6:
                assert box.count() == 0, f"{path}: a capstone task before week 6"
            else:
                assert box.count() == 1, f"{path}: no capstone box"
                assert box.locator("a").get_attribute("href").endswith(f"capstone/index.html#week-{n}"), path
    page.goto(base + "capstone/index.html", wait_until="domcontentloaded")
    hours = page.locator(".trk-milestones tr[id^='week-'] td:nth-child(2)").all_inner_texts()
    assert len(hours) == 7 and sum(map(int, hours)) == 20, f"milestone hours {hours}"
    assert page.locator("#milestones").count() == 1 and page.locator("#final-session").count() == 1


def check_course_entry(page, base):
    """A starter page leads back to its assignment in one click; the assignment says where to work;
    Concepts points to the slides for class, the case study to the practice after class."""
    page.goto(base + "projects/bacterial-growth.html", wait_until="domcontentloaded")
    page.locator(".trk-course-use a", has_text="Module 1 assignment").click()
    page.wait_for_url("**/lessons/01-r-fundamentals/assignment.html")
    table = page.locator("main table").first.inner_text()
    for needed in ("~/01-growth", "~/practice/01-r-fundamentals", "scripts/curves.R", "growth.png", "interpretation.md", "Deadline"):
        assert needed in table, f"the module 1 assignment table does not mention {needed}"
    page.goto(base + "lessons/04-data-wrangling/concepts.html", wait_until="domcontentloaded")
    assert page.locator(".trk-context a", has_text="slides").get_attribute("href").endswith("04-data-wrangling/slides.html")
    page.goto(base + "lessons/04-data-wrangling/case-study.html", wait_until="domcontentloaded")
    assert page.locator(".trk-context a").first.get_attribute("href").endswith("exercises/wrangling-checks.html")
    assert page.locator(".trk-pager .trk-next").get_attribute("href").endswith("mental-models.html")


def check_checklist(browser, base):
    """The week's checklist agrees with course.yml, keeps a tick after a reload, keeps
    weeks and phases apart, and its reset clears only this week."""
    weeks = {m["stem"]: m for m in yaml.safe_load((SITE.parent / "_track" / "course.yml").read_text())["modules"]}
    page = browser.new_context().new_page()
    for stem in CORE:
        page.goto(base + f"lessons/{stem}.html", wait_until="domcontentloaded")
        rows = page.locator(".trk-checklist li[data-task]")
        expected = 2 + sum(len(weeks[stem][when].split(",")) for when in ("class", "after"))
        assert rows.count() == expected, f"{stem}: {rows.count()} checklist rows, course.yml has {expected}"
        tasks = rows.evaluate_all("rows => rows.map(r => r.dataset.task)")
        assert len(set(tasks)) == len(tasks), f"{stem}: repeated checklist ids {tasks}"
        minutes = sum(int(t.split()[0]) for t in page.locator(".trk-checklist .trk-min").all_text_contents() if t.strip())
        assert minutes == 270, f"{stem}: the checklist adds up to {minutes} minutes, not 270"
    page.goto(base + "lessons/02-data-structures.html")
    page.locator(".trk-checklist > summary").click()
    page.locator(".trk-checklist li[data-task$='/class/practice'] input").check()
    page.goto(base + "lessons/01-r-fundamentals.html")
    page.locator(".trk-checklist > summary").click()
    page.locator(".trk-checklist li[data-task$='/after/practice'] input").check()
    page.reload()
    page.locator(".trk-checklist > summary").click()
    assert page.locator(".trk-checklist li[data-task$='/after/practice'] input").is_checked(), "a tick was lost on reload"
    assert not page.locator(".trk-checklist li[data-task$='/class/practice'] input").is_checked(), "phases are not kept apart"
    assert "1 of" in page.locator(".trk-check-count").inner_text()
    page.locator(".trk-check-tools button", has_text="Reset this week").click()
    page.locator(".trk-confirm button[data-answer=yes]").click()
    assert not page.locator(".trk-checklist li input:checked").count(), "reset left a tick"
    page.goto(base + "lessons/02-data-structures.html")
    page.locator(".trk-checklist > summary").click()
    assert page.locator(".trk-checklist li[data-task$='/class/practice'] input").is_checked(), "reset cleared another week"
    page.context.close()


def check_core_practice(browser, base):
    """Core count, continue link, and the Core only filter, which only hides sections."""
    page = browser.new_context().new_page()
    page.goto(base + "exercises/growth-vectors.html", wait_until="domcontentloaded")
    count = page.locator(".trk-core-count")
    assert count.inner_text() == "0 of 8 core exercises solved", count.inner_text()
    first_core = page.locator(".trk-menu a[data-kind=core]").first.get_attribute("href").split("#")[-1]
    assert page.locator(".trk-continue").get_attribute("href").endswith("#" + first_core)
    assert "Subtract the blank" in page.locator(".trk-continue").inner_text(), page.locator(".trk-continue").inner_text()
    page.evaluate("""(id) => { const g = document.createElement('div'); g.className = 'alert exercise-grade alert-success';
        document.getElementById(id).append(g); }""", first_core)
    page.wait_for_timeout(300)
    page.reload()
    assert page.locator(".trk-core-count").inner_text() == "1 of 8 core exercises solved"
    extra = page.locator(".trk-menu a[data-kind=extra]").first.get_attribute("href").split("#")[-1]
    page.evaluate("(id) => { document.getElementById(id).dataset.kept = 'yes'; }", extra)
    page.locator(".trk-practice-tools button", has_text="Core only").click()
    assert not page.locator(f"[id='{extra}']").is_visible(), "Core only still shows an extra exercise"
    assert page.locator("main section.level2:visible").count() >= 8
    page.locator(".trk-practice-tools button", has_text="All exercises").click()
    assert page.locator(f"[id='{extra}']").get_attribute("data-kept") == "yes", "the filter re-created a section"
    page.context.close()


def check_resume(browser, base):
    """Home offers the last section read; one click lands on its heading below the bar.
    Blocked or broken storage and unknown pages never break a page."""
    context = browser.new_context(viewport={"width": 1280, "height": 800})
    page = context.new_page()
    errors = []
    page.on("pageerror", lambda error: errors.append(error.stack or str(error)))
    page.goto(base)
    assert page.locator(".trk-resume").is_hidden(), "a new visitor sees an empty panel"
    page.goto(base + "lessons/01-r-fundamentals/concepts.html", wait_until="domcontentloaded")
    target = "missing-values-na-nan-inf-and-null"
    page.wait_for_timeout(300)
    page.evaluate("(id) => document.getElementById(id).scrollIntoView()", target)
    page.wait_for_timeout(1800)
    page.goto(base + "reference/index.html")
    page.goto(base)
    panel = page.locator(".trk-resume")
    assert panel.is_visible() and "Missing values" in panel.inner_text(), "Continue reading does not show the section"
    panel.locator("a", has_text="Resume this section").click()
    page.wait_for_url(f"**/concepts.html#{target}")
    page.wait_for_timeout(3500)
    top = page.locator(f"[id='{target}']").bounding_box()["y"]
    bar = page.locator(".trk-compact").bounding_box()
    assert bar["y"] + bar["height"] - 2 <= top < 400, f"the resumed heading is at {top}"
    for bad in ("{broken", '{"version":1,"last":{"page":"lessons/gone.html","section":"x"},"recent":[],"checked":{}}'):
        page.evaluate("(v) => localStorage.setItem('r_for_biologists:progress:v1', v)", bad)
        page.goto(base)
        assert page.locator(".trk-resume").is_hidden(), f"panel shown for stored {bad!r}"
    context.close()
    blocked = browser.new_context()
    blocked.add_init_script("Object.defineProperty(window, 'localStorage', { get() { throw new Error('blocked'); } });")
    page = blocked.new_page()
    page.on("pageerror", lambda error: errors.append(error.stack or str(error)))
    for path in ("index.html", "lessons/01-r-fundamentals.html", "exercises/growth-vectors.html", "lessons/01-r-fundamentals/concepts.html"):
        page.goto(base + path, wait_until="load")
        page.wait_for_timeout(300)
    page.locator(".trk-all > summary").click()
    assert page.locator(".trk-all[open]").count() == 1, "menus do not work without storage"
    blocked.close()
    # Quarto's own scripts (reader mode, tabsets) throw when storage is blocked; ours must not.
    ours = [e for e in errors if "track.js" in e]
    assert not ours, f"track.js errors: {ours}"


def main(engines, chrome):
    check_minutes()
    with serve_site() as base, sync_playwright() as pw:
        for name in engines:
            browser = getattr(pw, name).launch(**({"executable_path": chrome} if chrome else {}))
            page = browser.new_page(viewport={"width": 1280, "height": 800})
            page.on("pageerror", lambda error, name=name: print(f"{name}: {error}", flush=True))
            check_headers(page, base)
            check_search(page, base)
            check_capstone_weeks(page, base)
            check_course_entry(page, base)
            check_checklist(browser, base)
            check_core_practice(browser, base)
            check_resume(browser, base)
            check_tiles_are_links(page, base)
            check_reading_position(page, base)
            check_solved(page, base)
            check_next_walk(page, base)
            check_without_script(browser, base)
            check_narrow(browser, base)
            check_menus(browser, base)
            browser.close()
            print(f"{name}: the Track design works on every module.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--engine", choices=["chromium", "firefox", "both"], default="both")
    parser.add_argument("--executable", help="Use this browser instead of Playwright's own")
    args = parser.parse_args()
    main(("chromium", "firefox") if args.engine == "both" else (args.engine,), args.executable)
