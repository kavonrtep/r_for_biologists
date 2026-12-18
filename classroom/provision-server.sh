#!/usr/bin/env bash
# Set up a fresh classroom server from this repository, in one run.
#
# Usage (as root, from a checkout of the course repository in /srv/r-course/course):
#   ./classroom/provision-server.sh
#
# Steps, each safe to repeat:
#   1. apt: upgrade all packages; install git, curl, ca-certificates, unzip, zip and at
#      (at schedules the deadline record of collect-assignment.sh);
#   2. checks that SSH accepts keys only and allows TCP forwarding (changes nothing);
#   3. creates the staff group r-course-staff and /srv/r-course/git for hand-ins;
#   4. installs Miniforge, the two course R environments exactly as recorded in
#      classroom/locks/, and Quarto (install-course-environments.sh --locked);
#   5. installs the pinned OpenCode and the course configuration (install-opencode.sh).
# Then add instructor accounts with add-staff-account.sh and students with
# create-student-accounts.sh. Record every run in docs/server-log.md.
set -euo pipefail

QUARTO=1.11.9
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
[[ $EUID -eq 0 ]] || { echo "run as root" >&2; exit 1; }
step() { echo; echo "== $*"; }

step "1. System packages"
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get -y -qq -o Dpkg::Options::=--force-confold full-upgrade
apt-get install -y -qq git curl ca-certificates unzip zip at

step "2. SSH settings"
sshd -T | grep -E '^(passwordauthentication|pubkeyauthentication|allowtcpforwarding) '
sshd -T | grep -qx 'passwordauthentication no' || echo "WARNING: password logins are allowed; set PasswordAuthentication no" >&2
sshd -T | grep -qx 'allowtcpforwarding yes' || echo "WARNING: Positron needs AllowTcpForwarding yes" >&2

step "3. Staff group and hand-in directory"
getent group r-course-staff >/dev/null || groupadd r-course-staff
install -d -m 755 /srv/r-course /srv/r-course/git

step "4. Course environments and Quarto"
"$HERE/install-course-environments.sh" --locked --quarto "$QUARTO" --skip-system

step "5. OpenCode"
"$HERE/install-opencode.sh"

step "Done"
[[ -f /var/run/reboot-required ]] && echo "A reboot is required: systemctl reboot"
echo "Next: ./classroom/add-staff-account.sh --sudo ACCOUNT KEY.pub, then create-student-accounts.sh."
