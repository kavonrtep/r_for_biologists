# Variants in four EMS lines

Module 6 case study of R for Biologists. The parent and four lines from an EMS mutagenesis of *Arabidopsis* were sequenced and variants were called; one library failed. The scripts filter the calls, mark the G:C to A:T changes that EMS causes, and turn the result into a figure and a short report. The data are invented for teaching.

## How to rebuild the results

Run these commands from a terminal in this folder (the project root), in this order:

```sh
Rscript --vanilla scripts/check_setup.R   # checks files and packages
Rscript --vanilla scripts/prepare.R       # writes data/derived/variants.csv
Rscript --vanilla scripts/figure.R        # writes results/variants.png
quarto render report.qmd                  # writes report.html
```

Expected: 28 calls, of which 22 pass the filters; 7 variants per EMS line on average, 95% of them G:C to A:T; no data for M04 (library failed).

## Layout

| Path | Contents |
|---|---|
| `data/raw/` | The tables as they arrived. Never edit them. |
| `data/derived/` | Tables made by the scripts; can be deleted and rebuilt. |
| `scripts/` | R scripts, run from the project root. |
| `results/` | Figures made by the scripts. |
| `report.qmd` | The report; its numbers are computed when it is rendered. |

It needs R with the packages `readr`, `dplyr`, `stringr`, `ggplot2`, `knitr` and `rmarkdown`, and the Quarto command-line tool. On the course server, all of them are in the `r-course` environment.
