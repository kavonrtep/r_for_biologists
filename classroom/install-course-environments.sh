#!/usr/bin/env bash
# Install the shared course software on the classroom server (Debian or Ubuntu, amd64).
#
# Usage (as root, from a checkout of the course repository):
#   ./classroom/install-course-environments.sh [--prefix /opt/miniforge] [--quarto 1.11.9] [--skip-bioc]
#
# It installs:
#   - system tools: git, curl, unzip, zip;
#   - Miniforge in PREFIX, owned by root and readable by every user;
#   - the conda environments r-course and r-course-bioc from website/assets/environments/;
#   - Quarto CLI (optional, --quarto VERSION);
#   - /etc/profile.d/r-course.sh and a line in /etc/bash.bashrc, so that every shell,
#     including Positron terminals, starts with r-course active and can switch with
#     `conda activate r-course-bioc`.
# Running it again updates the environments from the YAML files.
set -euo pipefail

PREFIX=/opt/miniforge
QUARTO=""
BIOC=1
REPO=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
ENVS="$REPO/website/assets/environments"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --prefix) PREFIX=$2; shift 2 ;;
    --quarto) QUARTO=$2; shift 2 ;;
    --skip-bioc) BIOC=0; shift ;;
    -h|--help) sed -n '2,/^set -euo/p' "$0" | sed '$d; s/^# \{0,1\}//'; exit 0 ;;
    *) echo "unknown option $1" >&2; exit 1 ;;
  esac
done
[[ $EUID -eq 0 ]] || { echo "run as root" >&2; exit 1; }
[[ -r "$ENVS/r-course.yml" ]] || { echo "cannot find $ENVS/r-course.yml" >&2; exit 1; }

apt-get update
apt-get install -y git curl ca-certificates unzip zip

if [[ ! -x "$PREFIX/bin/conda" ]]; then
  installer=$(mktemp --suffix=.sh)
  curl -fsSL -o "$installer" \
    "https://github.com/conda-forge/miniforge/releases/latest/download/Miniforge3-Linux-$(uname -m).sh"
  bash "$installer" -b -p "$PREFIX"
  rm -f "$installer"
fi
CONDA="$PREFIX/bin/conda"

create_or_update() {
  local name=$1 file=$2
  if [[ -d "$PREFIX/envs/$name" ]]; then
    "$CONDA" env update -n "$name" -f "$file" --prune
  else
    "$CONDA" env create -n "$name" -f "$file"
  fi
}
create_or_update r-course "$ENVS/r-course.yml"
[[ $BIOC -eq 1 ]] && create_or_update r-course-bioc "$ENVS/r-course-bioc.yml"
"$CONDA" clean -afy >/dev/null
chmod -R a+rX "$PREFIX"

if [[ -n "$QUARTO" ]]; then
  deb=$(mktemp --suffix=.deb)
  curl -fsSL -o "$deb" \
    "https://github.com/quarto-dev/quarto-cli/releases/download/v$QUARTO/quarto-$QUARTO-linux-amd64.deb"
  apt-get install -y "$deb"
  rm -f "$deb"
fi

cat > /etc/profile.d/r-course.sh <<EOF
# Course R environment (installed by install-course-environments.sh)
# Always define the conda shell function; activate r-course only once per session,
# so that a shell started from an r-course-bioc shell keeps r-course-bioc.
if [ -f "$PREFIX/etc/profile.d/conda.sh" ]; then
  . "$PREFIX/etc/profile.d/conda.sh"
  if [ -z "\${CONDA_DEFAULT_ENV:-}" ]; then
    conda activate r-course
  fi
fi
EOF
# Interactive non-login shells (Positron terminals) read /etc/bash.bashrc, not /etc/profile.d.
if ! grep -q 'profile.d/r-course.sh' /etc/bash.bashrc; then
  echo '[ -f /etc/profile.d/r-course.sh ] && . /etc/profile.d/r-course.sh' >> /etc/bash.bashrc
fi

echo
echo "Check from a student account:"
echo "  Rscript -e 'R.home(); library(ggplot2); library(testthat)'"
[[ $BIOC -eq 1 ]] && echo "  conda activate r-course-bioc && Rscript -e 'library(Biostrings); reverseComplement(DNAString(\"ATGC\"))'"
