# Data

Both files are comma-separated, with a header row. Date-times are written as year-month-day hour:minute, in the time zone of the sequencing laboratory.

## raw/barcodes.csv

One row per barcode (library); 96 barcodes, 24 for each extraction method. The extractions were done in four batches of 24, with the methods distributed at random over the batches.

| Column | Meaning |
|---|---|
| `barcode` | barcode, BC01 to BC96 |
| `batch` | extraction batch, B1 to B4 |
| `method` | extraction method: `CTAB + beads` (CTAB, then a clean-up with magnetic beads), `column` (a silica column kit), `CTAB` (CTAB alone) or `quick prep` (a fast crude extraction) |
| `started` | start of the sequencing run |
| `reached` | date-time at which the barcode reached 10× coverage of the genome; empty if it did not |
| `n50_kb` | read N50 of the barcode at that time, in kilobases: half of the sequenced bases are in reads at least this long; empty if 10× was not reached |
| `status` | `reached`, `not reached` (still below 10× when the run ended after 72 hours) or `failed` (the library failed quality control and was not sequenced) |

## raw/run_log.csv

One row per hour of the run, from the start to 72 hours: the minimum, maximum and mean number of active pores during that hour, as `time`, `pores_min`, `pores_max` and `pores_mean`. After 24 and 48 hours the flow cell was washed and reloaded, which frees blocked pores.
