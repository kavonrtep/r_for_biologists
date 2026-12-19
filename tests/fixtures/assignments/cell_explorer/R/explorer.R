# Analysis functions for the explorer. Shiny loads every file in R/ before
# app.R, and the tests call these functions without starting the app.

load_explorer_data <- function(dir = "data") {
  counts <- readRDS(file.path(dir, "root_counts.rds"))
  cells <- read.csv(file.path(dir, "root_cells.csv"))
  genes <- read.csv(file.path(dir, "root_genes.csv"))
  cells <- cells[match(colnames(counts), cells$cell_id), ]
  stopifnot(identical(cells$cell_id, colnames(counts)),
            identical(genes$gene_id, rownames(counts)))
  list(counts = counts, cells = cells, genes = genes)
}

gene_choices <- function(genes) {
  named <- !is.na(genes$symbol) & genes$symbol != ""
  labels <- ifelse(named, paste0(genes$symbol, " (", genes$gene_id, ")"), genes$gene_id)
  choices <- stats::setNames(genes$gene_id, labels)
  choices[order(!named[match(choices, genes$gene_id)], names(choices))]
}

gene_values <- function(counts, cells, gene_id) {
  stopifnot(identical(cells$cell_id, colnames(counts)), length(gene_id) == 1)
  raw <- as.numeric(counts[gene_id, ])
  cells$count <- raw
  cells$expression <- log1p(raw / cells$total_counts * 10000)
  cells
}

lineage_summary <- function(values) {
  groups <- split(values, values$lineage)
  data.frame(
    lineage = names(groups),
    cells = vapply(groups, nrow, integer(1)),
    pct_expressing = vapply(groups, function(g) round(100 * mean(g$count > 0), 1), numeric(1)),
    mean_expression = vapply(groups, function(g) round(mean(g$expression), 3), numeric(1)),
    row.names = NULL
  )
}

# The table on screen shows text formatted to the stated precision, so that a
# small mean (0.004) is not shown as 0.00; the download keeps the numbers.
display_summary <- function(summary) {
  summary$pct_expressing <- sprintf("%.1f", summary$pct_expressing)
  summary$mean_expression <- sprintf("%.3f", summary$mean_expression)
  summary
}
