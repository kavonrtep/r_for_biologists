# Concept inventory

Status: approved by the instructor on 14 December 2026, including the levels for modules 01–03.

**Levels revised on 18 December 2026.** The course review of that date found the required independent study at 42–61 hours against the 40 allowed, with the heaviest weeks near the capstone. Eighteen concepts were moved from **W** to **R** so that the required reading route through each Concepts guide is genuinely short: no module now has more Write sections than Read ones. Nothing was removed; every concept is still explained and still examined at its new level. The affected rows are 01 atomic types, recycling, summary functions and getting help; 02 lists, matrices, text file formats and string basics; 03 vectorised alternatives, the apply family and running a script from the terminal; 04 tidy data principles, arrange/distinct/count and stringr; 05 base distribution plots and themes; 06 clean-session reproducibility; 08 rank and count tests; 10 subsetting GRanges. The module 01–03 levels therefore differ from the approved set and need the instructor's confirmation. Later modules' levels are reviewed when each module is written. This inventory is the content baseline required by [PRD section 5.3](../PRD_R_for_Biologists.md#53-concept-inventory-and-coverage-parity). Each module's Concepts guide MUST cover every concept marked **W** or **R**. It SHOULD mention each **A** concept with a pointer to where it is explained.

## How to read this inventory

### Competency levels

Students later rely more on coding agents, so the course distinguishes concepts a student must *write* from concepts they must *understand*. Every concept is still explained in the Concepts guide. The level determines practice and assessment.

| Level | Student can… | Taught with | Assessed by |
|---|---|---|---|
| **W** · write | Write the code from memory or documentation without assistance, predict its result, and debug it. | Explanation, runnable example, several manual exercises. | Independent no-AI practical. |
| **R** · read and explain | Explain what the code does and why, predict output and object shape, spot a wrong assumption, and make a small modification. Writing it from scratch is not required. | Explanation, annotated runnable example, prediction and code-reading exercises, review of generated code. | Code review, debugging, project defense. |
| **A** · aware | Say what the concept is for, when it applies, and where to find out more. Recognise it in someone else's code. | Short explanation with an example or diagram, plus a reference link. | Project decisions and defense questions. |

### Current status

The **Now** column records what the current lesson draft does (lessons dated 14 December 2026). It is based on reading lessons 1, 3 and 8 in full and a text search of all lessons, exercises, references and projects. Recheck it when each module is rewritten.

| Mark | Meaning |
|---|---|
| ✓ | Explained with a worked example. |
| ◐ | Used or mentioned, not taught as a concept. |
| — | Absent. |

### Legacy source abbreviations

Paths refer to [kavonrtep/r_intro](https://github.com/kavonrtep/r_intro) at commit `a8ba234`.

| Code | Legacy material |
|---|---|
| L01 | `01_Introduction/notes/R_fundamentals`, `Intro_slides`, `Rstudio.md`, `Assignment_1` |
| L02 | `02_Data_Import_Export/notes/data_import_export`, `Assignment_1` |
| L03 | `03_Control_Apply/notes/control_structures`, `Assignment_2`, `Assignment_3` |
| L04 | `04_Base_Graphics/notes/base_graphics`, `04_Assignment_1` |
| L05 | `05_ggplot2/notes/ggplot2_graphics`, `Assignment_5_ggplot2` |
| L06 | `06_DESeq2/notes/deseq2`, `Assignment_7` |
| L07 | `07_Tidyverse/notes/tidyverse`, `tidyverse_example`, `Assignment_4` |
| L08 | `08_RMarkdown_CLI/notes/rmarkdown_quarto`, `command_line_scripts`, `Assignment_5` |
| L09 | `09_Biostrings/notes/Biostrings_BSgenome`, `Biostrings_example1`, `Biostrings_example2` |
| L10 | `10_GenomicRanges/notes/GenomicRanges`, `Assignment_8` |
| L11 | `11_Genomic_Visualization/notes/Genomic_Data_Visualization` |
| L12 | `12_Phylogenetics/notes/Phylogenetics`, `Assignment_6`, `Assignment_7_v1` |
| LP | `Proteome_analysis_project/notes/agentic_coding_intro`, `agentic_coding_security_slides`, `AGENTS.md` |
| LX | `Example_projects/SARS-CoV_*` |

## Proposed course structure

The course has a **core track** of 12 taught modules and an **extension track** of self-study modules that students take after the core track or alongside their capstone.

| # | Slug | Module | Part | Replaces current draft | Legacy |
|---|---|---|---|---|---|
| 01 | `r-fundamentals` | R, objects and vectors | Foundations | 01 | L01 |
| 02 | `data-structures` | Data structures, files and import | Foundations | 02 | L01, L02 |
| 03 | `functions-testing` | Control flow, functions, iteration and testing | Foundations | 03 | L03 |
| 04 | `data-wrangling` | Tidy data and the tidyverse | Data analysis | 04 | L07 |
| 05 | `visualization` | Scientific graphics | Data analysis | 05 | L04, L05 |
| 06 | `reproducible-projects` | Projects, Git, the command line and reports | Research computing | parts of 06, 09 | L08, LP |
| 07 | `agentic-development` | Working with coding agents | Research computing | parts of 12 | LP, LX |
| 08 | `statistics` | Statistics and exploratory multivariate analysis | Data analysis | parts of 06, 09 | L06 |
| 09 | `sequence-analysis` | Bioconductor and biological sequences | Bioinformatics | 07 | L09 |
| 10 | `genomic-ranges` | Genomic intervals and annotation | Bioinformatics | 08 | L10 |
| 11 | `r-packages` | R packages | Research software | 10 | L08 (assembly task) |
| 12 | `shiny` | Interactive applications with Shiny | Research software | 11 | new |
| — | `capstone` | Capstone project and defense | Project | 12 | LP, LX |

| # | Slug | Extension module | Legacy |
|---|---|---|---|
| E1 | `rna-seq` | Differential expression with DESeq2 | L06 |
| E2 | `phylogenetics` | Phylogenetic trees with ape, treeio and ggtree | L12, LX |
| E3 | `genomic-visualization` | Genome tracks, heatmaps and interaction plots | L11 |
| E4 | `git-collaboration` | GitHub, branches, pull requests and continuous integration | new |
| E5 | `workflows` | Pipelines with targets, caching and dependency graphs | new |
| E6 | `functional-programming` | purrr, list-columns and iteration at scale | L03 (apply) |
| E7 | `how-r-works` | Environments, scoping, S3 and S4 classes, lazy evaluation | L09 (S4) |
| E8 | `large-data` | Large tables with Arrow, DuckDB or data.table; profiling | new |
| E9 | `advanced-shiny` | Modules, testing and Shinylive deployment | new |
| E10 | `single-cell` | Single-cell RNA-seq with SingleCellExperiment, scater and scran | new |

The instructor approved this order on 14 December 2026. The capstone defense is a separate session after module 12. Extension modules E1, E2 and E4 are written first.

## Cross-cutting threads

These threads run through every module. Each module's Concepts guide includes the thread items listed for it, so infrastructure and agent literacy grow alongside R.

| Thread | 01 | 02 | 03 | 04–05 | 06 | 07 | 08–10 | 11–12 |
|---|---|---|---|---|---|---|---|---|
| Files, paths and the terminal | Project folder; the console, script and terminal are different places | Working directory; relative and absolute paths; file formats | Running a script with `Rscript` | Reading and writing outputs to `results/` | **Full treatment**: shell navigation, paths, exit codes, arguments | Agent tool access to the filesystem | Large external files, indexes | Package files; app directories |
| Git | First commit (concept: snapshot) | Commit after each change | Diff before commit | Small commits | **Full treatment**: model, history, restore, branches, remotes, `.gitignore` | Reviewing agent diffs; reverting | Routine | Package history |
| Reproducibility and environments | Scripts over console history | Saving clean data; never editing raw data | Clean-session runs | Rendered output from source | **Full treatment**: library paths, `renv`, Conda, `sessionInfo()` | Pinning what the agent installs | Bioconductor releases | `DESCRIPTION` dependencies |
| Testing and validation | Predict, then check | Validate import (types, keys, NA) | `stopifnot()`, boundary tests | Row counts, join audits | Checks in scripts | Tests as the agent's contract | Hand-checked toy data | `testthat`; app tests |
| Agent use | Mode 0–1; asking for explanations | Mode 1 | Mode 1–2: compare implementations | Mode 2 | `AGENTS.md` as project context | **Full treatment** | Mode 2–3 with audits | Mode 3 with review |

## Module inventories

### 01 · R, objects and vectors

Question thread: when did a bacterial culture first exceed a threshold optical density?

Written in the full module contract and approved by the instructor on 15 December 2026 (B22) ([review note](reviews/module-01.md)). Legacy L01 also introduced factors, lists, matrices and data frames; these are covered in module 02, as planned.

| Concept | Level | Now | Legacy | Notes |
|---|---|---|---|---|
| What R is; R vs Positron; console vs script vs terminal | R | ✓ | L01 | Covered with a table of the panes. Add a labelled screenshot of the remote Positron window once the server is tested. |
| Working on the course server: local vs remote window, where files and R run, connecting with Positron Remote SSH | A | ✓ | — | The setup page covers the steps; the concept is explained in 06. Replaces the earlier remote desktop. |
| Expressions, evaluation and printing; `[1]` index | W | ✓ | L01 | |
| Arithmetic operators, precedence, built-in math functions (`sqrt`, `log`, `exp`, `round`, `abs`) | W | ✓ | L01 | Natural vs base-10 log is a common error. |
| Objects and assignment; naming rules; comments | W | ✓ | L01 | |
| Atomic types: double, integer, character, logical; `typeof()`, `class()` | R | ✓ | L01 | |
| Implicit and explicit coercion (`as.numeric("1,5")` → NA with a warning) | W | ✓ | L01 | A frequent source of silent errors. Link to the data import problems in 02. |
| Vectors: `c()`, `length()`, `:`, `seq()`, `rep()` | W | ✓ | L01 | |
| Vectorised arithmetic and recycling, including the warning | R | ✓ | L01 | |
| Positional, negative, logical and name-based indexing | W | ✓ | L01 | |
| Comparison and logical operators (`==`, `!=`, `&`, `|`, `!`, `%in%`) | W | ✓ | L01, L03 | |
| Summary functions (`sum`, `mean`, `median`, `sd`, `min`, `max`, `range`, `which`, `which.max`) | R | ✓ | L01 | |
| Missing values: `NA`, `is.na()`, `na.rm`, NA propagation; `NULL`, `NaN`, `Inf` | W | ✓ | L01, L02 | Introduced in 01 and used in 02. |
| Function calls: arguments by position and name, defaults | W | ✓ | L01 | |
| Getting help: `?`, `help.search`, examples, vignettes, reading a help page | R | ✓ | L01 | Teach how to read the Usage, Arguments and Value sections. |
| Packages: install vs load, `library()`, `pkg::fun()`, CRAN vs Bioconductor | R | ✓ | L01 | |
| Reading error and warning messages | W | ✓ | L01 | Use deliberately broken examples. |
| A first plot with `plot()` | W | ✓ | L01 | Base plotting is convenient for quick checks; covered properly in 05. |
| *Thread:* project folder, first Git commit as a snapshot; clone, push and pull to hand in assignments | A | ✓ | LP | Explained briefly in the Concepts guide; the first class demonstrates cloning the assignment repository, and the assignment is handed in with `git push`. Full treatment in 06. |

### 02 · Data structures, files and import

Question thread: do sample identities survive import, cleaning and export?

Written in the full module contract on 15 December 2026 (B23) and waiting for the instructor's review ([review note](reviews/module-02.md)). Covers the factors, lists, matrices and data frames from legacy L01. Legacy base-plot examples are reduced to one box plot; base graphics are taught in module 05. On 17 December 2026 the examples were changed to molecular biology (luciferase reporter case study, T-DNA genotyping assignment), keeping every teaching problem.

| Concept | Level | Now | Legacy | Notes |
|---|---|---|---|---|
| Factors: levels, order, reference level, `droplevels`, factor-to-number pitfall | W | ✓ | L01 | Reference level matters later in 08 and E1. |
| Lists: creation, `[` vs `[[` vs `$`, nesting, `str()` | R | ✓ | L01 | |
| Matrices: creation, `dim`, `[i, j]`, `apply` preview, `t()`, matrix arithmetic, row and column names | R | ✓ | L01 | `apply()` and `sweep()` named as a preview; taught in 03. CPM example with `t()`. Needed for count matrices in 08, 09 and E1. |
| Data frames: columns as vectors, `$`, `[i, j]`, logical row selection, adding columns, `nrow`/`ncol`, `subset()` | W | ✓ | L01 | |
| Tibbles vs data frames | A | ✓ | L02 | |
| Inspecting data: `str`, `summary`, `head`, `table`, `unique`, `dim`, `names` | W | ✓ | L01, L02 | |
| Text file formats: TSV, CSV, delimiters, headers, quoting, decimal marks, comment lines | R | ✓ | L02 | Quoting is mentioned only through `quote = FALSE` on export. |
| `read.table` family: `sep`, `header`, `stringsAsFactors`, `na.strings`, `col.names`; what goes wrong with wrong settings | W | ✓ | L02 | Four wrong-settings examples with their symptoms. |
| `readr` equivalents and column specifications | R | ✓ | L07 | Live examples, including `problems()`. |
| Excel files (`readxl`) | A | ✓ | L02 | With the gene-name-to-date problem. |
| Headerless biological formats (BED as a first example) | R | ✓ | L02 | Prepares for 10. |
| Missing data: finding, counting, `complete.cases`, removing vs keeping | W | ✓ | L02 | |
| Export: `write.csv`/`write.table`/`write_tsv`; `saveRDS`/`readRDS` | W | ✓ | L02 | Round trip shows what CSV loses. |
| Identifiers and keys: uniqueness, duplicates, whitespace and case | W | ✓ | — | Also `setdiff()`, `%in%`, `sprintf()` padding; `match()` at Read level in the assignment. |
| Sorting and ordering (`order`, `sort`, `rev`) | W | ✓ | L01 | |
| String basics: `paste`, `paste0`, `nchar`, `toupper`, `substr` | R | ✓ | L01, L03 | Also `trimws()` and `sprintf()`. |
| *Thread:* working directory, relative vs absolute paths, `getwd()`, project-root convention | W | ✓ | L01 (Rstudio.md) | The cause of most beginner import errors. |
| *Thread:* raw data is read-only; derived data goes in `results/` | R | ✓ | LP | Layout `data/raw`, `data/derived`, `results`. |

### 03 · Control flow, functions, iteration and testing

Question thread: does a threshold rule behave correctly at its boundary and on every sample?

Written in the full module contract on 15 December 2026 (B24) and waiting for the instructor's review ([review note](reviews/module-03.md)). The legacy per-gene expression assignment becomes the case study (salt-treated *Arabidopsis* roots instead of the legacy gender comparison); the legacy CpG island exercise and assignment become the module assignment. The legacy heatmap and histogram are left to module 05.

| Concept | Level | Now | Legacy | Notes |
|---|---|---|---|---|
| `if`, `else if`, `else`; single vs vectorised conditions; `ifelse()` | W | ✓ | L03 | |
| `&&`/`||` vs `&`/`|` | R | ✓ | L03 | |
| `for` loops: `seq_along`, preallocation, accumulating results | W | ✓ | L03 | |
| `while`, `repeat`, `break`, `next` | R | ✓ | L03 | |
| Nested loops (e.g. sliding windows over a sequence) | R | ✓ | L03 | Legacy CpG island exercise; the assignment scans a contig. |
| Vectorised alternatives to loops and why they are faster | R | ✓ | L03 | |
| The apply concept: applying one function to each element, row or group | R | ✓ | L03 | Explain the concept thoroughly. Present tidyverse equivalents (grouped `summarise`, `across`, purrr `map`) as the preferred style from 04 onward. |
| Writing functions: arguments, defaults, return values, explicit `return()` | W | ✓ | L03 | |
| Scope: local variables, function environment, why globals are risky | R | ✓ | L03 | |
| Input validation: `stopifnot`, `stop`, `warning`, `match.arg` | W | ✓ | — | |
| Handling errors: `tryCatch` | A | ✓ | — | |
| Debugging: reading errors, `print` tracing, `traceback()`, `browser()`, IDE breakpoints | R | ✓ | L03 | Reading error messages is W (module 01). The debugging tools are not examined without AI. |
| Tests: expected values computed independently, boundary and empty cases | W | ✓ | — | A strength of the current draft. |
| Timing code: `system.time()` | A | ✓ | L03 (Assignment_3) | |
| Applying functions to expression data (per-gene statistics) | R | ✓ | L03 | The case study: one t-test per gene with `apply()`. |
| *Thread:* run a script with `Rscript --vanilla`, see output in a terminal | R | ✓ | L08 | |
| *Thread:* ask a tutor to explain, not solve; compare two implementations | R | ✓ | LP | |

### 04 · Tidy data and the tidyverse

Question thread: which plants were measured at which visit, and does joining to metadata change the row count?

Written in the full module contract on 16 December 2026 (B25) and waiting for the instructor's review ([review note](reviews/module-04.md)); on 17 December 2026 the case study became SNP genotypes and expression in 48 accessions, replacing the drought experiment described below. The legacy worked example on the Golub leukaemia array (call columns, control probes, reshaping signals and calls, joining annotation) becomes the model for the assignment, with simulated *Arabidopsis* cold-stress data; the case study is a new drought experiment with three tables. The legacy heatmaps and ggplot2 figures are left to module 05; this module uses simple base R plots of the data.

| Concept | Level | Now | Legacy | Notes |
|---|---|---|---|---|
| Tidy data principles; wide vs long | R | ✓ | L07 | |
| The tidyverse as a set of packages; tibbles | R | ✓ | L07 | |
| Pipes: native `|>` vs `%>%`; reading a pipeline step by step | W | ✓ | L07 | |
| `select` and helpers (`starts_with`, `contains`, `-`) | W | ✓ | L07 | |
| `filter` with multiple conditions, `%in%`, NA behaviour | W | ✓ | L07 | |
| `mutate`, `if_else`, `case_when` | W | ✓ | L07 | |
| `arrange`, `distinct`, `count`, `slice_*` | R | ✓ | L07 | |
| `group_by` + `summarise`; `.by`; grouped `mutate`; `ungroup` | W | ✓ | L07 | |
| `across()` for several columns | R | ✓ | — | |
| `pivot_longer`, `pivot_wider`; `separate_wider_*`, `unite` | W | ✓ | L07 | |
| Joins: left, inner, full, anti; keys; cardinality and row-count audits; `relationship` argument | W | ✓ | L07, L06 | Anti-join as a validation tool in the Concepts guide, case study and assignment. |
| Base `merge()` for comparison | A | ✓ | L06 | |
| stringr: detect, replace, extract, split, pad | R | ✓ | L07 | |
| Regular expressions: `.`, anchors, classes, quantifiers, alternation, escaping, `\\d`, `\\w` | R | ✓ | L07 | Every legacy regex example has a counterpart. |
| Dates with lubridate | R | ✓ | L05 (Assignment) | |
| Base R equivalents of each verb | R | ✓ | L01, L02 | Translation table and a practice exercise. |
| Worked real-data pipeline (expression probes: filter, flag controls, summarise, reshape, join annotation) | R | ✓ | L07 | The assignment follows the legacy `tidyverse_example` pipeline on simulated data. |

### 05 · Scientific graphics

Question thread: what does each mark on a plot represent, and does the figure show the observations behind a mean?

Written in the full module contract on 16 December 2026 (B26) and waiting for the instructor's review ([review note](reviews/module-05.md)). Legacy L04 (base graphics) and L05 (ggplot2) are merged into one module; since 17 December 2026 the Concepts guide uses yeast DNA-repair mutant growth curves and colony sizes. The legacy ChickWeight growth curves become yeast growth curves; the outbreak time series of the ggplot2 assignment becomes the time axis and the cumulative curve of libraries reaching 10× in the nanopore-run assignment; the case study (γH2AX in root nuclei, pseudoreplication) is new. The legacy gene-density exercise from a BED file is left to module 10 (genomic intervals).

| Concept | Level | Now | Legacy | Notes |
|---|---|---|---|---|
| Choosing a plot for a question and a data type | R | ✓ | L04, L05 | Table of questions and plot types; what one mark represents. |
| Base graphics: `plot` types, `points`, `lines`, `abline`, `legend`, `text` | W | ✓ | L04 | Includes `type = "h"` (legacy ChIP-seq signal) and `type = "n"` with lines per plant (legacy ChickWeight). |
| Base `hist`, `boxplot` (formula input), `stripchart`, `barplot` | R | ✓ | L04 | Bins changing the impression; strip chart over a box plot; bars only for counts. |
| Base layout and parameters: `par(mfrow)`, `layout`, `col`, `pch`, `cex`, `lty`, `log`, limits | R | ✓ | L04 | Saving and restoring `par()`. |
| Grammar of graphics: data, aesthetics, geoms, stats, scales, coordinates, facets, themes | W | ✓ | L05 | |
| Mapped vs fixed aesthetics | W | ✓ | L05 | The colour-that-is-not-blue error, an exercise and a slide. |
| Geoms: point, line, col vs bar, boxplot, violin, histogram, density, jitter, smooth | W | ✓ | L05 | Lines need `group`; layers with their own `data`. |
| Statistical layers: `geom_smooth` methods, summary statistics, error bars | R | ✓ | L05 | SD vs SE vs CI; `stat_summary(mean_se)`. |
| Scales: continuous, log, colour (viridis, manual), dates | W | ✓ | L05 | Okabe–Ito and named manual colours; `scale_x_date()` in the assignment. |
| Facets: `facet_wrap`, `facet_grid`; free scales | W | ✓ | L05 | |
| Coordinates: `coord_flip`, `coord_cartesian` vs filtering limits | R | ✓ | L05 | Audit case in the Concepts guide, the case study, an exercise and a slide. |
| Themes and labels: built-in themes, `theme()`, `labs()` | R | ✓ | L05 | |
| Combining plots (patchwork or `grid.arrange`) | R | ✓ | L05 | patchwork taught; `grid.arrange()` named for older code. |
| Export: `ggsave`, `png`/`pdf` devices, bitmap vs vector, size and resolution | W | ✓ | L04, L05 | Journal column widths; an exercise reads the saved PDF page size. |
| Heatmaps (`pheatmap` or `geom_tile`) | R | ✓ | L06, L07 | `geom_tile()` in the Concepts guide; `pheatmap` named for modules 8 and E1. |
| Interactive plots (plotly) | A | ✓ | L06 | |
| Honest figures: showing observations and variability, misleading axes, colour accessibility | R | ✓ | — | Plus pseudoreplication and the right *n* (case study); censored observations (assignment). |

### 06 · Projects, Git, the command line and reports (infrastructure module)

Built 16 December 2026 ([review note](reviews/module-06.md)); on 17 December 2026 the case study became a variant-calling report of EMS lines and the assignment a ddPCR copy-number project, to fit the students' molecular biology and genomics specialisation. Question thread: can someone else, or you in six months, rerun this analysis from a clean copy and get the same figure?

| Concept | Level | Now | Legacy | Notes |
|---|---|---|---|---|
| Project layout: `data/raw`, `data/derived`, `R/`, `scripts/`, `results/`, `README` | W | ✓ | LP | |
| The shell: what a terminal is; `pwd`, `ls`, `cd`, `mkdir`, `cp`, `mv`, `rm`; absolute vs relative paths; `~`; tab completion | W | ✓ | — | Prerequisite for agents, Git and CLI scripts. |
| Programs, arguments, standard output and error, exit codes; `PATH` | R | ✓ | L08 | |
| SSH: client and server, key pairs and passphrases, `authorized_keys`, `~/.ssh/config`, host fingerprints; creating your own key on each device; port forwarding to preview an app | R | ✓ | — | Students replace the instructor-issued key with their own. Also used for GitHub in E4 and for HPC clusters. |
| Git model: working tree, staging area, commit, history as snapshots; what a hash is | R | ✓ | LP | Explain with a diagram. |
| Git commands: `status`, `add`, `commit`, `log`, `diff`, `restore`, `show` | W | ✓ | LP | |
| Writing good commit messages; small commits | W | ✓ | LP | |
| `.gitignore`; what not to commit (data, secrets, outputs) | W | ✓ | — | |
| Branches and merging (concept); remotes, `clone`, `push`, `pull` | R | ✓ | — | Students have cloned, pushed and pulled assignment repositories since module 01; 06 explains the model behind it. Full workflow is in E4. |
| GitHub: connecting an account with your own SSH key; a private repository shared with the instructor for the capstone | W | ✓ | — | Students registered before module 01. |
| Recovering from mistakes: undo a change, go back to a commit | R | ✓ | — | |
| Command-line R scripts: `Rscript`, shebang, `commandArgs()`, `optparse`, validating arguments, writing outputs, progress messages | W (`commandArgs`), R (`optparse`) | ✓ | L08 | |
| Quarto: YAML header, Markdown, code chunks, chunk options, inline code, figures, tables (`kable`), rendering, caching | W | ✓ | L08 | |
| Quarto from the command line; parameters | R | ✓ | L08 | |
| R library paths; where packages live; `sessionInfo()` | R | ✓ | — | |
| `renv`: init, snapshot, restore; what the lockfile does and does not pin | R | ✓ | — | |
| Conda environments for R and system tools | A | ✓ | — | Matches the course setup. |
| Clean-session reproducibility; no `setwd()`, no `rm(list = ls())`; avoid saving the workspace | R | ✓ | — | |
| *Thread:* `AGENTS.md` and README as project context for people and agents | R | ✓ | LP | |

### 07 · Working with coding agents

Built 17 December 2026 ([review note](reviews/module-07.md)). Question thread: how do you get a correct analysis from an agent and prove that it is correct?

| Concept | Level | Now | Legacy | Notes |
|---|---|---|---|---|
| What a coding agent is: language model, context window, tools, the agent loop | R | ✓ | LP | Mermaid diagram of the loop in the Concepts guide and slides. |
| Assistance modes and why the course uses them | R | ✓ | — | |
| Specification-driven vs "vibe" coding; anatomy of a plan (question, inputs, outputs, steps, success criteria) | W | ✓ | LP | |
| Decomposing work into small, checkable steps | W | ✓ | LP | |
| Rules files (`AGENTS.md`): code style, data rules, workflow | W | ✓ | LP | |
| Context management: what the agent can see; the attention curve and why long sessions degrade | R | ✓ | LP | Explained in words with a source (Liu et al. 2024); the legacy figures are not reused. |
| Tests as the contract; writing expected values before the code | W | ✓ | LP | |
| Reviewing agent output: reading diffs, running checks, hallucinated functions and arguments, silent logical errors | W | ✓ | LP | |
| When to stop and replan | R | ✓ | LP | |
| Security: what an agent can do on your machine; prompt injection; secrets; permissions; sandboxing | R | ✓ | LP (security slides) | With the course OpenCode permission rules. |
| Data privacy and what you may send to a model provider | R | ✓ | — | |
| Disclosing AI use; keeping a decision log | W | ✓ | — | |
| Why learning R still matters with agents | R | ✓ | LP | |
| Worked case: an end-to-end agent-assisted mini project with a planted error to catch | R | ✓ | LP, LX | qPCR case study (reconstructed session, three planted problems); CRISPR amplicon assignment with data traps and a prompt injection. |
| Running OpenCode on the course server: starting in the project folder, Build and Plan agents, `@file`, `/undo`, `/new`, answering permission requests | W | ✓ | LP | Added 17 December 2026 with [decision 0005](decisions/0005-coding-agent.md). |

### 08 · Statistics and exploratory multivariate analysis

Question thread: is the observed difference larger than replicate-to-replicate variation, and how should it be reported?

Built on 17 December 2026 ([decision 0006](decisions/0006-genomics-focus-modules-8-12.md), [review](reviews/module-08.md)): simulated qPCR, reporter, foci and segregation examples in the Concepts guide; a 160-cell slice of the real root-tip single-cell subset for normalisation, distances, clustering, heatmaps and PCA; a simulated heat-stress RNA-seq case study with a partly confounded library batch; and the full root-tip subset in the assignment. The two first-draft lessons were merged into one hub. Their extras moved: the DESeq2 count example (`examples/plant-counts`) belongs to E1, the tree-tip metadata example to E2, and the command-line PCA script (`examples/field-traits`) repeats module 6; the folders stay in the repository. k-means was added (R).

| Concept | Level | Now | Legacy | Notes |
|---|---|---|---|---|
| Experimental design: unit of observation, biological vs technical replicates, pairing, confounding | R | ✓ | L06 | qPCR wells vs plants; batch in the case study |
| Descriptive statistics and distributions; checking with plots | W | ✓ | — | |
| Sampling variability, standard error, confidence intervals | R | ✓ | — | Coverage simulated |
| Hypothesis tests in R: `t.test`, paired and unpaired | W | ✓ | — | |
| Rank and count tests: `wilcox.test`, `chisq.test`/`fisher.test` | R | ✓ | — | Demoted from W on 18 December 2026 to reduce the module's required load. |
| Effect sizes vs p-values | R | ✓ | — | |
| Formula interface (`y ~ x`) | W | ✓ | — | |
| Linear models: `lm`, `summary`, coefficients, factors and reference levels, `anova` | R | ✓ | — | Reporter genotype × treatment |
| Model diagnostics: residual plots, assumptions, influential points | R | ✓ | — | |
| Correlation and its limits | R | ✓ | — | MYB36 and CASP1 across and within cell types |
| Multiple testing: family-wise error vs FDR; `p.adjust` | W | ✓ | L06 | p-value histograms |
| Simulation to understand a method (`set.seed`, `rnorm`, `sample`) | R | ✓ | — | |
| Distance matrices, hierarchical clustering, heatmaps | R | ✓ | L06, L07 | Ward vs average linkage; k-means |
| PCA: centring, scaling, `prcomp`, scores vs loadings, variance explained; MDS | R | ✓ | L06 | Batch effect on PC1 in the case study |
| Tidy model output (`broom`) | A | ✓ | — | |
| Reporting statistics in a Quarto report | W | ✓ | L08 | |
| Normalisation for library size and log transformation of expression data (mean–variance relationship) | R | ✓ | L06 | Added: legacy VST motivation; DESeq2's VST itself is in E1 |

### 09 · Bioconductor and biological sequences

Question thread: where in a sequence is the signal, and would you notice if the answer were on the other strand?

Built on 18 December 2026 ([decision 0006](decisions/0006-genomics-focus-modules-8-12.md), [review](reviews/module-09.md)): a Concepts guide that runs Biostrings in the browser from `bioc.r-universe.dev`; a case study comparing the GC profile around transcription start sites in two simulated genomes, with the Ensembl/UCSC name mismatch and a strand fault that halves the finding; and a CRISPR guide-design assignment (PAM search on both strands, GC and off-target filters, frameshift check with `translate()`) that revisits the three guides of module 7. Added beyond the legacy material: the denominator audit for ambiguous bases, the four-fault checklist for sequence code written by an assistant, and the reading-frame argument for knockouts. The data are generated by `data-raw/module-09/`.

| Concept | Level | Now | Legacy | Notes |
|---|---|---|---|---|
| What Bioconductor is; release cycle; `BiocManager::install`, version matching | R | ✓ | L09 | Plus the two course environments |
| S4 objects: classes, slots, accessors, methods and generic functions; why not `$` or `@` | R | ✓ | L09 | `genes$width` returns NULL rather than erroring |
| Finding help: vignettes, `browseVignettes`, `showMethods`, `?"function,Class-method"` | W | ✓ | L09 | |
| `DNAString`, `DNAStringSet`, `AAString`; `width`, `length`, `names`, indexing | W | ✓ | L09 | `[` vs `[[`; `length()` on a set |
| Sequence operations: `reverseComplement`, `translate`, `subseq` | W | ✓ | L09 | Frames, `GENETIC_CODE`, fuzzy codons, the truncation warning |
| Composition: `alphabetFrequency`, `letterFrequency`, k-mers (`oligonucleotideFrequency`), sliding windows | W | ✓ | L09 | Denominator with `N`; window starts vs centres |
| Pattern matching: `matchPattern`, `vmatchPattern`, `countPattern`, mismatches, IUPAC codes | W | ✓ | L09 | Views and `start()`; `fixed = FALSE` for PAMs; both strands |
| Reading and writing FASTA; protein FASTA | W | ✓ | L09 | Header repair and the `%in%` check |
| Multiple sequence alignments; consensus | A | ✓ | L09 | `consensusMatrix`, position weight matrices |
| Pairwise alignment and scoring matrices (`pwalign`) | R | ✓ | L09 | Global/local/overlap; BLOSUM; when to use a read mapper instead |
| Palindromes and restriction sites | A | ✓ | L09 | `findPalindromes` |
| BSgenome packages; `getSeq`; genome provenance | R | ✓ | L09 | Build and release recorded in the report |
| TxDb transcript databases | A | ✓ | L09 | Named as the companion to BSgenome; used in module 10 |
| Case study: GC profile around transcription start sites in two species; the `chr` prefix problem | R | ✓ | L09 (examples 1–2) | Reworked with two simulated genomes and a strand fault |
| CRISPR guide design: PAM search, GC and off-target filters, frameshift check | W | ✓ | — | Added; assignment, follows module 7's editing data |

### 10 · Genomic intervals and annotation

Question thread: which ChIP-seq peaks fall in promoters, and does the answer depend on the coordinate convention?

Built on 18 December 2026 ([decision 0006](decisions/0006-genomics-focus-modules-8-12.md), [review](reviews/module-10.md)): a Concepts guide that runs GenomicRanges in the browser from `bioc.r-universe.dev`; a case study annotating 200 simulated ChIP-seq peaks against 536 genes, where the two files disagree about sequence-name style and a strand-blind promoter rule moves the headline from 67.5% to 40.5%; and an assignment that places the module 6 EMS variants on an annotated draft assembly and works out each one's consequence. `rtracklayer` has no WebAssembly build, so BED and GFF3 are read with `read.delim()` and converted in plain sight, which suits the module's subject; `rtracklayer` is named and left at [Read]{.level-r}. Added beyond the legacy material: the seven-point check before believing an interval result, the splice-site flag, and the EMS signature check. The data are generated by `data-raw/module-10/`.

| Concept | Level | Now | Legacy | Notes |
|---|---|---|---|---|
| Coordinate systems: 0-based half-open (BED) vs 1-based closed (GFF, GRanges) | W | ✓ | L10 | The width check; the width-1 case |
| `IRanges` and `GRanges`: construction, `seqnames`, `ranges`, `strand`, metadata columns (`mcols`) | W | ✓ | L10 | Built from vectors and from files |
| Accessors: `start`, `end`, `width`, `seqlevels`, `seqinfo` | W | ✓ | L10 | `x$start` is NULL; `strand()` is an `Rle` |
| Subsetting GRanges | R | ✓ | L10 | One dimension; `x[i, ]` is an error |
| Intra-range operations: `shift`, `resize`, `narrow`, `flank`, `promoters`, `restrict`, `trim` | W | ✓ | L10 | Which of them are strand-aware, and what `*` does |
| Inter-range operations: `reduce`, `disjoin`, `gaps`, `coverage` | R | ✓ | L10 | Covered bases counted once; `Rle` coverage |
| Overlaps: `findOverlaps`, `Hits` objects, `countOverlaps`, `subsetByOverlaps`, `overlapsAny`; overlap types | W | ✓ | L10 | Pairs against queries; `pintersect` for shared bases |
| Nearest-feature operations: `nearest`, `distance`, `precede`, `follow`; strand effects | R | ✓ | L10 | `NA` from `nearest`; distance 0 when touching |
| Set operations: `union`, `intersect`, `setdiff` | R | ✓ | L10 | Not element-wise; `pintersect`/`psetdiff` are |
| `GRangesList` (for example, exons by gene) | R | ✓ | L10 | Introns via `psetdiff(unlist(range(x)), x)` |
| Importing BED and GFF with `rtracklayer`; seqname styles | W | ✓ | L09, L10 | Read with `read.delim()` in the browser; `rtracklayer` named for desktop use |
| Extracting sequences for ranges (`getSeq`) | W | ✓ | L10 | `subseq()` + `reverseComplement()` helper; `getSeq` needs a `BSgenome` |
| Visualising ranges (a track plot helper) | R | ✓ | L10 | An arrow plot that shows the strand; `Gviz` named only |
| Case study: peak annotation (promoter, genic, intergenic; nearest gene; distance to TSS) | R | ✓ | L10 (Assignment_8) | Reworked with simulated peaks, a name mismatch and the strand comparison |
| Variant annotation: region classes, codon consequence, splice sites, EMS signature | W | ✓ | — | Added; assignment, follows the module 6 screen |

### 11 · R packages

Question thread: a colleague's package says the worst of three assemblies is the best, and all twelve of its tests pass. What does a package give you, and what does it still not give you?

Built on 19 December 2026: a Concepts guide that builds a package from nothing in fifteen browser cells — `roxygen2`, `pkgload` and `testthat` all have WebAssembly builds, so documenting, loading and testing a package run in the browser, and only `R CMD build`, `check` and `INSTALL` need the server; a case study on a flawed package shipped as a lesson resource, where the fault is found with a fact from outside the software (the genome is about 100,000 bases, the winning assembly claims 111,450); and an assignment that builds `contigstats` from nothing against four assemblies of one genome. The reference solution is itself a package, `tests/fixtures/assignments/contigstats`, and `scripts/check_package.R` builds, checks and installs it in full mode, so the claim that `R CMD check` comes back clean is tested rather than asserted. Added beyond the legacy material: the gap against the ambiguous base, NG50, the invariant that splitting must conserve bases, and `cumsum()` integer overflow. The data are generated by `data-raw/module-11/`.

| Concept | Level | Now | Legacy | Notes |
|---|---|---|---|---|
| Why packages: reuse, documentation, tests, dependencies | R | ✓ | — | The threshold: two functions used by two people |
| Package anatomy: `DESCRIPTION`, `NAMESPACE`, `R/`, `man/`, `tests/`, `inst/`, `data/` | W | ✓ | — | Which are generated and must never be edited |
| The development loop: `usethis::create_package`, `use_r`, `devtools::load_all`, `document`, `test`, `check`, `install` | W | ✓ | — | `load_all()` for the loop; a fresh session is the real test |
| roxygen2 documentation; `@export`, `@param`, `@return`, `@examples` | W | ✓ | — | `@return` as a scientific claim; `@inheritParams` |
| Exports and namespaces; `pkg::fun` inside packages | R | ✓ | — | `@export` itself is written under roxygen2; `NAMESPACE` is generated. Why package code must not call `library()` |
| Imports vs Suggests | W | ✓ | — | Guarded Suggests with `requireNamespace()`; students declare their own dependencies in the assignment |
| testthat: `test_that`, expectations, test-driven changes, fixtures | W | ✓ | — | Expected value worked out by hand, before the function |
| `R CMD check`: reading errors, warnings and notes | R | ✓ | — | The three failures students meet first |
| Including example data and a README | R | ✓ | — | `inst/extdata` and `system.file()` |
| Versioning and a NEWS file | R | ✓ | — | Raised from A: the rename case is a judgement students must make |
| A command-line interface wrapping package functions | R | ✓ | L08 | `optparse` with positional arguments; optional in the assignment |
| Package websites (pkgdown) | A | ✓ | — | Named and shown, not run |
| Algorithm thread: total length, N50, L50, ties, boundaries, integer overflow | W | ✓ | L08 | `cumsum()` overflows where `sum()` does not |
| Contig against FASTA record: gaps, ambiguous bases, NG50, the conservation invariant | W | ✓ | — | Added; the whole point of the case study |

### 12 · Interactive applications with Shiny

Question thread: an app shows a number — how do you know it is right, and that every output on the screen describes the same selection?

Built on 19 December 2026 ([decision 0006](decisions/0006-genomics-focus-modules-8-12.md), [review](reviews/module-12.md)): a single-cell explorer on the real root-tip data of module 8 replaces the assembly filter app. The Concepts guide runs Shiny's reactive engine, `testServer()` and bslib in the browser (webR, with `options(expressions = 2000)`); apps themselves run on the course server. The case study audits a colleague's explorer whose map and table disagree about MYB36 (cells paired by position, a filter on one output only, a picker that matches symbols shared by RPL16 and H3.1 genes); the assignment builds the explorer with tested functions in `R/`, one reactive selection, a download, server tests and a manual test plan. There is no legacy lecture for Shiny. The `assemblyQC` workshop stays as optional practice in module 11.

| Concept | Level | Now | Legacy | Notes |
|---|---|---|---|---|
| App structure: UI, server, `shinyApp`; running locally | W | ✓ | — | `app.R`, the `R/` folder sourced automatically, running on the course server through Positron |
| Inputs and outputs; render functions and output functions | W | ✓ | — | Matching IDs; server-side selectize for many choices |
| Reactivity: the reactive graph, `reactive()`, laziness and caching | R | ✓ | — | Mermaid graph; `reactiveConsole()` demonstration |
| One selection, one reactive: every output that describes the selection reads it | W | ✓ | — | Added: the point of the case study |
| `observe`, `observeEvent`, `eventReactive`; when to use each | R | ✓ | — | Optional assignment task with a Compare button |
| Validation: `req`, `validate`, `need` | W | ✓ | — | |
| Downloads: `downloadHandler` | R | ✓ | — | The download writes the reactive behind the table |
| Layout with bslib | R | ✓ | — | `page_sidebar`, `sidebar`, `card`, `layout_columns` |
| Separating analysis (package) from interface | W | ✓ | — | Functions in `R/explorer.R` tested with testthat without the app |
| Testing: `testServer`, manual test plan | R | ✓ | — | Against a number worked out by hand; a written manual plan for what tests cannot see |
| Deployment options: local, Shiny Server, shinyapps.io, Shinylive | A | ✓ | — | |

### Capstone project and defense

Taught on [the capstone page](../website/capstone/index.qmd) and the [briefs](../website/projects/capstones.qmd), not in a Concepts guide. Rewritten on 19 December 2026: the page now separates planning from the defense, the briefs use real public data, and each week from 6 to 12 carries a milestone in its hub.

| Concept | Level | Now | Legacy | Notes |
|---|---|---|---|---|
| Writing a project specification: question, input contract, outputs, first result, failure case | W | ✓ | LP | A seven-row table on the capstone page, with a worked miniature specification and its two tests |
| Data provenance and access terms: source, version, licence, checksum | W | ✓ | LX | Raised from R: every brief requires it, and the TEMPURA table (CC BY-NC) and the daily Nextstrain build make it a real decision |
| Choosing a question that the data could contradict | W | ✓ | LP | |
| Defending a result: explaining code, assumptions and limitations | W | ✓ | LP | Four-part defense; all four parts rehearsed with the reviewer in week 12, at least two days before the final session |
| Making a small independent modification live | W | ✓ | — | Each brief names the assumption most likely to be changed |
| Reproducing a classmate's analysis from its README | W | ✓ | — | Week 11 milestone, with a retry window if it fails |

### Extension modules

Extension modules follow the same contract as core modules, but they are self-paced and have lighter exercise requirements (see PRD 6.3).

| Module | Key concepts | Legacy |
|---|---|---|
| E1 `rna-seq` | Count data and why raw counts; `DESeqDataSet`; design formula and reference level; size factors and dispersion (concept); `results`, contrasts, shrinkage; VST; PCA, MA, volcano plots and heatmaps; annotation (`org.*.eg.db`); sample–metadata alignment | L06 |
| E2 `phylogenetics` | Newick and Nexus; `phylo` structure (edge matrix, tip labels, branch lengths, node numbering); rooting, ladderizing, pruning; MRCA and clade extraction; plotting with ape and ggtree; attaching metadata (`treedata`); time-calibrated trees; `gheatmap` and tip-order pitfalls | L12, LX |
| E3 `genomic-visualization` | Track-based plots (Gviz), ideograms, gene models, data tracks; trackViewer interaction plots; ggplot-based genome plots; coverage and density | L11 |
| E4 `git-collaboration` | GitHub, SSH keys, remotes, branches, merge conflicts, pull requests, code review, issues, GitHub Actions for tests | — |
| E5 `workflows` | Dependency graphs, targets, caching and invalidation; when a pipeline tool (Snakemake, Nextflow) is better | — |
| E6 `functional-programming` | purrr `map` family, anonymous functions, list-columns, nested data, safely and possibly | L03 |
| E10 `single-cell` | `SingleCellExperiment` structure (assays, `colData`, `rowData`, reduced dimensions); QC metrics (library size, detected genes, mitochondrial or plastid fraction, doublets); normalisation and log counts; highly variable genes; PCA; graph-based clustering; UMAP and t-SNE (aware: what distances do not mean); marker genes and cell-type annotation; pseudobulk differential expression and why cells are not replicates | new |
| E7 `how-r-works` | Environments and scoping in depth, copy-on-modify, S3 classes and generics, S4 classes, lazy evaluation, tidy evaluation basics | L09 |
| E8 `large-data` | Memory, profiling, data.table vs dplyr, Arrow and DuckDB for larger-than-memory data | — |
| E9 `advanced-shiny` | Shiny modules, `bindCache`, testing with shinytest2, Shinylive export | — |

### E1 · Differential expression with DESeq2

Written 20 December 2026 ([review note](reviews/module-e1.md)). DESeq2 does not run in webR (its dependency `locfit` has no WebAssembly build), so the Concepts guide pairs browser examples in base R with DESeq2 code evaluated at render time.

| Concept | Level | Now | Legacy | Notes |
|---|---|---|---|---|
| From reads to a count matrix (QC, alignment, counting, tximport) | A | ✓ | L06 | |
| Why raw counts; library size and composition | R | ✓ | L06 | |
| Aligning the sample sheet with the count columns; DESeq2's row-name check | W | ✓ | L06 | The case study's misaligned sheet gives 50 genes, 49 false |
| Size factors by the median of ratios | R | ✓ | L06 | Computed by hand in webR, equal to DESeq2's |
| Poisson, negative binomial, dispersion and its shrinkage | R | ✓ | — | |
| `DESeqDataSetFromMatrix()` and the design formula; model matrix | W | ✓ | L06 | |
| Reference level (`factor(levels =)`, `relevel()`) | W | ✓ | L06 | |
| Pre-filtering low counts | W | ✓ | L06 | |
| The steps of `DESeq()`; `sizeFactors()`, `plotDispEsts()` | R | ✓ | L06 | |
| Reading `results()`: columns, `alpha`, `NA` in `padj` (zero counts, outliers, independent filtering) | R | ✓ | L06 | |
| Counting significant genes with `NA` | W | ✓ | — | |
| Contrasts and `resultsNames()` | R | ✓ | L06 | |
| Blocking a batch (`~ batch + condition`); confounded designs | R | ✓ | L06 | The legacy `~ type + condition` example, rebuilt as chamber runs |
| `lfcThreshold` against filtering on fold change | R | ✓ | — | Assignment task 5 |
| Fold-change shrinkage (`lfcShrink`) | A | ✓ | — | |
| VST, `blind`; values for plots only | R | ✓ | L06 | |
| PCA of samples (`plotPCA`) | R | ✓ | L06 | The legacy MDS and pairs plots are replaced by PCA alone |
| MA and volcano plots with ggplot2 | W | ✓ | L06 | |
| Heatmaps of selected genes, row scaling, export | R | ✓ | L06 | |
| Annotation by left join; duplicates; `org.*.eg.db` and `mapIds()` | R | ✓ | L06 | |
| Technical against biological replicates; `collapseReplicates()` | R | ✓ | — | |
| Interactive plots (plotly, heatmaply); edgeR and limma-voom; pseudobulk | A | ✓ | L06 | |

### E2 · Phylogenetic trees in R

Written 20 December 2026 ([review note](reviews/module-e2.md)). ape and ggtree run in webR (ggtree from the Bioconductor and CRAN r-universe repositories); phangorn does not (its dependency `fastmatch` fails to load), so its examples are evaluated at render time. The legacy virus examples (L12 assignments, LX) are replaced by two invented plant gene families with simulated sequences, so the true tree is known.

| Concept | Level | Now | Legacy | Notes |
|---|---|---|---|---|
| Reading a tree: shared ancestry, rotation, branch lengths | R | ✓ | — | Tree-thinking; the most common misreading is by tip order |
| Newick: read and write, strings and files | W | ✓ | L12 | Missing semicolon gives `NULL` with a warning |
| Nexus, NHX, BEAST output; treeio and `treedata` | A | ✓ | L12 | |
| `phylo` structure: edge matrix, tip labels, branch lengths, node numbering, root at `Ntip + 1` | R | ✓ | L12 | Numbered diagram with `nodelabels()`/`tiplabels()` |
| Plotting with ape: types, colours in tip order, scale bar, labels | W | ✓ | L12 | `match()` for colours by name |
| Rooting with an outgroup; `resolve.root` | W | ✓ | L12 | |
| Midpoint rooting and why it fails with a fast lineage | R | ✓ | — | The case study's central problem |
| Ladderizing and rotating | W | ✓ | L12 | |
| Pruning: `drop.tip()`, `keep.tip()`, misspelt names | W | ✓ | L12 | |
| MRCA, `extract.clade()`, `is.monophyletic()` | W | ✓ | L12 | |
| Building a distance tree: alignment, `dist.dna()` models, `nj()` | R | ✓ | — | New; the legacy lecture started from finished trees |
| Bootstrap support (`boot.phylo`) and what it does not measure | R | ✓ | — | |
| Orthologs and paralogs on a rooted gene tree | R | ✓ | — | Case study and assignment |
| Time trees, `mrsd`, checking branch-length units | R | ✓ | L12 | Raised from the PRD's list; the legacy units check is kept |
| ggtree: layers, layouts, highlight and clade labels | R | ✓ | L12 | |
| Attaching metadata: `%<+%`, `full_join` to `treedata`; continuous traits | R | ✓ | L12 | |
| `gheatmap()`; the tip-order trap; `pivot_wider()` dropping tips | R | ✓ | L12 | Case study draws the trap with base R |
| Maximum likelihood and Bayesian methods | A | ✓ | — | |

### E3 · Genome tracks in R

Written 20 December 2026 ([review note](reviews/module-e3.md)). ggplot2, patchwork and GenomicRanges run in webR; Gviz and trackViewer do not (a dependency fails to load), so their examples are evaluated at render time. The legacy CpG-island and Hi-C examples are replaced by a CRISPR exon deletion (case study) and an association locus (assignment), both simulated.

| Concept | Level | Now | Legacy | Notes |
|---|---|---|---|---|
| What a track figure is; the shared axis | R | ✓ | L11 | |
| Genomic positions on an axis; kb/Mb labels; chromosome and build; 0- and 1-based input | W | ✓ | L11 | Builds on module 10 |
| Feature tracks (`geom_rect`, `end + 1`); stacking overlaps (`disjointBins`) | W | ✓ | L11 | The legacy `AnnotationTrack` of CpG islands, rebuilt in ggplot2 and kept in Gviz |
| Gene models and strand; exon numbering from the 5′ end | W | ✓ | L11 | The case study's central problem |
| Data tracks; library-size normalisation; one y scale; log with zeros | W | ✓ | L11 | |
| Coverage from ranges (`coverage`, `Rle`, binning) | R | ✓ | — | |
| Stacking with patchwork; `coord_cartesian` with `&` | W | ✓ | — | The misaligned stack shown deliberately |
| Zooming and highlighting | W | ✓ | L11 | The legacy zoom to base level, via `SequenceTrack` at Read |
| Values and densities along a chromosome (Manhattan-style points, windows) | W | ✓ | — | |
| Gviz: axis, annotation, gene-region, data (types), sequence, highlight, ideogram tracks; `plotTracks(from, to)`; display parameters | R | ✓ | L11 | Render-time; `ucscChromosomeNames` |
| trackViewer lollipop plots | R | ✓ | L11 | |
| Interaction data (Hi-C, TADs, loops) with trackViewer | A | ✓ | L11 | Lowered from the legacy example: few course projects produce interaction data |
| Ideograms, karyoploteR, circos | A | ✓ | L11 | |
| Genome browsers (IGV, JBrowse, igvR) | A | ✓ | — | |
| Mistakes that make track figures lie | R | ✓ | — | |

### E4 · Collaborating with Git and GitHub

Written 20 December 2026 ([review note](reviews/module-e4.md)). Git does not run in webR, so the Git examples are bash chunks evaluated at render time in two clones of a local bare repository that stands in for GitHub (fixed dates and no personal settings, so the hashes are stable). The practice uses R on what Git shows: status messages, conflicted files, diffs, workflow YAML, logs. No legacy material: the module is new, as planned in the PRD.

| Concept | Level | Now | Legacy | Notes |
|---|---|---|---|---|
| Why a shared repository rather than shared files | R | ✓ | — | |
| GitHub remotes: SSH and HTTPS addresses, `origin`, `remote add`, `push -u`, `ssh -T` | W | ✓ | — | Builds on the SSH key of module 6 |
| `fetch`, `pull`, `push`; ahead, behind and diverged; a rejected push; never `--force` | W | ✓ | — | `status` compares with the last fetch |
| Branches: create, switch, list, push, delete; naming | W | ✓ | — | Module 6 had the concept at Read |
| Fast-forward and merge commits; the GitHub button always makes a merge commit | W | ✓ | — | |
| Merge conflicts: markers, resolving as a content decision, combining both sides, `--abort`, `diff --check`; what Accept Current/Incoming/Both do | W | ✓ | — | The case study's central problem; the assignment's conflict breaks the file under Accept Both |
| Checking a merge: `diff main...BRANCH`, `HEAD^1`, first-parent diffs; combined diffs; `log -S` skips merges | R | ✓ | — | |
| Rebase; squash and rebase merges | A | ✓ | — | |
| Pull requests: description, small scope, drafts, `Fixes #N`, updating with new commits | W | ✓ | — | |
| Code review: what to check in which order, removed lines, results before and after, reviewing agent-written changes | W | ✓ | — | Links module 7 |
| Issues and reprex bug reports | R | ✓ | — | |
| GitHub Actions: workflow anatomy, triggers, steps, exit codes, `stop_on_failure`, reading a failed log, `use_github_action()`; YAML `on` read as true | W | ✓ | — | |
| What a green check proves; value tests | R | ✓ | — | |
| Branch protection and required checks | R | ✓ | — | |
| Secrets and files never pushed; revoke first; Actions secrets | R | ✓ | — | |
| History: `log -S`, `blame`, `show BRANCH:FILE`, `revert`, `revert -m 1` | R | ✓ | — | |
| Forks and contributing | A | ✓ | — | |
| Tags, releases, archiving with a DOI | A | ✓ | — | |

### E10 · Single-cell RNA-seq with Bioconductor

Written 20 December 2026 ([decision 0006](decisions/0006-genomics-focus-modules-8-12.md), [review note](reviews/module-e10.md)). The Bioconductor single-cell packages do not run in webR, so, as in E1, the Concepts guide pairs browser examples in base R and Matrix with package calls run at render time. The Concepts guide uses the module 8 root-tip subset (Oliva and Lister 2025); the case study and the assignment use nine real samples of wild-type, *shr-2* and *scr-4* roots from Shahan et al. (2022, GEO GSE152766), with cell labels transferred from the root-tip subset. No legacy material: the module is new.

| Concept | Level | Now | Legacy | Notes |
|---|---|---|---|---|
| Droplets, cell barcodes, UMIs, empty droplets, ambient RNA, protoplasting artefacts | A | ✓ | — | Ambient RNA returns in the case study (CASP1 in wild-type cortex) |
| Doublets and their detection (scDblFinder) | A | ✓ | — | Not in the course environment |
| Sparse matrices (`dgCMatrix`), what makes them dense | R | ✓ | — | |
| `SingleCellExperiment`: assays, `colData`, `rowData`, reduced dimensions, subsetting; checking the order | W | ✓ | — | |
| QC metrics: library size, detected genes, mitochondrial and plastid fraction; MAD outliers; per-sample thresholds; tabulating what a filter removes | W | ✓ | — | The root cap loses 77 of 220 cells to the mitochondrial filter |
| Normalisation: library-size factors, `logNormCounts()`; deconvolution | W | ✓ | — | Deconvolution at Read |
| Highly variable genes: `modelGeneVar()`, `getTopHVGs()`, blocking by sample | W | ✓ | — | |
| PCA on variable genes; how many components | W | ✓ | — | |
| Graph-based clustering (SNN, Louvain), the effect of *k*, ARI | W | ✓ | — | ARI at Read |
| UMAP and t-SNE: what distances and sizes do not mean | A | ✓ | — | |
| Marker genes: known markers, `scoreMarkers()` and AUC; why marker p-values are circular | W | ✓ | — | |
| Reference-based annotation | R | ✓ | — | The case study's labels |
| Cell-type composition per sample | R | ✓ | — | |
| Pseudobulk differential expression with edgeR; cells are not replicates; minimum cells per profile | W | ✓ | — | Browser simulation, then real wild type against wild type |
| Composition against expression: whole-tissue comparisons of mutants | R | ✓ | — | Case study step 4 |
| Genotype confounded with a batch; genes changed in every cell type | R | ✓ | — | Case study step 7 |

## Gap summary

The gaps listed here on 14 December 2026 (against the single-page drafts of that date) are closed in every core module: each module's table above marks every W and R concept ✓ with the place it is taught. The review note of each module in `docs/reviews/` has the coverage table.

| Module | Gaps closed | Instructor review |
|---|---|---|
| 01 | 15 December 2026 | Approved |
| 02–05 | 15–16 December 2026 | Open |
| 06–07 | 16–17 December 2026 (new modules) | Open |
| 08–10 | 17–18 December 2026 | Open |
| 11–12 | 19 December 2026 | Open |
| Capstone | 19 December 2026, corrected 20 December 2026 | Open |
| E1 | 20 December 2026 | Open |
| E2 | 20 December 2026 | Open |
| E3 | 20 December 2026 | Open |
| E4 | 20 December 2026 | Open |
| E10 | 20 December 2026 | Open |
| E5–E9 | Not started; see the [implementation plan](../IMPLEMENTATION_PLAN.md#current-phase-m2r--content-depth-and-orientation). | — |
