#!/usr/bin/env bash
# Report and export the handed-in state of an assignment.
#
# Usage (as root or as a member of the staff group):
#   ./classroom/collect-assignment.sh ASSIGNMENT students.txt [--deadline "2027-03-01 23:59"] [--export DIR]
#
# For each student it prints the number of student commits, the last commit time and
# message. With --deadline it reports the last commit at or before the deadline and marks
# students who pushed later. With --export it writes DIR/<student>/ with the files of that
# commit (the latest, or the last one before the deadline), ready for marking.
#
# To give feedback, clone the student's repository, add FEEDBACK.md or comments, commit
# and push. The student runs `git pull`.
set -euo pipefail

GIT_ROOT=/srv/r-course/git
DEADLINE=""
EXPORT=""
die() { echo "error: $*" >&2; exit 1; }
args=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    --git-root) GIT_ROOT=$2; shift 2 ;;
    --deadline) DEADLINE=$2; shift 2 ;;
    --export) EXPORT=$2; shift 2 ;;
    -h|--help) sed -n '2,/^set -euo/p' "$0" | sed '$d; s/^# \{0,1\}//'; exit 0 ;;
    *) args+=("$1"); shift ;;
  esac
done
[[ ${#args[@]} -eq 2 ]] || die "expected ASSIGNMENT students.txt (see --help)"
ASSIGNMENT=${args[0]}; STUDENTS=${args[1]}

# Repositories belong to the students; let Git read them as another user.
g() { git -c safe.directory='*' -C "$1" "${@:2}"; }

printf '%-14s %8s  %-19s  %s\n' account commits last-commit message
# commits = commits after the starter, including any feedback commits
while IFS= read -r line || [[ -n "$line" ]]; do
  user=$(echo "${line%%#*}" | tr -d '[:space:]')
  [[ -z "$user" ]] && continue
  repo="$GIT_ROOT/$user/$ASSIGNMENT.git"
  if [[ ! -d "$repo" ]]; then
    printf '%-14s %8s\n' "$user" "no repo"
    continue
  fi
  ref=main
  late=""
  if [[ -n "$DEADLINE" ]]; then
    ontime=$(g "$repo" rev-list -1 --before="$DEADLINE" main || true)
    if [[ -z "$ontime" ]]; then
      printf '%-14s %8s\n' "$user" "nothing before the deadline"
      continue
    fi
    [[ "$(g "$repo" rev-parse main)" != "$ontime" ]] && late="  (later commits after deadline)"
    ref=$ontime
  fi
  n=$(( $(g "$repo" rev-list --count "$ref") - 1 ))
  when=$(g "$repo" log -1 --format='%ci' "$ref" | cut -c1-19)
  msg=$(g "$repo" log -1 --format='%s' "$ref")
  printf '%-14s %8s  %-19s  %s%s\n' "$user" "$n" "$when" "$msg" "$late"
  if [[ -n "$EXPORT" ]]; then
    mkdir -p "$EXPORT/$user"
    g "$repo" archive "$ref" | tar -x -C "$EXPORT/$user"
  fi
done < "$STUDENTS"
