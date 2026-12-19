#' Read the records of a FASTA file
#'
#' @param path Path to a FASTA file.
#' @return A named character vector: one sequence per record, named by the
#'   record identifier (the header up to the first space).
#' @examples
#' fasta <- tempfile(fileext = ".fasta")
#' writeLines(c(">one", "ACGT", "ACGT"), fasta)
#' read_records(fasta)
#' @export
read_records <- function(path) {
  lines <- readLines(path, warn = FALSE)
  header <- startsWith(lines, ">")
  if (!any(header)) {
    stop("No FASTA header (a line starting with '>') found in ", path)
  }
  ids <- sub("\\s.*$", "", sub("^>\\s*", "", lines[header]))
  sequence <- tapply(lines[!header], cumsum(header)[!header], paste,
                     collapse = "")
  # tapply() returns a one-dimensional array; as.vector() makes it a plain
  # character vector, so that nchar() later gives a vector and not an array.
  stats::setNames(as.vector(sequence), ids)
}

#' Length of every record in a FASTA file
#'
#' Measures each record as the file presents it, so a gap of N counts as
#' sequence. Use [contig_lengths()] for the lengths of the contigs.
#'
#' @inheritParams read_records
#' @return A named integer vector of record lengths in bases.
#' @examples
#' fasta <- tempfile(fileext = ".fasta")
#' writeLines(c(">one", "ACGT", "ACGT"), fasta)
#' record_lengths(fasta)
#' @export
record_lengths <- function(path) {
  nchar(read_records(path))
}

#' Length of every contig in a FASTA file
#'
#' Splits each record at its gaps and reports the lengths of the pieces. A
#' gap is a run of at least `min_gap` N characters, written by a scaffolder
#' where it knows two contigs are neighbours but not what lies between them.
#' A shorter run is an ambiguous base inside a contig and is kept, so that
#' splitting an assembly without gaps does not change its total length.
#'
#' @inheritParams read_records
#' @param min_gap The shortest run of N that counts as a gap.
#' @return An unnamed integer vector of contig lengths in bases.
#' @examples
#' fasta <- tempfile(fileext = ".fasta")
#' writeLines(c(">s1", "ACGTACGTAC", strrep("N", 20), "ACGTA"), fasta)
#' contig_lengths(fasta)
#' @export
contig_lengths <- function(path, min_gap = 10) {
  pieces <- unlist(strsplit(read_records(path),
                            paste0("[Nn]{", min_gap, ",}")))
  unname(nchar(pieces[nchar(pieces) > 0]))
}

#' Gaps and ambiguous bases in an assembly
#'
#' @inheritParams contig_lengths
#' @return A one-row data frame with `gap_runs`, `gap_bases` and
#'   `ambiguous_bases`.
#' @examples
#' fasta <- tempfile(fileext = ".fasta")
#' writeLines(c(">s1", "ACGT", strrep("N", 20), "ACGT", ">s2", "ACNGT"), fasta)
#' gap_summary(fasta)
#' @export
gap_summary <- function(path, min_gap = 10) {
  records <- read_records(path)
  widths <- nchar(unlist(regmatches(records, gregexpr("[Nn]+", records))))
  data.frame(gap_runs = sum(widths >= min_gap),
             gap_bases = sum(widths[widths >= min_gap]),
             ambiguous_bases = sum(widths[widths < min_gap]))
}
