# Properties of the lab's qPCR primers.
#
# Each function takes one primer sequence (a character string of A, C, G and T);
# primer_report() applies them to a table of primers.

# Fraction of G and C bases in a sequence.
gc_content <- function(seq) {
  bases <- strsplit(seq, "")[[1]]
  mean(bases %in% c("G", "C"))
}

# Melting temperature in degrees C by the basic formula for primers of 14 or
# more bases: Tm = 64.9 + 41 * (nGC - 16.4) / N.
tm_basic <- function(seq) {
  n <- nchar(seq)
  n_gc <- gc_content(seq) * n
  64.9 + 41 * (n_gc - 16.4) / n
}

# One row per primer with its length, GC content and melting temperature.
primer_report <- function(primers) {
  data.frame(
    name = primers$name,
    length = nchar(primers$sequence),
    gc = round(vapply(primers$sequence, gc_content, numeric(1)), 3),
    tm = round(vapply(primers$sequence, tm_basic, numeric(1)), 1),
    row.names = NULL
  )
}
