#!/usr/bin/env bash
# Remove student or test accounts: the account, its home, its assignment repositories and
# its key bundle.
#
# Usage (as root on the server):
#   ./classroom/remove-accounts.sh [--keys /root/r-course-keys] accounts.txt
#
# accounts.txt has the same format as students.txt (account name first). Members of
# r-course-staff and the image's default user (uid 1000) are refused. Running processes of
# the account are stopped first. This cannot be undone: export what you want to keep with
# collect-assignment.sh before.
set -euo pipefail

GIT_ROOT=/srv/r-course/git
KEYS=/root/r-course-keys
die() { echo "error: $*" >&2; exit 1; }
while [[ $# -gt 0 ]]; do
  case "$1" in
    --keys) KEYS=$2; shift 2 ;;
    --git-root) GIT_ROOT=$2; shift 2 ;;
    -h|--help) sed -n '2,/^set -euo/p' "$0" | sed '$d; s/^# \{0,1\}//'; exit 0 ;;
    -*) die "unknown option $1" ;;
    *) break ;;
  esac
done
[[ $# -eq 1 ]] || die "expected accounts.txt (see --help)"
[[ $EUID -eq 0 ]] || die "run as root"
staff=" $(getent group r-course-staff | cut -d: -f4 | tr ',' ' ') $(getent passwd 1000 | cut -d: -f1) "

while IFS= read -r line || [[ -n "$line" ]]; do
  read -r user _ <<<"${line%%#*}" || true
  [[ -z "${user:-}" ]] && continue
  [[ "$staff" == *" $user "* ]] && die "$user is staff; refusing"
  if id "$user" >/dev/null 2>&1; then
    [[ $(id -u "$user") -ge 1000 ]] || die "$user is a system account; refusing"
    pkill -KILL -u "$user" 2>/dev/null || true
    loginctl terminate-user "$user" 2>/dev/null || true
    userdel --remove "$user" 2>/dev/null || userdel --remove --force "$user"
  fi
  rm -rf "${GIT_ROOT:?}/$user" "${KEYS:?}/$user" "$KEYS/$user.zip"
  if [[ -f "$KEYS/passphrases.tsv" ]]; then
    grep -v "^$user	" "$KEYS/passphrases.tsv" > "$KEYS/passphrases.tsv.tmp" || true
    mv "$KEYS/passphrases.tsv.tmp" "$KEYS/passphrases.tsv"
  fi
  echo "removed $user"
done < "$1"
