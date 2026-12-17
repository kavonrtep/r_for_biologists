# Classroom setup pilot

Record the OS, IDE and version, R version, Quarto version, and available agent for each environment actually tested. Positron is the selected course IDE. Use this Ubuntu installation for current development, testing, and lesson walkthroughs. The proposed student environment uses Positron Desktop with Remote SSH to a Debian VPS. See the [VPS requirements and acceptance checks](vps-requirements.md). Student sign-off is pending.

1. Extract the growth starter into a directory containing a space. Open that directory as the IDE project and run its setup check in a clean terminal.
2. Run the exploration script in the console, inspect the table, create a plot, and locate its output. Restart R and reproduce it.
3. Initialize Git, make a commit and inspect a diff. Render a small Quarto document with an R block.
4. Ask a tutor for a hint on a deliberately mistyped object name. Repeat using R help and the printed hint. Record sign-in, accessibility, quota, and privacy obstacles without collecting credentials.
5. For advanced modules, install the software environment and run the package tests and Shiny example. Record pass, failure, or untested per step, with the exact command and error.

Record local walkthrough results now. Repeat the access and environment checks on the student VPS after provisioning.

## Classroom server

Created by the instructor in the university OpenStack web interface on 17 December 2026 and checked over SSH the same day:

| Item | Value |
|---|---|
| Image | Debian-13-UEFI (public image; Debian 13.0 trixie, kernel 6.12.41 cloud) |
| Size | 32 vCPU, 61 GiB RAM visible to the OS |
| Disk | One 160 GB root disk (`/dev/sda1`, ext4, 150 GB free); homes and `/srv` on the root disk, so instance snapshots include them |
| Login | Default user `debian` with the instructor's ed25519 key; passwordless `sudo` |
| SSH | `PasswordAuthentication no`, `PubkeyAuthentication yes`, `KbdInteractiveAuthentication no`, `PermitRootLogin without-password`, `AllowTcpForwarding yes` |
| Network | Reachable only through the university VPN. The IP address is in the instructor's notes, not in this public repository. Outgoing HTTPS works. |
| Time | UTC, NTP synchronised |
| State | Upgraded and rebooted (kernel 6.12.122); course software installed; test account `rtest01` |

Students connect from home through the university VPN (confirmed by the instructor on 17 December 2026); the [setup page](../website/setup/index.qmd#connect) asks them to turn it on first.

### Setup and checks, 17 December 2026

Done by Claude Code over SSH as `debian`, following [Prepare the server](vps-requirements.md#prepare-the-server). The repository is cloned in `/root/r_for_biologists`.

| Step | Result |
|---|---|
| `apt full-upgrade` (121 packages), new kernel, reboot | Passed |
| `install-course-environments.sh --quarto 1.11.9` | Passed in 1 min 23 s: Miniforge in `/opt/miniforge`, `r-course` (R 4.5.3) and `r-course-bioc`, Quarto 1.11.9. Rerun after adding Matrix and the single-cell packages to the environment files: 26 s. 4.7 GB of disk used in total. |
| `create-student-accounts.sh` for `rtest01` | Passed: home mode 700, key bundle and passphrase in `/root/r-course-keys` (root only) |
| Student setup script `setup-ssh.sh` (run on Linux with a temporary home) | Passed: key installed, `r-course` entry written |
| `ssh r-course` with the passphrase and the bundle's host key (`StrictHostKeyChecking yes`) | Passed |
| Terminal starts with `r-course`; ggplot2, testthat and Matrix load | Passed |
| `conda activate r-course-bioc`; Biostrings and scran load | Passed |
| Quarto renders an R document as the student | Passed |
| Other homes and `/root` are not readable | Passed |
| Positron settings list both course R installations | Passed |
| Growth starter: `Rscript scripts/check_setup.R` | Passed: "Setup passed. Eight observations are ready." |
| Shiny app on port 8765 reached through `ssh -L` | Passed |
| OpenCode 1.19.6 in `/opt/opencode`, linked from `/usr/local/bin` (SHA-256 checked); course config in `/etc/opencode/opencode.json` | Passed: as `rtest01`, `opencode debug config` shows model `e-infra/coder`, sharing and autoupdate off, edits ask, commits, pushes, `rm -rf`, `sudo` and key reads denied; the Plan agent cannot edit. Without `~/.e-infra-key` it refuses to start ("bad file reference"). |
| OpenCode with the instructor's e-INFRA key in `rtest01`'s `~/.e-infra-key` (mode 600), using `opencode run` | Passed: the `coder` model answers in about 3 s; it reads `data/growth.tsv` with its read tool and reports 8 rows and the columns correctly; reading `~/.e-infra-key` is denied by the rule; a file write asks for approval (auto-rejected in `opencode run`); the push command is denied by the rule and nothing reaches the remote. Compound shell commands such as `ls -la && find …` do not match the `ls*` allow rule, so they ask. |

Not checked yet: a Positron Remote SSH session from a Windows classroom computer and from a home computer through the VPN; OpenCode in its interactive interface (approving an edit and an `Rscript` run); assignment repositories; several students at once; per-user CPU and memory limits.

## Reference-machine results

Tested on Ubuntu 26.04.1 LTS with Conda R 4.5.3, Git 2.53.0, and Quarto 1.11.9 from Positron. This run used the terminal and the 0.1.1 growth ZIP.

| Check | Result |
|---|---|
| Extract into a directory containing spaces and run both supplied R scripts | Passed in a clean session. The setup check found eight observations and the first row matched the documented reading. |
| Create a Git project and inspect a change | Made an initial commit, staged a new report, and inspected the staged diff. |
| Render an R figure from the starter in a Quarto report | Plotted the four culture A readings against time. Two independent renders produced an HTML report and identical PNG checksums. |

The prepared growth starter supports the local setup checks below. Learner timing is deferred until a learner is available. For current planning, use the original course as the reference for the expected student level. Each lesson occupied a 90-minute class, with occasional homework.

## Open the prepared project on the reference host

From the repository root, run `positron .pilot/bacterial-growth`. This local workspace contains a fresh 0.1.1 starter, an independent Git repository, and [pilot-report.qmd](pilot-report.qmd). Its folder settings point the R interpreter and integrated terminal at the course Conda environment. Positron Desktop 2026.11.1 is installed. The setup script, exploration script, and report render passed from the terminal.

To repeat the desktop check, open `scripts/explore.R`, run it in the Positron console, and inspect `growth` in the Variables pane. Run `plot(od600 ~ minutes, subset(growth, replicate == "A"))` and inspect the Plots pane. Compare `R.home()` with the course Conda prefix, restart R, and render the report again. The instructor confirmed that Positron setup and report rendering work on this host. Schedule Remote SSH verification when a student VPS becomes available.

## Foundational lesson walkthrough

The technical walkthrough used clean R 4.5.3 sessions from the local Positron environment. The table lists earlier estimates for selected activities within each lesson. If a learner pilot takes place later, record the stopping point, elapsed time, and first difficulty.

| Lesson | Proposed time box | Evidence to collect before moving on |
|---|---|---|
| 1. Growth curve | 15 min worked example, 10 min debugging, 10 min exercises | The learner returns 60 and 90 minutes and explains why 60 is the first **observed** crossing. Schedule the 35-minute downloadable project separately. |
| 2. Sample identities | 10 min import, 10 min exercises, 10 min CSV round trip | The learner preserves “001” through export and reimport, identifies the missing reading for “002”, and explains the denominators behind 0.21 and 0.14. |
| 3. Functions and tests | 10 min function, 10 min exercises, 10 min script checks | The learner predicts the empty and exact-threshold results, then shows a test that fails after changing the comparison. Leave the loop rewrite as an extension. |
| 4. Joining tables | 10 min valid join, 10 min duplicate audit, 10 min summary export | The learner finds the fourth joined row and explains how counting B twice moves the light-group mean from 0.35 to one third. |
| 5. Visualization | 10 min plot, 10 min interpretation, 10 min export and caption | The learner reopens the figure, identifies three observations per group, and explains how the caption would change for repeated measurements of one plant. |

The five core time boxes total 155 minutes. The local walkthrough reproduced the threshold selections, CSV round trip, boundary tests, duplicate-join effect, and PNG export with base R. It also checked the nine exercise graders in R using a correct and an incorrect result for each. These checks establish that the activities run successfully. Student completion times remain unmeasured.

## Package, app and defense walkthrough

On the local Ubuntu host, create the environment from `examples/environment.yml` and activate `r-course-software`. The maintainer followed the package change in a disposable copy. The new test first failed on the missing column. After the implementation and expected-row update, the package tests passed, the documentation regenerated, and both the reference package and the changed package returned `Status: OK` from `R CMD check --no-manual`. A fresh R session reported 4 contigs, 28 total bases, N50 of 8 bp, L50 of 2, and a longest contig of 11 bp for the changed package.

The module 11 teaching app displayed the added column using the installed package. The worked explorer launched locally. Chrome displayed the table and plot, and its CSV contained 20, 18, and 10 total bases at minimum lengths of 1, 5, and 9. An empty selection and an invalid length produced their respective messages. The server regression checks also read the actual CSV after two filter changes.

Module 12 links a practice defense to a peer feedback sheet covering reproduction, interpretation, an independent change and disclosure of assistance. Formal assessment and private submission require instructor decisions.
