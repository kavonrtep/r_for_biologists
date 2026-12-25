#!/usr/bin/env python3
"""Add direct matches for module searches to the site's search index.

Run by Quarto after every render (project post-render), and safe to run again.

Quarto's search matches the whole query as one fuzzy string, so "module 1
assignment" found the project pages that mention an assignment, "M1 homework"
found nothing, and a starter page outranked its course assignment. This script
puts one entry per module part at the start of website/_site/search.json:

  title    the page's own name, e.g. "Compare two growth curves" (the assignment)
  section  "Module 1 assignment"
  text     the usual ways of asking for it: module 1 / module 01 / week 1 /
           week 01 / m1 / m01, followed by assignment, homework, concepts,
           practice, exercises, case study, mental models, summary, slides

Entries earlier in the index win ties, so a course page comes before a project
page with the same name. Every entry points at a page that exists in _site;
module numbers are whole words in the aliases, so "module 1" never names module 10.
"""
import json
import os
import re
import sys
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parent.parent
SITE = ROOT / "website"
MARK = "alias:"

PARTS = {  # card name -> words a student may use
    "Concepts": ["concepts", "concepts page", "theory"],
    "Slides": ["slides"],
    "Practice": ["practice", "exercises"],
    "Case study": ["case study"],
    "Mental models": ["mental models"],
    "Assignment": ["assignment", "homework", "hw"],
    "Summary": ["summary", "cheat sheet"],
}
CARD = re.compile(r"\*\*\d+ · \[([^\]]+)\]\(([^)]+)\)\*\*")


def title_of(path):
    match = re.search(r'^title:\s*"?(.+?)"?\s*$', path.read_text(), re.M)
    return match.group(1) if match else ""


def aliases(n, words):
    numbers = [f"module {n}", f"module {n:02d}", f"week {n}", f"week {n:02d}", f"m{n}", f"m{n:02d}", f"lesson {n}"]
    return " · ".join(f"{number} {word}" for word in words for number in numbers)


def entries(output):
    course = yaml.safe_load((SITE / "_track" / "course.yml").read_text())
    out = []
    for n, module in enumerate(course["modules"], 1):
        hub = SITE / "lessons" / f"{module['stem']}.qmd"
        module_title = title_of(hub)
        out.append({"href": f"lessons/{module['stem']}.html", "title": f"Module {n} · {module_title}",
                    "section": f"Module {n} overview", "text": aliases(n, ["overview", "", "week plan"])})
        for name, href in CARD.findall(hub.read_text()):
            if name not in PARTS:
                continue
            target = (hub.parent / href).resolve().relative_to(SITE).as_posix().replace(".qmd", ".html")
            if not (output / target).exists():
                sys.exit(f"search_aliases.py: module {n} {name} points to {target}, which was not rendered")
            title = title_of(SITE / target.replace(".html", ".qmd"))
            # "Assignment: compare two growth curves" -> "Compare two growth curves"
            short = re.sub(r"^(Module \d+ )?(assignment|Assignment)[:·]\s*", "", title)
            short = short[:1].upper() + short[1:]
            out.append({"href": target, "title": short or name, "section": f"Module {n} {name.lower()}",
                        "text": (short + " · " if short else "") + aliases(n, PARTS[name])})
    for entry in out:
        entry["objectID"] = MARK + entry["href"]
        entry["crumbs"] = ["Modules", entry["section"]]
    return out


def main():
    output = Path(os.environ.get("QUARTO_PROJECT_OUTPUT_DIR", SITE / "_site"))
    if not output.is_absolute():
        output = SITE / output
    index = output / "search.json"
    if not index.exists():
        return
    items = [item for item in json.loads(index.read_text()) if not str(item.get("objectID", "")).startswith(MARK)]
    added = entries(output)
    index.write_text(json.dumps(added + items, ensure_ascii=False))


if __name__ == "__main__":
    main()
