#' Summarise a set of contig lengths
#'
#' N50 is a length: sort the lengths from longest to shortest, add them up
#' until the running total reaches half of the whole, and report the length
#' of the record that got you there. L50 is how many records that took.
#'
#' @param lengths A non-empty numeric vector of finite, positive, whole
#'   lengths in bases.
#' @return A one-row data frame with `records`, `total_bp`, `largest_bp`,
#'   `n50_bp` and `l50`.
#' @examples
#' assembly_summary(c(6, 5, 3, 2))
#' @export
assembly_summary <- function(lengths) {
  if (!is.numeric(lengths) || length(lengths) == 0L ||
      any(!is.finite(lengths)) ||
      any(lengths <= 0 | lengths != floor(lengths))) {
    stop("Supply a non-empty vector of positive whole lengths in bases.")
  }
  ordered <- sort(as.double(lengths), decreasing = TRUE)
  total <- sum(ordered)
  crossing <- which(cumsum(ordered) >= total / 2)[1L]
  data.frame(records = length(ordered),
             total_bp = total,
             largest_bp = ordered[1L],
             n50_bp = ordered[crossing],
             l50 = crossing)
}

#' Compare several assemblies of the same genome
#'
#' @param paths A character vector of paths to FASTA files.
#' @return A data frame with one row per file: the file name followed by the
#'   columns that `assembly_summary()` returns.
#' @examples
#' \dontrun{
#' compare_assemblies(c("long_reads.fasta", "short_reads.fasta"))
#' }
#' @export
compare_assemblies <- function(paths) {
  rows <- lapply(paths, function(path) {
    summary <- assembly_summary(fasta_lengths(path))
    cbind(assembly = basename(path), summary)
  })
  out <- do.call(rbind, rows)
  out[order(out$n50_bp, decreasing = TRUE), ]
}
