all_lineages <- c("cortex", "endodermis", "epidermis", "phloem", "ppp",
                  "procambium", "rootcap", "xpp", "xylem")

test_that("MYB36 at most 5% mitochondrial reads matches the hand check", {
  testServer(shinyAppDir("../.."), {
    session$setInputs(gene = "AT5G57620", lineages = all_lineages, max_mito = 5)
    expect_equal(nrow(selected()), 1871)
    endo <- summary_table()[summary_table()$lineage == "endodermis", ]
    expect_equal(endo$cells, 216L)
    expect_equal(endo$pct_expressing, 81.9)
    expect_equal(endo$mean_expression, 1.916)
    # The screen shows what the summary holds, to its stated precision.
    expect_match(output$summary, "1.916")
    expect_match(output$summary, "0.004")
  })
})

test_that("the download matches the table after every change in one session", {
  testServer(shinyAppDir("../.."), {
    same <- function() {
      downloaded <- read.csv(output$download)
      expect_equal(downloaded$lineage, summary_table()$lineage)
      expect_equal(downloaded$cells, summary_table()$cells)
      expect_equal(downloaded$pct_expressing, summary_table()$pct_expressing)
      expect_equal(downloaded$mean_expression, summary_table()$mean_expression)
      downloaded
    }
    session$setInputs(gene = "AT5G57620", lineages = all_lineages, max_mito = 20)
    expect_equal(sum(same()$cells), 1980)
    session$setInputs(max_mito = 5)
    expect_equal(sum(same()$cells), 1871)
    session$setInputs(lineages = "endodermis")
    expect_equal(same()$cells, 216L)
    session$setInputs(gene = "AT3G54220")     # SCR, in the same session
    expect_equal(same()$pct_expressing, 20.8)
  })
})

test_that("no lineage chosen gives a message and no file", {
  testServer(shinyAppDir("../.."), {
    session$setInputs(gene = "AT5G57620", lineages = character(0), max_mito = 20)
    expect_error(output$summary, "No cells pass these filters.")
    expect_error(output$download, "No cells pass these filters.")
  })
})
