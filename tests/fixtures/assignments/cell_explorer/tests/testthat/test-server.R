all_lineages <- c("cortex", "endodermis", "epidermis", "phloem", "ppp",
                  "procambium", "rootcap", "xpp", "xylem")

test_that("MYB36 in damaged-cell-filtered data matches the hand check", {
  testServer(shinyAppDir("../.."), {
    session$setInputs(gene = "AT5G57620", lineages = all_lineages, max_mito = 5)
    expect_equal(nrow(selected()), 1871)
    endo <- summary_table()[summary_table()$lineage == "endodermis", ]
    expect_equal(endo$cells, 216L)
    expect_equal(endo$pct_expressing, 81.9)
    expect_equal(nrow(read.csv(output$download)), 9)
  })
})

test_that("no lineage chosen gives a message, not an error", {
  testServer(shinyAppDir("../.."), {
    session$setInputs(gene = "AT5G57620", lineages = character(0), max_mito = 20)
    expect_error(output$summary, "No cells pass these filters.")
  })
})
