#!/usr/bin/env bash
# PostToolUse (Write|Edit): lint an edited course page; exit 2 sends the problems back to Claude.
f="$(jq -r '.tool_input.file_path // .tool_response.filePath // empty')"
case "$f" in
  "$CLAUDE_PROJECT_DIR"/website/*.qmd) ;;
  *) exit 0 ;;
esac
cd "$CLAUDE_PROJECT_DIR" || exit 0
out="$(python3 scripts/lint_content.py "$f" 2>&1)" || { echo "$out" >&2; exit 2; }
exit 0
