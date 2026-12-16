# Data

The two raw files arrived in the top folder of the project. Task 2 moves them here, to `data/raw/`; never edit them.

## spad_readings.csv

One row per reading: `plot` (plot code, F01–F36), `plant` (1–5, the plant measured in that plot) and `spad` (SPAD-502 chlorophyll meter reading, unitless). A failed reading was written as `0`; one reading is missing (empty).

## plots.csv

One row per field plot: `plot`, `block` (B1–B3, the three blocks of the field), `line` (wheat line) and `nitrogen` (nitrogen applied, kg N/ha: 0, 60 or 120).

## How the data were collected

Four wheat lines were grown at three nitrogen rates, with three plots of each combination (36 plots). At flowering, the flag leaf of five plants in every plot was measured with a SPAD meter, which estimates the chlorophyll content from the light transmitted through the leaf. The nitrogen rate was applied to the whole plot, so the plot, not the plant, is the replicate. The data are simulated for this course.
