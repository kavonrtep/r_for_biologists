test_that("a record is split into contigs at its gaps", {
  fasta <- tempfile(fileext = ".fasta")
  writeLines(c(">s1", "ACGTACGTAC", strrep("N", 20), "ACGTA",
               ">s2", "ACGTNACGTA"), fasta)
  # By hand: s1 is a scaffold of two contigs, 10 and 5 bases, separated by a
  # gap of 20 N. s2 is one contig of 10 bases whose fifth base is ambiguous.
  expect_equal(contig_lengths(fasta), c(10, 5, 10))
  expect_equal(record_lengths(fasta), c(s1 = 35L, s2 = 10L))
})

test_that("the gap threshold sits exactly at min_gap", {
  fasta <- tempfile(fileext = ".fasta")
  writeLines(c(">below", "ACGTA", strrep("N", 9), "ACGTA",
               ">at", "ACGTA", strrep("N", 10), "ACGTA"), fasta)
  # By hand, with the default min_gap = 10: a run of 9 N is one short of a gap,
  # so "below" stays one contig of 5 + 9 + 5 = 19 bases; a run of exactly 10 is
  # a gap, so "at" is two contigs of 5. Lowering the threshold to 5 makes the
  # run of 9 a gap as well.
  expect_equal(contig_lengths(fasta), c(19, 5, 5))
  expect_equal(contig_lengths(fasta, min_gap = 5), c(5, 5, 5, 5))
  expect_equal(gap_summary(fasta)$gap_runs, 1L)
  expect_equal(gap_summary(fasta)$ambiguous_bases, 9L)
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
