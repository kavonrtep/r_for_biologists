# Sourced by every bash chunk on the E4 pages (through BASH_ENV, set in each page's
# setup chunk). Git runs without the settings of whoever renders the site, with a
# fixed date, so the commit hashes on the pages do not change from one build to
# the next.
#
# Addresses of the form git@github.com:... point to bare repositories in
# _demo/github/, which stand in for GitHub. They are reached through the fixed
# path /tmp/r4b-e4-github, so that merge messages that name the remote, and
# therefore the hashes, are the same on every machine; the git function below
# shows that path as github.com in the output.
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
GH=/tmp/r4b-e4-github
[[ -d $here/_demo/github ]] && ln -sfn "$here/_demo/github" "$GH"
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_DATE="2026-11-02T10:00:00+0100" GIT_COMMITTER_DATE="2026-11-02T10:00:00+0100"
export GIT_CONFIG_COUNT=5 \
  GIT_CONFIG_KEY_0=init.defaultBranch GIT_CONFIG_VALUE_0=main \
  GIT_CONFIG_KEY_1=pull.rebase GIT_CONFIG_VALUE_1=false \
  GIT_CONFIG_KEY_2=advice.detachedHead GIT_CONFIG_VALUE_2=false \
  GIT_CONFIG_KEY_3=core.pager GIT_CONFIG_VALUE_3=cat \
  GIT_CONFIG_KEY_4="url.$GH/.insteadOf" GIT_CONFIG_VALUE_4="git@github.com:"

git() {
  command git "$@" 2>&1 | sed -E -e "s#\t($GH|$here/_(demo|lab)/[^ \t]*github)/#\tgit@github.com:#" \
                               -e "s#($GH|$here/_(demo|lab)/[^ \t]*github)/#github.com:#g"
  return "${PIPESTATUS[0]}"
}
