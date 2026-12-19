test_that("record lengths are read over wrapped lines", {
  fasta <- tempfile(fileext = ".fasta")
  writeLines(c(">one length 8", "ACGT", "ACGT", ">two", "ACG"), fasta)
  expect_equal(fasta_lengths(fasta), c(one = 8L, two = 3L))
})

test_that("a file with no header is refused", {
  plain <- tempfile(fileext = ".txt")
  writeLines(c("ACGT", "ACGT"), plain)
  expect_error(fasta_lengths(plain), "No FASTA header")
})
