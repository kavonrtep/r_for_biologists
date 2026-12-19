#' Read the length of every record in a FASTA file
#'
#' Reads a FASTA file and returns how long each record is. The file is read
#' with [base::readLines()] rather than with Biostrings, to keep the package
#' free of dependencies.
#'
#' @param path Path to a FASTA file.
#' @return A named integer vector with one element per record: the length of
#'   the record in bases, named by its identifier (the header up to the first
#'   space).
#' @examples
#' fasta <- tempfile(fileext = ".fasta")
#' writeLines(c(">one some notes", "ACGTACGT", ">two", "ACGT"), fasta)
#' fasta_lengths(fasta)
#' @export
fasta_lengths <- function(path) {
  lines <- readLines(path, warn = FALSE)
  header <- startsWith(lines, ">")
  if (!any(header)) {
    stop("No FASTA header (a line starting with '>') found in ", path)
  }
  ids <- sub("\\s.*$", "", sub("^>\\s*", "", lines[header]))
  width <- nchar(lines)
  width[header] <- 0L
  per_record <- tapply(width, cumsum(header), sum)
  stats::setNames(as.integer(per_record), ids)
}
