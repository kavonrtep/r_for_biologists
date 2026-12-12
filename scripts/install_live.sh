#!/usr/bin/env bash
set -euo pipefail

site=$(cd "$(dirname "$0")/../website" && pwd)
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
cd "$scratch"
quarto add r-wasm/quarto-live@v0.2.0 --no-prompt
mkdir -p "$site/_extensions/r-wasm"
cp -R _extensions/r-wasm/live "$site/_extensions/r-wasm/"
