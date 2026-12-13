"""Check that rendered HTML links and assets resolve under the Pages project URL."""

import argparse
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import unquote, urljoin, urlsplit

BASE = "https://kavonrtep.github.io/r_for_biologists/"


class References(HTMLParser):
    def __init__(self):
        super().__init__()
        self.urls = []

    def handle_starttag(self, tag, attrs):
        self.urls.extend(value for key, value in attrs if key in ("href", "src") and value)


def check(site):
    required = ["", "lessons", "exercises", "projects", "reference", "setup", "assessment"]
    errors = [f"Missing {section}/index.html" for section in required
              if not (site / section / "index.html").is_file()]
    for page in sorted(site.rglob("*.html")):
        parser = References()
        parser.feed(page.read_text())
        page_url = urljoin(BASE, page.relative_to(site).as_posix())
        for ref in parser.urls:
            target = urlsplit(urljoin(page_url, ref))
            if target.scheme not in ("http", "https") or target.netloc != urlsplit(BASE).netloc:
                continue
            path = unquote(target.path)
            prefix = urlsplit(BASE).path
            # An absolute link can intentionally visit another Pages project on this host.
            if urlsplit(ref).netloc and not path.startswith(prefix):
                continue
            if path.startswith(prefix):
                file = site / path[len(prefix):]
                if file.is_dir():
                    file = file / "index.html"
                if file.is_file():
                    continue
            errors.append(f"{page}: unresolved {ref}")
    if errors:
        raise SystemExit("\n".join(errors))
    print("All required pages and local HTML link and asset paths resolve.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--site", type=Path, required=True)
    check(parser.parse_args().site)
