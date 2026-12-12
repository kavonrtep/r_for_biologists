test_that("hand-calculated metrics include the exact half boundary", {
  expect_equal(assembly_stats(c(2, 8, 10)),
               data.frame(contigs = 3L, total_bp = 20, n50_bp = 10, l50 = 1L))
  expect_equal(n50(c(4, 4, 4)), 4)
  expect_equal(l50(c(4, 4, 4)), 2L)
  expect_equal(l50(9), 1L)
  expect_equal(assembly_stats(rep(2000000000L, 2))$total_bp, 4e9)
})

test_that("invalid lengths are rejected", {
  for (x in list(numeric(), NA_real_, Inf, -1, 0, 0.5, "12", matrix(1))) {
    expect_error(assembly_stats(x), "positive whole")
  }
  expect_error(assembly_stats(2^53), "exact integer range")
})
