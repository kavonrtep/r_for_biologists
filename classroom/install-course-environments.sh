#!/usr/bin/env bash
# Install the shared course software on the classroom server (Debian or Ubuntu, amd64).
#
# Usage (as root, from a checkout of the course repository):
#   ./classroom/install-course-environments.sh [--prefix /opt/miniforge] [--quarto 1.11.9]
#                                              [--miniforge 26.9.4-2] [--locked]
#                                              [--skip-bioc] [--skip-system]
#
# It installs:
#   - system tools with apt: git, curl, unzip, zip (skip with --skip-system);
#   - Miniforge in PREFIX (release --miniforge, default 26.9.4-2), owned by root and
#     readable by every user;
#   - the conda environments r-course and r-course-bioc from website/assets/environments/,
#     or with --locked the exact packages recorded in classroom/locks/ (rebuilds the
#     environments; use it to reproduce the classroom server);
#   - Quarto CLI (optional, --quarto VERSION; needs apt);
#   - PREFIX/etc/r-course-shell.sh, which create-student-accounts.sh adds to each student's
#     ~/.bashrc, so that their terminals start with r-course active and can switch with
#     `conda activate r-course-bioc`. Other accounts on the machine are not changed, so the
#     script is also safe on a personal Linux workstation used as a test server.
# Running it again updates the environments from the YAML files. After changing them on the
# server, record the result with
#   conda list -n ENV --explicit --md5 > classroom/locks/ENV.linux-64.txt
set -euo pipefail

PREFIX=/opt/miniforge
QUARTO=""
BIOC=1
SYSTEM=1
MINIFORGE=26.9.4-2
LOCKED=0
REPO=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
ENVS="$REPO/website/assets/environments"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --prefix) PREFIX=$2; shift 2 ;;
    --quarto) QUARTO=$2; shift 2 ;;
    --miniforge) MINIFORGE=$2; shift 2 ;;
    --locked) LOCKED=1; shift ;;
    --skip-bioc) BIOC=0; shift ;;
    --skip-system) SYSTEM=0; shift ;;
    -h|--help) sed -n '2,/^set -euo/p' "$0" | sed '$d; s/^# \{0,1\}//'; exit 0 ;;
    *) echo "unknown option $1" >&2; exit 1 ;;
  esac
done
[[ $EUID -eq 0 ]] || { echo "run as root" >&2; exit 1; }
[[ -r "$ENVS/r-course.yml" ]] || { echo "cannot find $ENVS/r-course.yml" >&2; exit 1; }

if [[ $SYSTEM -eq 1 ]]; then
  apt-get update
  apt-get install -y git curl ca-certificates unzip zip
fi

if [[ ! -x "$PREFIX/bin/conda" ]]; then
  installer=$(mktemp --suffix=.sh)
  curl -fsSL -o "$installer" \
    "https://github.com/conda-forge/miniforge/releases/download/$MINIFORGE/Miniforge3-Linux-$(uname -m).sh"
  bash "$installer" -b -p "$PREFIX"
  rm -f "$installer"
fi
CONDA="$PREFIX/bin/conda"

create_or_update() {
  local name=$1 file=$2
  if [[ $LOCKED -eq 1 ]]; then
    local lock="$REPO/classroom/locks/$name.linux-64.txt"
    [[ -r "$lock" ]] || { echo "cannot find $lock" >&2; exit 1; }
    [[ -d "$PREFIX/envs/$name" ]] && "$CONDA" env remove -y -n "$name"
    "$CONDA" create -y -n "$name" --file "$lock"
  elif [[ -d "$PREFIX/envs/$name" ]]; then
    "$CONDA" env update -n "$name" -f "$file" --prune
  else
    "$CONDA" env create -n "$name" -f "$file"
  fi
}
create_or_update r-course "$ENVS/r-course.yml"
if [[ $BIOC -eq 1 ]]; then
  create_or_update r-course-bioc "$ENVS/r-course-bioc.yml"
fi
"$CONDA" clean -afy >/dev/null
chmod -R a+rX "$PREFIX"

if [[ -n "$QUARTO" ]]; then
  deb=$(mktemp --suffix=.deb)
  curl -fsSL -o "$deb" \
    "https://github.com/quarto-dev/quarto-cli/releases/download/v$QUARTO/quarto-$QUARTO-linux-amd64.deb"
  apt-get install -y "$deb"
  rm -f "$deb"
fi
if ! command -v quarto >/dev/null; then
  echo "note: the Quarto CLI is not installed; students cannot render reports. Rerun with --quarto VERSION." >&2
fi

# Shell start-up file for student accounts. Always define the conda shell function;
# activate r-course only if no environment is active, so that a shell started from an
# r-course-bioc shell keeps r-course-bioc.
cat > "$PREFIX/etc/r-course-shell.sh" <<EOF
# Course R environment (written by install-course-environments.sh, sourced from ~/.bashrc)
if [ -f "$PREFIX/etc/profile.d/conda.sh" ]; then
  . "$PREFIX/etc/profile.d/conda.sh"
  if [ -z "\${CONDA_DEFAULT_ENV:-}" ]; then
    conda activate r-course
  fi
fi
EOF
chmod 644 "$PREFIX/etc/r-course-shell.sh"

echo
echo "Check from a student account:"
echo "  Rscript -e 'R.home(); library(ggplot2); library(testthat)'"
if [[ $BIOC -eq 1 ]]; then
  echo "  conda activate r-course-bioc && Rscript -e 'library(Biostrings); reverseComplement(DNAString(\"ATGC\"))'"
fi
