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
from course_qmd import exercises  # noqa: E402

RUNNER = r"""
grade <- function(id, label, setup, code, check) {
  env <- new.env(parent = globalenv())
  if (nzchar(setup)) eval(parse(text = setup), env)
  out <- tryCatch({
    exprs <- parse(text = code)
    res <- NULL
    for (e in exprs) res <- withVisible(eval(e, env))$value
    chk <- new.env(parent = globalenv())
    assign(".result", res, chk); assign(".envir_result", env, chk); assign(".user_code", code, chk)
    g <- eval(parse(text = check), chk)
    if (isTRUE(g$correct)) "correct" else paste("incorrect:", g$message)
  }, error = function(e) paste("error:", conditionMessage(e)))
  cat(sprintf("%s\t%s\t%s\n", id, label, gsub("[\r\n]+", " ", out)))
}
"""


def main(pages):
    calls, problems = [], []
    for page in pages:
        for eid, ex in exercises(Path(page).read_text()).items():
            where = f"{page}:{ex['line']} {eid}"
            missing = [k for k in ("code", "check", "solution") if k not in ex]
            if missing:
                problems.append(f"{where}: missing {', '.join(missing)}")
                continue
            for label in ("solution", "code"):
                calls.append(f"grade({json.dumps(where)}, {json.dumps(label)}, "
                             f"{json.dumps(ex.get('setup', ''))}, {json.dumps(ex[label])}, "
                             f"{json.dumps(ex['check'])})")
    result = subprocess.run(["Rscript", "--vanilla", "-"], input=RUNNER + "\n".join(calls),
                            capture_output=True, text=True)
    if result.returncode:
        sys.exit(result.stderr)
    count = 0
    for line in result.stdout.splitlines():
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
