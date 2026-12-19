test_that("the worked example is reproduced", {
  # 6, 5, 3, 2 span 16 bases. Half is 8. 6 is not enough; 6 + 5 = 11 is.
  result <- assembly_summary(c(6, 5, 3, 2))
  expect_equal(result$contigs, 4L)
  expect_equal(result$total_bp, 16)
  expect_equal(result$largest_bp, 6)
  expect_equal(result$n50_bp, 5)
  expect_equal(result$l50, 2L)
})

test_that("a running total landing exactly on half counts as reaching it", {
  # 10, 8, 2 span 20. Half is 10, and the longest contig is exactly 10.
  expect_equal(assembly_summary(c(2, 8, 10))$n50_bp, 10)
  expect_equal(assembly_summary(c(2, 8, 10))$l50, 1L)
})

test_that("ties do not disturb N50", {
  expect_equal(assembly_summary(c(4, 4, 4))$n50_bp, 4)
  expect_equal(assembly_summary(c(4, 4, 4))$l50, 2L)
})

test_that("a single contig is its own N50", {
  expect_equal(assembly_summary(5000)$n50_bp, 5000)
  expect_equal(assembly_summary(5000)$l50, 1L)
})

test_that("NG50 uses half the genome, not half the assembly", {
  # 6, 5, 3, 2 against a 40 base genome: half is 20, and the running total
  # only reaches 16, so there is no NG50.
  expect_true(is.na(assembly_summary(c(6, 5, 3, 2), genome_size = 40)$ng50_bp))
  # Against a 20 base genome: half is 10, reached at the second contig.
  expect_equal(assembly_summary(c(6, 5, 3, 2), genome_size = 20)$ng50_bp, 5)
})

test_that("impossible lengths are refused", {
  expect_error(assembly_summary(numeric(0)), "non-empty")
  expect_error(assembly_summary(c(5, -1)), "positive")
  expect_error(assembly_summary(c(5, 2.5)), "whole")
})
