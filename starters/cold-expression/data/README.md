# Data

All three files are comma-separated text with a header row. They are simulated for teaching.

## `raw/cold_array.csv`

One row per probe: 390 gene probes (`P0001_at` to `P0390_at`) and 10 control probes, whose names start with `AFFX`. Control probes measure spike-in RNA and housekeeping genes; they are used to check the array, not to study genes.

For each of 12 samples there are two columns:

- `<sample>`: the signal, a positive number on a linear scale (not logged);
- `<sample>_call`: the detection call made by the array software: `P` (present), `M` (marginal) or `A` (absent, the signal is not distinguishable from background).

Sample names have the form `condition_time_replicate`, for example `cold_24h_r2`: plants kept at 22 °C (`control`) or moved to 4 °C (`cold`), harvested 6 or 24 hours later, three biological replicates each.

## `raw/samples.csv`

One row per sample: `sample` (the name used in the array columns), `rna_batch` (the day the RNA was extracted) and `rin` (RNA integrity number, from 1, completely degraded, to 10, intact). Samples with a RIN below 7 should not be used.

## `raw/probe_annotation.csv`

The genes each probe measures: `probe_id`, `gene` and `description`. Most probes measure one gene. Some probes match two similar genes and therefore have two rows. Control probes are not annotated. Six of the genes are well-known cold markers, listed by their usual names: *CBF1*, *CBF3*, *COR15A*, *COR47*, *KIN1* and *RD29A*. The other genes have placeholder names (`gene0001` and so on).

Do not edit these files. Write everything you derive to `results/`.
