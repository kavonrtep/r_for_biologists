# Check the module 7 starters against the reference solutions in tests/fixtures/agent-cases.
#   Rscript --vanilla scripts/check_agent_cases.R
# qpcr-drought: the agent's first two versions fail the shipped tests on the promises that the
# case study names, the corrected version passes, and the results match the numbers on the page.
# crispr-editing: the shipped draft gives the distorted numbers that the review notes record, and
# the reference solution passes the tests that the assignment asks for, with the stated results.
fixtures <- normalizePath("tests/fixtures/agent-cases")
starters <- normalizePath("starters")
rscript <- file.path(R.home("bin"), "Rscript")

in_copy <- function(starter, code) {
  dir <- file.path(tempfile("agent-case-"), starter)
  dir.create(dir, recursive = TRUE)
  file.copy(list.files(file.path(starters, starter), full.names = TRUE, all.files = TRUE, no.. = TRUE),
            dir, recursive = TRUE)
  old <- setwd(dir)
  on.exit(setwd(old))
  code()
}
run <- function(script) {
  out <- suppressWarnings(system2(rscript, c("--vanilla", script), stdout = TRUE, stderr = TRUE))
  list(status = attr(out, "status") %||% 0L, output = paste(out, collapse = "\n"))
}

in_copy("qpcr-drought", function() {
  dir.create("R")
  for (case in list(c("v1", "treated fold change is 8"),
                    c("v2", "technical wells averaged: one row per sample"))) {
    file.copy(file.path(fixtures, paste0("fold_change_", case[1], ".R")), "R/fold_change.R", overwrite = TRUE)
    res <- run("tests/test_fold_change.R")
    stopifnot(res$status != 0, grepl(case[2], res$output, fixed = TRUE))
  }
  file.copy(file.path(fixtures, "fold_change_final.R"), "R/fold_change.R", overwrite = TRUE)
  res <- run("tests/test_fold_change.R")
  stopifnot(res$status == 0, grepl("All fold-change tests passed", res$output))
  suppressPackageStartupMessages(library(dplyr))
  source("R/fold_change.R")
  fc <- fold_change(read.csv("data/raw/qpcr_wells.csv"), read.csv("data/raw/samples.csv"))
  s <- fc |> group_by(gene, condition) |>
    summarise(mean_fold = mean(fold), se = sd(fold) / sqrt(n()), n = n(), .groups = "drop")
  rd <- s[s$gene == "RD29A" & s$condition == "drought", ]
  rab <- s[s$gene == "RAB18" & s$condition == "drought", ]
  stopifnot(all(s$n == 3), round(rd$mean_fold, 1) == 41.1, round(rd$se, 2) == 5.95,
            round(rab$mean_fold, 1) == 13.9, round(rab$se, 1) == 2.0,
            min(fc$fold[fc$condition == "drought"]) > max(fc$fold[fc$condition == "control"]))
})
cat("qPCR case verified: the two flawed versions fail the tests, the fix gives RD29A 41.1 ± 5.95 (n = 3).\n")

in_copy("crispr-editing", function() {
  res <- run("review/draft_import.R")
  stopifnot(res$status == 0)
  draft <- read.csv("results/editing_summary.csv")
  stopifnot(round(draft$mean_efficiency[draft$guide == "g2"], 1) == 22.5,
            round(draft$mean_efficiency[draft$guide == "g3"], 1) == 88.1,
            draft$n[draft$guide == "g3"] == 6, draft$n[draft$guide == "g1"] == 4)
  dir.create("R", showWarnings = FALSE)
  dir.create("tests", showWarnings = FALSE)
  file.copy(file.path(fixtures, "crispr_editing.R"), "R/editing.R", overwrite = TRUE)
  # The starter ships a template at tests/test_editing.R; the reference test replaces it.
  file.copy(file.path(fixtures, "crispr_test_editing.R"), "tests/test_editing.R", overwrite = TRUE)
  res <- run("tests/test_editing.R")
  stopifnot(res$status == 0, grepl("All tests passed", res$output))
  suppressPackageStartupMessages(library(dplyr))
  source("R/editing.R")
  res <- guide_summary(sample_efficiency(read_counts()), read.csv("data/raw/samples.csv"))
  eff <- setNames(round(res$mean_efficiency), res$guide)
  above <- setNames(round(res$above_nt), res$guide)
  stopifnot(identical(unname(eff[c("NT", "g1", "g2", "g3")]), c(1, 60, 38, 78)),
            identical(unname(above[c("g1", "g2", "g3")]), c(59, 37, 77)), all(res$n == 3))
  # Module 9 starts from these results: its bundled table and its opening sentence must carry
  # the same numbers, to one decimal place, as this reference analysis.
  handed <- round(setNames(res$mean_efficiency, res$guide)[c("g1", "g2", "g3")], 1)
  tested <- read.csv(file.path(starters, "guide-design", "data", "raw", "guides_tested.csv"))
  stopifnot(identical(unname(handed), tested$editing_percent[match(c("g1", "g2", "g3"), tested$guide)]))
  page <- paste(readLines(file.path(dirname(starters), "website", "lessons", "09-sequence-analysis",
                                    "assignment.qmd")), collapse = "\n")
  stopifnot(all(vapply(sprintf("%.1f%%", handed), grepl, logical(1), x = page, fixed = TRUE)))
})
cat("CRISPR case verified: the draft gives g2 22.5% and g3 88.1%; the reference, after excluding the one impossible lane, gives 59.7%, 37.9% and 77.7%, as module 9 says.\n")
