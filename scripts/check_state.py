#!/usr/bin/env python3
"""Remember which steps of scripts/check_all.sh passed, and on which inputs.

Each step depends on a set of source files, given below as path prefixes or
glob patterns. Its
key is a hash of the contents of those files (tracked or untracked, minus what
.gitignore excludes), plus any extra words such as the browser engine. After a
step passes, check_all.sh records its key; with --resume, a step whose current
key equals the recorded one is skipped.

  check_state.py fresh STEP [EXTRA]   exit 0 if STEP passed on the current inputs
  check_state.py pass STEP [EXTRA]    record that STEP passed on the current inputs
  check_state.py changed NAME         exit 0 if the inputs of NAME changed since
                                      the last 'mark NAME' (for the freeze reset)
  check_state.py mark NAME            record the current inputs of NAME
  check_state.py render-plan          print the pages to render after the last
                                      'render-mark': nothing, a list of .qmd
                                      files whose body alone changed, or ALL
  check_state.py render-mark          record the rendered state of every page
"""
import fnmatch
import hashlib
import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
STATE = ROOT / ".check-state" / "steps.json"

ENV = ["environment.yml"]
WEBSITE = ["website/"]
STARTERS = ["starters/", "manifests/", "tests/fixtures/", "data-raw/"]

# Step name (as printed by check_all.sh) -> the inputs it depends on.
INPUTS = {
    "Lint sources": WEBSITE + ["scripts/lint_content.py", "scripts/course_qmd.py"],
    "Validate metadata": WEBSITE + ["scripts/validate_content.py", "scripts/course_qmd.py"],
    "Verify exercises": ["website/exercises/", "scripts/check_exercises.py", "scripts/course_qmd.py"] + ENV,
    "Run R examples": WEBSITE + ["scripts/check_examples.py", "scripts/course_qmd.py"] + ENV,
    "Variant chain": STARTERS + ["scripts/check_variant_chain.R"] + ENV,
    "Agent cases": STARTERS + ["website/lessons/09-sequence-analysis/", "scripts/check_agent_cases.R"] + ENV,
    "Assignment references": STARTERS + ["scripts/check_assignment_refs.R"] + ENV,
    "Package starters": STARTERS + ["scripts/build_projects.py"],
    "Practice folders": WEBSITE + ["scripts/build_practice.py", "scripts/course_qmd.py"] + ENV,
    "Variant chain report": STARTERS + ["scripts/check_variant_chain.R"] + ENV,
    "Render site": WEBSITE + STARTERS + ["scripts/build_projects.py", "scripts/build_practice.py",
                                         "scripts/write_version.py", "scripts/search_aliases.py"] + ENV,
    "Check site": WEBSITE + STARTERS + ["scripts/check_site.py", "scripts/build_projects.py",
                                        "scripts/build_practice.py"] + ENV,
    "Check slides": ["website/lessons/*/slides.qmd", "website/*.scss", "website/_quarto.yml",
                     "website/_extensions/", "tests/check_slides.py"] + ENV,
    "Check track design": WEBSITE + STARTERS + ["tests/check_track.py", "tests/site_server.py",
                                                "scripts/build_projects.py", "scripts/build_practice.py"] + ENV,
    "Build and check the module 11 package": STARTERS + ["scripts/check_package.R"] + ENV,
    "Browser journey": WEBSITE + STARTERS + ["tests/check_browser.py", "tests/site_server.py",
                                             "scripts/build_projects.py"] + ENV,
    # Not a step: the non-page files whose change makes frozen render results stale.
    "freeze": ["website/"],
}

# Files that change how pages look but never what their R code computes. A
# change to them re-renders the site but keeps the frozen R results. A Lua
# filter that rewrites R code would be the exception: then delete website/_freeze.
NOT_FREEZE = (".css", ".scss", ".js", ".lua", ".svg", ".png")


def files_for(prefixes, only_non_qmd=False):
    out = subprocess.run(["git", "ls-files", "-co", "--exclude-standard", "-z"],
                         cwd=ROOT, check=True, capture_output=True).stdout.decode()
    plain = tuple(p for p in prefixes if "*" not in p)
    globs = [p for p in prefixes if "*" in p]
    names = sorted(n for n in out.split("\0")
                   if n and (n.startswith(plain) or any(fnmatch.fnmatch(n, g) for g in globs)))
    if only_non_qmd:
        names = [n for n in names if not n.endswith((".qmd",) + NOT_FREEZE)]
    return names


def key(name, extra=""):
    if name not in INPUTS:
        raise SystemExit(f"Unknown step: {name}")
    h = hashlib.sha256(f"{name}\n{extra}\n".encode())
    for rel in files_for(INPUTS[name], only_non_qmd=(name == "freeze")):
        path = ROOT / rel
        if path.is_file():
            h.update(rel.encode() + b"\0")
            h.update(hashlib.sha256(path.read_bytes()).digest())
    return h.hexdigest()


def page_parts(path):
    text = path.read_text()
    m = re.match(r"---\n.*?\n---\n", text, re.S)
    head = m.group(0) if m else ""
    digest = lambda t: hashlib.sha256(t.encode()).hexdigest()
    return [digest(head), digest(text[len(head):])]


def render_snapshot():
    names = files_for(INPUTS["Render site"])
    pages = [n for n in names if n.startswith("website/") and n.endswith(".qmd")]
    others = [n for n in names if n not in set(pages)]
    h = hashlib.sha256()
    for rel in others:
        path = ROOT / rel
        if path.is_file():
            h.update(rel.encode() + b"\0" + hashlib.sha256(path.read_bytes()).digest())
    return {"other": h.hexdigest(), "pages": {n: page_parts(ROOT / n) for n in pages}}


def render_plan(state):
    old, new = state.get("render"), render_snapshot()
    if not old or old["other"] != new["other"] or set(old["pages"]) != set(new["pages"]):
        return ["ALL"]
    changed = []
    for name, (head, body) in new["pages"].items():
        if old["pages"][name][0] != head:
            return ["ALL"]
        if old["pages"][name][1] != body:
            changed.append(name)
    return changed


def load():
    try:
        return json.loads(STATE.read_text())
    except (OSError, ValueError):
        return {}


def save(state):
    STATE.parent.mkdir(exist_ok=True)
    STATE.write_text(json.dumps(state, indent=1, sort_keys=True) + "\n")


def main(argv):
    if argv[:1] == ["render-plan"]:
        print("\n".join(render_plan(load())))
        return 0
    if argv[:1] == ["render-mark"]:
        state = load()
        state["render"] = render_snapshot()
        save(state)
        return 0
    if len(argv) < 2 or argv[0] not in {"fresh", "pass", "changed", "mark"}:
        raise SystemExit(__doc__)
    action, name, extra = argv[0], argv[1], " ".join(argv[2:])
    record = f"{name}|{extra}" if extra else name
    state = load()
    current = key(name, extra)
    if action in {"fresh", "changed"}:
        same = state.get(record) == current
        return 0 if same == (action == "fresh") else 1
    state[record] = current
    save(state)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
