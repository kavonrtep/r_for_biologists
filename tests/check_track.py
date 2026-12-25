"""Check the "Track" design on a site rendered with the `track` profile.

    python tests/check_track.py [--engine chromium|firefox|both]

Needs no webR, so it takes about two minutes. It checks that course.yml agrees
with each page's "Your week" table, that every track opens its panel or marks
the section on screen, that solved exercises are remembered, that the pages work
without JavaScript, and that no page is wider than a 320-pixel screen.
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
CURRENT = """() => [...document.querySelectorAll('.trk-sections .trk-line > a')]
    .findIndex((a) => a.hasAttribute('aria-current'))"""


def check_minutes():
    """The minutes in course.yml are those of the page's own table."""
    course = yaml.safe_load(Path("website/_track/course.yml").read_text())
    for module in course["modules"]:
        page = Path(f"website/lessons/{module['stem']}.qmd").read_text()
        row = next(line for line in page.splitlines() if line.startswith("| **In class**"))
        table = [int(m) for m in re.findall(r"\((\d+) min", row)]
        track = [int(m) for m in re.findall(r"\d+", module["class"])]
        assert table == track, f"{module['stem']}: the page says {table}, course.yml says {track}"
        row = next(line for line in page.splitlines() if line.startswith("| **After class**"))
        table = [int(m) for m in re.findall(r"\(about (\d+) min", row)]
        track = [int(m) for m in re.findall(r"\d+", module["after"])]
        assert table + [120 - sum(table)] == track, f"{module['stem']}: the page says {table}, course.yml says {track}"
    return [module["stem"] for module in course["modules"]]


def fragment(link):
    return "#" + link.get_attribute("href").split("#")[1]


def check_panels(page, base, stems):
    page.goto(base)
    for link in page.locator(".trk-modules > a").all():
        link.click()
        assert page.locator(".trk-panel:visible").count() == 1, page.url
        assert page.locator(fragment(link)).is_visible(), page.url
    for stem in stems:
        page.goto(base + f"lessons/{stem}.html")
        assert page.locator(".trk-strip a[aria-current]").count() == 1, page.url
        assert page.locator(".module-parts a").count() == page.locator(".trk-body").count() > 0, page.url
        for link in page.locator(".trk-week .trk-line > a").all():
            link.click()
            assert page.locator(".trk-body:visible").count() == 1, page.url
            assert page.locator(fragment(link) + " .trk-body").is_visible(), page.url


def check_reading_position(page, base):
    pages = sorted(SITE.glob("lessons/*/concepts.html")) + sorted(SITE.glob("exercises/*-*.html"))
    for path in pages:
        page.goto(base + path.relative_to(SITE).as_posix(), wait_until="domcontentloaded")
        links = page.locator(".trk-sections .trk-line > a")
        middle = links.count() // 2
        assert middle, f"{page.url} has no track"
        page.wait_for_timeout(300)
        links.nth(middle).click()
        page.wait_for_timeout(700)
        assert page.evaluate(CURRENT) == middle, page.url
        assert page.locator(".trk-tabs a[aria-current]").count() == 1, page.url


def check_solved(page, base):
    """Quarto Live adds the grade; here a grade is added by hand."""
    page.goto(base + "exercises/sequence-checks.html")
    page.evaluate("""() => {
        for (const [id, kind] of [['the-other-strand', 'success'], ['keep-the-frame', 'danger']]) {
            const grade = document.createElement('div');
            grade.className = 'alert exercise-grade alert-' + kind;
            document.getElementById(id).append(grade);
        }
    }""")
    page.wait_for_timeout(300)
    assert page.locator(".is-solved").all_text_contents() == ["4"]
    page.reload()
    assert page.locator(".is-solved").all_text_contents() == ["4"], "Solved exercises were forgotten"


def check_without_script(browser, base):
    page = browser.new_context(java_script_enabled=False).new_page()
    page.goto(base)
    assert page.locator(".trk-panel:visible").count() == 12
    page.goto(base + "lessons/09-sequence-analysis.html")
    assert page.locator(".trk-body:visible").count() == page.locator(".trk-body").count() > 0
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
    page.close()
    assert not wide, "Wider than 320 px: " + ", ".join(wide)


def main(engines, chrome):
    stems = check_minutes()
    with serve_site() as base, sync_playwright() as pw:
        for name in engines:
            browser = getattr(pw, name).launch(**({"executable_path": chrome} if chrome else {}))
            page = browser.new_page(viewport={"width": 1280, "height": 800})
            check_panels(page, base, stems)
            check_reading_position(page, base)
            check_solved(page, base)
            check_without_script(browser, base)
            check_narrow(browser, base)
            browser.close()
            print(f"{name}: the Track design works on every module.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--engine", choices=["chromium", "firefox", "both"], default="both")
    parser.add_argument("--executable", help="Use this browser instead of Playwright's own")
    args = parser.parse_args()
    main(("chromium", "firefox") if args.engine == "both" else (args.engine,), args.executable)
