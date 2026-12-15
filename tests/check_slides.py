"""Check that every slide of every rendered deck fits on screen with all fragments shown.

    .venv-test/bin/python tests/check_slides.py [lessons/02-data-structures/slides.html ...]
"""
import sys
from pathlib import Path

from playwright.sync_api import sync_playwright

from site_server import serve_site

WIDTH, HEIGHT, MARGIN = 1280, 760, 10   # deck size; measured bottoms include ~40px of slide padding

MEASURE = """(i) => {
  const s = Reveal.getSlides()[i]; const x = Reveal.getIndices(s);
  Reveal.slide(x.h, x.v); Reveal.navigateFragment(99);
  const bottom = Math.max(0, ...[...s.children].map(c => c.offsetTop + c.offsetHeight));
  const title = (s.querySelector('h1, h2') || {}).textContent || '';
  return [bottom, title.trim()];
}"""


def main(decks):
    site = Path("website/_site")
    decks = decks or sorted(str(p.relative_to(site)) for p in site.glob("lessons/*/slides.html"))
    problems = []
    with serve_site() as base, sync_playwright() as pw:
        browser = pw.chromium.launch()
        page = browser.new_page(viewport={"width": WIDTH, "height": HEIGHT})
        for deck in decks:
            page.goto(base + deck)
            page.wait_for_function("window.Reveal && Reveal.isReady()")
            for i in range(page.evaluate("Reveal.getTotalSlides()")):
                bottom, title = page.evaluate(MEASURE, i)
                page.wait_for_timeout(50)
                if bottom > HEIGHT - MARGIN:
                    problems.append(f"{deck}: slide {i + 1} '{title}' is {bottom}px tall "
                                    f"(limit {HEIGHT - MARGIN}); split it or add {{.smaller}}")
        browser.close()
    if problems:
        sys.exit("\n".join(problems))
    print(f"All slides fit in {len(decks)} decks.")


if __name__ == "__main__":
    main(sys.argv[1:])
