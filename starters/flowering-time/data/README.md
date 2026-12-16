# Data

Both files are comma-separated, with a header row. Dates are written as year-month-day.

## raw/flowering.csv

One row per plant; 96 plants, 24 of each line, sown on the same day and distributed at random over four trays.

| Column | Meaning |
|---|---|
| `plant` | plant identifier, F001 to F096 |
| `tray` | tray, T1 to T4 |
| `genotype` | `Col-0`, `FRI`, `FRI flc-3` or `ft-10` |
| `sown` | sowing date |
| `flowered` | date on which the first flower opened; empty if the plant did not flower |
| `leaves` | number of rosette leaves on that day; empty if the plant did not flower |
| `status` | `flowered`, `not flowered` (still vegetative when the experiment ended on 15 July) or `died` |

## raw/temperature.csv

One row per day from 15 March to 15 July: the minimum, maximum and mean air temperature in the greenhouse (°C), as `date`, `tmin`, `tmax` and `tmean`.
