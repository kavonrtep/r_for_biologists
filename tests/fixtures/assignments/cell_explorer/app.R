library(shiny)
library(bslib)
library(ggplot2)
suppressPackageStartupMessages(library(Matrix))

explorer <- load_explorer_data("data")
lineages <- sort(unique(explorer$cells$lineage))

ui <- page_sidebar(
  title = "Root-tip cell explorer",
  sidebar = sidebar(
    selectizeInput("gene", "Gene", choices = NULL),
    checkboxGroupInput("lineages", "Lineages", choices = lineages, selected = lineages),
    sliderInput("max_mito", "Maximum mitochondrial %", min = 0, max = 20,
                value = 20, step = 0.5),
    # Hidden while no lineage is ticked: the condition is JavaScript.
    conditionalPanel("input.lineages && input.lineages.length > 0",
                     downloadButton("download", "Download the table"))
  ),
  # Side by side on a wide screen, stacked below 1,200 pixels, where the
  # sidebar leaves too little room for the table.
  layout_columns(
    col_widths = breakpoints(sm = 12, xl = c(6, 6)),
    card(card_header("Expression on the UMAP"), plotOutput("umap")),
    card(card_header("By lineage"), textOutput("kept"), tableOutput("summary"))
  )
)

server <- function(input, output, session) {
  # 1,583 genes are too many to send to the browser at once: the server
  # sends the matching names as the user types.
  updateSelectizeInput(session, "gene", choices = gene_choices(explorer$genes),
                       selected = "AT5G57620", server = TRUE)
  selected <- reactive({
    req(input$gene)
    values <- gene_values(explorer$counts, explorer$cells, input$gene)
    values[values$lineage %in% input$lineages & values$pct_mito <= input$max_mito, ]
  })
  summary_table <- reactive({
    validate(need(nrow(selected()) > 0, "No cells pass these filters."))
    lineage_summary(selected())
  })
  output$kept <- renderText({
    paste(nrow(selected()), "of", nrow(explorer$cells), "cells shown")
  })
  output$umap <- renderPlot({
    values <- selected()
    validate(need(nrow(values) > 0, "No cells pass these filters."))
    ggplot(values[order(values$expression), ], aes(umap_1, umap_2, colour = expression)) +
      geom_point(size = 0.8) +
      scale_colour_viridis_c(name = "log expression") +
      coord_equal() +
      theme_minimal()
  })
  output$summary <- renderTable(display_summary(summary_table()))
  output$download <- downloadHandler(
    filename = function() paste0(input$gene, "_by_lineage.csv"),
    content = function(file) write.csv(summary_table(), file, row.names = FALSE)
  )
}

shinyApp(ui, server)
