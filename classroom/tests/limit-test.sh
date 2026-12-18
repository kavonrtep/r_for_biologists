#!/usr/bin/env bash
# Check the per-user limits: one test student's R tries to use 12 GB, more than the
# MemoryMax of set-user-limits.sh; the kernel must stop that R process, and only that one,
# within a minute, while another student's R keeps working.
#
# Usage (as root on the server, from the checkout):
#   ./classroom/tests/limit-test.sh KEYS_DIR RUNAWAY_ACCOUNT OTHER_ACCOUNT
# The accounts need bundles without passphrase in KEYS_DIR (as for load-test.sh), so that
# they log in through SSH and get their own systemd user slice.
set -uo pipefail
[[ $# -eq 3 ]] || { echo "usage: $0 KEYS_DIR RUNAWAY_ACCOUNT OTHER_ACCOUNT" >&2; exit 2; }
[[ $EUID -eq 0 ]] || { echo "run as root" >&2; exit 2; }
KEYS=$1; BAD=$2; GOOD=$3
login() {
  local u=$1; shift
  ssh -i "$KEYS/$u/r-course-key" -o BatchMode=yes -o IdentitiesOnly=yes \
      -o StrictHostKeyChecking=accept-new -o UserKnownHostsFile=/root/.ssh/known_hosts_loadtest \
      "$u@localhost" "$@"
}
R=/opt/miniforge/envs/r-course/bin/Rscript
fails=0
limits=$(login "$BAD" 'cat /sys/fs/cgroup/user.slice/user-$(id -u).slice/memory.max /sys/fs/cgroup/user.slice/user-$(id -u).slice/cpu.max')
echo "Limits seen by $BAD: memory.max $(echo $limits | cut -d" " -f1) bytes, cpu.max $(echo $limits | cut -d" " -f2-)"

login "$GOOD" "$R -e 'Sys.sleep(5); x <- rnorm(1e7); cat(\"other student OK\", round(mean(x), 2), \"\\n\")'" > /tmp/limit-good.$$ 2>&1 &
good=$!
out=$(timeout 60 ssh -o BatchMode=yes -i "$KEYS/$BAD/r-course-key" -o IdentitiesOnly=yes -o UserKnownHostsFile=/root/.ssh/known_hosts_loadtest "$BAD@localhost" "$R -e 'x <- numeric(1.5e9); cat(\"allocated\\n\")'" 2>&1); status=$?
echo "Runaway R exit status: $status (124 = still running after 60 s)"
pkill -KILL -u "$BAD" -f "numeric" 2>/dev/null || true
echo "$out" | tail -2 | sed 's/^/   /'
if [[ $status -ne 0 ]] && ! grep -q allocated <<<"$out"; then
  echo "PASS  the 12 GB R session was stopped"
else
  echo "FAIL  the 12 GB R session was not stopped"; fails=1
fi
wait "$good"
if grep -q "other student OK" /tmp/limit-good.$$; then
  echo "PASS  the other student's R kept working"
else
  echo "FAIL  the other student's R was affected:"; cat /tmp/limit-good.$$; fails=1
fi
rm -f /tmp/limit-good.$$
login "$BAD" "$R -e 'cat(\"runaway student can start R again\\n\")'" && echo "PASS  the student can work again at once" || fails=1
exit $fails
