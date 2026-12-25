"""Fast source checks for course pages, for mistakes that otherwise appear only after rendering.

    python3 scripts/lint_content.py [page.qmd ...]    # default: every page under website/

Runs in well under a second, so it is also used by the Claude Code edit hook.
"""
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
from course_qmd import cells, course_pages, exercises, front_matter  # noqa: E402

STATUSES = {"draft", "review", "ready"}
PART = re.compile(r"\*\*\d+ · \[([^\]]+)\]\(([^)]+)\)\*\*")
_NEXT = None
_WEEKS = None


def week_minutes():
    """Minutes of each card of a core module, from website/_track/course.yml."""
    global _WEEKS
    if _WEEKS is None:
        import yaml
        _WEEKS = {}
        for m in yaml.safe_load(Path("website/_track/course.yml").read_text())["modules"]:
            week = {}
            for when in ("class", "after"):
                week[when] = {k: int(v) for k, v in (x.split() for x in m[when].split(","))}
            practice = week["class"].get("practice", 0) + week["after"].get("practice", 0)
            a_in, a_after = week["class"].get("assignment", 0), week["after"]["assignment"]
            _WEEKS[Path(f"website/lessons/{m['stem']}.qmd")] = {
                "Practice": f"{practice} min Core",
                "Case study": f"{week['class']['case']} min",
                "Mental models": f"{week['after']['models']} min",
                "Assignment": f"{a_in} + {a_after} min" if a_in else f"{a_after} min",
            }
    return _WEEKS


NUMBERS = ("zero one two three four five six seven eight nine ten eleven twelve thirteen fourteen fifteen "
           "sixteen seventeen eighteen nineteen twenty twenty-one twenty-two twenty-three twenty-four twenty-five").split()


def check_exercise_count(page, text, report):
    """The Practice card says how many graded exercises its page has: that must stay true."""
    found = re.search(r"\*\*\d+ · \[Practice\]\(([^)]+)\)\*\*.*?\n\[([^\]\n]*)\]\{\.part-lead\}", text, re.S)
    if not found or not page.is_relative_to(Path("website/lessons")) or page.parent != Path("website/lessons"):
        return
    practice = (page.parent / found.group(1)).resolve()
    if not practice.exists():
        return
    practice_text = practice.read_text()
    graded = sum(1 for e in exercises(practice_text).values() if "check" in e)
    want = week_minutes().get(page, {}).get("Practice")
    core = front_matter(practice_text)[0].get("core_minutes")
    if want and str(core) + " min Core" != want:
        report(1, f"{practice.name} has core_minutes: {core}, but course.yml gives {want!r} for this module")
    word = found.group(2).split()[0].lower()
    line = text[:found.end()].count("\n") + 1
    if word not in NUMBERS:
        report(line, f"the Practice card should say how many exercises there are: {NUMBERS[graded].capitalize()}")
    elif NUMBERS.index(word) != graded:
        report(line, f"the Practice card says {word} exercises, but {practice.name} has {graded} graded exercises")


def check_card_minutes(page, lines, report):
    """The time tag on a module page's part card must agree with course.yml."""
    want = week_minutes().get(page)
    if not want:
        return
    card = None
    for number, line in enumerate(lines, 1):
        found = PART.search(line)
        if found:
            card = found.group(1)
            continue
        tags = re.findall(r"\[([^\]]+)\]\{\.part-tag\}", line)
        if card in want and tags:
            times = [t for t in tags if re.search(r"\d+ (min|hour)", t)]
            if times != [want[card]]:
                report(number, f"the {card} card says {times or 'no time'}, but course.yml gives {want[card]!r}")
            card = None


def next_pages():
    """The page each module page's "next" arrow opens: the overview, then the parts
    in the order of its numbered cards, without the slides (as in _track/track.lua)."""
    global _NEXT
    if _NEXT is None:
        _NEXT = {}
        for hub in sorted(Path("website/lessons").glob("*.qmd")):
            chain = [hub] + [(hub.parent / href).resolve().relative_to(Path.cwd())
                             for name, href in PART.findall(hub.read_text()) if name != "Slides"]
            for here, there in zip(chain, chain[1:]):
                _NEXT[here] = there
    return _NEXT


def check_next(page, lines, body_line, report):
    """A sentence that starts with "Next", or the first item under "What to do next",
    must point where the page's next arrow points."""
    target = next_pages().get(page)
    if not target:
        return
    after_heading = False
    for number, line in enumerate(lines, 1):
        if number < body_line:
            continue
        if line.startswith("## "):
            after_heading = "what to do next" in line.lower()
            continue
        first_item = after_heading and line.startswith("- ")
        if not (re.match(r"^(\*\*)?Next\b", line) or first_item):
            continue
        after_heading = False
        links = [t for t in re.findall(r"\]\(([^)#\s]+\.qmd)", line)]
        if not links:
            continue
        linked = (page.parent / links[0]).resolve().relative_to(Path.cwd())
        if linked != target:
            report(number, f"this says the next page is {links[0]}, but the next arrow opens {target.name}")


def lint(page):
    text = page.read_text()
    problems = []

    def report(line, message):
        problems.append(f"{page}:{line}: {message}")

    try:
        meta, body_line = front_matter(text)
    except Exception as error:  # noqa: BLE001
        return [f"{page}:1: front matter is not valid YAML ({error})"]
    lines = text.split("\n")
    depth = len(page.relative_to("website").parts) - 1
    up = "../" * depth

    if "status" in meta and meta["status"] not in STATUSES:
        report(1, f"status must be one of {sorted(STATUSES)}")

    fmt = meta.get("format") or {}
    live = isinstance(fmt, dict) and "live-html" in fmt
    webr = [c for c in cells(text) if c["engine"] == "webr"]
    if webr and not live:
        report(webr[0]["line"], "webR cells need `format: live-html` in this page's front matter")
    if live:
        opts = fmt["live-html"] or {}
        for key, value in (("theme", "cosmo"), ("css", f"{up}course.css")):
            if opts.get(key) != value:
                report(1, f"live-html pages do not inherit site options: set `{key}: {value}`")
        if meta.get("engine") != "knitr":
            report(1, "live-html pages need `engine: knitr`")
        include = f"{{{{< include {up}_extensions/r-wasm/live/_knitr.qmd >}}}}"
        if include not in text:
            report(body_line, f"live-html pages need the line {include}")

    if page.parent.name == "exercises" and page.name != "index.qmd":
        if (meta.get("live") or {}).get("show-solutions") is not False:
            report(1, "exercise pages must set `live: show-solutions: false` (solutions are for checks only)")
        for eid, ex in exercises(text).items():
            missing = [k for k in ("code", "check", "solution", "hint") if k not in ex]
            if missing:
                report(ex["line"], f"exercise {eid} has no {', '.join(missing)}")

    if isinstance(fmt, dict) and "revealjs" in fmt and webr:
        report(webr[0]["line"], "slides run R at render time: use ```{r} cells, not {webr}")

    in_code = False
    fences = divs_open = divs_close = 0
    for number, line in enumerate(lines, 1):
        if number < body_line:
            continue
        if line.startswith("```"):
            fences += 1
            in_code = not in_code
            continue
        if in_code:
            continue
        if line.startswith("|") and "\\|" in line:
            report(number, r"`\|` renders literally in a table: write <code>&#124;</code> instead")
        if re.match(r"^:{3,}\s*\S", line):
            divs_open += 1
        elif re.match(r"^:{3,}\s*$", line):
            divs_close += 1
        for target in re.findall(r"\]\(([^)\s]+)", line):
            if "kavonrtep.github.io/r_for_biologists" in target:
                report(number, f"link to this site with a relative .qmd path, not {target}")
            elif not re.match(r"^(https?:|mailto:|#)", target) and re.search(r"\.html(#|$)", target):
                report(number, f"link to the .qmd source, not {target}")
    check_next(page, lines, body_line, report)
    check_card_minutes(page, lines, report)
    check_exercise_count(page, text, report)
    for number, line in enumerate(lines, 1):
        if "Concepts guide" in line:
            report(number, 'say "Concepts" or "the Concepts page", not "Concepts guide"')
    if fences % 2:
        report(len(lines), "unbalanced ``` code fence")
    if divs_open != divs_close:
        report(len(lines), f"{divs_open} ::: divs opened but {divs_close} closed")
    return problems


def main(paths):
    pages = [Path(p) for p in paths if p.endswith(".qmd") and Path(p).resolve().is_relative_to(Path("website").resolve())] \
        if paths else course_pages()
    pages = [p.resolve().relative_to(Path.cwd()) for p in pages]
    problems = [problem for page in pages for problem in lint(page)]
    if problems:
        sys.exit("\n".join(problems))
    print(f"Linted {len(pages)} pages.")


if __name__ == "__main__":
    main(sys.argv[1:])
