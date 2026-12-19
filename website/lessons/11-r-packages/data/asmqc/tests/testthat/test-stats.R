test_that("the worked example from the lab notebook is reproduced", {
  # Four contigs of 6, 5, 3 and 2 bases span 16 bases. Half is 8. Taking the
  # longest first: 6 is not enough, 6 + 5 = 11 is. So N50 is 5 and L50 is 2.
  result <- assembly_summary(c(6, 5, 3, 2))
  expect_equal(result$records, 4L)
  expect_equal(result$total_bp, 16)
  expect_equal(result$n50_bp, 5)
  expect_equal(result$l50, 2L)
})

test_that("a running total that lands exactly on half counts as reaching it", {
  # 10, 8, 2 span 20 bases. Half is 10, and the longest contig is exactly 10.
  result <- assembly_summary(c(2, 8, 10))
  expect_equal(result$n50_bp, 10)
  expect_equal(result$l50, 1L)
})

test_that("the largest contig is reported", {
  expect_equal(assembly_summary(c(3, 11, 6, 8))$largest_bp, 11)
})

test_that("impossible lengths are refused", {
  expect_error(assembly_summary(numeric(0)), "non-empty")
  expect_error(assembly_summary(c(5, -1)), "positive")
  expect_error(assembly_summary(c(5, 2.5)), "whole")
})
