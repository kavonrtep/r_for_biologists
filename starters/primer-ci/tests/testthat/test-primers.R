source(test_path("..", "..", "R", "primers.R"))

test_that("gc_content counts G and C", {
  expect_equal(gc_content("GGCC"), 1)
  expect_equal(gc_content("ATGC"), 0.5)
})

test_that("gc_content does not depend on letter case", {
  expect_equal(gc_content("atgc"), gc_content("ATGC"))
})

test_that("tm_basic follows the basic formula", {
  # 20 bases, 10 of them G or C: 64.9 + 41 * (10 - 16.4) / 20 = 51.78
  expect_equal(tm_basic("ACGTACGTACGTACGTACGT"), 51.78)
})

test_that("primer_report has one row per primer", {
  primers <- data.frame(name = c("a", "b"), sequence = c("ACGTACGTACGTACGT", "GGGGCCCCAAAATTTT"))
  report <- primer_report(primers)
  expect_equal(nrow(report), 2)
  expect_equal(report$length, c(16, 16))
})
