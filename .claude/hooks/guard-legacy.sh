#!/usr/bin/env bash
# PreToolUse (Write|Edit): the legacy course is a read-only reference.
f="$(jq -r '.tool_input.file_path // empty')"
case "$(realpath -m "$f" 2>/dev/null)" in
  /home/petr/workspace/r_intro|/home/petr/workspace/r_intro/*)
    echo "The legacy course (/home/petr/workspace/r_intro) is read-only. Rewrite the material in this repository instead." >&2
    exit 2 ;;
esac
exit 0
