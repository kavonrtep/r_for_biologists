# Classroom server over SSH

Decided 14 December 2026.

## Context

In the earlier course, students used a remote desktop (RDP) session on a Debian machine and ran every program in its graphical interface. About 10 students take the course. They work on university computers with university accounts, and at home. The SSH port is reachable from both. The server is under the instructor's control and has internet access. The server accepts only key-based SSH logins.

## Decision

Students run Positron Desktop on the computer in front of them and connect to the course server with Positron Remote SSH. R, the course environments, projects, Git and Quarto run on the server. The browser exercises run locally.

The instructor generates one key pair per student on the server, protects it with a passphrase and installs the public key. Students receive a ZIP with the private key, the connection details, the server's host key and a setup script. They keep it in their university home drive and run the script once per computer from a Positron terminal. The scripts are in `classroom/`; the procedure is in the [classroom server guide](../vps-requirements.md).

University IT is asked to install Positron system-wide on the classroom computers. At home, students use the Positron user-level installer, which does not need administrator rights on Windows.

## Reasons

- Only the editor's traffic crosses the network, not the screen image. Slow or unstable home connections remain usable, and the local interface is responsive.
- Everyone uses the same R, packages and operating system, so setup problems are the instructor's to fix once.
- Projects stay on the server whichever computer the student uses.
- Students who later work with HPC clusters or coding agents meet SSH, keys and remote files from the beginning.
- An instructor-issued key works on every computer the student uses without registering each device first. Students cannot register their own key before they can log in, because the server does not accept passwords.

## Consequences

- Students must connect before they can do anything else. Module 1 starts with the browser exercises, so the first class does not depend on every connection working. A local installation of `r-course` remains the fallback.
- A copied private key lets anyone log in as that student until the key is replaced. The passphrase reduces this risk. Module 6 teaches key pairs, and students then replace the issued key with their own per-device keys.
- Windows OpenSSH refuses private keys with loose permissions, which is typical on network drives. The setup script copies the key into the local profile and fixes its permissions.
- Each Positron version installs its own server component in the student's home. Ask students to keep the same Positron version during the term.
- Any Linux computer with an SSH server can stand in for the classroom server, for testing or as a fallback; the server guide describes this.
- Supersedes the remote-desktop setup. The VPS sizing in the server guide still applies.

## Update, 17 December 2026

The classroom server is reachable only from the university network. Students connect from home through the university VPN; the setup page says so.
