#' Summarise a set of contig lengths
#'
#' N50 is a length: sort the lengths longest first, add them up until the
#' running total reaches half of the total, and report the length of the
#' contig that got you there. L50 is how many contigs that took. NG50 is the
#' same calculation against half of the genome size rather than half of the
#' assembly, which makes assemblies of different completeness comparable.
#'
#' The running total is computed in doubles: a running total of integer
#' lengths stops at about 2.1 Gb and returns `NA`.
#'
#' @param lengths A non-empty numeric vector of finite, positive, whole
#'   lengths in bases.
#' @param genome_size The size of the genome in bases, or `NULL` to omit
#'   NG50. When the assembly never reaches half the genome, `ng50_bp` is
#'   `NA`.
#' @return A one-row data frame with `contigs`, `total_bp`, `largest_bp`,
#'   `n50_bp` and `l50`, and `ng50_bp` when `genome_size` is given.
#' @examples
#' assembly_summary(c(6, 5, 3, 2))
#' assembly_summary(c(6, 5, 3, 2), genome_size = 40)
#' @export
assembly_summary <- function(lengths, genome_size = NULL) {
  if (!is.numeric(lengths) || length(lengths) == 0L ||
      any(!is.finite(lengths)) ||
      any(lengths <= 0 | lengths != floor(lengths))) {
    stop("Supply a non-empty vector of positive whole lengths in bases.")
  }
  ordered <- sort(as.double(lengths), decreasing = TRUE)
  running <- cumsum(ordered)
  total <- running[length(running)]
  out <- data.frame(contigs = length(ordered),
                    total_bp = total,
                    largest_bp = ordered[1L],
                    n50_bp = ordered[which(running >= total / 2)[1L]],
                    l50 = which(running >= total / 2)[1L])
  if (!is.null(genome_size)) {
    reached <- which(running >= genome_size / 2)
    out$ng50_bp <- if (length(reached)) ordered[reached[1L]] else NA_real_
  }
  out
}

#' Compare several assemblies of one genome
#'
#' @param paths Paths to the FASTA files to compare.
#' @inheritParams contig_lengths
#' @inheritParams assembly_summary
#' @return A data frame with one row per assembly, ranked by N50: the
#'   assembly name, the columns of [assembly_summary()] and the columns of
#'   [gap_summary()].
#' @examples
#' fasta <- tempfile(fileext = ".fasta")
#' writeLines(c(">s1", "ACGTACGTAC", strrep("N", 20), "ACGTA"), fasta)
#' compare_assemblies(fasta)
#' @export
compare_assemblies <- function(paths, min_gap = 10, genome_size = NULL) {
  rows <- lapply(paths, function(path) {
    cbind(assembly = sub("\\.fasta$", "", basename(path)),
          assembly_summary(contig_lengths(path, min_gap), genome_size),
          gap_summary(path, min_gap))
  })
  out <- do.call(rbind, rows)
  out[order(out$n50_bp, decreasing = TRUE), ]
}
