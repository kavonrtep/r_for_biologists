"""Shared helpers for reading course .qmd sources: front matter and webR code cells."""
import re
from pathlib import Path

import yaml

FENCE = re.compile(r"^```\{(webr|r)\}[ \t]*$")
OPTION = re.compile(r"^#\|\s*([\w.-]+)\s*:\s*(.*?)\s*$")


def front_matter(text):
    """Return (metadata, first body line number, counted from 1)."""
    if not text.startswith("---\n"):
        return {}, 1
    end = text.find("\n---\n", 4)
    if end < 0:
        return {}, 1
    metadata = yaml.safe_load(text[4:end]) or {}
    return metadata, text[:end + 5].count("\n") + 1


def cells(text):
    """Yield {'engine', 'line', 'options', 'code'} for each ```{webr} or ```{r} cell."""
    lines = text.split("\n")
    i = 0
    while i < len(lines):
        fence = FENCE.match(lines[i])
        if not fence:
            i += 1
            continue
        start = i + 1
        j = start
        options = {}
        while j < len(lines) and OPTION.match(lines[j]):
            key, value = OPTION.match(lines[j]).groups()
            options[key] = value
            j += 1
        code_start = j
        while j < len(lines) and lines[j] != "```":
            j += 1
        yield {"engine": fence.group(1), "line": start, "options": options,
               "code": "\n".join(lines[code_start:j])}
        i = j + 1


def exercises(text):
    """Group exercise cells by id: {'code', 'check', 'solution', 'setup', 'line', 'hint'}."""
    found = {}
    for cell in cells(text):
        eid = cell["options"].get("exercise")
        if cell["engine"] != "webr" or not eid:
            continue
        entry = found.setdefault(eid, {"line": cell["line"]})
        for role in ("check", "solution", "setup"):
            if cell["options"].get(role) == "true":
                entry[role] = cell["code"]
                break
        else:
            entry["code"] = cell["code"]
    for eid in re.findall(r'^::: *\{\.hint exercise="([^"]+)"\}', text, re.M):
        found.setdefault(eid, {"line": 0})["hint"] = True
    return found


def course_pages(root=Path("website")):
    return sorted(p for p in root.rglob("*.qmd")
                  if all(not part.startswith(("_", ".")) for part in p.relative_to(root).parts))
