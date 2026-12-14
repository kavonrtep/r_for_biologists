args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 3L) {
  stop("Usage: Rscript --vanilla analyse.R counts.tsv samples.tsv results.csv")
}

input <- read.delim(args[1], check.names = FALSE, colClasses = c(feature = "character"))
samples <- read.delim(args[2], colClasses = "character")
if (!"feature" %in% names(input) || !all(c("sample", "condition") %in% names(samples))) {
  stop("Expected feature IDs in counts.tsv and sample and condition in samples.tsv.")
}
if (anyNA(input$feature) || any(!nzchar(input$feature)) || anyDuplicated(input$feature) ||
    anyNA(samples$sample) || any(!nzchar(samples$sample)) || anyDuplicated(samples$sample)) {
  stop("Feature and sample IDs must be present and unique in their tables.")
}
counts <- as.matrix(input[names(input) != "feature"])
if (anyDuplicated(colnames(counts)) || !setequal(colnames(counts), samples$sample)) {
  stop("Count columns and metadata must identify the same samples exactly once.")
}
if (!is.numeric(counts) || any(!is.finite(counts)) || any(counts < 0 | counts != floor(counts))) {
  stop("Provide raw, nonnegative whole counts without missing values.")
}

rownames(counts) <- input$feature
rownames(samples) <- samples$sample
samples <- samples[colnames(counts), , drop = FALSE]
samples$condition <- factor(samples$condition, levels = c("shade", "sun"))
if (anyNA(samples$condition) || any(table(samples$condition) < 2)) {
  stop("Use shade and sun labels with at least two independent plants in each group.")
}
stopifnot(identical(colnames(counts), rownames(samples)))

suppressPackageStartupMessages(library(DESeq2))
study <- DESeqDataSetFromMatrix(countData = counts, colData = samples, design = ~ condition)
study <- DESeq(study, quiet = TRUE)
# Keep the multiplicity adjustment visible for the full set of available tests.
result <- results(study, contrast = c("condition", "sun", "shade"),
                  independentFiltering = FALSE, pAdjustMethod = "BH")
output <- data.frame(feature = rownames(result), as.data.frame(result))
write.csv(output, args[3], row.names = FALSE)
