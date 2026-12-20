"""Check rendered links, public files, and size under the Pages project URL."""

import argparse
from hashlib import file_digest
from html.parser import HTMLParser
import json
from pathlib import Path
from urllib.parse import unquote, urljoin, urlsplit

BASE = "https://kavonrtep.github.io/r_for_biologists/"
SECTIONS = {"lessons", "exercises", "projects", "reference", "setup", "assessment", "capstone"}
ROOT_FILES = {"index.html", "start-here.html", "course.css", "listings.json", "search.json",
              "robots.txt", "sitemap.xml"}
FIGURES = {".png", ".jpg", ".jpeg", ".gif", ".svg", ".webp"}
ASSETS = FIGURES | {".tsv", ".csv", ".fa", ".fasta", ".nwk", ".yml", ".bed", ".gff3"}
# The home-page figure gallery ships one small script of its own.
ASSET_SCRIPTS = {"assets/front/gallery.js"}
# A teaching R package can be served as a lesson resource for webR to load.
# Scripts and binary data that a lesson offers for download next to its data.
LESSON_SCRIPTS = {"lessons/e4-git-collaboration/data/make_lab_repo.sh",
                  "lessons/e10-single-cell/data/root_mutant_counts.rds",
                  "lessons/e10-single-cell/data/pseudobulk_counts.rds"}
PACKAGE_SOURCE = {".r", ".rd", ".md"}
PACKAGE_FILES = {"DESCRIPTION", "NAMESPACE", "LICENSE"}
SITE_LIBS = {".css", ".js", ".map", ".woff", ".woff2"} | FIGURES
# Quarto's reveal.js library for class slides also ships older font formats, licences,
# the speaker-notes window and plugin metadata.
REVEALJS = SITE_LIBS | {".eot", ".ttf", ".html", ".yml", ""}


class References(HTMLParser):
    def __init__(self, path):
        super().__init__()
        self.urls = []
        self.anchors = set()
        self.feed(path.read_text(encoding="utf-8"))

    def handle_starttag(self, tag, attrs):
        self.urls.extend(value for key, value in attrs if key in ("href", "src") and value)
        self.anchors.update(value for key, value in attrs if key == "id" and value)
        if tag == "a":
            self.anchors.update(value for key, value in attrs if key == "name" and value)


def check_downloads(site, errors):
    manifest = site / "downloads" / "manifest.json"
    if not manifest.is_file():
        errors.append("Missing downloads/manifest.json")
        return {"manifest.json"}
    expected = {"manifest.json"}
    for record in json.loads(manifest.read_text(encoding="utf-8")):
        name = f'{record["id"]}-{record["version"]}.zip'
        if name != record["filename"] or name != Path(name).name:
            errors.append(f"Invalid download filename: {record['filename']}")
            continue
        checksum = f"{name}.sha256"
        expected.update({name, checksum})
        archive, checksum_file = manifest.parent / name, manifest.parent / checksum
        if not (archive.is_file() and checksum_file.is_file()):
            errors.append(f"Missing download or checksum for {name}")
            continue
        with archive.open("rb") as stream:
            digest = file_digest(stream, "sha256").hexdigest()
        if (archive.stat().st_size != record["bytes"] or digest != record["sha256"]
                or checksum_file.read_text().split() != [digest, name]):
            errors.append(f"Download size or checksum mismatch for {name}")
    practice = manifest.parent / "practice" / "manifest.json"
    if not practice.is_file():
        errors.append("Missing downloads/practice/manifest.json")
        return expected
    expected.add("practice/manifest.json")
    for record in json.loads(practice.read_text(encoding="utf-8")):
        name = record["filename"]
        archive = practice.parent / name
        if name != f'{record["module"]}.zip' or not archive.is_file():
            errors.append(f"Missing or misnamed practice folder {name}")
            continue
        with archive.open("rb") as stream:
            if file_digest(stream, "sha256").hexdigest() != record["sha256"]:
                errors.append(f"Practice folder checksum mismatch for {name}")
        expected.add(f"practice/{name}")
    return expected


def public_file(path, downloads):
    if any(part.startswith(".") for part in path.parts):
        return False
    if len(path.parts) == 1:
        return path.name in ROOT_FILES
    section = path.parts[0]
    suffix = path.suffix.lower()
    if section == "downloads":
        if len(path.parts) == 3 and path.parts[1] == "practice":
            return "/".join(path.parts[1:]) in downloads
        return len(path.parts) == 2 and path.name in downloads
    if section == "assets":
        return suffix in ASSETS or path.as_posix() in ASSET_SCRIPTS
    if section == "site_libs":
        if len(path.parts) > 2 and path.parts[1] == "revealjs":
            return suffix in REVEALJS
        return suffix in SITE_LIBS
    if section == "lessons" and len(path.parts) >= 4 and path.parts[2] == "data":
        if len(path.parts) == 4:
            return suffix in ASSETS or path.as_posix() in LESSON_SCRIPTS  # webR resources of a module part, e.g. lessons/03-x/data/a.csv
        # An R package shipped as a webR resource, e.g. lessons/11-x/data/asmqc/R/stats.R
        return suffix in PACKAGE_SOURCE or path.name in PACKAGE_FILES
    return section in SECTIONS and (suffix in FIGURES or suffix == ".html")


def check(site):
    site = site.resolve()
    required = [site / "index.html", *(site / name / "index.html" for name in sorted(SECTIONS))]
    errors = [f"Missing {page.relative_to(site)}" for page in required if not page.is_file()]
    files = []
    size = 0
    for path in sorted(site.rglob("*")):
        if path.is_symlink():
            errors.append(f"Unexpected symbolic link: {path.relative_to(site)}")
        elif path.is_file():
            files.append(path)
            size += path.stat().st_size
    if size > 800_000_000:
        raise SystemExit(f"Pages artifact is {size:,} bytes and exceeds the 800 MB course limit.")
    if size > 250_000_000:
        print(f"Review the Pages artifact size of {size:,} bytes against the 250 MB target.")
    downloads = check_downloads(site, errors)
    for path in files:
        if not public_file(path.relative_to(site), downloads):
            errors.append(f"Unexpected public file: {path.relative_to(site)}")

    pages = {path: References(path) for path in files if path.suffix == ".html"}
    base = urlsplit(BASE)
    for page, parser in pages.items():
        page_url = urljoin(BASE, page.relative_to(site).as_posix())
        for ref in parser.urls:
            target = urlsplit(urljoin(page_url, ref))
            if target.scheme not in ("http", "https") or target.netloc != base.netloc:
                continue
            path = unquote(target.path)
            # Absolute links may intentionally visit another Pages project on this host.
            if urlsplit(ref).netloc and not path.startswith(base.path):
                continue
            file = (site / path[len(base.path):]).resolve() if path.startswith(base.path) else None
            if file and file.is_dir():
                file /= "index.html"
            if not (file and file.is_relative_to(site) and file.is_file()):
                errors.append(f"{page.relative_to(site)}: unresolved {ref}")
            elif target.fragment and file in pages and unquote(target.fragment) not in pages[file].anchors:
                errors.append(f"{page.relative_to(site)}: missing anchor {ref}")
    if errors:
        raise SystemExit("\n".join(errors))
    print(f"Verified links, public files, and downloads in {len(pages)} pages ({size:,} bytes).")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--site", type=Path, required=True)
    check(parser.parse_args().site)
