# Tasks

Work in **manual** mode for tasks 1–5 and 8 (R help and the course pages are allowed; an assistant may explain an error message but not write code). Tasks 6 and 7 are **collaborator** mode: an assistant may write the code for colours, themes, the layout and saving, and you check that every panel still shows the same observations.

Put all code in `scripts/flowering.R`, so that `Rscript --vanilla scripts/flowering.R` runs it from top to bottom and writes every figure to `results/`. Use `readr`, `dplyr`, `tidyr`, `ggplot2` and `patchwork`.

1. **Read and check.** Read both files with `read_csv()`; check that `sown` and `flowered` are read as dates. Set the order of the genotypes to Col-0, FRI flc-3, ft-10, FRI. Add a column `days` (days from sowing to flowering; subtracting two dates gives a difference that `as.integer()` turns into a number). Count the plants per genotype and status. In `notes.md`, write what one row of each file is, and how many plants flowered, did not flower and died. Check these numbers with `stopifnot()`.

2. **Base graphics.** For the plants that flowered: draw a histogram of `days` with about 30 bins, and describe its shape in `notes.md`. Then draw a box plot of `days` by genotype with every plant on top (`boxplot()`, then `stripchart(..., method = "jitter", add = TRUE)`), with axis labels. Save this box plot to `results/days_base.png` with `png()` and `dev.off()`, 1600 × 1200 pixels at `res = 200`.

3. **Leaves and days.** With ggplot2, plot the number of leaves against `days`, one point per plant, coloured by genotype. Add one straight line (`geom_smooth(method = "lm")`) for all plants together, not one per genotype. (Hint: if the colour is mapped in `ggplot()`, every layer is split by genotype; where should the mapping go?) In `notes.md`, explain what the relation means biologically, and give the slope: how many leaves per extra day? (`coef(lm(leaves ~ days, data = ...))`.)

4. **The plants that did not flower.** How many plants of each genotype are in the box plot of task 2, and how many were alive at the end? A figure of flowering times that leaves out the plants that had not flowered yet makes a late line look earlier than it is. Make a figure that includes them: for each genotype, the **fraction of living plants that had flowered** by each date. Use the plants that did not die; count the plants that flowered on each `flowered` date per genotype; join the number of living plants per genotype; and compute the cumulative fraction with `cumsum()` within each genotype (sort by date first). Plot it with `geom_step()` against the date, with a dashed vertical line at the end of the experiment. Note in `notes.md` the final fraction for each genotype and the date by which half the plants of each line had flowered.

5. **Temperature.** Plot the greenhouse temperature over the season in two ways: (a) with `pivot_longer()`, the three columns `tmin`, `tmax` and `tmean` as three coloured lines (check the row count of the long table); (b) a grey band from `tmin` to `tmax` (`geom_ribbon()`) with `tmean` as a line on top. Label the date axis by month (`scale_x_date()`) and give the temperature axis its unit. In `notes.md`, say which version you would put in a paper, and why.

6. **One look for all panels (collaborator).** Choose a colour-blind-safe palette (for example Okabe–Ito) and use the same named colour for each genotype in every panel (`scale_colour_manual()` with a named vector). Apply one theme to all panels, with axis titles and units on every axis.

7. **Combine and save (collaborator; optional if you have reached the 2-hour stop point: then save the panels separately).** Combine the temperature band (task 5b), the cumulative flowering (task 4) and the leaves panel (task 3) into one figure with patchwork, tagged A, B and C, with one shared legend (`plot_layout(guides = "collect")` merges only identical legends; if two remain, ask why they differ, or hide one with `guides(colour = "none")`). Give panels A and B the same date range so that their x axes line up. Save the figure with `ggsave()` to `results/flowering_figure.pdf` and `results/flowering_figure.png` (300 dpi), 17 cm wide. Open both files outside R and check that every label is readable at that size.

8. **Report.** In `notes.md`, write a figure caption that says what every mark in each panel is and how many plants are behind it. Then, in 150–250 words: when each line flowered, how the leaf number relates to flowering time, how many plants had not flowered on 15 July and what the box plot of task 2 hides, and whether the result fits what is known about *FRI*, *FLC* and *FT*. Restart R, run `Rscript --vanilla scripts/flowering.R` in a terminal, commit `scripts/flowering.R`, `notes.md` and `results/`, and hand in with `git push`.

## Going further

- Plot the flowering date of each plant against its tray (`facet_wrap(~ tray)`). Do the trays differ?
- Draw the figure of task 4 in base R with `plot(..., type = "s")` and `lines()`, and compare the effort.
