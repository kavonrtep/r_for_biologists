#!/usr/bin/env bash
# Build the repository of the E4 case study: the root lab's DREB2A qPCR analysis,
# with the history of two pull requests, as it was on 9 November 2026.
#
# Usage, in an empty folder, with qpcr_wells.csv next to this script:
#   bash make_lab_repo.sh
#
# It creates github/root-lab/dreb2a-qpcr.git (a bare repository that stands in for the lab's GitHub
# repository git@github.com:root-lab/dreb2a-qpcr.git) and kim/, the PI's clone.
# Every commit has a fixed author and date, so the commit hashes are the same as
# on the case-study page. Your own Git settings are not used while it runs.
set -euo pipefail
unset -f git 2>/dev/null || true   # use Git itself, even if a shell function wraps it
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
data="$here/data/qpcr_wells.csv"
[[ -f $data ]] || data="$here/qpcr_wells.csv"
[[ -f $data ]] || { echo "qpcr_wells.csv not found next to this script" >&2; exit 1; }
[[ ! -e github && ! -e kim && ! -e ana && ! -e ben ]] || { echo "run it in an empty folder" >&2; exit 1; }

export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_CONFIG_COUNT=3 \
  GIT_CONFIG_KEY_0=init.defaultBranch GIT_CONFIG_VALUE_0=main \
  GIT_CONFIG_KEY_1=pull.rebase GIT_CONFIG_VALUE_1=false \
  GIT_CONFIG_KEY_2=url.$PWD/github/.insteadOf GIT_CONFIG_VALUE_2=git@github.com:
URL=git@github.com:root-lab/dreb2a-qpcr.git

when() { export GIT_AUTHOR_DATE="$1" GIT_COMMITTER_DATE="$1"; }
clone() {   # clone NAME "Full Name"
  git clone -q "$URL" "$1" 2>/dev/null
  git -C "$1" config user.name "$2"
  git -C "$1" config user.email "$1@root-lab.example"
  git -C "$1" config "url.$PWD/github/.insteadOf" git@github.com:
}
merge_pr() {  # merge_pr NUMBER BRANCH TITLE: what the green button on GitHub does
  git -C kim fetch -q
  git -C kim switch -q main
  git -C kim pull -q
  git -C kim merge -q --no-ff "origin/$2" -m "Merge pull request #$1 from root-lab/$2" -m "$3"
  git -C kim push -q origin main
}

mkdir -p github/root-lab
git init -q --bare github/root-lab/dreb2a-qpcr.git

# Kim starts the project.
when "2026-11-02T09:00:00+0100"
clone kim "Kim Lee"
cd kim
mkdir -p R data tests/testthat
cp "$data" data/qpcr_wells.csv
cat > R/relative_expression.R <<'EOF'
# Relative expression of a target gene by the 2^-ddCt method.
#
# wells: one row per qPCR well, with columns sample, condition, gene and ct.
# reference: the reference genes; their mean Ct normalises the target.
#
# Returns the mean fold change per condition, relative to the control.
relative_expression <- function(wells, target, reference = "ACT2", control = "control") {
  means <- aggregate(ct ~ sample + condition + gene, data = wells, FUN = mean)
  ref <- aggregate(ct ~ sample, data = means[means$gene %in% reference, ], FUN = mean)
  tgt <- means[means$gene == target, ]
  d <- merge(tgt, ref, by = "sample", suffixes = c("", "_ref"))
  d$dct <- d$ct - d$ct_ref
  d$ddct <- d$dct - mean(d$dct[d$condition == control])
  out <- aggregate(ddct ~ condition, data = d, FUN = mean)
  out$fold <- 2^-out$ddct
  out[, c("condition", "fold")]
}
EOF
cat > analysis.R <<'EOF'
# DREB2A induction by drought, relative to the control plants.
source("R/relative_expression.R")
wells <- read.csv("data/qpcr_wells.csv")
print(relative_expression(wells, "DREB2A"), digits = 3)
EOF
cat > tests/testthat/helper-source.R <<'EOF'
source(test_path("..", "..", "R", "relative_expression.R"))
EOF
cat > tests/testthat/test-relative-expression.R <<'EOF'
test_that("relative_expression gives one fold change per condition", {
  wells <- read.csv(test_path("..", "..", "data", "qpcr_wells.csv"))
  res <- relative_expression(wells, "DREB2A")
  expect_named(res, c("condition", "fold"))
  expect_equal(nrow(res), 2)
  expect_equal(res$fold[res$condition == "control"], 1)
})
EOF
cat > README.md <<'EOF'
# DREB2A induction by drought

qPCR of DREB2A in Arabidopsis seedlings, three control and three drought
plants, three technical wells each. Run `Rscript analysis.R`; run the tests
with `Rscript -e 'testthat::test_dir("tests/testthat")'`.
EOF
git add .
git commit -q -m "Start the DREB2A qPCR analysis"
git push -q -u origin main

when "2026-11-02T11:30:00+0100"
mkdir -p .github/workflows
cat > .github/workflows/tests.yml <<'EOF'
name: tests
on:
  push:
    branches: [main]
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: r-lib/actions/setup-r@v2
      - name: Install testthat
        run: Rscript -e 'install.packages("testthat")'
      - name: Run the tests
        run: Rscript -e 'testthat::test_dir("tests/testthat", stop_on_failure = TRUE)'
EOF
git add .github
git commit -q -m "Run the tests on GitHub Actions"
git push -q
cd ..

# Ana and Ben clone the repository and each start a branch.
clone ana "Ana Ruiz"
clone ben "Ben Okafor"

when "2026-11-04T14:10:00+0100"
cd ana
git switch -q -c reference-genes
sed -i 's/^# reference: the reference genes; their mean Ct normalises the target.$/&\n#   ACT2 responds to drought (its Ct falls by about one cycle), so it is not\n#   a reference here; UBQ10 and PP2A are stable in both conditions./' R/relative_expression.R
sed -i 's/reference = "ACT2"/reference = c("UBQ10", "PP2A")/' R/relative_expression.R
git commit -q -am "Normalise to UBQ10 and PP2A: ACT2 responds to drought"
git push -q -u origin reference-genes
cd ..

when "2026-11-05T10:20:00+0100"
cd ben
git switch -q -c outlier-wells
sed -i 's/control = "control") {$/control = "control",\n                                max_spread = 0.5) {\n  # Drop wells more than max_spread cycles from the median of their triplicate.\n  median_ct <- ave(wells$ct, wells$sample, wells$gene, FUN = median)\n  wells <- wells[abs(wells$ct - median_ct) <= max_spread, ]/' R/relative_expression.R
git commit -q -am "Drop outlier wells before averaging"
git push -q -u origin outlier-wells
cd ..

# Kim reviews and merges Ana's pull request (#2).
when "2026-11-06T16:45:00+0100"
merge_pr 2 reference-genes "Normalise to UBQ10 and PP2A"

# Ben brings main into his branch. The signature line conflicts; he keeps his
# side of the conflict ("Accept Current Change"), which drops Ana's default.
when "2026-11-09T09:15:00+0100"
cd ben
git fetch -q
git merge -q -X ours origin/main -m "Merge branch 'main' into outlier-wells" >/dev/null
git push -q
cd ..

# Kim merges Ben's pull request (#3). The tests on main pass.
when "2026-11-09T11:00:00+0100"
merge_pr 3 outlier-wells "Drop outlier wells before averaging"
rm -rf ana ben
echo "Built github/root-lab/dreb2a-qpcr.git and the clone kim/."
