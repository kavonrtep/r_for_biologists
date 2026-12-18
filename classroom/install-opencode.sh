#!/usr/bin/env bash
# Install one pinned OpenCode release for every user, with the course configuration.
#
# Usage (as root, from a checkout of the course repository):
#   ./classroom/install-opencode.sh
#
# It downloads the release below from GitHub (anomalyco/opencode), checks its SHA-256,
# installs it as /opt/opencode/VERSION/opencode, links /usr/local/bin/opencode to it and
# installs classroom/opencode/opencode.json as /etc/opencode/opencode.json, which OpenCode
# reads for every user. CPUs without AVX2 get the "baseline" build.
# To change the version, update VERSION and both digests from the release page, run the
# script on the server and record it in docs/server-log.md.
set -euo pipefail

VERSION=1.19.6
SHA_X64=47734e08968b30cc22a0bffb6d9feeed76ad4aa743213a12122040392d09a057
SHA_BASELINE=8443113b3f3dfebf8b0fa91c4377e5519a62b9231732d9344a5df001e4a852b3
REPO=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)

[[ $EUID -eq 0 ]] || { echo "run as root" >&2; exit 1; }
if grep -q avx2 /proc/cpuinfo; then
  asset=opencode-linux-x64.tar.gz; sha=$SHA_X64
else
  asset=opencode-linux-x64-baseline.tar.gz; sha=$SHA_BASELINE
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
curl -fsSL -o "$tmp/oc.tgz" \
  "https://github.com/anomalyco/opencode/releases/download/v$VERSION/$asset"
echo "$sha  $tmp/oc.tgz" | sha256sum -c --quiet
tar -xzf "$tmp/oc.tgz" -C "$tmp"
install -D -m 755 "$tmp/opencode" "/opt/opencode/$VERSION/opencode"
ln -sfn "/opt/opencode/$VERSION/opencode" /usr/local/bin/opencode
install -D -m 644 "$REPO/classroom/opencode/opencode.json" /etc/opencode/opencode.json
echo "OpenCode $(/usr/local/bin/opencode --version) ($asset) installed."
