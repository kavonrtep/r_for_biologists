# Drought and RD29A expression: an agent-assisted qPCR analysis

Module 7 case study of R for Biologists. Is the drought-marker gene *RD29A* induced in *Arabidopsis* plants after 7 days without water? The project has a plan, rules for coding agents and a test, but no analysis code yet: you specify and review, and an agent implements. The data are simulated for teaching.

## Layout

```text
qpcr-drought/
├── README.md        this file
├── PLAN.md          the question, inputs, method, outputs and success criteria
├── AGENTS.md        rules that a coding agent reads at the start of every session
├── TASKS.md         what to do
├── data/
│   ├── README.md    what each column means
│   └── raw/         qpcr_wells.csv, samples.csv (read-only)
├── tests/
│   └── test_fold_change.R   the contract, written before the code
└── scripts/
    └── check_setup.R
```

The agent creates `R/fold_change.R` and `scripts/summarise.R`; the scripts write to `results/`, which Git ignores.

## Commands

Run from this folder:

```sh
Rscript --vanilla scripts/check_setup.R        # files and packages
Rscript --vanilla tests/test_fold_change.R     # fails until R/fold_change.R exists and is right
Rscript --vanilla scripts/summarise.R          # once it exists: results/fold_change.csv and .png
```

Expected when everything is right: the tests pass; *RD29A* is about 41 times higher after drought and *RAB18* about 14 times, each the mean of 3 plants.

## Software

R 4.5 or later with `dplyr`, `readr` and `ggplot2` (the course environment `r-course` has them). For the agent: OpenCode with the course configuration on the course server, and your personal e-INFRA key in `~/.e-infra-key`.
