# Data

The two raw files arrived in the top folder of the project. Task 2 moves them here, to `data/raw/`; never edit them.

## wells.csv

One row per ddPCR well: `well` (plate and position, for example `P1-A01`), `sample` (DNA sample, S01–S36), `nuclear` and `plastid` (concentration of the nuclear reference gene and of the plastid gene, copies per µl of reaction). The plastid gene was measured in a 1:200 dilution of the same DNA, and its concentration is already multiplied back by 200. A failed well (too few droplets) was written as `0` in both columns; one nuclear value is missing (empty).

## samples.csv

One row per DNA sample, which is one plant: `sample`, `plate` (P1–P3, the three ddPCR plates), `accession` (*Arabidopsis* accession) and `age_days` (age of the leaf when it was harvested, in days after it emerged: 14, 21 or 28).

## How the data were collected

Four *Arabidopsis* accessions were grown together. Leaf 5 of each plant was harvested 14, 21 or 28 days after it emerged, three plants for each accession and age (36 plants), and DNA was extracted from each leaf. Every DNA sample was measured in four ddPCR wells (technical replicates), with assays for a plastid gene and for a single-copy nuclear gene. The ratio of the two concentrations is the number of plastid genome copies per nuclear genome. Each plant was harvested and extracted separately, so the plant, not the well, is the replicate. Each plate holds one plant of every accession and age. The data are simulated for this course.
