# Positron classroom VPS

Students use Positron Desktop on their own computer. The proposed connection is **Positron Remote SSH** to a Linux VPS. The student's project directory, R process, Git working tree, and Quarto render all live on the VPS. The course site and webR exercises open in the student's local browser. Positron installs its matching headless component on first connection. [Positron Remote SSH](https://positron.posit.co/remote-ssh.html)

## Size the first pilot

| Resource | Single active learner, proposed trial |
|---|---|
| OS and architecture | Debian 13 stable, amd64, to match the architecture tested on the Ubuntu reference host. Confirm the chosen image with a real Remote SSH connection. [Debian release information](https://www.debian.org/releases/trixie/) |
| Compute | Start with 2 vCPU and 4 GiB RAM for introductory R work. Posit specifies 2 GB for the remote component and recommends at least 4 GB for realistic work. [Positron system requirements](https://positron.posit.co/remote-ssh.html#system-requirements) |
| Storage | Start with 30 GiB persistent SSD for the OS, first environment, package cache, and one home directory. The introductory course Conda prefix occupies about 1.7 GiB on the test host. Measure advanced environments and actual student files separately. |
| Access | One ordinary Linux account and persistent private home per learner. Set up SSH authentication, an executable home for the remote component, and SSH forwarding for previewing a local Shiny app. Give students the hostname, account name, and verified host fingerprint. |
| Network | Provide SSH access from student machines. Test HTTPS access for the remote component, Conda packages, and course downloads. Test webR from the classroom browser network. |

These are pilot allocations. For a shared VPS, measure memory before students connect, then measure several simultaneous Positron sessions while each renders the sample report. Repeat with the largest assigned analysis or Shiny task. Record peak memory, swap activity, elapsed render time, and disk growth. Size the shared host from the expected simultaneous users plus operating-system and workload headroom. Include package caches and student projects in the storage budget. Class size and concurrency are still open.

## Prepare a Debian image

1. Install the system tools with `sudo apt update` and `sudo apt install openssh-server git curl ca-certificates unzip tar`. Confirm that a student can log in and reconnect using their own account.
2. Install Miniforge for amd64. From a course checkout, use an administrator-owned prefix readable by students, for example `conda env create --prefix /opt/r-course/intro --file environment.yml`. Run this as the account that owns the prefix. Keep student projects in their home directories. [Miniforge installation](https://github.com/conda-forge/miniforge#install)
3. Install Quarto CLI 1.11.9 on the VPS for reporting exercises. Make `quarto`, `git`, and the course environment's `Rscript` available in a fresh student terminal. Verify with `quarto --version`, `git --version`, and `Rscript --version`. [Quarto releases](https://github.com/quarto-dev/quarto-cli/releases)
4. In the **remote** Positron window, select the same R interpreter. If it is absent from the picker, add `/opt/r-course/intro/bin/R` to `positron.r.customBinaries` in remote settings. Compare `R.home()` in the console with `R RHOME` in the remote terminal. [Positron R discovery](https://positron.posit.co/r-installations.html)
5. Before advanced lessons, prepare separate environments from `examples/bioinformatics/environment.yml` and `examples/environment.yml` and run their documented checks. Snapshot the tested image before rolling it out and confirm that a student's project survives reconnect and reboot.

## Accept the image

Follow the [classroom pilot](student-environment-pilot.md) from an ordinary student account. Open the growth starter remotely, run its setup check, inspect the data frame in Positron, plot one culture, restart R, and render [the pilot report](pilot-report.qmd) from the extracted folder. Check a Git commit, remote port forwarding for advanced modules, and isolation between two student homes on a shared server. Record Debian version, VPS allocation, client OS and Positron version, concurrency, and any failures before booking the class.
