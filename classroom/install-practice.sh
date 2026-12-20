#!/usr/bin/env bash
# Install the practice folders (each module's web-page code as R scripts) on the classroom
# server, and put them into students' home folders. Safe to repeat: rerun it whenever the
# website is published, to bring every student up to date.
#
# Usage (as root, from the course checkout /srv/r-course/course):
#   ./classroom/install-practice.sh [--from URL-or-DIR] [--modules 01,02,e10] [ACCOUNTS.txt ...]
#
# Steps:
#   1. downloads the practice ZIPs listed in downloads/practice/manifest.json of the
#      published website (or reads them from a local build folder given with --from),
#      checks their SHA-256 sums and unpacks them into /srv/r-course/practice (readable by
#      everyone);
#   2. installs the student command /usr/local/bin/course-practice;
#   3. for every account in the ACCOUNTS files (the same lists as create-student-accounts.sh;
#      staff accounts may be listed too), runs course-practice as that user, which creates
#      ~/practice/<module>/ or updates it. Files a student changed are kept; the newest
#      version is written next to them as NAME.new.R. Nothing a student wrote is deleted.
#
# --modules limits step 3 to some modules (default: all). Without ACCOUNTS files, only
# steps 1 and 2 run, and students can fetch folders themselves with course-practice.
set -euo pipefail

FROM="https://kavonrtep.github.io/r_for_biologists/downloads/practice"
MODULES="all"
DEST=/srv/r-course/practice
lists=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    --from) FROM=$2; shift 2 ;;
    --modules) MODULES=$2; shift 2 ;;
    -h|--help) sed -n '2,22p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    -*) echo "unknown option $1" >&2; exit 2 ;;
    *) lists+=("$1"); shift ;;
  esac
done
[[ $EUID -eq 0 ]] || { echo "run as root" >&2; exit 1; }
here=$(cd "$(dirname "$0")" && pwd)

echo "== 1. Practice folders from $FROM"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
fetch() {   # fetch NAME -> $work/NAME
  if [[ -d "$FROM" ]]; then cp "$FROM/$1" "$work/$1"; else curl -fsSL -o "$work/$1" "$FROM/$1"; fi
}
fetch manifest.json
python3 - "$work/manifest.json" > "$work/list.tsv" <<'EOF'
import json, sys
for r in json.load(open(sys.argv[1])):
    print(f'{r["module"]}\t{r["filename"]}\t{r["sha256"]}')
EOF
mkdir -p "$work/unpacked"
while IFS=$'\t' read -r module file sha; do
  fetch "$file"
  echo "$sha  $work/$file" | sha256sum -c --quiet - || { echo "checksum mismatch: $file" >&2; exit 1; }
  unzip -q "$work/$file" -d "$work/unpacked"
  [[ -d "$work/unpacked/$module" ]] || { echo "$file does not contain $module/" >&2; exit 1; }
done < "$work/list.tsv"
mkdir -p "$(dirname "$DEST")"
rm -rf "$DEST.new"
mv "$work/unpacked" "$DEST.new"
chmod -R a+rX,go-w "$DEST.new"
rm -rf "$DEST.old"
[[ -d "$DEST" ]] && mv "$DEST" "$DEST.old"
mv "$DEST.new" "$DEST"
rm -rf "$DEST.old"
echo "$(wc -l < "$work/list.tsv") modules in $DEST"

echo "== 2. The course-practice command"
install -m 755 "$here/practice/course-practice" /usr/local/bin/course-practice
echo "/usr/local/bin/course-practice"

if [[ ${#lists[@]} -eq 0 ]]; then
  echo "No account lists given: students can run course-practice themselves."
  exit 0
fi

echo "== 3. Students' ~/practice folders"
mods=${MODULES//,/ }
for list in "${lists[@]}"; do
  while read -r account _; do
    account=${account%%#*}
    [[ -z "$account" ]] && continue
    if ! id "$account" >/dev/null 2>&1; then echo "  $account: no such account, skipped"; continue; fi
    home=$(getent passwd "$account" | cut -d: -f6)
    echo "  $account:"
    # shellcheck disable=SC2086
    runuser -u "$account" -- env HOME="$home" /usr/local/bin/course-practice $mods | grep -v '^Open a folder' | sed 's/^/    /'
  done < "$list"
done
