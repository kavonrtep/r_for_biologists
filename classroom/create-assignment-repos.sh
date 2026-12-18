#!/usr/bin/env bash
# Create one Git repository per student for an assignment, seeded with the starter files.
#
# Usage (as root on the server):
#   ./classroom/create-assignment-repos.sh ASSIGNMENT STARTER_DIR students.txt
# students.txt is the list used for create-student-accounts.sh (account name first).
# Example:
#   ./classroom/create-assignment-repos.sh 01-growth starters/bacterial-growth students.txt
#
# For each student it creates GIT_ROOT/<student>/<ASSIGNMENT>.git, a bare repository whose
# first commit contains STARTER_DIR. The repository belongs to the student and to the staff
# group, so the student and the instructor can push to it and other students cannot read it.
# Students then run:
#   git clone GIT_ROOT/<student>/<ASSIGNMENT>.git ~/<ASSIGNMENT>
# and hand in with `git push`. Existing repositories are left unchanged.
#
# Options:
#   --git-root DIR   Where repositories live (default /srv/r-course/git).
#   --staff GROUP    Group of instructors (default r-course-staff; created if missing).
#   --no-chown       Do not change owners (testing as an ordinary user).
set -euo pipefail

GIT_ROOT=/srv/r-course/git
STAFF=r-course-staff
CHOWN=1
die() { echo "error: $*" >&2; exit 1; }

while [[ $# -gt 0 ]]; do
  case "$1" in
    --git-root) GIT_ROOT=$2; shift 2 ;;
    --staff) STAFF=$2; shift 2 ;;
    --no-chown) CHOWN=0; shift ;;
    -h|--help) sed -n '2,/^set -euo/p' "$0" | sed '$d; s/^# \{0,1\}//'; exit 0 ;;
    -*) die "unknown option $1" ;;
    *) break ;;
  esac
done
[[ $# -eq 3 ]] || die "expected ASSIGNMENT STARTER_DIR students.txt (see --help)"
ASSIGNMENT=$1; STARTER=$2; STUDENTS=$3
[[ "$ASSIGNMENT" =~ ^[a-z0-9][a-z0-9_-]*$ ]] || die "assignment name: lower case, digits, - and _ only"
[[ -d "$STARTER" ]] || die "starter directory $STARTER not found"
[[ -r "$STUDENTS" ]] || die "cannot read $STUDENTS"
if [[ $CHOWN -eq 1 ]]; then
  [[ $EUID -eq 0 ]] || die "run as root, or use --no-chown for a test"
  getent group "$STAFF" >/dev/null || groupadd "$STAFF"
fi

mkdir -p "$GIT_ROOT"
chmod 755 "$GIT_ROOT"
seed=$(mktemp -d)
trap 'rm -rf "$seed"' EXIT

count=0
while IFS= read -r line || [[ -n "$line" ]]; do
  read -r user _ <<<"${line%%#*}" || true
  [[ -z "${user:-}" ]] && continue
  if [[ $CHOWN -eq 1 ]]; then id "$user" >/dev/null 2>&1 || die "no account $user"; fi
  repo="$GIT_ROOT/$user/$ASSIGNMENT.git"
  if [[ -e "$repo" ]]; then
    echo "skip $user: $repo exists"
    continue
  fi
  mkdir -p "$GIT_ROOT/$user"
  git init --quiet --bare --shared=0660 --initial-branch=main "$repo"

  work="$seed/$user"
  rm -rf "$work"
  cp -R "$STARTER" "$work"
  git -C "$work" init --quiet --initial-branch=main
  git -C "$work" add -A
  git -C "$work" -c user.name="R for Biologists" -c user.email="course@invalid" \
    commit --quiet -m "Starter for $ASSIGNMENT"
  git -C "$work" push --quiet "$repo" main

  if [[ $CHOWN -eq 1 ]]; then
    chown -R "$user:$STAFF" "$GIT_ROOT/$user"
    chmod 2770 "$GIT_ROOT/$user"
    find "$repo" -type d -exec chmod 2770 {} +
    find "$repo" -type f -exec chmod g+rw,o-rwx {} +
  fi
  echo "created $repo"
  count=$((count + 1))
done < "$STUDENTS"
echo "$count repositories created for $ASSIGNMENT."
