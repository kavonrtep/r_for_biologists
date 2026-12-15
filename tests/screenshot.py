"""Screenshot rendered pages for visual review, after webR cells have run.

    .venv-test/bin/python tests/screenshot.py OUTDIR PAGE[#section] ...
    e.g. lessons/02-data-structures/case-study.html#step-5-look-at-the-data

A page alone gives a full-page image; with #section, only that section (waiting for its
output or plot). Slides: lessons/02-data-structures/slides.html@7 for slide 7.
"""
import re
import sys
from pathlib import Path

from playwright.sync_api import sync_playwright

from site_server import serve_site


def main(out, targets):
    out = Path(out)
    out.mkdir(parents=True, exist_ok=True)
    with serve_site() as base, sync_playwright() as pw:
        browser = pw.chromium.launch()
        page = browser.new_page(viewport={"width": 1300, "height": 1000})
        for target in targets:
            name = re.sub(r"[^A-Za-z0-9]+", "-", target).strip("-") + ".png"
            if "@" in target:
                deck, number = target.split("@")
                page.set_viewport_size({"width": 1280, "height": 760})
                page.goto(base + deck)
                page.wait_for_function("window.Reveal && Reveal.isReady()")
                page.evaluate("(i) => { const s = Reveal.getSlides()[i]; const x = Reveal.getIndices(s);"
                              " Reveal.slide(x.h, x.v); Reveal.navigateFragment(99); }", int(number) - 1)
                page.wait_for_timeout(800)
                page.screenshot(path=out / name)
                page.set_viewport_size({"width": 1300, "height": 1000})
            elif "#" in target:
                path, section = target.split("#")
                page.goto(base + path)
                sec = page.locator(f"section[id='{section}']")
                if sec.locator(".exercise-cell, .cell").count():
                    sec.locator("canvas, pre:not(.sourceCode) code, .cell-output").first.wait_for(timeout=240_000)
                page.wait_for_timeout(2000)
                sec.screenshot(path=out / name)
            else:
                page.goto(base + target)
                page.wait_for_timeout(1000)
                page.screenshot(path=out / name, full_page=True)
            print(out / name)
        browser.close()


if __name__ == "__main__":
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2:])
