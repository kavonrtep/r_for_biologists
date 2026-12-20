"""Run worked R examples in a fresh session with temporary outputs.

Lesson pages: every ```r block. Module parts (Concepts guides and case studies in
website/lessons/NN-topic/ and eN-topic/): every {webr} block that is not an exercise, in page order and
in one session, as the browser runs them, with the page's `resources` files copied
into the working folder. A block marked `#| error: true` must contain at
least one line that fails; its lines run one at a time from text, so that a deliberate
syntax error does not stop the check.

A page whose code, resource files and R environment are unchanged since it last
passed is not run again (.check-state/examples.json); --all runs every page.
The other pages run in parallel.
"""

from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import hashlib
import json
import os
import sys
import re
import shutil
import subprocess
import tempfile

from course_qmd import front_matter


CACHE = Path(".check-state/examples.json")
ENV_FILES = [Path("environment.yml"), Path(__file__)]


def page_key(page, code, resources):
    h = hashlib.sha256(code.encode())
    for path in [page.parent / r for r in resources] + ENV_FILES:
        h.update(str(path).encode() + b"\0" + path.read_bytes())
    return h.hexdigest()


def run(page, code, resources=()):
    with tempfile.TemporaryDirectory() as tmp:
        for resource in resources:
            target = Path(tmp) / resource
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy(page.parent / resource, target)
        result = subprocess.run(["Rscript", "--vanilla", "-"], input=code, text=True, cwd=tmp,
                                capture_output=True)
    if result.returncode:
        return f"{page}: R examples failed\n{result.stderr[-3000:]}"
    print(f"Checked {page}", flush=True)
    return None


def expect_error(block):
    lines = [line for line in block.splitlines() if line.strip() and not line.startswith("#|")]
    calls = "".join(
        f"failed <- inherits(try(eval(parse(text = {json.dumps(line)}), globalenv()), silent = TRUE), "
        f"'try-error') || failed\n"
        for line in lines
    )
    return f"failed <- FALSE\n{calls}if (!failed) stop('expected an error in: ', {json.dumps(lines[-1])})\n"


lessons = Path("website/lessons")
jobs = []   # (page, code, resources)
for page in sorted(lessons.glob("[0-9]*.qmd")) + sorted(lessons.glob("e[0-9]*.qmd")):
    blocks = re.findall(r"^```r\n(.*?)^```$", page.read_text(), re.M | re.S)
    if not blocks:
        raise ValueError(f"{page}: no worked R example")
    jobs.append((page, "\n".join(blocks), []))

for page in sorted(lessons.glob("[0-9]*/*.qmd")) + sorted(lessons.glob("e[0-9]*/*.qmd")):
    code = []
    for block in re.findall(r"^```\{webr\}\n(.*?)^```$", page.read_text(), re.M | re.S):
        if re.search(r"^#\| *exercise:", block, re.M):
            continue
        if re.search(r"^#\| *error: *true", block, re.M):
            code.append(expect_error(block))
        else:
            code.append(block)
    if code:
        resources = front_matter(page.read_text())[0].get("resources") or []
        jobs.append((page, "\n".join(code), [resources] if isinstance(resources, str) else resources))

try:
    cache = {} if "--all" in sys.argv else json.loads(CACHE.read_text())
except (OSError, ValueError):
    cache = {}
keys = {str(page): page_key(page, code, res) for page, code, res in jobs}
todo = [job for job in jobs if cache.get(str(job[0])) != keys[str(job[0])]]
skipped = len(jobs) - len(todo)
with ThreadPoolExecutor(max_workers=min(4, os.cpu_count() or 1)) as pool:
    results = list(pool.map(lambda job: run(*job), todo))
for (page, _, _), error in zip(todo, results):
    if error is None:
        cache[str(page)] = keys[str(page)]
CACHE.parent.mkdir(exist_ok=True)
CACHE.write_text(json.dumps(cache, indent=1, sort_keys=True) + "\n")
errors = [e for e in results if e]
if errors:
    raise SystemExit("\n\n".join(errors))
print(f"R examples: {len(todo)} pages run, {skipped} unchanged.")
