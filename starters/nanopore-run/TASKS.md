# Tasks

Work in **manual** mode for tasks 1–5 and 8 (R help and the course pages are allowed; an assistant may explain an error message but not write code). Tasks 6 and 7 are **collaborator** mode: an assistant may write the code for colours, themes, the layout and saving, and you check that every panel still shows the same observations.

Each task names its **assistance mode**, what an AI assistant may do (R help and the course pages are always allowed):

- **Manual**: you do everything; an assistant may only explain an error message.
- **Tutor**: you write the code; an assistant may explain concepts and errors and give hints, but not write the solution.
- **Collaborator**: you specify and check; an assistant may write functions or tests you asked for.
- **Agent**: a coding agent changes the project under your supervision (module 7).

Put all code in `scripts/nanopore.R`, so that `Rscript --vanilla scripts/nanopore.R` runs it from top to bottom and writes every figure to `results/`. It is the script you hand in, and it is ready for you: it loads the packages and has a section for each task below, with the task, space for your code and a hint. Use `readr`, `dplyr`, `tidyr` and `ggplot2` (and `patchwork` for the optional task 7).

**Required:** tasks 1–4 and 8, and three figure files: `results/hours_base.png` (task 2), `results/length_time.png` (task 3) and `results/reached_fraction.png` (task 4). **Tasks 5, 6 and 7 are optional**; do them only if tasks 1–4 went quickly.

1. **Read and check.** Read both files with `read_csv()`; check that `started`, `reached` and `time` are read as date-times (`class()` gives `"POSIXct"`). Set the order of the methods to CTAB + beads, column, CTAB, quick prep. Add a column `hours`: the time from the start of the run to 10× coverage, `as.numeric(difftime(reached, started, units = "hours"))`. Count the barcodes per method and status. In `notes.md`, write what one row of each file is, and how many libraries reached 10×, did not reach it and failed. Check these numbers with `stopifnot()`.

2. **Base graphics.** For the barcodes that reached 10×: draw a histogram of `hours` with about 30 bins, and describe its shape in `notes.md`. Then draw a box plot of `hours` by method with every barcode on top (`boxplot()`, then `stripchart(..., method = "jitter", add = TRUE)`), with axis labels. Save this box plot to `results/hours_base.png` with `png()` and `dev.off()`, 1600 × 1200 pixels at `res = 200`.

3. **Read length and time.** With ggplot2, plot `hours` against `n50_kb`, one point per barcode, coloured by method. Add one straight line (`geom_smooth(method = "lm")`) for all barcodes together, not one per method. (Hint: if the colour is mapped in `ggplot()`, every layer is split by method; where should the mapping go?) Save it with `ggsave("results/length_time.png", ..., width = 17, height = 10, units = "cm", dpi = 300)`. In `notes.md`, explain what the relation means, and give the slope: how many hours per extra kilobase of N50? (`coef(lm(hours ~ n50_kb, data = ...))`.)

4. **The libraries that did not reach 10×.** How many barcodes of each method are in the box plot of task 2, and how many were sequenced? A figure of the times to 10× that leaves out the libraries that had not reached it when the run ended makes a slow method look faster than it is. Make a figure that includes them: for each method, the **fraction of sequenced libraries that had reached 10×** by each time. Use the barcodes that did not fail; count the barcodes that reached 10× at each `reached` time per method; join the number of sequenced libraries per method; and compute the cumulative fraction with `cumsum()` within each method (sort by time first). Plot it with `geom_step()` against the time, with a dashed vertical line at the end of the run, and save it as `results/reached_fraction.png` at the same size. Note in `notes.md` the final fraction for each method and the time by which half the libraries of each method had reached 10×.

5. **Optional: pores.** Plot the active pores over the run in two ways: (a) with `pivot_longer()`, the three columns `pores_min`, `pores_max` and `pores_mean` as three coloured lines (check the row count of the long table); (b) a grey band from `pores_min` to `pores_max` (`geom_ribbon()`) with `pores_mean` as a line on top. Label the time axis by day (`scale_x_datetime()`) and give the pore axis a title. In `notes.md`, say which version you would put in a paper, and why.

6. **Optional: one look for all panels (collaborator).** Choose a colour-blind-safe palette (for example Okabe–Ito) and use the same named colour for each method in every panel (`scale_colour_manual()` with a named vector). Apply one theme to all panels, with axis titles and units on every axis.

7. **Optional: combine and save (collaborator).** Combine the pore band (task 5b), the cumulative fraction (task 4) and the read-length panel (task 3) into one figure with patchwork, tagged A, B and C, with one shared legend (`plot_layout(guides = "collect")` merges only identical legends; if two remain, ask why they differ, or hide one with `guides(colour = "none")`). Give panels A and B the same time range so that their x axes line up. Save the figure with `ggsave()` to `results/run_figure.pdf` and `results/run_figure.png` (300 dpi), 17 cm wide. Open both files outside R and check that every label is readable at that size.

8. **Report.** In `notes.md`, write a figure caption that says what every mark in each panel is and how many libraries are behind it. Then, in 150–250 words: how quickly the libraries of each method reached 10×, how read length relates to that time, how many libraries had not reached 10× when the run ended and what the box plot of task 2 hides, and which method you would recommend for the next run, and why. Restart R, run `Rscript --vanilla scripts/nanopore.R` in a terminal, commit `scripts/nanopore.R`, `notes.md` and `results/`, and hand in with `git push`.

## Going further

- Plot the time to 10× of each barcode against its extraction batch (`facet_wrap(~ batch)`). Do the batches differ?
- Draw the figure of task 4 in base R with `plot(..., type = "s")` and `lines()`, and compare the effort.
