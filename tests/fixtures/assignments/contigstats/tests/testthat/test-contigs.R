test_that("a record is split into contigs at its gaps", {
  fasta <- tempfile(fileext = ".fasta")
  writeLines(c(">s1", "ACGTACGTAC", strrep("N", 20), "ACGTA",
               ">s2", "ACGTNACGTA"), fasta)
  # By hand: s1 is a scaffold of two contigs, 10 and 5 bases, separated by a
  # gap of 20 N. s2 is one contig of 10 bases whose fifth base is ambiguous.
  expect_equal(contig_lengths(fasta), c(10, 5, 10))
  expect_equal(record_lengths(fasta), c(s1 = 35L, s2 = 10L))
})

test_that("splitting an assembly without gaps keeps every base", {
  fasta <- tempfile(fileext = ".fasta")
  writeLines(c(">a", "ACGTNACGT", ">b", "ACGTACG"), fasta)
  expect_equal(sum(contig_lengths(fasta)), sum(record_lengths(fasta)))
})

test_that("gaps and ambiguous bases are counted apart", {
  fasta <- tempfile(fileext = ".fasta")
  writeLines(c(">s1", "ACGT", strrep("N", 20), "ACGT", ">s2", "ACNGT"), fasta)
  result <- gap_summary(fasta)
  expect_equal(result$gap_runs, 1L)
  expect_equal(result$gap_bases, 20L)
  expect_equal(result$ambiguous_bases, 1L)
})

test_that("a file with no header is refused", {
  plain <- tempfile(fileext = ".txt")
  writeLines(c("ACGT", "ACGT"), plain)
  expect_error(contig_lengths(plain), "No FASTA header")
})
