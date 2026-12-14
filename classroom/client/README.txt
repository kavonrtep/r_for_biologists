Course server access for @USER@
================================

This folder lets you connect to the R for Biologists course server.

  Server:   @HOST@  (port @PORT@)
  Account:  @USER@
  Server identity (SHA256 fingerprint): @FINGERPRINT@

r-course-key is your PRIVATE key. Treat it like a password: keep this folder in your
university home drive or another place only you can access, do not send it to anyone,
and do not put it in a Git repository. You received its passphrase separately.

Set up each computer once (about 2 minutes), from a terminal in Positron
(Terminal -> New Terminal) opened in this folder:

  Windows:          powershell -ExecutionPolicy Bypass -File .\setup-ssh.ps1
  Linux or macOS:   bash setup-ssh.sh

Then test with:   ssh r-course
and connect in Positron: Command Palette -> "Remote SSH: Connect to Host" -> r-course

Full instructions: https://kavonrtep.github.io/r_for_biologists/setup/
