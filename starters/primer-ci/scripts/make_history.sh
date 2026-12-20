#!/usr/bin/env bash
# Turn this folder into a Git repository with the history of a small lab project:
# Kim's first version on main, and two branches that colleagues pushed but nobody
# has reviewed or merged yet:
#   salt-correction  Ana adds a salt-adjusted melting temperature
#   gc-clamp         Ben adds the number of G and C bases at the 3' end
#
# Run it once, from this folder, before task 1:
#   bash scripts/make_history.sh
# Your own Git settings are used for everything you do afterwards.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
[[ -f R/primers.R && -f data/primers.csv ]] || { echo "Run this in the primer-ci folder." >&2; exit 1; }
[[ ! -e .git ]] || { echo "This folder is already a Git repository; make_history.sh runs only once." >&2; exit 1; }

as() {  # as NAME EMAIL DATE MESSAGE: commit everything that is staged
  GIT_AUTHOR_NAME="$1" GIT_AUTHOR_EMAIL="$2" GIT_COMMITTER_NAME="$1" GIT_COMMITTER_EMAIL="$2" \
    GIT_AUTHOR_DATE="$3" GIT_COMMITTER_DATE="$3" git -c commit.gpgsign=false commit -q -m "$4"
}

git init -q -b main
git add .
as "Kim Lee" kim@root-lab.example "2026-11-16T09:00:00+0100" "Add the primer table and functions for primer properties"

# Ana's branch: a salt-adjusted melting temperature.
git switch -q -c salt-correction
cat > R/primers.R <<'EOF'
# Properties of the lab's qPCR primers.
#
# Each function takes one primer sequence (a character string of A, C, G and T);
# primer_report() applies them to a table of primers.

# Fraction of G and C bases in a sequence.
gc_content <- function(seq) {
  bases <- strsplit(seq, "")[[1]]
  mean(bases %in% c("G", "C"))
}

# Melting temperature in degrees C by the basic formula for primers of 14 or
# more bases: Tm = 64.9 + 41 * (nGC - 16.4) / N.
tm_basic <- function(seq) {
  n <- nchar(seq)
  n_gc <- gc_content(seq) * n
  64.9 + 41 * (n_gc - 16.4) / n
}

# Salt-adjusted melting temperature in degrees C:
# Tm = 81.5 + 16.6 * log10([Na+]) + 0.41 * (%GC) - 675 / N, with [Na+] in mol/L.
# na_mM is the sodium concentration of the PCR buffer in mmol/L.
tm_salt <- function(seq, na_mM = 50) {
  n <- nchar(seq)
  81.5 + 16.6 * log10(na_mM) + 0.41 * 100 * gc_content(seq) - 675 / n
}

# One row per primer with its length, GC content and melting temperature.
primer_report <- function(primers) {
  data.frame(
    name = primers$name,
    length = nchar(primers$sequence),
    gc = round(vapply(primers$sequence, gc_content, numeric(1)), 3),
    tm = round(vapply(primers$sequence, tm_basic, numeric(1)), 1),
    tm_salt = round(vapply(primers$sequence, tm_salt, numeric(1)), 1),
    row.names = NULL
  )
}
EOF
cat >> tests/testthat/test-primers.R <<'EOF'

test_that("tm_salt gives a temperature", {
  expect_true(is.numeric(tm_salt("ACGTACGTACGTACGTACGT")))
})
EOF
git add -A
as "Ana Ruiz" ana@root-lab.example "2026-11-17T14:20:00+0100" "Add the salt-adjusted melting temperature"

# Ben's branch, also from Kim's first version: the GC clamp.
git switch -q main
git switch -q -c gc-clamp
cat > R/primers.R <<'EOF'
# Properties of the lab's qPCR primers.
#
# Each function takes one primer sequence (a character string of A, C, G and T);
# primer_report() applies them to a table of primers.

# Fraction of G and C bases in a sequence.
gc_content <- function(seq) {
  bases <- strsplit(seq, "")[[1]]
  mean(bases %in% c("G", "C"))
}

# Number of G and C bases among the last five bases at the 3' end.
gc_clamp <- function(seq) {
  last5 <- substring(toupper(seq), nchar(seq) - 4)
  sum(strsplit(last5, "")[[1]] %in% c("G", "C"))
}

# Melting temperature in degrees C by the basic formula for primers of 14 or
# more bases: Tm = 64.9 + 41 * (nGC - 16.4) / N.
tm_basic <- function(seq) {
  n <- nchar(seq)
  n_gc <- gc_content(seq) * n
  64.9 + 41 * (n_gc - 16.4) / n
}

# One row per primer with its length, GC content and melting temperature.
primer_report <- function(primers) {
  data.frame(
    name = primers$name,
    length = nchar(primers$sequence),
    gc = round(vapply(primers$sequence, gc_content, numeric(1)), 3),
    tm = round(vapply(primers$sequence, tm_basic, numeric(1)), 1),
    clamp = vapply(primers$sequence, gc_clamp, integer(1)),
    row.names = NULL
  )
}
EOF
cat >> tests/testthat/test-primers.R <<'EOF'

test_that("gc_clamp counts G and C in the last five bases", {
  expect_equal(gc_clamp("AAAAAAAAAAGGCCA"), 4L)
  expect_equal(gc_clamp("GGGGGGGGGGAAAAT"), 0L)
})
EOF
git add -A
as "Ben Okafor" ben@root-lab.example "2026-11-18T10:05:00+0100" "Add the GC clamp to the primer report"

git switch -q main
echo "Made a repository with three branches:"
git log --oneline --graph --all
