# Which guide RNA edits PDS3 best? CRISPR editing from amplicon sequencing

Module 7 assignment of R for Biologists. Allow about 2 hours.

*Arabidopsis* protoplasts were transfected with Cas9 protein and one of three guide RNAs (g1, g2, g3) targeting exon 2 of *PDS3* (phytoene desaturase), or a non-targeting guide (NT) as a control, in three independent transfections each. Three days later, DNA was extracted, the target site was amplified by PCR, and the amplicons were sequenced on two lanes. A counting pipeline reported, for each sample and lane, the number of reads covering the site and the number of those reads with an insertion or deletion (indel) at the cut site. Which guide edits most efficiently?

This time you work as the scientist in charge and a coding agent writes most of the code. You write the plan, the rules and the tests; the agent implements in small steps; you review every change, run the checks and commit. The tasks are in `TASKS.md` and on the course website. The data are simulated for teaching.

## Layout

```text
crispr-editing/
├── README.md         this file; you add the commands and an AI-use statement
├── TASKS.md          what to do
├── PLAN.md           the plan: a template that you complete in task 1
├── AGENTS.md         rules for the agent: you extend them in task 2
├── data/
│   ├── README.md     what each column means
│   └── raw/          amplicon_counts.csv, samples.csv (read-only)
├── review/
│   └── draft_import.R   a draft for the route without an agent (TASKS.md)
├── scripts/
│   └── check_setup.R
└── tests/
    └── test_editing.R   your tests: a template that you fill in in task 3
```

## Commands

Run from this folder:

```sh
Rscript --vanilla scripts/check_setup.R
```

Add the commands that rebuild your results here, in order, with the numbers to expect.

## Software

R 4.5 or later with `dplyr`, `readr`, `ggplot2`, `knitr` and `rmarkdown`, and Quarto (the course environment `r-course` has them). The agent: OpenCode on the course server, with the course configuration and your personal e-INFRA key in `~/.e-infra-key`.
