#!/usr/bin/env bash
# Report and export the handed-in state of an assignment.
#
# Usage (as root or as a member of the staff group):
#   ./classroom/collect-assignment.sh ASSIGNMENT students.txt [--record FILE | --accepted FILE]
#                                     [--deadline "2027-03-01 23:59"] [--export NEWDIR]
#
# For each student it prints the account, the full name stored with the account, the number
# of student commits, the last commit time and message.
#
# Deadlines. Commit times are set by the student's computer, so they do not show when a
# push arrived. To enforce a deadline, run the script with --record FILE at the cutoff
# (by hand, or with `at`): it writes the commit that main points to at that moment for
# each student to FILE. Later, --accepted FILE reports and exports exactly those commits,
# and marks students who pushed afterwards. --deadline only reports the last commit
# whose own time is before the deadline; treat it as advisory.
#
# With --export it writes NEWDIR/<student>/ with the files of the reported commit, ready
# for marking. NEWDIR must not exist yet, so that no files from an earlier export remain.
#
# To give feedback, clone the student's repository, add FEEDBACK.md or comments, commit
# and push. The student runs `git pull`.
set -euo pipefail

GIT_ROOT=/srv/r-course/git
DEADLINE=""
EXPORT=""
RECORD=""
ACCEPTED=""
die() { echo "error: $*" >&2; exit 1; }
args=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    --git-root) GIT_ROOT=$2; shift 2 ;;
    --deadline) DEADLINE=$2; shift 2 ;;
    --export) EXPORT=$2; shift 2 ;;
    --record) RECORD=$2; shift 2 ;;
    --accepted) ACCEPTED=$2; shift 2 ;;
    -h|--help) sed -n '2,/^set -euo/p' "$0" | sed '$d; s/^# \{0,1\}//'; exit 0 ;;
    *) args+=("$1"); shift ;;
  esac
done
[[ ${#args[@]} -eq 2 ]] || die "expected ASSIGNMENT students.txt (see --help)"
ASSIGNMENT=${args[0]}; STUDENTS=${args[1]}
[[ -n "$RECORD" && -n "$ACCEPTED" ]] && die "use either --record or --accepted"
[[ -n "$ACCEPTED" && -n "$DEADLINE" ]] && die "use either --accepted or --deadline"
[[ -n "$ACCEPTED" && ! -f "$ACCEPTED" ]] && die "no such file: $ACCEPTED"
[[ -n "$EXPORT" && -e "$EXPORT" ]] && die "$EXPORT exists; export to a new directory"
if [[ -n "$RECORD" ]]; then
  [[ -e "$RECORD" ]] && die "$RECORD exists; record each cutoff in a new file"
  printf '# %s recorded %s\n' "$ASSIGNMENT" "$(date '+%Y-%m-%d %H:%M:%S %z')" > "$RECORD"
fi

# Repositories belong to the students; let Git read them as another user.
g() { git -c safe.directory='*' -C "$1" "${@:2}"; }

printf '%-14s %-22s %8s  %-19s  %s\n' account name commits last-commit message
# commits = commits after the starter, including any feedback commits
while IFS= read -r line || [[ -n "$line" ]]; do
  read -r user _ <<<"${line%%#*}" || true
  [[ -z "${user:-}" ]] && continue
  fullname=$( (getent passwd "$user" || true) | cut -d: -f5 | cut -d, -f1)
  repo="$GIT_ROOT/$user/$ASSIGNMENT.git"
  if [[ ! -d "$repo" ]]; then
    printf '%-14s %-22s %8s\n' "$user" "${fullname:0:22}" "no repo"
    continue
  fi
  ref=main
  late=""
  if [[ -n "$RECORD" ]]; then
    printf '%s\t%s\n' "$user" "$(g "$repo" rev-parse main)" >> "$RECORD"
  fi
  if [[ -n "$ACCEPTED" ]]; then
    accepted=$(awk -F'\t' -v u="$user" '$1 == u {print $2}' "$ACCEPTED")
    if [[ -z "$accepted" ]]; then
      printf '%-14s %-22s %8s\n' "$user" "${fullname:0:22}" "not in the record"
      continue
    fi
    [[ "$(g "$repo" rev-parse main)" != "$accepted" ]] && late="  (pushed again after the cutoff)"
    ref=$accepted
  elif [[ -n "$DEADLINE" ]]; then
    ontime=$(g "$repo" rev-list -1 --before="$DEADLINE" main || true)
    if [[ -z "$ontime" ]]; then
      printf '%-14s %-22s %8s\n' "$user" "${fullname:0:22}" "nothing before the deadline"
      continue
    fi
    [[ "$(g "$repo" rev-parse main)" != "$ontime" ]] && late="  (later commits after deadline)"
    ref=$ontime
  fi
  n=$(( $(g "$repo" rev-list --count "$ref") - 1 ))
  when=$(g "$repo" log -1 --format='%ci' "$ref" | cut -c1-19)
  msg=$(g "$repo" log -1 --format='%s' "$ref")
  printf '%-14s %-22s %8s  %-19s  %s%s\n' "$user" "${fullname:0:22}" "$n" "$when" "$msg" "$late"
  if [[ -n "$EXPORT" ]]; then
    mkdir -p "$EXPORT/$user"
    g "$repo" archive "$ref" | tar -x -C "$EXPORT/$user"
  fi
done < "$STUDENTS"
