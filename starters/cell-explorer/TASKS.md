# Tasks

Tasks 1, 2, 3 and 5 are **manual** (no assistant writes them; the course pages and R help are allowed). Tasks 4 and 6 are **collaborator** mode: an assistant may write code you have specified; you decide what it must do, test it and explain it. Task 7 is **tutor** mode: an assistant may explain bslib with its own examples; you write the layout and the test plan. The optional task 8 is **agent** mode: OpenCode implements within the scope you give; you review and test. Work on the course server, in this folder, with `conda activate r-course`. Commit after each task. Keep a log in `notes.md` (create it in task 1).

Run the app from R in this folder with `shiny::runApp()`; stop it with Escape before you edit. Run the tests with `Rscript -e 'library(shiny); testthat::test_dir("tests/testthat")'`.

1. **Read the skeleton and plan.** Run `Rscript --vanilla scripts/check_setup.R`, then the app. Find the user interface, the server and `shinyApp()` in `app.R`. In `notes.md`, draw the reactive graph of the app you will build: inputs `gene`, `lineages`, `max_mito`; reactives `selected()` and `summary_table()`; outputs `umap`, `kept`, `summary`, `download`.

2. **Calculations first, tests first.** In `R/explorer.R` write `load_explorer_data(dir = "data")` (reads the three files, puts the cell table in the order of the matrix columns with `match()`, checks it with `stopifnot(identical(...))`), `gene_values(counts, cells, gene_id)` (adds `count` and `expression = log1p(count / total_counts * 10000)`; stops if the cells are out of order), `lineage_summary(values)` (per lineage: `cells`, `pct_expressing` to one decimal, `mean_expression` to three) and `gene_choices(genes)` (a named vector: values are gene identifiers, names are labels such as `MYB36 (AT5G57620)`). Work by hand: a cell with `total_counts` = 4000 and 2 molecules — its expression? Write `tests/testthat/setup.R` (`source("../../R/explorer.R")`) and `tests/testthat/test-explorer.R` with a 2 × 3 matrix and your hand-worked values, a test that out-of-order cells are refused, and a test that two genes with one symbol stay two choices. Commit the tests, then the functions. Use `load_explorer_data()` in `app.R`.

3. **The gene and the map.** Add `selectizeInput("gene", "Gene", choices = NULL)` and fill it in the server with `updateSelectizeInput(session, "gene", choices = gene_choices(explorer$genes), selected = "AT5G57620", server = TRUE)`. Write a reactive `selected()` with `req(input$gene)` that returns `gene_values()` for the chosen gene, and colour the map by `expression`. Check that MYB36 forms one band (endodermis) and that a stele and a root-cap marker appear where expected.

4. **Collaborator: the table and the filters.** Specify in `notes.md` first. Add `checkboxGroupInput("lineages", ...)` (all selected) and `sliderInput("max_mito", ...)` (0 to 20), both applied inside `selected()` only. Add `summary_table()` with `validate(need(...))` for an empty selection, `output$summary` and `output$kept` (`1871 of 1980 cells shown`). Check: no lineage ticked shows your message; at a slider value of 5 every output describes the same cells.

5. **Pin the numbers with `testServer()`.** Outside the app, with your functions, compute for MYB36 at a maximum of 5% mitochondrial reads: cells kept (1,871), endodermis cells (216) and the percentage expressing (81.9). Write `tests/testthat/test-server.R` that runs `testServer(shinyAppDir("../.."), {...})` with those inputs (all nine lineage names written out) and checks the three numbers, and a second test that no lineage selected gives your message.

6. **Collaborator: download what is on the screen.** Add a `downloadButton()` and a `downloadHandler()` that writes `summary_table()` with `write.csv()`, with the gene identifier in the file name. Extend the server test: `read.csv(output$download)` has 9 rows and the same `cells` column as `summary_table()`.

7. **Tutor: layout and a manual test plan.** Use `page_sidebar()`, `sidebar()`, `card()` with `card_header()` and `layout_columns()`. In `notes.md`, write and run a manual test plan of at least five checks (what to do, what to expect, the result): a marker with a known pattern, the two RPL16 genes, a gene without a symbol, no lineage ticked, a download with the slider moved.

8. **Optional, agent: an event-driven comparison.** A second gene picker and a **Compare** button; on pressing it, a table with both genes' `pct_expressing` per lineage, built with `eventReactive()` from the functions in `R/explorer.R`. Give OpenCode the scope in one request, review the diff, test it yourself with `session$setInputs(compare = 1)`, and log the exchange in `notes.md`.

9. **Wrap up.** In `README.md`, write how to run the app and the tests and the numbers the server test checks, and an **AI-use statement**: which tools you used, for which tasks, and how you checked the results. Push.

## Without an assistant

If you cannot use an assistant, do tasks 4, 6 and 8 yourself in manual mode, with the [Concepts guide](https://kavonrtep.github.io/r_for_biologists/lessons/12-shiny/concepts.html) of module 12 and R help.

## Going further

- A violin or box plot of `expression` per lineage for the chosen gene, from `selected()`.
- Colour the map by the authors' `cell_type` when no gene is chosen.
- Turn the gene picker and its map into a Shiny module that could be used twice on one page.
