#!/usr/bin/env bash
# Limit the memory, CPU and processes of every login user, so that one runaway R session
# cannot slow down or crash the server for the whole class.
#
# Usage (as root on the server):
#   ./classroom/set-user-limits.sh [--memory-max 8G] [--cpu 400%] [--memory-high infinity]
#                                  [--tasks 1024]
#   ./classroom/set-user-limits.sh --remove
#
# It writes /etc/systemd/system/user-.slice.d/50-r-course.conf, which systemd applies to
# each user's slice (all of that user's SSH, Positron and terminal processes together):
#   MemoryMax   above this the kernel ends the user's largest process at once (R stops;
#               Positron offers to restart it);
#   MemoryHigh  off by default: without swap, a session over MemoryHigh is slowed down and
#               hangs for minutes instead of stopping (limit test, 18 December 2026);
#   CPUQuota    400% = at most 4 of the server's cores at once;
#   TasksMax    processes and threads together.
# Members of the group r-course-staff and the image's default user (uid 1000) are exempt
# (user-UID.slice.d/60-r-course-staff.conf). Run it again after adding instructors.
# Sized from the load test on 18 December 2026 (docs/server-log.md).
set -euo pipefail

HIGH=infinity
MAX=8G
CPU=400%
TASKS=1024
REMOVE=0
DIR=/etc/systemd/system
die() { echo "error: $*" >&2; exit 1; }

while [[ $# -gt 0 ]]; do
  case "$1" in
    --memory-high) HIGH=$2; shift 2 ;;
    --memory-max) MAX=$2; shift 2 ;;
    --cpu) CPU=$2; shift 2 ;;
    --tasks) TASKS=$2; shift 2 ;;
    --remove) REMOVE=1; shift ;;
    -h|--help) sed -n '2,/^set -euo/p' "$0" | sed '$d; s/^# \{0,1\}//'; exit 0 ;;
    *) die "unknown option $1" ;;
  esac
done
[[ $EUID -eq 0 ]] || die "run as root"

rm -f "$DIR"/user-[0-9]*.slice.d/60-r-course-staff.conf
rmdir "$DIR"/user-[0-9]*.slice.d 2>/dev/null || true
if [[ $REMOVE -eq 1 ]]; then
  rm -f "$DIR/user-.slice.d/50-r-course.conf"
  systemctl daemon-reload
  echo "User limits removed."
  exit 0
fi

install -d "$DIR/user-.slice.d"
cat > "$DIR/user-.slice.d/50-r-course.conf" <<EOF
# Written by classroom/set-user-limits.sh
[Slice]
MemoryAccounting=yes
MemoryHigh=$HIGH
MemoryMax=$MAX
MemorySwapMax=0
CPUQuota=$CPU
TasksMax=$TASKS
EOF

exempt=$( { getent group r-course-staff | cut -d: -f4 | tr ',' '\n'; getent passwd 1000 | cut -d: -f1; } | sort -u | grep . || true)
for user in $exempt; do
  uid=$(id -u "$user")
  install -d "$DIR/user-$uid.slice.d"
  cat > "$DIR/user-$uid.slice.d/60-r-course-staff.conf" <<EOF
# Written by classroom/set-user-limits.sh: $user is staff, no course limits
[Slice]
MemoryHigh=infinity
MemoryMax=infinity
MemorySwapMax=infinity
CPUQuota=
TasksMax=infinity
EOF
done
systemctl daemon-reload
echo "Limits per user: MemoryHigh=$HIGH MemoryMax=$MAX CPUQuota=$CPU TasksMax=$TASKS"
echo "Exempt: $(echo $exempt)"
echo "Sessions started before this keep their old limits until the user logs in again."
