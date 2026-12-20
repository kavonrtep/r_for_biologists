# Reference solution of the E4 assignment (primer-ci starter), run from a copy of
# the starter folder. GitHub is replaced by local merges (what the green button
# does: git merge --no-ff); everything else is what the tasks ask for. Leaves the
# key results in the environment.
Sys.setenv(GIT_CONFIG_GLOBAL = "/dev/null", GIT_CONFIG_NOSYSTEM = "1",
           GIT_AUTHOR_NAME = "Student", GIT_AUTHOR_EMAIL = "student@example.org",
           GIT_COMMITTER_NAME = "Student", GIT_COMMITTER_EMAIL = "student@example.org")
git <- function(...) {
  out <- suppressWarnings(system2("git", shQuote(c(...)), stdout = TRUE, stderr = TRUE))
  status <- attr(out, "status")
  if (!is.null(status) && status != 0) {
    stop("git ", paste(c(...), collapse = " "), " failed:\n", paste(out, collapse = "\n"))
  }
  out
}
git_may_fail <- function(...) suppressWarnings(system2("git", shQuote(c(...)), stdout = TRUE, stderr = TRUE))
test_results <- function() {
  res <- as.data.frame(testthat::test_dir("tests/testthat", reporter = "silent",
                                          stop_on_failure = FALSE, stop_on_warning = FALSE))
  res[, c("test", "failed", "error")]
}
report <- function() {
  env <- new.env()
  sys.source("R/primers.R", envir = env)
  env$primer_report(read.csv("data/primers.csv"))
}
edit <- function(file, from, to) {
  x <- readLines(file)
  i <- which(x == from)
  stopifnot(length(i) == 1)
  writeLines(append(x[-i], to, after = i - 1), file)
}

# Task 1: the history.
setup <- system2("bash", "scripts/make_history.sh", stdout = TRUE, stderr = TRUE)
branches <- sort(sub("^[* ]+", "", git("branch")))

# Task 2: the tests on main fail, because gc_content() ignores lowercase bases.
tests_main <- test_results()
failed_on_main <- tests_main$test[tests_main$failed > 0 | tests_main$error]
report_before <- report()

# Task 3: fix the letter case on a branch and merge it.
git("switch", "-q", "-c", "fix-letter-case")
edit("R/primers.R", '  bases <- strsplit(seq, "")[[1]]', '  bases <- strsplit(toupper(seq), "")[[1]]')
git("commit", "-q", "-am", "Count lowercase bases in gc_content (fixes #1)")
tests_fixed <- test_results()
git("switch", "-q", "main")
git("merge", "-q", "--no-ff", "fix-letter-case", "-m", "Merge pull request #2 from fix-letter-case")
report_fixed <- report()
tm_changed <- merge(report_before[, c("name", "tm")], report_fixed[, c("name", "tm")],
                    by = "name", suffixes = c("_before", "_after"))
tm_changed <- tm_changed[tm_changed$tm_before != tm_changed$tm_after, ]

# Task 4: review Ana's branch. Its tm_salt() treats mmol/L as mol/L.
git("switch", "-q", "salt-correction")
salt_env <- new.env()
sys.source("R/primers.R", envir = salt_env)
tm_salt_buggy <- round(salt_env$tm_salt("CAGACGGAGTCACTGGATGA"), 1)
edit("R/primers.R", "  81.5 + 16.6 * log10(na_mM) + 0.41 * 100 * gc_content(seq) - 675 / n",
     "  81.5 + 16.6 * log10(na_mM / 1000) + 0.41 * 100 * gc_content(seq) - 675 / n")
edit("tests/testthat/test-primers.R", 'test_that("tm_salt gives a temperature", {',
     'test_that("tm_salt follows the salt-adjusted formula", {')
edit("tests/testthat/test-primers.R", '  expect_true(is.numeric(tm_salt("ACGTACGTACGTACGTACGT")))',
     c("  # 20 bases, 50 % GC, 50 mM Na+: 81.5 + 16.6 * log10(0.05) + 0.41 * 50 - 675 / 20",
       '  expect_equal(tm_salt("ACGTACGTACGTACGTACGT"), 46.653, tolerance = 1e-4)'))
git("commit", "-q", "-am", "Use mol/L in tm_salt; test it against a hand calculation")
git("switch", "-q", "main")
git("merge", "-q", "--no-ff", "salt-correction", "-m", "Merge pull request #3 from salt-correction")

# Task 5: Ben's branch conflicts with main in the report and in the tests.
git("switch", "-q", "gc-clamp")
merge_out <- git_may_fail("merge", "main")
conflicted <- sort(git("diff", "--name-only", "--diff-filter=U"))
code <- readLines("R/primers.R")
code <- code[!grepl("^(<<<<<<< |=======$|>>>>>>> )", code)]   # keep both report lines
writeLines(code, "R/primers.R")
tests <- readLines("tests/testthat/test-primers.R")
accept_both <- tests[!grepl("^(<<<<<<< |=======$|>>>>>>> )", tests)]
accept_both_parses <- !inherits(try(parse(text = accept_both), silent = TRUE), "try-error")
main_tests <- git("show", "main:tests/testthat/test-primers.R")
clamp_test <- c("", 'test_that("gc_clamp counts G and C in the last five bases", {',
                '  expect_equal(gc_clamp("AAAAAAAAAAGGCCA"), 4L)',
                '  expect_equal(gc_clamp("GGGGGGGGGGAAAAT"), 0L)', "})")
writeLines(c(main_tests, clamp_test), "tests/testthat/test-primers.R")
git("add", "R/primers.R", "tests/testthat/test-primers.R")
git("commit", "-q", "--no-edit")
tests_merged <- test_results()
git("switch", "-q", "main")
git("merge", "-q", "--no-ff", "gc-clamp", "-m", "Merge pull request #4 from gc-clamp")

# Task 6: the final report on main.
final <- report()
tests_final <- test_results()
graph <- git("log", "--oneline", "--graph", "--all")
