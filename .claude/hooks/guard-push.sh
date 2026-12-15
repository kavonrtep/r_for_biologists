#!/usr/bin/env bash
# PreToolUse (Bash): a bare `git push` can hang on SSH; publishing also needs the Pages dispatch run.
cmd="$(jq -r '.tool_input.command // empty')"
if printf '%s\n' "$cmd" | grep -qE '(^|[;&|(]|&&|\|\|)[[:space:]]*git([[:space:]]+-C[[:space:]]+[^[:space:]]+)?[[:space:]]+push\b'; then
  echo "Use scripts/publish.sh to push and deploy (or wrap the push in 'timeout 90' if you only need to push)." >&2
  exit 2
fi
exit 0
