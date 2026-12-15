#!/usr/bin/env bash
# Push main, run the Pages deploy (the push run only builds), wait for it, and check pages.
#   scripts/publish.sh [site-path ...]   e.g. lessons/03-functions-testing.html
set -euo pipefail
cd "$(dirname "$0")/.."
SITE="https://kavonrtep.github.io/r_for_biologists/"
[ "$(git branch --show-current)" = main ] || { echo "Not on main." >&2; exit 1; }
[ -z "$(git status --porcelain)" ] || { echo "Commit or stash changes first." >&2; exit 1; }

timeout 90 git push -q origin main
started="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
gh workflow run pages.yml --ref main
run=""
for _ in $(seq 30); do
  sleep 4
  run="$(gh run list --workflow pages.yml --event workflow_dispatch --limit 1 \
         --json databaseId,createdAt -q ".[] | select(.createdAt >= \"$started\") | .databaseId")"
  [ -n "$run" ] && break
done
[ -n "$run" ] || { echo "The deploy run did not start." >&2; exit 1; }
echo "Deploy run $run"
timeout 1200 gh run watch "$run" --exit-status >/dev/null
gh run view "$run" --json jobs -q '.jobs[] | "\(.name): \(.conclusion)"'
for path in "" "$@"; do
  code="$(curl -s -o /dev/null -w '%{http_code}' "$SITE$path")"
  echo "$code $SITE$path"
  [ "$code" = 200 ] || exit 1
done
