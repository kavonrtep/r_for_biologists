#!/usr/bin/env bash
# Test the student and instructor steps on the classroom server from the command line.
#
# Usage (as root on the server, from the checkout):
#   ./classroom/tests/student-journey.sh STUDENT OTHER_STUDENT STAFF
# Example:
#   ./classroom/tests/student-journey.sh rtest02 rtest03 petr
#
# STUDENT and OTHER_STUDENT are test accounts whose assignment repositories for modules
# 1-8 exist (create-assignment-repos.sh); STAFF is an instructor account.
# As STUDENT, in an interactive shell like a Positron terminal, it:
#   - checks the course R, Quarto, OpenCode and the bioc environment;
#   - clones the eight assignment repositories and runs each setup check;
#   - renders a Quarto report; commits and pushes a change to 01-growth.
# As the instructor it records and exports the hand-in, pushes feedback, and checks that
# the student receives it. Then it checks privacy: a student cannot read another student's
# home or repositories, or the key bundles; staff can read repositories but not homes.
# It changes only the test accounts' homes and repositories. Prints PASS/FAIL per check.
set -uo pipefail

[[ $# -eq 3 ]] || { echo "usage: $0 STUDENT OTHER_STUDENT STAFF" >&2; exit 2; }
[[ $EUID -eq 0 ]] || { echo "run as root" >&2; exit 2; }
A=$1; B=$2; STAFF=$3
GIT=/srv/r-course/git
REPO=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
REPOS="01-growth 02-genotyping 03-cpg-islands 04-cold-expression 05-nanopore-run 06-plastid-ddpcr 07-crispr-editing 08-root-cells"
fails=0
pass() { echo "PASS  $*"; }
fail() { echo "FAIL  $*"; fails=$((fails + 1)); }
check() { local what=$1; shift; if "$@" >/tmp/journey.out 2>&1; then pass "$what"; else fail "$what"; sed 's/^/      /' /tmp/journey.out | tail -5; fi; }
refuse() { local what=$1; shift; if "$@" >/tmp/journey.out 2>&1; then fail "$what (was allowed)"; else pass "$what"; fi; }
# Run a command as a user in an interactive bash, as in a Positron terminal.
as() {
  local u=$1; shift
  runuser -u "$u" -- env -i HOME="$(getent passwd "$u" | cut -d: -f6)" USER="$u" LOGNAME="$u" \
    PATH=/usr/local/bin:/usr/bin:/bin TERM=dumb LANG=C.UTF-8 \
    bash -ic "cd; $*" 2> >(grep -v -e 'no job control' -e 'cannot set terminal' >&2)
}

echo "== Software as $A"
check "r-course is active in a terminal" as "$A" '[ "$CONDA_DEFAULT_ENV" = r-course ] && Rscript -e "library(ggplot2); library(testthat); library(Matrix)"'
check "r-course-bioc loads the single-cell packages" as "$A" 'conda activate r-course-bioc && Rscript -e "suppressMessages({library(SingleCellExperiment); library(scran); library(Biostrings)}); reverseComplement(DNAString(\"ATGC\"))"'
check "Quarto works" as "$A" 'quarto --version'
check "OpenCode is installed" as "$A" 'opencode --version'
check "Positron settings list both R installations" as "$A" 'grep -q r-course-bioc ~/.positron-server/data/Machine/settings.json'

echo "== Assignment repositories as $A"
for r in $REPOS; do
  check "clone $r and run its setup check" as "$A" "rm -rf ~/$r && git clone -q $GIT/$A/$r.git ~/$r && cd ~/$r && if [ -f scripts/check_setup.R ]; then Rscript scripts/check_setup.R; fi"
done
check "render a Quarto report in 01-growth" as "$A" "cd ~/01-growth && cp $REPO/docs/pilot-report.qmd report-test.qmd && quarto render report-test.qmd --quiet && test -s report-test.html && rm -rf report-test*"
check "commit and push to 01-growth" as "$A" 'cd ~/01-growth && echo "Test hand-in $(date +%s)" > interpretation.md && git add interpretation.md && git -c user.name="Test Student" -c user.email=test@invalid commit -qm "Hand in a test interpretation" && git push -q'

echo "== Instructor steps as $STAFF"
tmp=$(mktemp -d); chmod 755 "$tmp"; printf '%s\n%s\n' "$A" "$B" > "$tmp/students.txt"
check "record the hand-in at the cutoff" as "$STAFF" "$REPO/classroom/collect-assignment.sh 01-growth $tmp/students.txt --record /tmp/journey-record-$$.tsv"
check "the record has the student's push" grep -q "$(as "$A" 'git -C ~/01-growth rev-parse HEAD' 2>/dev/null)" "/tmp/journey-record-$$.tsv"
check "export the recorded commit for marking" as "$STAFF" "$REPO/classroom/collect-assignment.sh 01-growth $tmp/students.txt --accepted /tmp/journey-record-$$.tsv --export /tmp/journey-export-$$ && test -s /tmp/journey-export-$$/$A/interpretation.md"
check "push feedback to the student's repository" as "$STAFF" "rm -rf /tmp/journey-fb-$$ && git clone -q $GIT/$A/01-growth.git /tmp/journey-fb-$$ && cd /tmp/journey-fb-$$ && echo Good start, \$(date +%s). > FEEDBACK.md && git add FEEDBACK.md && git -c user.name=Instructor -c user.email=staff@invalid commit -qm 'Feedback' && git push -q"
check "the student pulls the feedback" as "$A" 'cd ~/01-growth && git pull -q && test -s FEEDBACK.md'
rm -rf "$tmp" /tmp/journey-record-$$.tsv /tmp/journey-export-$$ /tmp/journey-fb-$$

echo "== Privacy"
refuse "$A cannot list $B's home" as "$A" "ls /home/$B"
refuse "$A cannot list $B's repositories" as "$A" "ls $GIT/$B"
refuse "$A cannot clone $B's repository" as "$A" "git clone -q $GIT/$B/01-growth.git /tmp/steal-$$"
refuse "$A cannot read the key bundles" as "$A" "ls /root/r-course-keys"
refuse "$A cannot list the instructor's home" as "$A" "ls /home/$STAFF"
refuse "$A cannot use sudo" as "$A" "sudo -n true"
refuse "$A cannot push to $B's repository" as "$A" "git -C ~/01-growth push -q $GIT/$B/01-growth.git HEAD:main"
refuse "$STAFF cannot list $A's home without sudo" as "$STAFF" "ls /home/$A"
check "$STAFF can read $A's repository" as "$STAFF" "git ls-remote $GIT/$A/08-root-cells.git"
rm -rf "/tmp/steal-$$" /tmp/journey.out

echo
if [[ $fails -eq 0 ]]; then echo "All checks passed."; else echo "$fails check(s) failed."; fi
exit $(( fails > 0 ))
