#!/usr/bin/env bash
# Simulate a class working at once: every listed account runs load-workload.sh in its own
# SSH session to this server, at the same time, while the server's memory and load are
# sampled every 2 seconds.
#
# Usage (as root on the server, from the checkout):
#   ./classroom/tests/load-test.sh KEYS_DIR accounts.txt
# KEYS_DIR holds the accounts' bundles made with
#   create-student-accounts.sh --no-passphrase --host localhost accounts.txt KEYS_DIR
# The sessions are real SSH logins, so per-user limits (set-user-limits.sh) apply as they
# would to students. Positron's own server process (several hundred MiB per connected
# student) is not simulated; add it from a measured Positron session.
set -uo pipefail
[[ $# -eq 2 ]] || { echo "usage: $0 KEYS_DIR accounts.txt" >&2; exit 2; }
[[ $EUID -eq 0 ]] || { echo "run as root" >&2; exit 2; }
KEYS=$1; LIST=$2
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
out=$(mktemp -d)
mapfile -t users < <(sed 's/#.*//' "$LIST" | awk 'NF{print $1}')
echo "Starting ${#users[@]} sessions at $(date -u +%H:%M:%S) UTC"
base=$(free -m | awk '/^Mem:/{print $3}')
for u in "${users[@]}"; do
  ssh -i "$KEYS/$u/r-course-key" -o BatchMode=yes -o IdentitiesOnly=yes \
      -o StrictHostKeyChecking=accept-new -o UserKnownHostsFile=/root/.ssh/known_hosts_loadtest \
      "$u@localhost" 'bash -s' < "$HERE/load-workload.sh" > "$out/$u.log" 2>&1 &
done
maxmem=0; maxload=0; t0=$SECONDS
while [[ -n "$(jobs -r)" ]]; do
  mem=$(free -m | awk '/^Mem:/{print $3}')
  load=$(cut -d' ' -f1 /proc/loadavg)
  (( mem > maxmem )) && maxmem=$mem
  awk -v a="$load" -v b="$maxload" 'BEGIN{exit !(a>b)}' && maxload=$load
  sleep 2
done
wait
echo "Finished after $((SECONDS - t0)) s"
echo "Memory used before: $base MiB; peak during the test: $maxmem MiB (of $(free -m | awk '/^Mem:/{print $2}') MiB); peak 1-min load: $maxload on $(nproc) cores"
ok=0
for u in "${users[@]}"; do
  if r=$(grep '^RESULT' "$out/$u.log"); then echo "$r"; ok=$((ok + 1)); else echo "FAILED $u:"; tail -5 "$out/$u.log" | sed 's/^/   /'; fi
done
echo "$ok of ${#users[@]} sessions completed."
rm -rf "$out"
[[ $ok -eq ${#users[@]} ]]
