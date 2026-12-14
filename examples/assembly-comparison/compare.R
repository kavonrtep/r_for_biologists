compare_assemblies <- function(input, output, minimum_bp) {
  if (length(minimum_bp) != 1L || !is.finite(minimum_bp) ||
      minimum_bp < 1 || minimum_bp != floor(minimum_bp)) {
    stop("Minimum length must be a positive whole number of bases.")
  }

  lengths <- read.delim(
    input, colClasses = c(assembly = "character", contig = "character", bases = "numeric"),
    row.names = NULL
  )
  if (!setequal(names(lengths), c("assembly", "contig", "bases")) ||
      ncol(lengths) != 3L || nrow(lengths) == 0L) {
    stop("Input must contain at least one row and the columns assembly, contig and bases.")
  }
  if (anyNA(lengths[c("assembly", "contig")]) ||
      any(!nzchar(trimws(lengths$assembly))) || any(!nzchar(trimws(lengths$contig))) ||
      anyDuplicated(lengths[c("assembly", "contig")])) {
    stop("Each assembly and contig pair must be present and unique.")
  }
  if (any(!is.finite(lengths$bases) | lengths$bases < 1 | lengths$bases != floor(lengths$bases))) {
    stop("Supply only positive whole contig lengths.")
  }

  retained <- lengths[lengths$bases >= minimum_bp, ]
  empty <- setdiff(unique(lengths$assembly), retained$assembly)
  if (length(empty)) {
    stop("No contigs meet the minimum in assembly: ", paste(empty, collapse = ", "))
  }

  groups <- split(retained$bases, retained$assembly)
  rows <- lapply(groups, assemblyQC::assembly_stats)
  summary <- data.frame(assembly = names(rows), minimum_bp = minimum_bp,
                        do.call(rbind, unname(rows)))

  # Build both files together before naming the result directory.
  if (file.exists(output) || !dir.exists(dirname(output))) {
    stop("Choose a new output directory inside an existing directory.")
  }
  stage <- tempfile(".assembly-comparison-", tmpdir = dirname(output))
  if (!dir.create(stage)) stop("Could not create the result directory.")
  on.exit(unlink(stage, recursive = TRUE))
  write.csv(summary, file.path(stage, "metrics.csv"), row.names = FALSE)
  png(file.path(stage, "retained-lengths.png"), width = 840, height = 480)
  tryCatch(
    stripchart(bases ~ assembly, data = retained, method = "stack", pch = 19,
               xlab = "Contig length (bp)", ylab = "Assembly",
               main = paste("Contigs retained at", minimum_bp, "bp minimum")),
    finally = dev.off()
  )
  if (file.exists(output) || !file.rename(stage, output)) {
    stop("Could not save result directory: ", output)
  }
}

args <- commandArgs(trailingOnly = TRUE)
if (!length(args) %in% c(2L, 3L)) {
  stop("Usage: Rscript --vanilla compare.R input.tsv output-dir [minimum-bp]")
}
minimum_bp <- if (length(args) == 3L) suppressWarnings(as.numeric(args[3])) else 1
compare_assemblies(args[1], args[2], minimum_bp)
