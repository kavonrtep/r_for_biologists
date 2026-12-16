"""Verify browser exercises: each solution passes its check, and the starting code does not.

Each exercise needs a hidden solution cell (`#| solution: true`); exercise pages set
`live: show-solutions: false`, so students never see them. Run from the repository root:

    python3 scripts/check_exercises.py [page.qmd ...]
"""
import json
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
from course_qmd import exercises, front_matter  # noqa: E402

RUNNER = r"""
pdf(NULL)
grade <- function(id, label, setup, code, check) {
  env <- new.env(parent = globalenv())
  if (nzchar(setup)) eval(parse(text = setup), env)
  out <- tryCatch({
    exprs <- parse(text = code)
    res <- NULL
    # Printed output of the code is discarded: stdout carries the grading lines.
    for (e in exprs) utils::capture.output(res <- withVisible(eval(e, env))$value)
    chk <- new.env(parent = globalenv())
    assign(".result", res, chk); assign(".envir_result", env, chk); assign(".user_code", code, chk)
    g <- eval(parse(text = check), chk)
    if (isTRUE(g$correct)) "correct" else paste("incorrect:", g$message)
  }, error = function(e) paste("error:", conditionMessage(e)))
  cat(sprintf("%s\t%s\t%s\n", id, label, gsub("[\r\n]+", " ", out)))
}
"""


def page_packages(text):
    """Packages that the page's webR runtime installs and attaches before any code runs."""
    webr = front_matter(text)[0].get("webr") or {}
    return list(webr.get("packages") or [])


def run_page(text, calls):
    """Grade one page's exercises in a fresh R session with the page's packages attached."""
    attach = "".join(f"suppressPackageStartupMessages(library({json.dumps(p)}, character.only = TRUE))\n"
                     for p in page_packages(text))
    result = subprocess.run(["Rscript", "--vanilla", "-"], input=attach + RUNNER + "\n".join(calls),
                            capture_output=True, text=True)
    if result.returncode:
        sys.exit(result.stderr)
    return result.stdout.splitlines()


def main(pages):
    lines, problems = [], []
    for page in pages:
        text = Path(page).read_text()
        calls = []
        for eid, ex in exercises(text).items():
            where = f"{page}:{ex['line']} {eid}"
            missing = [k for k in ("code", "check", "solution") if k not in ex]
            if missing:
                problems.append(f"{where}: missing {', '.join(missing)}")
                continue
            for label in ("solution", "code"):
                calls.append(f"grade({json.dumps(where)}, {json.dumps(label)}, "
                             f"{json.dumps(ex.get('setup', ''))}, {json.dumps(ex[label])}, "
                             f"{json.dumps(ex['check'])})")
        if calls:
            lines += run_page(text, calls)
    count = 0
    for line in lines:
        where, label, outcome = line.split("\t", 2)
        if label == "solution":
            count += 1
            if outcome != "correct":
                problems.append(f"{where}: solution is not accepted ({outcome})")
        elif outcome == "correct":
            problems.append(f"{where}: the starting code already passes the check")
    if problems:
        sys.exit("\n".join(problems))
    print(f"Verified {count} exercises in {len(pages)} pages.")


if __name__ == "__main__":
    main(sys.argv[1:] or sorted(str(p) for p in Path("website/exercises").glob("*.qmd")))
