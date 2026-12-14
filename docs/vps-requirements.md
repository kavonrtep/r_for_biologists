# Classroom server

Students work on a Linux server that the instructor administers. On their own computer they run only Positron Desktop and a web browser. Positron connects over SSH with **Positron Remote SSH**. The R process, the course environments, the student's projects, Git and Quarto all run on the server. The course website and the webR exercises open in the local browser. Positron installs its server component in the student's home directory on the first connection. [Positron Remote SSH](https://positron.posit.co/remote-ssh.html)

The [decision record](decisions/0002-classroom-server-ssh.md) explains why SSH replaced the earlier remote-desktop setup and why the instructor issues the keys.

## Server baseline

| Resource | Configuration |
|---|---|
| OS and architecture | Debian 13 stable, amd64. Debian 12 or a current Ubuntu LTS also works. |
| Compute | About 10 students: 4 vCPU and 8 GiB RAM for the core modules. Use 16 GiB for the Bioconductor modules (9, 10, E1–E3). Expect each connected Positron session to use several hundred MiB before R loads any data; measure it in the pilot. |
| Storage | About 80 GB free. The two course environments need about 5 GiB; each Positron server installation adds a few hundred MiB per student and Positron version. |
| Access | SSH with keys only (no passwords). One ordinary Linux account and private home per student. |
| Network | SSH reachable from the university network and from home. Outgoing HTTPS for the Positron server download, Conda packages and course downloads. |

## Prepare the server

Run these steps as root from a checkout of this repository.

1. **SSH.** Confirm that `/etc/ssh/sshd_config` has `PasswordAuthentication no` and `PubkeyAuthentication yes`. Keep `AllowTcpForwarding yes` (the default): Positron needs it, and students use it to preview Shiny apps.
2. **Course software.** Run `./classroom/install-course-environments.sh --quarto 1.11.9`. It installs Miniforge in `/opt/miniforge`, creates the `r-course` and `r-course-bioc` environments from `website/assets/environments/`, installs Quarto, and makes every shell start with `r-course` active. Rerun it after changing the environment files.
3. **Accounts and keys.** Write the account names, one per line, in `students.txt`, then run:

   ```bash
   ./classroom/create-student-accounts.sh --host SERVER-NAME students.txt /root/r-course-keys
   ```

   For each student it creates a locked-password account with a private home, an ed25519 key pair with a random passphrase, the `authorized_keys` entry, and Positron settings that list the two course R installations. It writes one ZIP per student and `passphrases.tsv`. Each ZIP contains the private key, `connection.txt`, the server's host key, the client setup scripts and a README. Run it again with new names to add students. Use `--force` to issue a new key for a student who lost theirs; the old key stops working and keys the student added themselves are kept.
4. **Distribute.** Send each ZIP through a university channel that reaches only that student, for example the LMS or university email. Give the passphrase separately, in class or on paper. Keep `/root/r-course-keys` on the server only, or delete it once the class has connected.
5. **Check one account** before the class, from a Windows computer in the classroom and from a Linux computer, by following the student steps on the [setup page](../website/setup/index.qmd).

## What students do

Students store the extracted ZIP folder in their university home drive, so that it is available on every classroom computer. On each computer they use, they run the setup script once from a terminal in Positron:

- Windows: `powershell -ExecutionPolicy Bypass -File .\setup-ssh.ps1`
- Linux or macOS: `bash setup-ssh.sh`

The script copies the key into the local `~/.ssh` folder, restricts its permissions (Windows OpenSSH refuses a key that other accounts can read, which is common on network drives), adds the server's host key to `known_hosts`, and writes a `Host r-course` entry at the top of `~/.ssh/config`. Students then connect with **Remote SSH: Connect to Host → r-course**. If the classroom computers delete the local profile at logout, students rerun the script after logging in.

In module 6, after the SSH concepts, students generate their own key on each device and add its public key to `~/.ssh/authorized_keys` on the server. The issued key can then be removed with `--force` or by deleting its line, which ends with `r-course-<account>`.

## Open checks

Record results in the [classroom pilot](student-environment-pilot.md).

| Check | Status |
|---|---|
| Bundle creation, Linux client setup script, key and host-key verification against a test SSH server | Passed on Ubuntu 26.04 (OpenSSH), 14 December 2026. Reruns leave the SSH config unchanged. |
| Positron Remote SSH from a Linux client: passphrase prompt, server installation, R discovery from the generated settings | Not yet tested |
| Windows client: `setup-ssh.ps1` under the classroom execution policy, key permissions on a domain account, passphrase prompt in Positron | Not yet tested; waiting for the university installation of Positron |
| Positron finds the course R from `~/.positron-server/data/Machine/settings.json`; otherwise add the paths in the remote settings by hand | Not yet tested |
| Several simultaneous sessions rendering the pilot report: peak memory, swap, render time | Not yet tested |
| Student homes are not readable by other students | Not yet tested |

## Accept the server

Follow the [classroom pilot](student-environment-pilot.md) from an ordinary student account. Open the growth starter remotely, run its setup check, inspect the data frame in Positron, plot one culture, restart R, and render [the pilot report](pilot-report.qmd) from the extracted folder. Check a Git commit, port forwarding for a Shiny app, and isolation between two student homes. Record the Debian version, server size, client OS and Positron version, number of simultaneous users, and any failures before the first class.
