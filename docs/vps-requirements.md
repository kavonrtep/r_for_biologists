# Classroom server

Students work on a Linux server that the instructor administers. On their own computer they run only Positron Desktop and a web browser. Positron connects over SSH with **Positron Remote SSH**. The R process, the course environments, the student's projects, Git and Quarto all run on the server. The course website and the webR exercises open in the local browser. Positron installs its server component in the student's home directory on the first connection. [Positron Remote SSH](https://positron.posit.co/remote-ssh.html)

The [decision record](decisions/0002-classroom-server-ssh.md) explains why SSH replaced the earlier remote-desktop setup and why the instructor issues the keys.

## Server baseline

| Resource | Configuration |
|---|---|
| OS and architecture | Debian 13 stable, amd64. Debian 12 or a current Ubuntu LTS also works. |
| Compute | One shared instance for the whole class, not one per student. The planned university OpenStack flavour has 32 vCPU and 64 GiB RAM, well above the minimum (about 4 vCPU and 8 GiB for 10 students in the core modules, 16 GiB for the Bioconductor modules 9, 10 and E1–E3). The headroom goes to per-user limits, so that one runaway R session cannot slow down the class. Each connected Positron session uses several hundred MiB before R loads any data; measure it in the load test. |
| Storage | About 80 GB free. The two course environments need about 5 GiB; each Positron server installation adds a few hundred MiB per student and Positron version. |
| Access | SSH with keys only (no passwords). One ordinary Linux account and private home per student. |
| Network | SSH reachable from the university network and from home. Outgoing HTTPS for the Positron server download, Conda packages, course downloads and the course AI service API (`llm.ai.e-infra.cz`). |

## Create the instance (OpenStack web interface)

The university OpenStack does not allow API access, so the instance is created by hand in the web interface (Horizon). Everything after that is done over SSH with the scripts in `classroom/`, so the configuration is recorded in this repository and can be repeated on a new instance.

1. **Image:** Debian 13 (or the newest Debian or Ubuntu LTS image offered).
2. **Flavour:** 32 vCPU, 64 GiB RAM.
3. **Disk:** at least 80 GB. Prefer a root disk large enough for everything. If homes and repositories go on a separate volume, remember that instance snapshots do not include attached volumes (see [Backup](#backup)).
4. **Key pair:** the instructor's public SSH key, for the first login as the image's default user (`debian` or `ubuntu`).
5. **Security group:** allow incoming TCP 22 (the server accepts keys only). No other incoming ports: Shiny previews use SSH port forwarding. The course server is reachable only from the university network; students connect from home through the university VPN (decided 17 December 2026; instructions on the [university IT wiki](https://wiki.jcu.cz/VPN)).
6. **Floating IP:** associate one, and ask for a DNS name if the university provides it. Use this name for `--host` when creating the student bundles.
7. Log in with `ssh debian@SERVER-NAME`, clone this repository into `/srv/r-course/course` (`sudo git clone https://github.com/kavonrtep/r_for_biologists.git /srv/r-course/course`), and continue with [Prepare the server](#prepare-the-server).

Record the image, flavour, disk layout, IP address and DNS name in the [classroom pilot](student-environment-pilot.md).

## Prepare the server

Run these steps as root from the checkout in `/srv/r-course/course`. Steps 1, 2 and 4 are done in one run by `./classroom/provision-server.sh`, which installs the exact package versions recorded in `classroom/locks/`. Record every change you make on the server in the [server log](server-log.md).

1. **SSH.** Confirm that `/etc/ssh/sshd_config` has `PasswordAuthentication no` and `PubkeyAuthentication yes`. Keep `AllowTcpForwarding yes` (the default): Positron needs it, and students use it to preview Shiny apps.
2. **Course software.** Run `./classroom/install-course-environments.sh --locked --quarto 1.11.9`. It installs Miniforge 26.9.4-2 in `/opt/miniforge`, creates the `r-course` and `r-course-bioc` environments with the exact packages in `classroom/locks/` (without `--locked`, the newest versions allowed by `website/assets/environments/`), and installs Quarto. It also writes `/opt/miniforge/etc/r-course-shell.sh`, which the account script adds to each student's `~/.bashrc` so that their terminals start with `r-course` active. Other accounts are not changed. Rerun it without `--locked` after changing the environment files, then export new lock files.
3. **Accounts and keys.** Write one student per line in `students.txt`: the account name, then optionally the full name, which is stored with the account and shown when you collect assignments. Account names are lower case letters, digits, `-` and `_`, starting with a letter; a nickname is fine.

   ```
   jnovakova   Jana Nováková
   kuba        Jakub Dvořák
   ```

   Then run:

   ```bash
   ./classroom/create-student-accounts.sh --host SERVER-NAME students.txt /root/r-course-keys
   ```

   For each student it creates a locked-password account with a private home, an ed25519 key pair with a random passphrase, the `authorized_keys` entry, Positron settings that list the two course R installations, a Git name and e-mail (so that the first commit works), and, once step 4b has run, the practice folders in `~/practice`. It writes one ZIP per student and `passphrases.tsv`. Each ZIP contains the private key, `connection.txt`, the server's host key, the client setup scripts and a README. Run it again with new names to add students. Use `--force` to issue a new key for a student who lost theirs; the old key stops working and keys the student added themselves are kept.
4. **Coding agent.** Run `./classroom/install-opencode.sh`. It installs one pinned OpenCode release for all users (1.19.6, the SHA-256 is checked against the digest in the script; the release binaries are on GitHub under `anomalyco/opencode`, formerly `sst/opencode`) and the course configuration as `/etc/opencode/opencode.json`.

   OpenCode reads `/etc/opencode/opencode.json` for every user without further setup. Until a student has saved `~/.e-infra-key`, `opencode` refuses to start with "bad file reference". It defines the e-INFRA provider with CERIT's model aliases (`coder` by default), reads each student's key from `~/.e-infra-key`, and sets the permission rules that module 7 teaches: ask before edits and commands, allow read-only Git, refuse commits, pushes, recursive deletes and reading keys; the Plan agent cannot edit. Turn off automatic updates; recheck the model names in the [CERIT list](https://docs.cerit.io/en/docs/ai-as-a-service/llm-models) each term.
   **4b. Practice folders.** Run `./classroom/install-practice.sh` before creating the accounts. It downloads the practice ZIPs of the published website (each module's Concepts guide, case study and practice page as R scripts with their data), unpacks them into `/srv/r-course/practice`, and installs the student command `course-practice`. Rerun it after each website publish with the student list, `./classroom/install-practice.sh /root/students.txt`, to bring every student's `~/practice` up to date: files a student has not changed are replaced, a changed file is kept and the new version saved next to it as `NAME.new.R`. `--modules 03,e10` limits the update.
5. **Instructor accounts.** For each instructor, copy their SSH public key to the server and run `./classroom/add-staff-account.sh --sudo --name "Full Name" ACCOUNT KEY.pub`. The account logs in with that key only, belongs to `r-course-staff` and, with `--sudo`, may use `sudo` without a password. Leave the image's default user only as a fallback login.
6. **Distribute.** Send each ZIP through a university channel that reaches only that student, for example the LMS or university email. Give the passphrase separately, in class or on paper. Keep `/root/r-course-keys` on the server only, or delete it once the class has connected.
6. **Check one account** before the class, from a Windows computer in the classroom and from a Linux computer, by following the student steps on the [setup page](../website/setup/index.qmd).

## Assignment repositories

Each assignment is handed in through a private Git repository per student on the server ([decision](decisions/0003-assignment-hand-in.md)).

1. Instructor accounts made with `add-staff-account.sh` are already in the staff group `r-course-staff`. Add any other instructor with `sudo usermod -aG r-course-staff INSTRUCTOR`, then log out and in again.
2. Before an assignment, create the repositories from its starter:

   ```bash
   sudo ./classroom/create-assignment-repos.sh 01-growth starters/bacterial-growth students.txt
   ```

   This creates `/srv/r-course/git/<account>/01-growth.git` with the starter as its first commit, and clones it into the student's home as `~/01-growth`, so that students only open the folder in Positron. Existing repositories and folders are left unchanged, so you can rerun it after adding a student (`--no-clone` skips the clone).
3. Students open `~/01-growth`, work, commit and `git push`. A student who deleted the folder clones it again: `git clone /srv/r-course/git/ACCOUNT/01-growth.git ~/01-growth`.
4. At the deadline, record what each student has pushed. Commit times come from the student's computer and do not show when a push arrived, so the record made at the cutoff is the evidence. Run it by hand, or schedule it with `at`:

   ```bash
   echo './classroom/collect-assignment.sh 01-growth students.txt --record ~/marking/01-growth-cutoff.tsv' | at 23:59 2027-03-03
   ```

   Later, export exactly the recorded commits for marking, into a new directory each time so that no files from an earlier export remain:

   ```bash
   ./classroom/collect-assignment.sh 01-growth students.txt --accepted ~/marking/01-growth-cutoff.tsv --export ~/marking/01-growth-v1
   ```

   It lists, for each student, the number of commits since the starter and the recorded commit with its message, and marks students who pushed again after the cutoff. `--deadline "2027-03-03 23:59"` instead of `--accepted` selects commits by their own time; use it only as a rough check.
5. Feedback: clone the student's repository, add `FEEDBACK.md` or comments, commit and push. Instructor accounts made with `add-staff-account.sh` already trust the student repositories (`safe.directory`); for another account run `git config --global --add safe.directory '/srv/r-course/git/*'`.

The repositories give both the student and the staff group access through ACLs. Without them, what a student pushes ends up readable by the student only. If an older repository shows "Permission denied" when you collect it, run the creation command again with `--repair`.

## When the student list arrives

The server was tested with test accounts on 18 December 2026 ([server log](server-log.md)). With the real list in `/root/students.txt`, as `petr` on the server:

```bash
cd /srv/r-course/course && sudo git pull
sudo ./classroom/remove-accounts.sh /root/load-test.txt          # the 20 load-test accounts
sudo ./classroom/remove-accounts.sh /root/students-test.txt      # rtest01-03, with the e-INFRA key
sudo ./classroom/install-practice.sh                            # practice folders and course-practice
sudo ./classroom/create-student-accounts.sh --host SERVER-NAME /root/students.txt /root/r-course-keys
sudo ./classroom/create-assignment-repos.sh 01-growth starters/bacterial-growth /root/students.txt
```

Then send the ZIPs and passphrases (step 6 of [Prepare the server](#prepare-the-server)), create each later module's repositories in the week before its class, rerun `install-practice.sh /root/students.txt` after each website publish, and record every step in the server log. Keep one test account (for example `rtest01`) if you want to try the student steps yourself during the term; it needs its own repositories.

## Per-user limits

`classroom/set-user-limits.sh` (run by `provision-server.sh`) gives each student at most 8 GB of memory, 4 cores and 1,024 processes, for all of their sessions together. A student's R that goes over 8 GB is stopped at once and can be restarted; other students are not affected. Instructors and the image's default user are exempt. The load test of 18 December 2026 measured about 0.85 GB per student for the module 8 analysis, a Quarto report and a Bioconductor single-cell analysis, without Positron. Positron's own server process adds several hundred MB per connected student; measure it in a real Positron session and change `--memory-max` if needed.

## Server tests

Run these as root from the checkout; they change only the test accounts.

| Script | What it checks |
|---|---|
| `classroom/tests/student-journey.sh STUDENT OTHER STAFF` | Software as a student; clone and setup check of all eight assignment repositories; a Quarto render; push, record, export and feedback; privacy between students and from staff |
| `classroom/tests/load-test.sh KEYS accounts.txt` | Every listed account works at once in its own SSH session; peak memory and load |
| `classroom/tests/limit-test.sh KEYS RUNAWAY OTHER` | A 12 GB R session is stopped within a minute; another student is not affected |

## Test on any Linux computer

Any Linux computer with an SSH server can stand in for the classroom server, including the instructor's own workstation. This is the quickest way to try the whole student path, and a fallback if the classroom server is unavailable. The scripts change only the test account and `/opt/miniforge`. On Debian or Ubuntu:

```bash
sudo apt install openssh-server zip
sudo systemctl enable --now ssh        # check: PasswordAuthentication no in /etc/ssh/sshd_config
sudo ./classroom/install-course-environments.sh --skip-system --quarto 1.11.9   # or check: quarto --version
echo rtest > /tmp/students.txt
sudo ./classroom/create-student-accounts.sh --host localhost /tmp/students.txt /root/r-course-keys
sudo cp /root/r-course-keys/rtest.zip ~ && sudo chown "$USER:" ~/rtest.zip
unzip ~/rtest.zip -d ~/r-course-key && bash ~/r-course-key/rtest/setup-ssh.sh
sudo cat /root/r-course-keys/passphrases.tsv
ssh r-course                           # passphrase, then: which R; exit
```

Then, in Positron on the same computer, run **Remote SSH: Connect to Host → r-course** and follow the student steps from [Select R on the server](../website/setup/index.qmd). To test from another computer on the network, use the computer's hostname or IP address for `--host` instead of `localhost`. Remove the test account afterwards with `sudo userdel -r rtest`, delete the `r-course` block from `~/.ssh/config`, and stop the SSH server with `sudo systemctl disable --now ssh` if you do not otherwise need it.

## What students do

Students store the extracted ZIP folder in their university home drive, so that it is available on every classroom computer. On each computer they use, they run the setup script once from a terminal in Positron:

- Windows: `powershell -ExecutionPolicy Bypass -File .\setup-ssh.ps1`
- Linux or macOS: `bash setup-ssh.sh`

The script copies the key into the local `~/.ssh` folder, restricts its permissions (Windows OpenSSH refuses a key that other accounts can read, which is common on network drives), adds the server's host key to `known_hosts`, and writes a `Host r-course` entry at the top of `~/.ssh/config`. Students then connect with **Remote SSH: Connect to Host → r-course**. If the classroom computers delete the local profile at logout, students rerun the script after logging in.

In module 6, after the SSH concepts, students generate their own key on each device and add its public key to `~/.ssh/authorized_keys` on the server. The issued key can then be removed with `--force` or by deleting its line, which ends with `r-course-<account>`.

## Backup

Backups are regular **OpenStack snapshots** of the instance, taken from the web interface (or by university IT, if they offer scheduled snapshots).

- Take a snapshot after the server is fully prepared and before the first class, and then regularly during the term, for example weekly and before each assignment deadline.
- A snapshot captures the root disk only. If `/home` or `/srv/r-course/git` live on a separate volume, snapshot that volume too.
- A snapshot is taken while the server runs, so it is crash-consistent: Git repositories survive this, but take snapshots at a quiet time.
- Snapshots are stored in the same cloud. As a second copy of what cannot be rebuilt, also copy the assignment repositories off the server, for example `rsync -a SERVER-NAME:/srv/r-course/git/ ~/r-course-backup/git/` after each deadline. Everything else (environments, accounts) can be recreated with the scripts.
- To restore, launch a new instance from the snapshot and move the floating IP to it. The snapshot keeps the server's host key, so students' `known_hosts` entries and SSH configurations keep working.

## Open checks

Record results in the [classroom pilot](student-environment-pilot.md).

| Check | Status |
|---|---|
| Bundle creation, Linux client setup script, key and host-key verification against a test SSH server | Passed on Ubuntu 26.04 (OpenSSH), 14 December 2026. Reruns leave the SSH config unchanged. |
| Positron Remote SSH from a Linux client (instructor workstation as test server, see above): passphrase prompt, server installation, R discovery from the generated settings | Not yet tested |
| Windows client: `setup-ssh.ps1` under the classroom execution policy, key permissions on a domain account, passphrase prompt in Positron | Not yet tested; waiting for the university installation of Positron |
| Positron finds the course R from `~/.positron-server/data/Machine/settings.json`; otherwise add the paths in the remote settings by hand | Not yet tested |
| Several simultaneous sessions rendering the pilot report: peak memory, swap, render time | Passed 18 December 2026 within the load test: 20 renders at once, 3-4 s each, no swap on the server |
| Load test on the 32 vCPU / 64 GiB instance: the whole class connected at once in Positron, running a Concepts guide, rendering a report and loading the Bioconductor environment; memory per session | Command-line part passed 18 December 2026 (`tests/load-test.sh`, 20 SSH sessions): 0.85 GB per student, 17 GB peak of 61 GB, all done in 24 s. It first found two problems, now fixed: sshd refused connections when 20 arrived at once (MaxStartups), and OpenBLAS started 32 threads per R process (load 328, 129 s; now 2 threads). Still to measure: Positron's own memory per connected student |
| Per-user CPU and memory limits (systemd user slices), sized from the load test, so that one student's session cannot exhaust the server | Configured 18 December 2026 (`set-user-limits.sh`: 8 GB, 4 cores, 1,024 tasks; staff exempt) and passed `tests/limit-test.sh`. A soft limit (MemoryHigh) made a runaway session hang instead of stopping, so it is off |
| Restore from a snapshot: new instance, floating IP moved, students reconnect without changing their setup | Not yet tested |
| Student homes are not readable by other students | Passed 18 December 2026 (`tests/student-journey.sh`): students cannot read other homes, repositories, key bundles or the instructor's home, cannot push to another student's repository and cannot use sudo; staff can read repositories but not homes |
| OpenCode (pinned version) with e-INFRA: key read from `~/.e-infra-key`, current model names, tool use (edit a file, run `Rscript`) works ([decision](decisions/0005-coding-agent.md)) | OpenCode 1.19.6 installed on the classroom server, 17 December 2026; as a student it loads `/etc/opencode/opencode.json` (model `e-infra/coder`, permissions as written). With a real key (17 December 2026, `opencode run`): answers, reads files, asks before edits, denies the key file and pushes. Interactive approval in the TUI tested 18 December 2026 as `rtest01` through tmux: asks before a shell command and before writing a file (with the change shown), and refuses to commit or push, citing the starter's AGENTS.md. |
| Course OpenCode permission config (`classroom/opencode/opencode.json`): asks before shell commands and file edits, refuses `git push`, refuses reading the key file | Written 17 December 2026 and validated with `opencode debug config` and `opencode debug agent` (OpenCode 1.19.6, without a model); with a real model, the deny rules (key file, push) and edit approval hold, 17 December 2026 |
| Assignment repositories: clone and setup check of all eight starters, push, record at the cutoff, export, feedback | Passed 18 December 2026 (`tests/student-journey.sh`) after a fix: objects a student pushed were readable by the student only (now ACLs) |
| Optional: `opencode acp` in Posit Assistant over Remote SSH; where Posit Assistant runs and stores credentials in a remote window | Not yet tested |

## Accept the server

Follow the [classroom pilot](student-environment-pilot.md) from an ordinary student account. Open the growth starter remotely, run its setup check, inspect the data frame in Positron, plot one culture, restart R, and render [the pilot report](pilot-report.qmd) from the extracted folder. Check a Git commit, port forwarding for a Shiny app, and isolation between two student homes. Record the Debian version, server size, client OS and Positron version, number of simultaneous users, and any failures before the first class.
