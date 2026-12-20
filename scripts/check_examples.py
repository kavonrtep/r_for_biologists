"""Run worked R examples in a fresh session with temporary outputs.

Lesson pages: every ```r block. Module parts (Concepts guides and case studies in
website/lessons/NN-topic/ and eN-topic/): every {webr} block that is not an exercise, in page order and
in one session, as the browser runs them, with the page's `resources` files copied
into the working folder. A block marked `#| error: true` must contain at
least one line that fails; its lines run one at a time from text, so that a deliberate
syntax error does not stop the check.
"""

from pathlib import Path
import json
import re
import shutil
import subprocess
import tempfile

from course_qmd import front_matter


def run(page, code, resources=()):
    with tempfile.TemporaryDirectory() as tmp:
        for resource in resources:
            target = Path(tmp) / resource
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy(page.parent / resource, target)
        result = subprocess.run(["Rscript", "--vanilla", "-"], input=code, text=True, cwd=tmp,
                                capture_output=True)
    if result.returncode:
        raise SystemExit(f"{page}: R examples failed\n{result.stderr[-3000:]}")
    print(f"Checked {page}")


def expect_error(block):
    lines = [line for line in block.splitlines() if line.strip() and not line.startswith("#|")]
    calls = "".join(
        f"failed <- inherits(try(eval(parse(text = {json.dumps(line)}), globalenv()), silent = TRUE), "
        f"'try-error') || failed\n"
        for line in lines
    )
    return f"failed <- FALSE\n{calls}if (!failed) stop('expected an error in: ', {json.dumps(lines[-1])})\n"


lessons = Path("website/lessons")
for page in sorted(lessons.glob("[0-9]*.qmd")) + sorted(lessons.glob("e[0-9]*.qmd")):
    blocks = re.findall(r"^```r\n(.*?)^```$", page.read_text(), re.M | re.S)
    if not blocks:
        raise ValueError(f"{page}: no worked R example")
    run(page, "\n".join(blocks))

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
        run(page, "\n".join(code), [resources] if isinstance(resources, str) else resources)
