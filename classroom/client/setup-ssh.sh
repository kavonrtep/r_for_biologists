#!/usr/bin/env bash
# Set up the SSH connection to the course server on Linux or macOS.
#
# Run it from the extracted key folder:   bash setup-ssh.sh
# or give the folder as an argument:      bash setup-ssh.sh /path/to/key-folder
#
# It copies the private key to ~/.ssh, records the server's host key, and adds a
# "r-course" entry to ~/.ssh/config. Running it again replaces the earlier entry.
# It also turns off Positron's folder-trust prompt (security.workspace.trust.enabled).
set -euo pipefail

BUNDLE=${1:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)}
CONN="$BUNDLE/connection.txt"
[[ -r "$CONN" ]] || { echo "Cannot find connection.txt in $BUNDLE" >&2; exit 1; }

get() { sed -n "s/^$1=//p" "$CONN" | tr -d '\r'; }
ALIAS=$(get alias); HOST=$(get host); PORT=$(get port); USER_NAME=$(get user)
for v in ALIAS HOST PORT USER_NAME; do
  [[ -n "${!v}" ]] || { echo "connection.txt has no value for $v" >&2; exit 1; }
done

SSH_DIR="$HOME/.ssh"
KEY="$SSH_DIR/$ALIAS-key"
CONFIG="$SSH_DIR/config"
KNOWN="$SSH_DIR/known_hosts"

mkdir -p "$SSH_DIR"
chmod 700 "$SSH_DIR"
install -m 600 "$BUNDLE/$ALIAS-key" "$KEY"
install -m 644 "$BUNDLE/$ALIAS-key.pub" "$KEY.pub"

touch "$KNOWN"
chmod 600 "$KNOWN"
while IFS= read -r line; do
  line=${line%$'\r'}
  [[ -z "$line" ]] && continue
  grep -qxF "$line" "$KNOWN" || echo "$line" >> "$KNOWN"
done < "$BUNDLE/known_hosts"

BEGIN="# >>> $ALIAS (added by setup-ssh) >>>"
END="# <<< $ALIAS <<<"
touch "$CONFIG"
chmod 600 "$CONFIG"
# Remove an earlier block written by this script, then prepend the new one.
# Prepending matters: ssh uses the first value it finds for each option.
OLD=$(awk -v b="$BEGIN" -v e="$END" '$0==b{skip=1} !skip{print} $0==e{skip=0}' "$CONFIG" | sed '/./,$!d')
{
  echo "$BEGIN"
  echo "Host $ALIAS"
  echo "    HostName $HOST"
  echo "    Port $PORT"
  echo "    User $USER_NAME"
  echo "    IdentityFile \"$KEY\""
  echo "    IdentitiesOnly yes"
  echo "    ServerAliveInterval 60"
  echo "$END"
  [[ -n "$OLD" ]] && { echo; echo "$OLD"; }
} > "$CONFIG.tmp"
mv "$CONFIG.tmp" "$CONFIG"
chmod 600 "$CONFIG"

# Positron: do not ask whether to trust each folder. Without trust, a folder opens in
# restricted mode and R does not start, which students otherwise meet on every project.
case "$(uname -s)" in
  Darwin) PSET="$HOME/Library/Application Support/Positron/User/settings.json" ;;
  *)      PSET="${XDG_CONFIG_HOME:-$HOME/.config}/Positron/User/settings.json" ;;
esac
TRUST='"security.workspace.trust.enabled": false'
if [[ ! -s "$PSET" ]]; then
  mkdir -p "$(dirname "$PSET")"
  printf '{\n  %s\n}\n' "$TRUST" > "$PSET"
elif ! grep -q '"security.workspace.trust.enabled"' "$PSET"; then
  cp "$PSET" "$PSET.bak"
  awk -v t="$TRUST" '!done && /\{/ { sub(/\{/, "{\n  " t ","); done = 1 } { print }' "$PSET.bak" > "$PSET"
fi
echo "Positron will open folders without asking whether to trust them ($PSET)."

echo "Done. The key is in $KEY and the host '$ALIAS' is in $CONFIG."
echo "Test the connection in this terminal (type the passphrase when asked):"
echo "    ssh $ALIAS"
echo "Then, in Positron: Command Palette -> 'Remote SSH: Connect to Host' -> $ALIAS"
