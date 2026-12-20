#!/usr/bin/env bash
# Set up a fresh classroom server from this repository, in one run.
#
# Usage (as root, from a checkout of the course repository in /srv/r-course/course):
#   ./classroom/provision-server.sh [--system-only]
#
# --system-only runs steps 1-3b only, for system changes on a running server without
# rebuilding the R environments.
#
# Steps, each safe to repeat:
#   1. apt: upgrade all packages; install git, curl, ca-certificates, unzip, zip, at, tmux,
#      acl and locales, and generate the UTF-8 locales SSH clients send (en_US, en_GB,
#      cs_CZ, sk_SK)
#      (at schedules the deadline record of collect-assignment.sh; tmux keeps a terminal
#      session alive after a disconnection; acl gives the instructor access to pushes); remove Docker, which
#      the course does not use (it was found on the first server, origin unknown);
#   2. lets many students connect at once (sshd MaxStartups), checks that SSH accepts keys
#      only and allows TCP forwarding, and limits R's maths library to 2 threads per
#      process (OPENBLAS_NUM_THREADS, OMP_NUM_THREADS);
#   3. creates the staff group r-course-staff and /srv/r-course/git for hand-ins, and lets
#      Git use repositories there that belong to other users (safe.directory); sets the
#      per-user memory, CPU and process limits (set-user-limits.sh);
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
apt-get install -y -qq git curl ca-certificates unzip zip at tmux acl locales
# SSH clients (Positron, macOS Terminal) send the laptop's LANG and LC_*, and sshd accepts
# them. A locale the server has not generated gives "setlocale: cannot change locale"
# warnings in every shell and makes R fall back to C. Generate the ones students use.
for loc in en_US.UTF-8 en_GB.UTF-8 cs_CZ.UTF-8 sk_SK.UTF-8; do
  sed -i "s/^# *\(${loc} UTF-8\)/\1/" /etc/locale.gen
  grep -q "^${loc} UTF-8" /etc/locale.gen || echo "${loc} UTF-8" >> /etc/locale.gen
done
locale-gen >/dev/null
locale -a | grep -iE '^(en_us|en_gb|cs_cz|sk_sk)\.utf-?8$'
installed=$(dpkg-query -W -f='${binary:Package} ${db:Status-Status}\n' $UNUSED 2>/dev/null | awk '$2=="installed"{print $1}' || true)
if [[ -n "$installed" ]]; then
  echo "removing unused packages: $installed"
  apt-get purge -y -qq $installed
  apt-get autoremove -y -qq --purge
  rm -rf /var/lib/docker /var/lib/containerd
  if getent group docker >/dev/null; then groupdel docker; fi
fi

step "2. SSH and session settings"
# A whole class connecting at once: by default sshd starts refusing connections when more
# than 10 are still logging in (load test, 18 December 2026). Positron opens several.
printf '%s\n' '# Written by classroom/provision-server.sh: many students connect at the start of a class.' \
  'MaxStartups 100:30:300' > /etc/ssh/sshd_config.d/50-r-course.conf
chmod 644 /etc/ssh/sshd_config.d/50-r-course.conf
sshd -t
systemctl reload ssh
sshd_settings=$(sshd -T)
grep -E '^(passwordauthentication|pubkeyauthentication|allowtcpforwarding|maxstartups) ' <<<"$sshd_settings"
grep -qx 'passwordauthentication no' <<<"$sshd_settings" || echo "WARNING: password logins are allowed; set PasswordAuthentication no" >&2
grep -qx 'allowtcpforwarding yes' <<<"$sshd_settings" || echo "WARNING: Positron needs AllowTcpForwarding yes" >&2
# R's OpenBLAS starts one thread per core in every R process; 20 students running a PCA at
# once then made 640 threads fight for 32 cores and a 2-second analysis took 80 seconds.
# /etc/environment reaches SSH logins and so Positron's R; profile.d reaches other shells.
for var in OPENBLAS_NUM_THREADS OMP_NUM_THREADS; do
  if grep -q "^$var=" /etc/environment; then
    sed -i "s/^$var=.*/$var=2/" /etc/environment
  else
    echo "$var=2" >> /etc/environment
  fi
done
printf '%s\n' '# Written by classroom/provision-server.sh: two maths threads per R process' \
  'export OPENBLAS_NUM_THREADS=2 OMP_NUM_THREADS=2' > /etc/profile.d/r-course-threads.sh
grep -E '^(OPENBLAS|OMP)_NUM_THREADS=' /etc/environment

step "3. Staff group and hand-in directory"
getent group r-course-staff >/dev/null || groupadd r-course-staff
install -d -m 755 /srv/r-course /srv/r-course/git
# Git refuses repositories owned by another user ("dubious ownership"). Trust the student
# repositories, so that instructors can collect them and push feedback, and the course
# checkout, which root owns.
for dir in '/srv/r-course/git/*' /srv/r-course/course; do
  git config --system --get-all safe.directory | grep -qxF "$dir" || git config --system --add safe.directory "$dir"
done

step "3b. Per-user limits"
"$HERE/set-user-limits.sh"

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
