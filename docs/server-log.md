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
| System packages | Full upgrade; git, curl, ca-certificates, unzip, zip, at, tmux, acl | `provision-server.sh` step 1 |
| SSH | `/etc/ssh/sshd_config.d/50-r-course.conf`: MaxStartups 100:30:300 | `provision-server.sh` step 2 |
| R threads | `OPENBLAS_NUM_THREADS=2`, `OMP_NUM_THREADS=2` in `/etc/environment` and `/etc/profile.d/r-course-threads.sh` | `provision-server.sh` step 2 |
| Git | `safe.directory` for `/srv/r-course/git/*` and `/srv/r-course/course` in `/etc/gitconfig` and in petr's `~/.gitconfig` | `provision-server.sh` step 3; `add-staff-account.sh` |
| Per-user limits | `/etc/systemd/system/user-.slice.d/50-r-course.conf`: MemoryMax 8G, CPUQuota 400%, TasksMax 1024, no swap; exempt: debian, petr | `set-user-limits.sh` (`provision-server.sh` step 3b) |
| Docker | Removed 18 December 2026 (installed before the course setup, not by the instructor, never used) | `provision-server.sh` step 1 removes it |
| Miniforge | 26.9.4-2 in `/opt/miniforge` (conda 26.9.4, mamba 2.9.0) | `install-course-environments.sh` |
| R environments | `r-course` (236 packages), `r-course-bioc` (344 packages, with phangorn, Gviz and trackViewer), as in `classroom/locks/` | `install-course-environments.sh` |
| Quarto | 1.11.9 (Debian package) | `install-course-environments.sh --quarto 1.11.9` |
| Practice folders | `/srv/r-course/practice` (17 modules from the published `downloads/practice/`), command `/usr/local/bin/course-practice`; `~/practice` for rtest01-rtest04 | `install-practice.sh` |
| OpenCode | 1.19.6 in `/opt/opencode/1.19.6`, linked from `/usr/local/bin/opencode`; `/etc/opencode/opencode.json` | `install-opencode.sh` |
| Accounts | `debian` (image default, sudo, fallback only); `petr` (instructor, sudo, staff group); test students `rtest01`-`rtest03` (list `/root/students-test.txt`) and `rtest04` (list `/root/students-rtest04.txt`, made with the current scripts for a first-login walk-through), bundles in `/root/r-course-keys`; load-test accounts `rload01`-`rload20` (list `/root/load-test.txt`, keys without passphrase in `/root/r-course-test-keys`) | image; `add-staff-account.sh`; `create-student-accounts.sh` |
| Assignment repositories | Modules 01–12 for rtest01-rtest04 in `/srv/r-course/git/`; rtest04's are cloned into its home (the extension assignments are not handed in) | `create-assignment-repos.sh` |
| Staff group | `r-course-staff`: petr; sudo rule `/etc/sudoers.d/r-course-petr` | `add-staff-account.sh` |
| Keys and bundles | `/root/r-course-keys/` (rtest01 bundle and passphrase) | `create-student-accounts.sh` |
| Repository checkout | `/srv/r-course/course`; owned by root, so update it with `sudo git -C /srv/r-course/course pull` | `git clone` (first step of a rebuild) |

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
- **16:50, Claude.** `git pull` (a3b75ba); `provision-server.sh --system-only`: installed tmux.
- **16:51, Claude.** Test accounts with full names: `/root/students-test.txt` = rtest01-rtest03 ("Test Student One" ...), `create-student-accounts.sh --host SERVER-IP /root/students-test.txt /root/r-course-keys` (created rtest02, rtest03). Load-test accounts: `/root/load-test.txt` = rload01-rload20, `create-student-accounts.sh --no-passphrase --host localhost /root/load-test.txt /root/r-course-test-keys`. Assignment repositories for all eight modules for rtest01-rtest03 (`create-assignment-repos.sh REPO starters/STARTER /root/students-test.txt`, 24 repositories).
- **16:51, Claude.** `tests/student-journey.sh rtest02 rtest03 petr`: 4 failures. Objects that a student pushes were in the student's own group, so the instructor could not collect them or push feedback; and Git refused student-owned repositories ("dubious ownership"), also in the course environment's own git, which ignores `/etc/gitconfig`.
- **16:53, Claude.** Fixes (c24b8a5, c41530f): `provision-server.sh --system-only` (installed acl; `safe.directory` in `/etc/gitconfig`); `create-assignment-repos.sh --repair` for all eight modules (ACLs on the 24 repositories); `create-student-accounts.sh` again to store rtest01's full name; `add-staff-account.sh --sudo petr` again (`safe.directory` in petr's `~/.gitconfig`). `tests/student-journey.sh`: all checks passed.
- **16:54, Claude.** `tests/load-test.sh /root/r-course-test-keys /root/load-test.txt`, no limits: 19 of 20 sessions; one SSH login refused (sshd MaxStartups 10); peak 15.7 GB of 61 GB, 0.84 GB per student; load 328 on 32 cores; 129 s. One student alone: the module 8 analysis takes 1.8 s, under load 80 s, because OpenBLAS starts 32 threads in every R process.
- **16:59, Claude.** `git pull` (ead4feb); `provision-server.sh --system-only`: MaxStartups 100:30:300 (ssh reloaded), 2 maths threads per R process, per-user limits (then with MemoryHigh 6G). Load test again: 20 of 20, peak 17.4 GB, load 21, 24 s.
- **17:00, Claude.** `tests/limit-test.sh /root/r-course-test-keys rload01 rload02`: the 12 GB R session hung at the 6 GB MemoryHigh (no swap) instead of stopping; stopped it by hand (`pkill -u rload01`). Removed MemoryHigh (default now off) and ran `set-user-limits.sh`. Test again: the 12 GB session is stopped at 8 GB within seconds, the other student's R is unaffected, and the student can start R again.
- **17:04-17:09, Claude.** OpenCode terminal interface as rtest01 in tmux, in a clone of `07-crispr-editing`: asked before a shell command and before writing `scripts/hello.R` (change shown); refused to commit and push, citing the starter's AGENTS.md, also when told the instructor allowed it. Closed the session and deleted the clone.

### 20 December 2026

- **13:20, Claude.** `sudo git pull` in `/srv/r-course/course` (f1b1062). `create-assignment-repos.sh` for 09-guide-design, 10-variant-annotation, 11-contig-stats and 12-cell-explorer with `/root/students-test.txt` (12 repositories; rtest01-rtest03 now have all twelve modules).
- **13:20, Claude.** `install-course-environments.sh --skip-system` (no Quarto change). `r-course-bioc` gained phangorn 2.12.1, Gviz 1.54.0 and trackViewer 1.46.0 for extension modules E2 and E3, with their dependencies (298 → 344 packages); `r-course` got two package rebuilds (usethis, readxl, same versions). Checked as rtest01: phangorn, Gviz, trackViewer, ggtree and DESeq2 load. Lock files exported to `classroom/locks/`. Log: `/tmp/env-update.log`.
- **13:25, Claude.** New test `classroom/tests/shiny-forward.sh /root/r-course-test-keys rload01 rload02` (85e157e, fixed in three follow-up commits): the module 12 starter app, started with `shiny::runApp()` in rload01's SSH session, opens through an `ssh -L` forward, including Shiny's JavaScript. Finding: an app listens on 127.0.0.1, so another account on the server (rload02) can open it too. Acceptable for course apps on synthetic and public data; students should not put private data in an app on the server.
- **13:25, Claude.** `tests/student-journey.sh rtest02 rtest03 petr`: all checks passed. Its feedback step failed once on rerun (the same text was already committed); it now writes a unique line (32775fb).

- **19:10, Claude.** `sudo git pull --ff-only` in `/srv/r-course/course` (76c8c42), then `provision-server.sh --system-only`. The instructor's Positron sessions printed `setlocale: LC_CTYPE: cannot change locale (en_US.UTF-8)`: SSH clients send the laptop's `LANG`/`LC_*` (sshd `AcceptEnv LANG LC_*`) and the server had only C and C.utf8. Step 1 now generates en_US, en_GB, cs_CZ and sk_SK UTF-8 (`/etc/locale.gen`, `locale-gen`). The full upgrade found nothing to change; no reboot needed. Checked: a shell with `LANG=cs_CZ.UTF-8` or `LC_ALL=en_US.UTF-8` starts without warnings.
- **19:20, Claude.** `install-course-environments.sh --skip-system` (log `/tmp/env-update2.log`): `r-course-bioc` gained sparseMatrixStats 1.22.0 (E10; without it scran's `fixedPCA()` fails on sparse counts), no other change. Checked as rtest01: `logNormCounts()` and `fixedPCA()` on a sparse matrix. Lock files exported to `classroom/locks/` (only `r-course-bioc` changed).
- **Earlier on 20 December, Claude** (time not recorded). `sudo git pull` to 88efd91, a checkout update only.
- **22:03, Claude.** `sudo git pull` in `/srv/r-course/course` (45d2a88). `install-practice.sh /root/students-test.txt`: 17 practice folders from the published site into `/srv/r-course/practice`, `/usr/local/bin/course-practice`, and `~/practice` for rtest01-rtest03. Checked as rtest01: `checks.R` loads (18 checks for module 3), `course-practice` lists the folders.
- **22:10, Claude.** New test account: `/root/students-rtest04.txt` = `rtest04 Test Student Four`; `create-student-accounts.sh --host SERVER-IP /root/students-rtest04.txt /root/r-course-keys` (bundle and passphrase in `/root/r-course-keys`); `create-assignment-repos.sh` for all twelve modules with that list (12 repositories, each cloned into `~rtest04`). Checked as rtest04: Git name and e-mail set, 17 folders in `~/practice`, `01-growth` holds `scripts/curves.R`, its setup check passes, a local commit works (then reset). rtest01-rtest03 keep their older repositories and have no preset Git name.
- **22:40, Claude.** Practice folders built locally from 1ace4f9 (not yet published: Markdown layout in comments), copied to `/tmp/practice-1ace4f9` on the server, then `install-practice.sh --from /tmp/practice-1ace4f9 /root/students-rtest04.txt` (the folder was removed afterwards). `/srv/r-course/practice` now holds this build; rtest04's 17 folders were updated (3 scripts each, none changed by the student). rtest01-rtest03 still have the previous version. The server checkout stays at its last pull: `install-practice.sh` and `course-practice` did not change.
- **22:50, Claude.** The same build: `install-practice.sh --from /tmp/practice-1ace4f9 /root/students-test.txt` (folder removed afterwards). rtest01-rtest03's 17 folders updated (3 scripts each, none changed by the students); all four test accounts now have the same version.
- **Time not recorded, 21 December, Claude.** Practice folders built locally from b8d2361 (not yet published: each folder has `.vscode/settings.json` that makes Positron start `r-course` or `r-course-bioc`), copied to `/tmp/practice-b8d2361`, then `install-practice.sh --from /tmp/practice-b8d2361` with a temporary list of rtest01-rtest04 (run twice; the second run changed nothing). The temporary files were removed. All four accounts' 17 folders now have the settings file; their assignment repositories do not (made from earlier starters).
