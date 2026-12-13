library(shiny)

ui <- fluidPage(
  titlePanel("Explore contig lengths"),
  textInput("lengths", "Contig lengths in bases, separated by commas", "10,8,2"),
  numericInput("minimum", "Minimum retained length (bp)", 1, min = 1, step = 1),
  h3("Summary of retained contigs"),
  tableOutput("metrics"), plotOutput("length_plot"),
  downloadButton("download", "Download retained summary")
)

server <- function(input, output, session) {
  retained <- reactive({
    req(input$lengths, is.finite(input$minimum))
    validate(need(input$minimum >= 1 && input$minimum == floor(input$minimum),
                  "Enter a positive whole minimum."))
    parts <- strsplit(paste0(input$lengths, ",end"), ",", fixed = TRUE)[[1]]
    x <- suppressWarnings(as.numeric(trimws(head(parts, -1))))
    validate(need(length(x) && all(is.finite(x) & x > 0 & x == floor(x)),
                  "Enter positive whole lengths."))
    x <- x[x >= input$minimum]
    validate(need(length(x) > 0, "No contigs meet this minimum."))
    x
  })
  metrics <- reactive(assemblyQC::assembly_stats(retained()))
  output$metrics <- renderTable(metrics())
  output$length_plot <- renderPlot({
    barplot(sort(retained(), decreasing = TRUE), xlab = "Retained contigs by rank",
            ylab = "Length (bp)")
  })
  output$download <- downloadHandler(
    filename = "retained-summary.csv",
    content = function(file) write.csv(metrics(), file, row.names = FALSE)
  )
}

shinyApp(ui, server)
