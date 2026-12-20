# Root-tip cell explorer: the starting point of the module 12 assignment.
# Run it from this folder with shiny::runApp(). Stop it with Escape (or Ctrl+C
# in a terminal).
#
# The "Task N" comments below mark where each task changes this file; the full
# tasks are in TASKS.md and on the course website. A "Hint" line is there if you
# get stuck; try without it first. The calculations go in R/explorer.R, not here.

library(shiny)
library(bslib)
library(ggplot2)
suppressPackageStartupMessages(library(Matrix))

# Task 2 (manual) replaces these three lines with one call to a function in
# R/explorer.R that also puts the cell table in the order of the matrix columns:
#   explorer <- load_explorer_data("data")
# and the plot below then uses explorer$cells.
counts <- readRDS("data/root_counts.rds")
cells <- read.csv("data/root_cells.csv")
genes <- read.csv("data/root_genes.csv")

ui <- page_sidebar(
  title = "Root-tip cell explorer",
  sidebar = sidebar(
    "The controls come here: a gene (task 3), the lineages and a quality filter",
    "(task 4), and a download button (task 6)."
    # Task 3 (manual): the gene picker, created empty and filled from the server:
    #   selectizeInput("gene", "Gene", choices = NULL)
    # Task 4 (collaborator): checkboxGroupInput("lineages", ...) with every lineage
    #   selected, sliderInput("max_mito", ...) from 0 to 20, and textOutput("kept").
    # Task 6 (collaborator): downloadButton("download", ...), hidden while no
    #   lineage is ticked:
    #   conditionalPanel("input.lineages && input.lineages.length > 0",
    #                    downloadButton(...))
    # Task 7 (tutor): check the order of the controls and the card headers below.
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
  # Task 3 (manual): fill the gene picker at the start of the server:
  #   updateSelectizeInput(session, "gene", choices = gene_choices(explorer$genes),
  #                        selected = "AT5G57620", server = TRUE)
  # Then write a reactive selected() that calls req(input$gene) and returns
  # gene_values() for the chosen gene.
  # Hint: selected <- reactive({ ... }); the outputs call it as selected().

  # Task 4 (collaborator): apply the lineages and max_mito filters inside selected()
  # only, never in a render function. Add summary_table(), which returns
  # lineage_summary(selected()) and stops with validate(need(...)) and a plain
  # message when no cells are selected; output$summary, formatted for display; and
  # output$kept, a line such as "1871 of 1980 cells shown". Specify all this in
  # notes.md before you ask an assistant.

  # Task 6 (collaborator): output$download <- downloadHandler(...), with the gene
  # identifier in the file name, writing summary_table() with write.csv().

  # Task 8 (agent, optional): a second gene picker, a Compare button and a table
  # built with eventReactive() from the functions in R/explorer.R.

  # For now the map shows the authors' lineage of each cell. In task 3 it
  # shows the expression of the chosen gene instead: it reads selected() and
  # colours the cells by expression, with the expressing cells drawn on top.
  # Hint: scale_colour_viridis_c() for the colours; sort the rows by expression
  # with order() so the highest values are drawn last.
  output$umap <- renderPlot({
    ggplot(cells, aes(umap_1, umap_2, colour = lineage)) +
      geom_point(size = 0.8) +
      coord_equal() +
      theme_minimal()
  })
}

shinyApp(ui, server)
