#!/usr/bin/env bash
# Set up a fresh classroom server from this repository, in one run.
#
# Usage (as root, from a checkout of the course repository in /srv/r-course/course):
#   ./classroom/provision-server.sh [--system-only]
#
# --system-only runs steps 1-3 only, for system changes on a running server without
# rebuilding the R environments.
#
# Steps, each safe to repeat:
#   1. apt: upgrade all packages; install git, curl, ca-certificates, unzip, zip, at, tmux
#      and acl
#      (at schedules the deadline record of collect-assignment.sh; tmux keeps a terminal
#      session alive after a disconnection; acl gives the instructor access to pushes); remove Docker, which
#      the course does not use (it was found on the first server, origin unknown);
#   2. checks that SSH accepts keys only and allows TCP forwarding (changes nothing);
#   3. creates the staff group r-course-staff and /srv/r-course/git for hand-ins, and lets
#      Git use repositories there that belong to other users (safe.directory);
#   4. installs Miniforge, the two course R environments exactly as recorded in
#      classroom/locks/, and Quarto (install-course-environments.sh --locked);
#   5. installs the pinned OpenCode and the course configuration (install-opencode.sh).
# Then add instructor accounts with add-staff-account.sh and students with
# create-student-accounts.sh. Record every run in docs/server-log.md.
set -euo pipefail

QUARTO=1.11.9
UNUSED="docker.io docker-cli docker-compose docker-buildx containerd runc tini criu"
SYSTEM_ONLY=0
[[ "${1:-}" == "--system-only" ]] && SYSTEM_ONLY=1
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
[[ $EUID -eq 0 ]] || { echo "run as root" >&2; exit 1; }
step() { echo; echo "== $*"; }

step "1. System packages"
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get -y -qq -o Dpkg::Options::=--force-confold full-upgrade
apt-get install -y -qq git curl ca-certificates unzip zip at tmux acl
installed=$(dpkg-query -W -f='${binary:Package} ${db:Status-Status}\n' $UNUSED 2>/dev/null | awk '$2=="installed"{print $1}' || true)
if [[ -n "$installed" ]]; then
  echo "removing unused packages: $installed"
  apt-get purge -y -qq $installed
  apt-get autoremove -y -qq --purge
  rm -rf /var/lib/docker /var/lib/containerd
  if getent group docker >/dev/null; then groupdel docker; fi
fi

step "2. SSH settings"
sshd_settings=$(sshd -T)
grep -E '^(passwordauthentication|pubkeyauthentication|allowtcpforwarding) ' <<<"$sshd_settings"
grep -qx 'passwordauthentication no' <<<"$sshd_settings" || echo "WARNING: password logins are allowed; set PasswordAuthentication no" >&2
grep -qx 'allowtcpforwarding yes' <<<"$sshd_settings" || echo "WARNING: Positron needs AllowTcpForwarding yes" >&2

step "3. Staff group and hand-in directory"
getent group r-course-staff >/dev/null || groupadd r-course-staff
install -d -m 755 /srv/r-course /srv/r-course/git
# Git refuses repositories owned by another user ("dubious ownership"). Trust the student
# repositories, so that instructors can collect them and push feedback, and the course
# checkout, which root owns.
for dir in '/srv/r-course/git/*' /srv/r-course/course; do
  git config --system --get-all safe.directory | grep -qxF "$dir" || git config --system --add safe.directory "$dir"
done

if [[ $SYSTEM_ONLY -eq 1 ]]; then
  [[ -f /var/run/reboot-required ]] && echo "A reboot is required: systemctl reboot"
  exit 0
fi

step "4. Course environments and Quarto"
"$HERE/install-course-environments.sh" --locked --quarto "$QUARTO" --skip-system

step "5. OpenCode"
"$HERE/install-opencode.sh"

step "Done"
[[ -f /var/run/reboot-required ]] && echo "A reboot is required: systemctl reboot"
echo "Next: ./classroom/add-staff-account.sh --sudo ACCOUNT KEY.pub, then create-student-accounts.sh."
