# Every number quoted in the module 11 case study and slides.
#
# Run from the repository root:
#   Rscript --vanilla data-raw/module-11/case_study_reference.R

data_dir <- "website/lessons/11-r-packages/data"
files <- file.path(data_dir, c("long_reads.fasta", "short_reads.fasta",
                               "scaffolds.fasta"))

pkgload::load_all(file.path(data_dir, "asmqc"), quiet = TRUE)

# The fix the case study arrives at: split each record at a run of N of at
# least `min_gap` bases, and keep any shorter run, because a single N is an
# ambiguous base inside a contig, not a gap between two of them.
contig_lengths <- function(path, min_gap = 10) {
  lines <- readLines(path, warn = FALSE)
  header <- startsWith(lines, ">")
  if (!any(header)) {
    stop("No FASTA header (a line starting with '>') found in ", path)
  }
  sequence <- tapply(lines[!header], cumsum(header)[!header], paste,
                     collapse = "")
  pieces <- unlist(strsplit(sequence, paste0("[Nn]{", min_gap, ",}")))
  unname(nchar(pieces[nchar(pieces) > 0]))
}

cat("== As the package reports it (records, gaps counted as sequence)\n")
print(compare_assemblies(files), row.names = FALSE)

cat("\n== Ambiguous bases and gap bases per file\n")
for (f in files) {
  text <- paste(grep("^>", readLines(f, warn = FALSE), invert = TRUE,
                     value = TRUE), collapse = "")
  runs <- regmatches(text, gregexpr("[Nn]+", text))[[1]]
  cat(sprintf("  %-18s %6d N in %3d runs; longest run %5d; runs of 10+ : %d\n",
              basename(f), sum(nchar(runs)), length(runs),
              if (length(runs)) max(nchar(runs)) else 0,
              sum(nchar(runs) >= 10)))
}

cat("\n== After splitting at runs of 10 or more N\n")
fixed <- do.call(rbind, lapply(files, function(f) {
  cbind(assembly = basename(f), assembly_summary(contig_lengths(f)))
}))
print(fixed[order(fixed$n50_bp, decreasing = TRUE), ], row.names = FALSE)

cat("\n== What splitting at every N would give instead (min_gap = 1)\n")
naive <- do.call(rbind, lapply(files, function(f) {
  cbind(assembly = basename(f), assembly_summary(contig_lengths(f, min_gap = 1)))
}))
print(naive[order(naive$n50_bp, decreasing = TRUE), ], row.names = FALSE)

cat("\n== The toy example for the failing test\n")
toy <- tempfile(fileext = ".fasta")
writeLines(c(">s1", "ACGTACGTAC", strrep("N", 20), "ACGTA",
             ">s2", "ACGTNACGTA"), toy)
cat("  records:    "); print(fasta_lengths(toy))
cat("  contigs:    "); print(contig_lengths(toy))
cat("  at every N: "); print(contig_lengths(toy, min_gap = 1))
