counts <- matrix(c(2, 0, 0,
                   0, 5, 1), nrow = 2, byrow = TRUE,
                 dimnames = list(c("G1", "G2"), c("c1", "c2", "c3")))
cells <- data.frame(cell_id = c("c1", "c2", "c3"), lineage = c("a", "a", "b"),
                    total_counts = c(4000, 10000, 2000))

test_that("expression is normalised by each cell's library size", {
  v <- gene_values(counts, cells, "G1")
  expect_equal(v$expression, c(log1p(5), 0, 0))
  expect_equal(gene_values(counts, cells, "G2")$expression, c(0, log1p(5), log1p(5)))
})

test_that("the summary counts cells and expressing cells per lineage", {
  s <- lineage_summary(gene_values(counts, cells, "G1"))
  expect_equal(s$lineage, c("a", "b"))
  expect_equal(s$cells, c(2L, 1L))
  expect_equal(s$pct_expressing, c(50, 0))
})

test_that("cells in a different order are refused", {
  expect_error(gene_values(counts, cells[c(2, 1, 3), ], "G1"))
})

test_that("genes that share a symbol stay separate choices", {
  genes <- data.frame(gene_id = c("AT1", "AT2", "AT3"), symbol = c("H3.1", "H3.1", NA))
  ch <- gene_choices(genes)
  expect_equal(unname(ch), c("AT1", "AT2", "AT3"))
  expect_equal(names(ch), c("H3.1 (AT1)", "H3.1 (AT2)", "AT3"))
})

test_that("the displayed table keeps three decimals for small means", {
  shown <- display_summary(data.frame(lineage = "xylem", cells = 216L,
                                      pct_expressing = 0.5, mean_expression = 0.004))
  expect_equal(shown$pct_expressing, "0.5")
  expect_equal(shown$mean_expression, "0.004")
})
