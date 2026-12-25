#!/usr/bin/env bash
# Run the course checks in order, stopping at the first failure.
#   scripts/check_all.sh [LEVEL] [--resume] [--engine chromium|firefox|both]
#
#   LEVEL quick    lint, metadata, exercises, R examples (seconds; the default)
#         full     + package starters, render, site and slide checks (minutes)
#         browser  + the student-journey browser test
#   --resume       skip each step that already passed on the same inputs
#                  (see scripts/check_state.py); a changed file reruns only the
#                  steps that depend on it. If only the text of some pages
#                  changed (not their front matter), only those pages are
#                  rendered; anything else renders the whole site.
#   --engine       browser for the journey; default both. Use chromium while
#                  working and both before scripts/publish.sh.
#
# Every passing step is recorded in .check-state/, with or without --resume.
# The site is rendered with Quarto's freeze: a page's R output is reused until
# the page changes. If any other file under website/ changes (data, helpers,
# _quarto.yml), the frozen results are discarded and every page runs again.
set -euo pipefail
cd "$(dirname "$0")/.."

level=quick resume=0 engine=both
while [ $# -gt 0 ]; do
  case "$1" in
    quick|full|browser) level="$1" ;;
    --resume) resume=1 ;;
    --engine) engine="${2:?--engine needs chromium, firefox or both}"; shift ;;
    --engine=*) engine="${1#--engine=}" ;;
    *) echo "Unknown argument: $1" >&2; exit 2 ;;
  esac
  shift
done
case "$engine" in chromium|firefox|both) ;; *) echo "Unknown engine: $engine" >&2; exit 2 ;; esac

QUARTO_BIN="/usr/share/positron/resources/app/quarto/bin"
export PATH="$QUARTO_BIN:$PWD/.conda/bin:$PATH"
state() { python3 scripts/check_state.py "$@"; }

# step NAME [EXTRA --] COMMAND...: run COMMAND unless --resume and NAME passed
# on the current inputs; record the pass afterwards.
step() {
  local name="$1" extra=""; shift
  if [ "${2:-}" = "--" ]; then extra="$1"; shift 2; fi
  if [ "$resume" = 1 ] && state fresh "$name" $extra; then
    printf '\n== %s (unchanged, skipped)\n' "$name"; return 0
  fi
  printf '\n== %s\n' "$name"
  local t0=$SECONDS
  "$@"
  state pass "$name" $extra
  printf '   %s: %ds\n' "$name" $((SECONDS - t0))
}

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
step "Practice folders" python3 scripts/build_practice.py --verify
step "Variant chain report" Rscript --vanilla scripts/check_variant_chain.R --render
render_site() {
  if [ -d website/_freeze ] && state changed freeze; then
    echo "Data or settings under website/ changed: discarding frozen results."
    rm -rf website/_freeze
  fi
  local log plan; log="$(mktemp)"
  plan=ALL
  [ "$resume" = 1 ] && [ -d website/_site ] && plan="$(state render-plan)"
  if [ "$plan" = ALL ]; then
    quarto render website >"$log" 2>&1 || { tail -30 "$log"; return 1; }
  else
    # Only the bodies of these pages changed: render them alone into _site.
    for page in $plan; do
      echo "Rendering $page"
      quarto render "$page" >>"$log" 2>&1 || { tail -30 "$log"; return 1; }
    done
  fi
  if grep -iE "^(WARN|ERROR)" "$log"; then return 1; fi
  state mark freeze
  state render-mark
  echo "Rendered without warnings."
}
step "Render site" render_site
step "Check site" python3 scripts/check_site.py --site website/_site
step "Check slides" .venv-test/bin/python tests/check_slides.py
# The optional Track design (docs/design/track.md), only while it is switched on.
if grep -q '^  default: track' website/_quarto.yml; then
  step "Check track design" "$engine" -- .venv-test/bin/python tests/check_track.py --engine "$engine"
fi
step "Build and check the module 11 package" Rscript --vanilla scripts/check_package.R
[ "$level" = full ] && { echo; echo "Full checks passed."; exit 0; }

# Each engine is recorded separately, so that --resume after a Chromium run
# with --engine both runs only Firefox.
engines=(chromium firefox); [ "$engine" = both ] || engines=("$engine")
for e in "${engines[@]}"; do
  step "Browser journey" "$e" -- .venv-test/bin/python tests/check_browser.py --engine "$e"
done
echo; echo "All checks passed, including the browser test (${engines[*]})."
