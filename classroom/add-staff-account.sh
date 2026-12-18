#!/usr/bin/env bash
# Create or update an instructor account on the classroom server.
#
# Usage (as root on the server):
#   ./classroom/add-staff-account.sh [--sudo] [--name "Full Name"] ACCOUNT PUBLIC_KEY_FILE
# Example:
#   ./classroom/add-staff-account.sh --sudo petr /tmp/petr.pub
#
# The account:
#   - logs in only with the given SSH public key (the password is locked);
#   - belongs to the staff group r-course-staff, so it can read and push to every
#     assignment repository and run collect-assignment.sh;
#   - with --sudo, may run any command as root without a password
#     (/etc/sudoers.d/r-course-ACCOUNT, checked with visudo);
#   - gets the same Positron settings and terminal start-up as a student, so the
#     instructor sees what students see;
#   - may use Git in the student repositories (safe.directory in ~/.gitconfig);
#   - is exempt from the per-user limits of set-user-limits.sh.
# Running it again adds the key if it is new and leaves everything else unchanged.
# Public keys are not stored in this repository; record whose key was used in
# docs/server-log.md.
set -euo pipefail

STAFF=r-course-staff
R_PREFIX=/opt/miniforge
SUDO=0
NAME=""
die() { echo "error: $*" >&2; exit 1; }

while [[ $# -gt 0 ]]; do
  case "$1" in
    --sudo) SUDO=1; shift ;;
    --name) NAME=$2; shift 2 ;;
    -h|--help) sed -n '2,/^set -euo/p' "$0" | sed '$d; s/^# \{0,1\}//'; exit 0 ;;
    -*) die "unknown option $1" ;;
    *) break ;;
  esac
done
[[ $# -eq 2 ]] || die "expected ACCOUNT and PUBLIC_KEY_FILE (see --help)"
user=$1; keyfile=$2
[[ $EUID -eq 0 ]] || die "run as root"
[[ "$user" =~ ^[a-z_][a-z0-9_-]{0,31}$ ]] || die "invalid account name '$user'"
[[ -r "$keyfile" ]] || die "cannot read $keyfile"
key=$(grep -m1 -E '^(ssh-ed25519|ssh-rsa|ecdsa-sha2-[a-z0-9-]+) ' "$keyfile") || die "$keyfile has no SSH public key"

getent group "$STAFF" >/dev/null || groupadd "$STAFF"
if ! id "$user" >/dev/null 2>&1; then
  useradd --create-home --shell /bin/bash --comment "$NAME" "$user"
  passwd --lock "$user" >/dev/null
  echo "created account $user"
elif [[ -n "$NAME" ]]; then
  usermod --comment "$NAME" "$user"
fi
usermod -aG "$STAFF" "$user"
home=$(getent passwd "$user" | cut -d: -f6)
group=$(id -gn "$user")
chmod 700 "$home"

install -d -m 700 -o "$user" -g "$group" "$home/.ssh"
auth="$home/.ssh/authorized_keys"
touch "$auth"
grep -qxF "$key" "$auth" || echo "$key" >> "$auth"
chown "$user:$group" "$auth"
chmod 600 "$auth"

settings="$home/.positron-server/data/Machine/settings.json"
if [[ ! -e "$settings" ]]; then
  install -d -o "$user" -g "$group" "$home/.positron-server" \
    "$home/.positron-server/data" "$home/.positron-server/data/Machine"
  cat > "$settings" <<EOF
{
  "positron.r.customBinaries": [
    "$R_PREFIX/envs/r-course/bin/R",
    "$R_PREFIX/envs/r-course-bioc/bin/R"
  ]
}
EOF
  chown "$user:$group" "$settings"
fi
shellrc="$R_PREFIX/etc/r-course-shell.sh"
if ! grep -qsF "$shellrc" "$home/.bashrc"; then
  echo "[ -f $shellrc ] && . $shellrc" >> "$home/.bashrc"
  chown "$user:$group" "$home/.bashrc"
fi

if [[ $SUDO -eq 1 ]]; then
  rule="/etc/sudoers.d/r-course-$user"
  echo "$user ALL=(ALL) NOPASSWD:ALL" > "$rule.tmp"
  chmod 440 "$rule.tmp"
  visudo -cqf "$rule.tmp" || { rm -f "$rule.tmp"; die "sudoers rule failed visudo"; }
  mv "$rule.tmp" "$rule"
fi
# Let Git use the student repositories, which belong to the students ("dubious ownership").
# Set per account, because the course environment's own git ignores /etc/gitconfig.
for dir in '/srv/r-course/git/*' /srv/r-course/course; do
  runuser -u "$user" -- env HOME="$home" git config --global --get-all safe.directory 2>/dev/null | grep -qxF "$dir" ||
    runuser -u "$user" -- env HOME="$home" git config --global --add safe.directory "$dir"
done

# Instructors are exempt from the per-user limits of set-user-limits.sh.
if [[ -f /etc/systemd/system/user-.slice.d/50-r-course.conf ]]; then
  uid=$(id -u "$user")
  install -d "/etc/systemd/system/user-$uid.slice.d"
  printf '%s\n' "# Written by classroom/add-staff-account.sh: $user is staff, no course limits" \
    '[Slice]' 'MemoryHigh=infinity' 'MemoryMax=infinity' 'MemorySwapMax=infinity' 'CPUQuota=' 'TasksMax=infinity' \
    > "/etc/systemd/system/user-$uid.slice.d/60-r-course-staff.conf"
  systemctl daemon-reload
fi
echo "$user: groups $(id -Gn "$user"); sudo $([[ -e /etc/sudoers.d/r-course-$user ]] && echo yes || echo no)"
