# Data dictionary

Both files are invented for teaching.

## raw/plate_layout.tsv

Tab-separated, with a header. One row per plate.

| Column | Meaning |
|---|---|
| plate_id | Plate identifier, two characters, "01" to "12" |
| line | Arabidopsis line: Col-0 (wild type), abi1-1, aba2-1 |
| treatment | mock, or ABA (1 µM abscisic acid) |
| sown | Number of seeds sown on the plate |

## raw/germination_counts.csv

Comma-separated, exported from a spreadsheet. Three description lines precede the header. One row per plate and scoring, with these columns:

| Column | Meaning |
|---|---|
| plate | Plate identifier (the spreadsheet stored it as a number) |
| day3, day5 | Number of germinated seeds on days 3 and 5 |
| note | Free-text remarks |

A `-` means that the plate was not scored. If a plate appears more than once, the later row is a recount and replaces the earlier one.
