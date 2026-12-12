#' Summarise contig lengths
#'
#' @param lengths A nonempty numeric vector of finite positive whole lengths in bases.
#' @return A one-row data frame with contig count, total bases, N50 in bases and L50 in contigs.
#' @examples
#' assembly_stats(c(2, 8, 10))
#' @export
assembly_stats <- function(lengths) {
  if (!is.numeric(lengths) || !is.null(dim(lengths)) || length(lengths) == 0L ||
      any(!is.finite(lengths)) || any(lengths <= 0 | lengths != floor(lengths))) {
    stop("Supply a nonempty vector of positive whole contig lengths.")
  }
  ordered <- sort(as.double(lengths), decreasing = TRUE)
  total <- sum(ordered)
  if (total >= 2^53) stop("Total exceeds the supported exact integer range.")
  crossing <- which(cumsum(ordered) >= total / 2)[1L]
  data.frame(contigs = length(ordered), total_bp = total,
             n50_bp = ordered[crossing], l50 = crossing)
}

#' Find the contig length at half the total span
#' @inheritParams assembly_stats
#' @return The N50 length in bases.
#' @examples
#' n50(c(4, 4, 4))
#' @export
n50 <- function(lengths) {
  assembly_stats(lengths)$n50_bp
}

#' Count contigs needed to cover half the total span
#' @inheritParams assembly_stats
#' @return The number of contigs in the shortest qualifying descending prefix.
#' @examples
#' l50(c(4, 4, 4))
#' @export
l50 <- function(lengths) {
  assembly_stats(lengths)$l50
}
