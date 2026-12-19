#!/usr/bin/env Rscript
# Reference analysis for the module 12 case study: the explorer's map and
# table disagree. Run from the repository root; prints every number quoted
# in website/lessons/12-shiny/case-study.qmd.

suppressPackageStartupMessages(library(shiny))
d <- "website/lessons/12-shiny/data"
counts <- as.matrix(read.csv(file.path(d, "marker_counts.csv"), row.names = 1, check.names = FALSE))
cells <- read.csv(file.path(d, "cells.csv"))
genes <- read.csv(file.path(d, "genes.csv"))
cat("counts:", nrow(counts), "x", ncol(counts), "| cells in matrix order:",
    identical(cells$cell_id, colnames(counts)), "\n")

# --- the colleague's server --------------------------------------------------
flawed_server <- function(input, output, session) {
  map_data <- reactive({
    gene <- genes$gene_id[match(input$symbol, genes$symbol)]
    d <- cells
    d$count <- counts[gene, ]
    d$expression <- log1p(d$count / d$total_counts * 1e4)
    d[d$pct_mito <= input$max_mito, ]
  })
  output$umap <- renderPlot({
    d <- map_data()
    plot(d$umap_1, d$umap_2, pch = 16, cex = 0.5,
         col = hcl.colors(50)[cut(d$expression, 50)])
  })
  output$summary <- renderTable({
    gene <- genes$gene_id[match(input$symbol, genes$symbol)]
    count <- counts[gene, cells$cell_id]
    expression <- log1p(count / cells$total_counts * 1e4)
    data.frame(lineage = sort(unique(cells$lineage)),
               cells = as.vector(table(cells$lineage)),
               pct_expressing = round(100 * tapply(count > 0, cells$lineage, mean), 1),
               mean_expression = round(tapply(expression, cells$lineage, mean), 3))
  })
}

pct_by_lineage <- function(d) round(100 * tapply(d$count > 0, d$lineage, mean), 1)

testServer(flawed_server, {
  session$setInputs(symbol = "MYB36", max_mito = 20)
  m <- map_data()
  cat("\n[flawed, MYB36, max 20] map rows:", nrow(m), "\n")
  cat("map % expressing by lineage:\n"); print(pct_by_lineage(m))
  cat("table:\n"); print(output$summary)
  cat("expressing cells on map:", sum(m$count > 0), "| in table data:",
      sum(counts["AT5G57620", ] > 0), "\n")
  session$setInputs(max_mito = 5)
  cat("[flawed, max 5] map rows:", nrow(map_data()), "\n")
  cat("table still:\n"); print(output$summary)
})

# --- fault 1 alone: what aligning does ------------------------------------------
aligned <- cells[match(colnames(counts), cells$cell_id), ]
stopifnot(identical(aligned$cell_id, colnames(counts)))
cat("\nfirst three cell table rows:", head(cells$cell_id, 3), "\n")
cat("first three matrix columns:", head(colnames(counts), 3), "\n")

# --- the fixed server ------------------------------------------------------
cells <- aligned
choices <- setNames(genes$gene_id, paste0(genes$symbol, " (", genes$gene_id, ")"))
fixed_server <- function(input, output, session) {
  selected <- reactive({
    req(input$gene)
    d <- cells
    d$count <- counts[input$gene, ]
    d$expression <- log1p(d$count / d$total_counts * 1e4)
    d[d$pct_mito <= input$max_mito, ]
  })
  summary_table <- reactive({
    d <- selected()
    validate(need(nrow(d) > 0, "No cells pass this filter."))
    data.frame(lineage = sort(unique(d$lineage)),
               cells = as.vector(table(d$lineage)),
               pct_expressing = round(100 * tapply(d$count > 0, d$lineage, mean), 1),
               mean_expression = round(tapply(d$expression, d$lineage, mean), 3))
  })
  output$summary <- renderTable(summary_table())
  output$download <- downloadHandler(
    filename = function() paste0(input$gene, ".csv"),
    content = function(file) write.csv(summary_table(), file, row.names = FALSE))
}
testServer(fixed_server, {
  session$setInputs(gene = "AT5G57620", max_mito = 20)
  cat("\n[fixed, max 20] map % expressing:\n"); print(pct_by_lineage(selected()))
  session$setInputs(max_mito = 5)
  cat("[fixed, max 5] rows:", nrow(selected()), "\n"); print(summary_table())
  dl <- read.csv(output$download)
  cat("download identical to table:", identical(dl$cells, summary_table()$cells), "\n")
})

# --- fault 3: the symbol picker -------------------------------------------
cat("\nH3.1 genes:", genes$gene_id[genes$symbol == "H3.1"], "\n")
cat("match() picks:", genes$gene_id[match("H3.1", genes$symbol)], "\n")
for (g in genes$gene_id[genes$symbol %in% c("H3.1", "RPL16")]) {
  x <- counts[g, ]
  cat(g, genes$symbol[genes$gene_id == g], "expressing cells:", sum(x > 0),
      "| top lineages:", paste(names(sort(-tapply(x > 0, cells$lineage, mean)))[1:3], collapse = ", "),
      "| % in top:", round(100 * max(tapply(x > 0, cells$lineage, mean)), 1), "\n")
}
