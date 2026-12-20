#!/usr/bin/env bash
# Check that a student can run a Shiny app on the server and open it on their own
# computer through SSH port forwarding, as Positron does for module 12.
#
# Usage (as root on the server, from the checkout):
#   ./classroom/tests/shiny-forward.sh KEYS_DIR STUDENT [OTHER_STUDENT]
# KEYS_DIR holds STUDENT's bundle made with --no-passphrase (as for load-test.sh).
#
# It copies starters/cell-explorer into STUDENT's home, logs in as STUDENT over SSH
# with a local forward (-L), activates r-course (a non-interactive SSH command does not
# read the course lines in ~/.bashrc), starts the app with shiny::runApp() in that session and
# fetches the page and Shiny's JavaScript through the tunnel. With OTHER_STUDENT it
# also reports whether another account on the server can open the same app directly:
# apps listen on 127.0.0.1, which every account on the machine can reach.
set -uo pipefail
[[ $# -eq 2 || $# -eq 3 ]] || { echo "usage: $0 KEYS_DIR STUDENT [OTHER_STUDENT]" >&2; exit 2; }
[[ $EUID -eq 0 ]] || { echo "run as root" >&2; exit 2; }
KEYS=$1; U=$2; OTHER=${3:-}
COURSE=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
PORT=$((20000 + RANDOM % 10000)); LOCAL=$((PORT + 10000))
DIR=/home/$U/shiny-forward-test
fail=0

rm -rf "$DIR"; cp -r "$COURSE/starters/cell-explorer" "$DIR"; chown -R "$U:" "$DIR"
ssh -i "$KEYS/$U/r-course-key" -o BatchMode=yes -o IdentitiesOnly=yes -o ExitOnForwardFailure=yes \
    -o StrictHostKeyChecking=accept-new -o UserKnownHostsFile=/root/.ssh/known_hosts_loadtest \
    -L "$LOCAL:127.0.0.1:$PORT" "$U@localhost" \
    ". /opt/miniforge/etc/profile.d/conda.sh && conda activate r-course && cd $DIR && exec Rscript -e 'shiny::runApp(port = $PORT, launch.browser = FALSE)'" \
    > /tmp/shiny-forward.log 2>&1 &
ssh_pid=$!

page=""
for _ in $(seq 60); do
  page=$(curl -fsS "http://127.0.0.1:$LOCAL/" 2>/dev/null) && break
  sleep 1
done
if grep -q "Root-tip cell explorer" <<<"$page"; then
  echo "PASS: the app's page came through the tunnel (server port $PORT, local port $LOCAL)"
else
  echo "FAIL: no app page through the tunnel; app log:"; sed 's/^/   /' /tmp/shiny-forward.log; fail=1
fi
js=$(grep -oE 'src="[^"]*shiny(\.min)?\.js"' <<<"$page" | head -1 | sed 's/^src="//; s/"$//')
if [[ -n $js ]] && curl -fsS -o /dev/null "http://127.0.0.1:$LOCAL/$js"; then
  echo "PASS: Shiny's JavaScript loads through the tunnel ($js)"
else
  echo "FAIL: Shiny's JavaScript did not load"; fail=1
fi
if [[ -n $OTHER ]]; then
  if sudo -u "$OTHER" curl -fsS -o /dev/null "http://127.0.0.1:$PORT/"; then
    echo "NOTE: $OTHER can open $U's running app at 127.0.0.1:$PORT (any account on the server can)"
  else
    echo "NOTE: $OTHER cannot open $U's app"
  fi
fi

kill "$ssh_pid" 2>/dev/null; wait "$ssh_pid" 2>/dev/null
pkill -u "$U" -f "runApp\(port = $PORT" 2>/dev/null
rm -rf "$DIR"
[[ $fail -eq 0 ]] && echo "Shiny forwarding works for $U."
exit $fail
