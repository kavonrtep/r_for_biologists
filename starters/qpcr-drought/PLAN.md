# Plan: is RD29A induced by drought?

## Question

Are the drought-marker genes *RD29A* and *RAB18* more strongly expressed in *Arabidopsis* plants after 7 days without water than in watered plants, and by how much?

## Inputs

- `data/raw/qpcr_wells.csv`: one row per qPCR well: `well`, `sample`, `gene`, `ct` (cycle threshold). Three technical wells per sample and gene.
- `data/raw/samples.csv`: one row per sample: `sample`, `condition` (`control` or `drought`), `plant`.
- Reference gene: *ACT2*. Control condition: `control`.

## Method

Relative expression by the 2^−ΔΔCt method (Livak and Schmittgen 2001):

1. Average the three technical wells of each sample and gene: one Ct per plant and gene.
2. ΔCt = Ct(target) − Ct(ACT2), per plant.
3. ΔΔCt = ΔCt − mean ΔCt of the control plants, per gene.
4. Fold change = 2^−ΔΔCt.

The unit of replication is the **plant**: 3 control and 3 drought plants. Technical wells measure the pipetting, not the biology.

## Outputs

- `R/fold_change.R`: a function `fold_change(wells, samples, reference = "ACT2", control = "control")` that returns one row per plant and target gene, with columns `sample`, `gene`, `condition`, `dct`, `ddct`, `fold`.
- `scripts/summarise.R`: writes `results/fold_change.csv` (one row per gene and condition: mean fold change, standard error, n) and `results/fold_change.png` (one point per plant, log scale).

## Success criteria

- The toy test `tests/test_fold_change.R` passes. Worked by hand: control ΔCt = 30 − 20 = 10, treated ΔCt = 27 − 20 = 7, ΔΔCt = 7 − 10 = −3, fold change = 2^3 = **8** for the treated sample and **1** for the control.
- The summary has n = 3 plants in every row.
- Control plants average a fold change close to 1.
- *RD29A* goes up under drought (it is a known drought marker); a fold change below 1 means something is wrong.
