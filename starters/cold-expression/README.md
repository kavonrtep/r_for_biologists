# Cold response in an expression array

Module 4 assignment of R for Biologists. Allow about 2 hours.

*Arabidopsis* plants that are moved to a few degrees above zero switch on a well-known set of genes within hours: first the CBF transcription factors, then the COR genes they activate. You receive an expression table from such an experiment, laid out the way array software exports it: one row per probe, a signal column and a detection-call column for every sample, control probes mixed in with the genes, and the sample information packed into the column names. Your task is to turn it into a tidy table with the tidyverse, join the sample sheet and the probe annotation with a row-count check at every step, find the cold-responsive genes, and check the result against the known markers.

Check that the project is complete from a terminal in this folder:

```sh
Rscript --vanilla scripts/check_setup.R
```

It prints "The data are present: 400 probes in 12 samples." Then read `TASKS.md` and `data/README.md`. Write your code in `scripts/cold.R` and your notes in `notes.md`. Never edit the files in `data/raw/`. Commit as you go and hand in with `git push`.

The data are simulated for teaching.
