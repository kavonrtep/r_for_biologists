#!/usr/bin/env bash
# Run the course checks in order, stopping at the first failure.
#   scripts/check_all.sh          quick: lint, metadata, exercises, R examples (seconds)
#   scripts/check_all.sh full     + package starters, render, site and slide checks (minutes)
#   scripts/check_all.sh browser  + the student-journey browser test (3-4 more minutes)
set -euo pipefail
cd "$(dirname "$0")/.."
level="${1:-quick}"
QUARTO_BIN="/usr/share/positron/resources/app/quarto/bin"
export PATH="$QUARTO_BIN:$PWD/.conda/bin:$PATH"
step() { printf '\n== %s\n' "$1"; shift; "$@"; }

step "Lint sources" python3 scripts/lint_content.py
step "Validate metadata" python3 scripts/validate_content.py
step "Verify exercises" python3 scripts/check_exercises.py
step "Run R examples" python3 scripts/check_examples.py
step "Variant chain" Rscript --vanilla scripts/check_variant_chain.R
step "Agent cases" Rscript --vanilla scripts/check_agent_cases.R
step "Assignment references" Rscript --vanilla scripts/check_assignment_refs.R
[ "$level" = quick ] && { echo; echo "Quick checks passed."; exit 0; }

[ -x .venv-test/bin/python ] || scripts/setup_test_env.sh
step "Package starters" python3 scripts/build_projects.py --target pages
step "Variant chain report" Rscript --vanilla scripts/check_variant_chain.R --render
render_site() {
  local log; log="$(mktemp)"
  quarto render website >"$log" 2>&1 || { tail -30 "$log"; return 1; }
  if grep -iE "^(WARN|ERROR)" "$log"; then return 1; fi
  echo "Rendered without warnings."
}
step "Render site" render_site
step "Check site" python3 scripts/check_site.py --site website/_site
step "Check slides" .venv-test/bin/python tests/check_slides.py
step "Build and check the module 11 package" Rscript --vanilla scripts/check_package.R
[ "$level" = full ] && { echo; echo "Full checks passed."; exit 0; }

step "Browser journey" .venv-test/bin/python tests/check_browser.py
echo; echo "All checks passed, including the browser test."
