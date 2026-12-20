# Root-tip cell explorer: the starting point of the module 12 assignment.
# Run it from this folder with shiny::runApp(). Stop it with Escape (or Ctrl+C
# in a terminal).

library(shiny)
library(bslib)
library(ggplot2)
suppressPackageStartupMessages(library(Matrix))

# Task 2 replaces these three lines with one call to a function in R/explorer.R
# that also puts the cell table in the order of the matrix columns.
counts <- readRDS("data/root_counts.rds")
cells <- read.csv("data/root_cells.csv")
genes <- read.csv("data/root_genes.csv")

ui <- page_sidebar(
  title = "Root-tip cell explorer",
  sidebar = sidebar(
    "The controls come here: a gene (task 3), the lineages and a quality filter",
    "(task 4), and a download button (task 6)."
  ),
  # Side by side on a wide screen, stacked below 1,200 pixels, where the
  # sidebar leaves too little room for the table.
  layout_columns(
    col_widths = breakpoints(sm = 12, xl = c(6, 6)),
    card(card_header("Expression on the UMAP"), plotOutput("umap")),
    card(card_header("By lineage"), tableOutput("summary"))
  )
)

server <- function(input, output, session) {
  # For now the map shows the authors' lineage of each cell. In task 3 it
  # shows the expression of the chosen gene instead.
  output$umap <- renderPlot({
    ggplot(cells, aes(umap_1, umap_2, colour = lineage)) +
      geom_point(size = 0.8) +
      coord_equal() +
      theme_minimal()
  })
}

shinyApp(ui, server)
