# Data

## raw/qpcr_wells.csv

One row per well of a 54-well qPCR run: `well` (plate position, A1–F9), `sample` (C1–C3, D1–D3), `gene` (`ACT2`, the reference gene; `RD29A` and `RAB18`, the targets) and `ct` (cycle threshold: the cycle at which the fluorescence crossed the threshold; a lower Ct means more transcript). Each sample and gene was measured in three technical wells.

## raw/samples.csv

One row per sample: `sample`, `condition` (`control`: watered; `drought`: no water for 7 days) and `plant`. Each sample is the rosette of one plant, so there are three biological replicates per condition.

## How the data were made

Simulated for this course, with values typical of a SYBR Green qPCR experiment in *Arabidopsis*: the reference gene near Ct 18–20, technical wells within about 0.2 cycles of each other. *RD29A* and *RAB18* are well-known drought- and ABA-responsive genes.
