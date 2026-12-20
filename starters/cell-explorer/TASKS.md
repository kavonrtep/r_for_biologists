# Tasks

Tasks 1, 2, 3, 5 and 9 are **manual** (no assistant writes them; the course pages and R help are allowed). Tasks 4 and 6 are **collaborator** mode: an assistant may write code you have specified; you decide what it must do, test it and explain it. Task 7 is **tutor** mode: an assistant may explain bslib with its own examples; you check the layout and write the test plan. The optional task 8 is **agent** mode: OpenCode implements within the scope you give; you review and test. Work on the course server, in this folder, with `conda activate r-course`. Commit after each task. Keep a log in `notes.md` (it is ready, with a section for each task). If you reach 2 hours, stop and push: a working map and table driven by one selection, a passing server test of the filtered result and a short interpretation are a good submission; note which of tasks 6 and 7 you did not reach.

The files you hand in are ready for you: `R/explorer.R`, `tests/testthat/setup.R`, `tests/testthat/test-explorer.R`, `tests/testthat/test-server.R` and `notes.md` each have a section for every task that uses them, with the task, space for your work and a hint; `app.R` has a `Task N` comment where each task changes it. The app and the tests run as they are, so you can start either way.

Each task names its **assistance mode**, what an AI assistant may do (R help and the course pages are always allowed):

- **Manual**: you do everything; an assistant may only explain an error message.
- **Tutor**: you write the code; an assistant may explain concepts and errors and give hints, but not write the solution.
- **Collaborator**: you specify and check; an assistant may write functions or tests you asked for.
- **Agent**: a coding agent changes the project under your supervision (module 7).

Run the app from R in this folder with `shiny::runApp()`; stop it with Escape before you edit. Run the tests with `Rscript -e 'library(shiny); testthat::test_dir("tests/testthat")'`.

1. **Read the skeleton and plan.** Run `Rscript --vanilla scripts/check_setup.R`, then the app. Find the user interface, the server and `shinyApp()` in `app.R`. In `notes.md`, draw the reactive graph of the app you will build: inputs `gene`, `lineages`, `max_mito`; reactives `selected()` and `summary_table()`; outputs `umap`, `kept`, `summary`, `download`.

2. **Calculations first, tests first.** In `R/explorer.R` (ready to fill in) write `load_explorer_data(dir = "data")` (reads the three files, puts the cell table in the order of the matrix columns with `match()`, checks it with `stopifnot(identical(...))`), `gene_values(counts, cells, gene_id)` (adds `count` and `expression = log1p(count / total_counts * 10000)`; stops if the cells are out of order), `lineage_summary(values)` (per lineage: `cells`, `pct_expressing` to one decimal, `mean_expression` to three) and `gene_choices(genes)` (a named vector: values are gene identifiers, names are labels such as `MYB36 (AT5G57620)`). Work by hand: a cell with `total_counts` = 4000 and 2 molecules — its expression? `tests/testthat/setup.R` (`source("../../R/explorer.R")`) is ready; in `tests/testthat/test-explorer.R` write tests with a 2 × 3 matrix and your hand-worked values, a test that out-of-order cells are refused, and a test that two genes with one symbol stay two choices. Commit the tests, then the functions. Use `load_explorer_data()` in `app.R`. (In class: draw the graph and get one hand-worked test passing; after class, resume at the first unfinished part of this task.)

3. **The gene and the map.** Add `selectizeInput("gene", "Gene", choices = NULL)` and fill it in the server with `updateSelectizeInput(session, "gene", choices = gene_choices(explorer$genes), selected = "AT5G57620", server = TRUE)`. Write a reactive `selected()` with `req(input$gene)` that returns `gene_values()` for the chosen gene, and colour the map by `expression`. Check that MYB36 forms one band (endodermis) and that a stele and a root-cap marker appear where expected.

4. **Collaborator: the table and the filters.** Specify in `notes.md` first. Add `checkboxGroupInput("lineages", ...)` (all selected) and `sliderInput("max_mito", ...)` (0 to 20), both applied inside `selected()` only. Add `summary_table()` with `validate(need(...))` for an empty selection, `output$summary` and `output$kept` (`1871 of 1980 cells shown`). Show the percentage to one decimal and the mean to three: `renderTable()` has one `digits` for all columns, so format the two columns for display yourself (e.g. `sprintf("%.3f", ...)`) and keep `summary_table()` numeric. Check: no lineage ticked shows your message; at a slider value of 5 every output describes the same cells, and the xylem mean (0.004) does not show as zero.

5. **Pin the numbers with `testServer()`.** Outside the app, with your functions, compute for MYB36 at a maximum of 5% mitochondrial reads: cells kept (1,871), endodermis cells (216) and the percentage expressing (81.9). In `tests/testthat/test-server.R`, write a test that runs `testServer(shinyAppDir("../.."), {...})` with those inputs (all nine lineage names written out) and checks the three numbers and that `output$summary` contains `0.004`, and a second test that no lineage selected gives your message.

6. **Collaborator: download what is on the screen.** Add a `downloadButton()` and a `downloadHandler()` that writes `summary_table()` with `write.csv()`, with the gene identifier in the file name. Extend the server test: in one session change the slider, then select a single lineage, then change the gene, and after each step compare `read.csv(output$download)` with `summary_table()` column by column. With no lineage selected the download must fail with your message. Hide the button while no lineage is ticked: `conditionalPanel("input.lineages && input.lineages.length > 0", downloadButton(...))`.

7. **Tutor: check the layout and a manual test plan.** The starter already uses `page_sidebar()`, `sidebar()`, `card()` and `layout_columns()`: check the order of the controls, the card headers and a half-width window. In `notes.md`, write and run a manual test plan of at least six checks (what to do, what to expect, the result): a marker with a known pattern, the two RPL16 genes, a gene without a symbol, no lineage ticked, a download with the slider moved, stopping and restarting the app.

8. **Optional, agent: an event-driven comparison.** A second gene picker and a **Compare** button; on pressing it, a table with both genes' `pct_expressing` per lineage, built with `eventReactive()` from the functions in `R/explorer.R`. Give OpenCode the scope in one request, review the diff, test it yourself with `session$setInputs(compare = 1)`, and log the exchange in `notes.md`.

9. **Interpret and wrap up.** In `notes.md`, answer: the cells are one pooled sample with 220 cells taken from each lineage on purpose — what can the explorer show, and what not? The 5% cutoff removes 33 root-cap but only 4 endodermis cells — what else would you need to call them damaged? Why does the endodermis fraction expressing MYB36 rise (81.4% to 81.9%) while the number of expressing cells falls (179 to 177)? In `README.md`, write how to run the app and the tests and the numbers the server test checks, and an **AI-use statement**: which tools you used, for which tasks, and how you checked the results. Push.

## Without an assistant

If you cannot use an assistant, do tasks 4, 6 and 8 yourself in manual mode, with the [Concepts guide](https://kavonrtep.github.io/r_for_biologists/lessons/12-shiny/concepts.html) of module 12 and R help.

## Going further

- A violin or box plot of `expression` per lineage for the chosen gene, from `selected()`.
- Colour the map by the authors' `cell_type` when no gene is chosen.
- Turn the gene picker and its map into a Shiny module that could be used twice on one page.
