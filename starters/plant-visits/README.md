# Plant heights at two visits

Module 6 case study of R for Biologists. Five plants were measured on two scheduled visits, 7 days apart; one follow-up measurement is missing. The scripts turn the two raw tables into one tidy table, a figure and a short report. The data are invented for teaching.

## How to rebuild the results

Run these commands from a terminal in this folder (the project root), in this order:

```sh
Rscript --vanilla scripts/check_setup.R   # checks files and packages
Rscript --vanilla scripts/prepare.R       # writes data/derived/plant-visits-long.csv
Rscript --vanilla scripts/figure.R        # writes results/plant-visits.png
quarto render report.qmd                  # writes report.html
```

Expected: 10 scheduled measurements, 9 measured heights, 4 plants with both visits, a mean change of 2 cm, and no change for P05 (missing follow-up).

## Layout

| Path | Contents |
|---|---|
| `data/raw/` | The tables as they arrived. Never edit them. |
| `data/derived/` | Tables made by the scripts; can be deleted and rebuilt. |
| `scripts/` | R scripts, run from the project root. |
| `results/` | Figures made by the scripts. |
| `report.qmd` | The report; its numbers are computed when it is rendered. |

It needs R with the packages `readr`, `dplyr`, `tidyr`, `stringr`, `ggplot2`, `knitr` and `rmarkdown`, and the Quarto command-line tool. On the course server, all of them are in the `r-course` environment.
