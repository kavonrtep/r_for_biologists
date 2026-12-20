#!/usr/bin/env bash
# Create student accounts on the classroom server and one SSH key bundle per student.
#
# Usage (as root on the server):
#   ./create-student-accounts.sh --host r-course.example.org students.txt OUTDIR
#
# students.txt has one student per line: the account name, then optionally the student's full
# name, which is stored with the account and shown by collect-assignment.sh:
#   jnovakova   Jana Nováková
# Account names: lower case letters, digits, - and _, starting with a letter (a nickname is
# fine). Blank lines and text after # are ignored.
# For each student the script:
#   1. creates the Linux account with a private home directory (unless --bundles-only),
#   2. generates an ed25519 key pair protected by a random passphrase,
#   3. installs the public key in the account's ~/.ssh/authorized_keys,
#   4. writes Positron settings that point at the course R installations, and makes the
#      account's terminals start with the r-course environment (via ~/.bashrc),
#   5. sets the account's Git name and e-mail (full name and NAME@HOST) unless set already,
#   6. copies the practice folders into ~/practice, if install-practice.sh has installed
#      them (course-practice all),
#   7. writes OUTDIR/<name>.zip containing the private key, the connection details, the
#      server's host key and the client setup scripts.
# Passphrases are written to OUTDIR/passphrases.tsv (mode 600). Give each student the ZIP
# and the passphrase through different channels.
#
# Options:
#   --host NAME        Hostname or IP address students connect to (required).
#   --port N           SSH port (default 22).
#   --host-key FILE    Server public host key (default /etc/ssh/ssh_host_ed25519_key.pub).
#   --r-prefix DIR     Conda installation with the course environments (default /opt/miniforge).
#   --no-passphrase    Create keys without a passphrase.
#   --bundles-only     Only create keys and ZIPs; do not create accounts or touch homes.
#                      Useful for testing on a machine that is not the server.
#   --force            Replace an existing key bundle for a student.
set -euo pipefail

HOST=""
PORT=22
HOST_KEY=/etc/ssh/ssh_host_ed25519_key.pub
R_PREFIX=/opt/miniforge
PASSPHRASE=1
BUNDLES_ONLY=0
FORCE=0
ALIAS=r-course
SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

die() { echo "error: $*" >&2; exit 1; }

while [[ $# -gt 0 ]]; do
  case "$1" in
    --host) HOST=$2; shift 2 ;;
    --port) PORT=$2; shift 2 ;;
    --host-key) HOST_KEY=$2; shift 2 ;;
    --r-prefix) R_PREFIX=$2; shift 2 ;;
    --no-passphrase) PASSPHRASE=0; shift ;;
    --bundles-only) BUNDLES_ONLY=1; shift ;;
    --force) FORCE=1; shift ;;
    -h|--help) sed -n '2,/^set -euo/p' "$0" | sed '$d; s/^# \{0,1\}//'; exit 0 ;;
    -*) die "unknown option $1" ;;
    *) break ;;
  esac
done

[[ $# -eq 2 ]] || die "expected students.txt and OUTDIR (see --help)"
STUDENTS=$1
OUTDIR=$2
[[ -n "$HOST" ]] || die "--host is required"
[[ -r "$STUDENTS" ]] || die "cannot read $STUDENTS"
[[ -r "$HOST_KEY" ]] || die "cannot read host key $HOST_KEY"
[[ "$PORT" =~ ^[0-9]+$ ]] || die "--port must be a number"
if [[ $BUNDLES_ONLY -eq 0 && $EUID -ne 0 ]]; then
  die "run as root, or use --bundles-only"
fi
command -v ssh-keygen >/dev/null || die "ssh-keygen not found"
command -v zip >/dev/null || die "zip not found (apt install zip)"

umask 077
mkdir -p "$OUTDIR"
PASSFILE="$OUTDIR/passphrases.tsv"
[[ -f "$PASSFILE" ]] || printf 'account\tpassphrase\n' > "$PASSFILE"

# known_hosts entry: students check the server's identity without trusting the first connection.
read -r KEYTYPE KEYDATA _ < "$HOST_KEY"
if [[ "$PORT" == 22 ]]; then KNOWN_NAME=$HOST; else KNOWN_NAME="[$HOST]:$PORT"; fi
FINGERPRINT=$(ssh-keygen -lf "$HOST_KEY" | awk '{print $2}')

new_passphrase() {
  # 4 groups of 4 characters from an alphabet without look-alike characters.
  local chars
  chars=$(LC_ALL=C tr -dc 'abcdefghjkmnpqrstuvwxyz23456789' < /dev/urandom | head -c 16 || true)
  echo "${chars:0:4}-${chars:4:4}-${chars:8:4}-${chars:12:4}"
}

write_positron_settings() {
  local user=$1 home=$2
  local dir="$home/.positron-server/data/Machine"
  [[ -e "$dir/settings.json" ]] && return 0
  mkdir -p "$dir"
  cat > "$dir/settings.json" <<EOF
{
  "positron.r.customBinaries": [
    "$R_PREFIX/envs/r-course/bin/R",
    "$R_PREFIX/envs/r-course-bioc/bin/R"
  ]
}
EOF
  chown -R "$user:" "$home/.positron-server"
}

count=0
while IFS= read -r line || [[ -n "$line" ]]; do
  read -r user fullname <<<"${line%%#*}" || true
  [[ -z "${user:-}" ]] && continue
  [[ "$user" =~ ^[a-z_][a-z0-9_-]{0,31}$ ]] || die "invalid account name '$user'"

  bundle="$OUTDIR/$user"
  if [[ -e "$bundle" && $FORCE -eq 0 ]]; then
    if [[ $BUNDLES_ONLY -eq 0 && -n "$fullname" ]] && id "$user" >/dev/null 2>&1; then
      usermod --comment "$fullname" "$user"
    fi
    echo "skip $user: $bundle exists (use --force to replace)"
    continue
  fi
  rm -rf "$bundle" "$OUTDIR/$user.zip"
  mkdir -p "$bundle"

  if [[ $PASSPHRASE -eq 1 ]]; then pass=$(new_passphrase); else pass=""; fi
  ssh-keygen -q -t ed25519 -N "$pass" -C "$ALIAS-$user" -f "$bundle/$ALIAS-key"

  cat > "$bundle/connection.txt" <<EOF
alias=$ALIAS
host=$HOST
port=$PORT
user=$user
EOF
  echo "$KNOWN_NAME $KEYTYPE $KEYDATA" > "$bundle/known_hosts"
  cp "$SCRIPT_DIR/client/setup-ssh.ps1" "$SCRIPT_DIR/client/setup-ssh.sh" "$bundle/"
  chmod 755 "$bundle/setup-ssh.sh"
  sed -e "s/@USER@/$user/g" -e "s/@HOST@/$HOST/g" -e "s/@PORT@/$PORT/g" \
      -e "s|@FINGERPRINT@|$FINGERPRINT|g" "$SCRIPT_DIR/client/README.txt" > "$bundle/README.txt"

  if [[ $BUNDLES_ONLY -eq 0 ]]; then
    if ! id "$user" >/dev/null 2>&1; then
      useradd --create-home --shell /bin/bash --comment "$fullname" "$user"
      passwd --lock "$user" >/dev/null
    elif [[ -n "$fullname" ]]; then
      usermod --comment "$fullname" "$user"
    fi
    home=$(getent passwd "$user" | cut -d: -f6)
    chmod 700 "$home"
    install -d -m 700 -o "$user" -g "$(id -gn "$user")" "$home/.ssh"
    auth="$home/.ssh/authorized_keys"
    touch "$auth"
    # Replace an earlier course key for this account, keep any keys the student added.
    grep -v " $ALIAS-$user\$" "$auth" > "$auth.tmp" || true
    cat "$bundle/$ALIAS-key.pub" >> "$auth.tmp"
    mv "$auth.tmp" "$auth"
    chown "$user:" "$auth"
    chmod 600 "$auth"
    write_positron_settings "$user" "$home"
    shellrc="$R_PREFIX/etc/r-course-shell.sh"
    if ! grep -qsF "$shellrc" "$home/.bashrc"; then
      echo "[ -f $shellrc ] && . $shellrc" >> "$home/.bashrc"
      chown "$user:" "$home/.bashrc"
    fi
    # A Git identity, so that the first commit works (students may change it).
    if ! runuser -u "$user" -- env HOME="$home" git config --global user.name >/dev/null; then
      runuser -u "$user" -- env HOME="$home" git config --global user.name "${fullname:-$user}"
      runuser -u "$user" -- env HOME="$home" git config --global user.email "$user@$HOST"
    fi
    # The practice folders (install-practice.sh), ready in ~/practice from the first login.
    if [[ -x /usr/local/bin/course-practice && -d /srv/r-course/practice ]]; then
      runuser -u "$user" -- env HOME="$home" /usr/local/bin/course-practice all --quiet
    fi
  fi

  (cd "$OUTDIR" && zip -q -r "$user.zip" "$user")
  grep -v "^$user	" "$PASSFILE" > "$PASSFILE.tmp" || true
  printf '%s\t%s\n' "$user" "${pass:-(none)}" >> "$PASSFILE.tmp"
  mv "$PASSFILE.tmp" "$PASSFILE"
  echo "created $user"
  count=$((count + 1))
done < "$STUDENTS"

echo
echo "$count bundle(s) in $OUTDIR. Host key fingerprint: $FINGERPRINT"
echo "Passphrases: $PASSFILE"
