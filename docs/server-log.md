# Classroom server log

This is the record of every change made on the classroom server, so that the same server can be rebuilt on a fresh instance. How to build one is in [vps-requirements.md](vps-requirements.md). The server's IP address is in the instructor's notes, not in this public repository.

## Rules

- Change the server only by running a script from this repository, from the server's checkout in `/srv/r-course/course`. If a change needs a command that no script contains yet, add it to a script first.
- After each change, add an entry below: date and time (UTC), who, the repository commit the server's checkout was at, the exact command, and the result.
- Secrets never go in this file: no keys, passphrases or tokens. Write *whose* key was used, not the key.
- Package versions are recorded in [`classroom/locks/`](../classroom/locks/). After changing an environment on the server, export its lock file again (see `install-course-environments.sh --help`) and commit it.

## Rebuilding from scratch

On a new instance created as in [vps-requirements.md](vps-requirements.md#create-the-instance-openstack-web-interface), as the image's default user:

```bash
sudo git clone https://github.com/kavonrtep/r_for_biologists.git /srv/r-course/course
cd /srv/r-course/course
sudo ./classroom/provision-server.sh          # packages, environments, Quarto, OpenCode
sudo systemctl reboot                          # if the script says so
sudo ./classroom/add-staff-account.sh --sudo --name "Petr Novák" petr /path/to/petr.pub
```

Then create the student accounts and assignment repositories as in [vps-requirements.md](vps-requirements.md#assignment-repositories). This reproduces everything in the current state below, except for what the instructor did by hand (marked *manual* in the log).

## Current state

| Item | Value | Installed by |
|---|---|---|
| Instance | Debian 13 (trixie) cloud image, 32 vCPU, 61 GiB RAM, one 160 GB root disk | OpenStack web interface (manual) |
| System packages | Full upgrade; git, curl, ca-certificates, unzip, zip, at | `provision-server.sh` step 1 |
| Docker | Removed 18 December 2026 (installed before the course setup, not by the instructor, never used) | `provision-server.sh` step 1 removes it |
| Miniforge | 26.9.4-2 in `/opt/miniforge` (conda 26.9.4, mamba 2.9.0) | `install-course-environments.sh` |
| R environments | `r-course` (236 packages), `r-course-bioc` (298 packages), as in `classroom/locks/` | `install-course-environments.sh` |
| Quarto | 1.11.9 (Debian package) | `install-course-environments.sh --quarto 1.11.9` |
| OpenCode | 1.19.6 in `/opt/opencode/1.19.6`, linked from `/usr/local/bin/opencode`; `/etc/opencode/opencode.json` | `install-opencode.sh` |
| Accounts | `debian` (image default, sudo, fallback only); `petr` (instructor, sudo, staff group); `rtest01` (test student) | image; `add-staff-account.sh`; `create-student-accounts.sh` |
| Staff group | `r-course-staff`: petr; sudo rule `/etc/sudoers.d/r-course-petr` | `add-staff-account.sh` |
| Keys and bundles | `/root/r-course-keys/` (rtest01 bundle and passphrase) | `create-student-accounts.sh` |
| Repository checkout | `/srv/r-course/course`, at f6b9a7c; owned by root, so use `sudo git -C /srv/r-course/course pull` | `git clone` (first step of a rebuild) |

## Log

Times are UTC (the server clock). Entries before 18 December were reconstructed from the session transcript and the server's apt history.

### 17 December 2026

- **Before 19:38, not the instructor and not Claude.** `apt-get install -y -qq docker.io docker-compose git`, run as `debian` (apt history, 19:37). This was before the first course login, probably while the instance was being tried out. Nothing uses it.
- **19:38, Claude.** First login: read the system, SSH settings and disk. No changes. Recorded in [student-environment-pilot.md](student-environment-pilot.md#classroom-server).
- **19:43, Claude.** `apt-get update; apt-get full-upgrade` (121 packages, kernel 6.12.41 → 6.12.122); `apt-get install git curl ca-certificates unzip zip at`; `git clone https://github.com/kavonrtep/r_for_biologists.git /root/r_for_biologists`. Now `provision-server.sh` step 1.
- **19:45, Claude.** `systemctl reboot` for the new kernel.
- **19:46, Claude.** `./classroom/install-course-environments.sh --quarto 1.11.9` from `/root/r_for_biologists`. Installed Miniforge (then the latest, 26.9.4-2), both environments and Quarto 1.11.9. Log: `/root/install.log`.
- **19:48, Claude.** Copied the updated environment files (commit f198841: Matrix and the single-cell packages) into the checkout and ran `./classroom/install-course-environments.sh --quarto 1.11.9 --skip-system`. Log: `/root/install2.log`.
- **19:49, Claude.** `echo rtest01 > /root/students-test.txt; ./classroom/create-student-accounts.sh --host SERVER-IP /root/students-test.txt /root/r-course-keys`. Created the test account `rtest01` and its bundle.
- **20:00, Claude.** Installed OpenCode 1.19.6 (x64 build, SHA-256 checked) and `/etc/opencode/opencode.json`. Now `install-opencode.sh`.
- **20:13, manual.** The instructor's e-INFRA key was saved as `/home/rtest01/.e-infra-key` (mode 600) for the OpenCode test. **Remove it before the course.**
- **22:00, Claude.** `git stash; git pull --ff-only; git stash drop` in `/root/r_for_biologists`, now at 74e67b8.

### 18 December 2026

- **16:30, Claude.** Read-only audit of the server against this log; exported the environment lock files to `classroom/locks/`.
- **16:23, Claude.** `git clone https://github.com/kavonrtep/r_for_biologists.git /srv/r-course/course` (at 1736cc9). From it: `./classroom/add-staff-account.sh --sudo --name "Petr Novák" petr /tmp/petr.pub` with the instructor's own SSH public key (the same key as the `debian` login). Created the account `petr`, the group `r-course-staff` and `/etc/sudoers.d/r-course-petr`. Checked as `petr`: key login, passwordless sudo, `r-course` active in the terminal, Positron settings present, other homes not readable.
- **16:25, Claude.** `rm -rf /root/r_for_biologists`, the old checkout (no local changes), replaced by `/srv/r-course/course`. `/root/install.log`, `/root/install2.log`, `/root/students-test.txt` and `/root/r-course-keys/` are kept.
- **16:40–16:42, Claude.** `git pull` (to f6b9a7c), then `./classroom/provision-server.sh --system-only`. The instructor confirmed that Docker was not theirs, so step 1 now removes it: purged docker.io, docker-cli, docker-compose, docker-buildx, containerd, runc, tini and criu, then by autoremove the libraries only they used (libnl-3, libnftables1, libjansson4, libcompel1, libnet1, libprotobuf32, python3-protobuf, python3-pycriu); deleted `/var/lib/docker` and the `docker` group. No other packages changed; no reboot needed. Two script bugs found on the way and fixed in the same commits: a false SSH warning, and a stop on rerun once Docker was gone. Second run: clean.
