# Product Requirements Document
## R Programming and Scientific Computing for Biologists
### An agent-assisted, project-based course hosted on GitHub Pages

| Field | Value |
|---|---|
| Document status | v1.1 — content-depth revision of the v1.0 baseline |
| Date | 2026-12-12 (v1.0); 2026-12-14 (v1.1) |
| Product owner / instructor | Petr Novak |
| Working course name | R Programming and Scientific Computing for Biologists |
| Working subtitle | From R fundamentals to AI-assisted research software development |
| Legacy course | [kavonrtep/r_intro](https://github.com/kavonrtep/r_intro) |
| New repository | To be selected by the instructor; independent of the legacy repository |
| Intended implementation workflow | Local development with Codex, Git, and small reviewable commits |
| Publication target | GitHub Pages (static Quarto website) |
| Intended audience | Biology and bioinformatics students with little or uneven programming experience |
| Planning assumption | 12–13 weekly 90-minute classes; about 40 hours of student self-study (about 3 hours a week, before and after class); about 20 hours for the capstone project and its presentation in place of exam preparation; self-study extension modules; English; assessment weights to be confirmed |

**Purpose of this document.** Define the educational product, technical architecture, content migration, implementation priorities, and testable acceptance criteria for a new course repository. This document is intended to be placed at the root of that repository as `PRD.md` and used as a long-lived specification for coding agents and the instructor.

**Revision v1.1 (2026-12-14).** The first implementation delivered working infrastructure, but its lessons were short audit vignettes. They covered much less than the legacy lectures and gave students no clear route through the course. This revision makes conceptual depth a requirement. It adds a concept inventory with three competency levels (write, read, aware), coverage parity with the legacy course, a five-part module contract with runnable examples, a module on research-computing infrastructure, a module on working with coding agents, self-study extension modules, and a student orientation route. Changed or new sections: 1.1, 2.1, 3.1, 3.2, 4.6, 5.1, 5.3, 6.1, 6.3, 7.1, 15, 16 (M2R), 16.1 (B20–B28), 18 and 20.

**Requirement terminology:** MUST = required for the specified release; SHOULD = preferred unless a documented reason prevents it; MAY = optional. P0 = foundation/MVP; P1 = first redesigned teaching release; P2 = subsequent enrichment. A proposed default is not an instructor-approved policy. Decisions still requiring approval are listed in Section 18.

---

## 1. Executive summary

The existing introductory R course teaches fundamental programming, data analysis, visualization, reproducible reporting and bioinformatics. In its final sessions it already introduces coding agents through substantial projects on proteome adaptation and SARS-CoV-2 analysis. The rapid adoption of agentic development changes the level of complexity that students can address, but it does not eliminate the need for programming literacy or scientific judgment.

The redesigned course will teach students to progress from a biological question to a tested, reproducible and reusable computational solution. Students will learn R syntax and data structures directly while progressively using AI agents to assist with larger implementations, unfamiliar packages, scientific workflows, R package development and Shiny applications.

The course will be presented as a searchable, readable, interactive website rather than as a collection of directories that students must clone. GitHub Pages is the primary delivery mechanism; Quarto is the recommended publishing framework. Browser-based R exercises provide immediate low-friction practice. Larger assignments are distributed as self-contained downloadable projects that students open in their own IDE and version-control independently.

The new repository is developed independently. The previous repository remains a reference and source of selected teaching material; it is not the target of an in-place migration. Existing materials will be reused selectively and progressively, preserving valuable biological examples while updating pedagogy, code and publication structure.

### 1.1 Product principles

1. **R literacy is non-negotiable.** Students must be able to read, write, predict and modify basic R code without a coding agent.
2. **Understand everything; write the core.** Every concept in the course is explained in depth, at least as thoroughly as the legacy lectures. Students write a defined core themselves. For the rest they must read, explain and verify code that an agent or a colleague writes (Section 4.6).
3. **Scientific correctness precedes software polish.** An executable script or attractive figure is not proof of a valid analysis.
4. **Agents amplify knowledge rather than replace it.** Delegate implementation detail gradually; retain student responsibility for assumptions, specifications, tests and interpretation.
5. **The website is the learning interface.** Repository navigation, cloning and build tools are not prerequisites for reading a lesson.
6. **Projects are portable.** A student receives only the data, code and instructions needed for the task, with no hidden dependence on the course source repository.
7. **Reproducibility is routine.** Start using scripts, Git, documentation and validation early rather than introducing them only at the end.
8. **Build incrementally.** Demonstrate one complete teaching unit before redesigning the entire course. Avoid unnecessary infrastructure or frameworks.
9. **Technology choices are reversible.** Content should remain useful across IDEs, coding agents and model providers.
10. **Infrastructure is content.** The terminal, files and paths, Git, environments, packages and agents are taught as concepts with their own explanations. They are not only setup instructions. Students who delegate code to agents need this understanding more, not less.
11. **The website teaches, not only assigns.** A student who reads a module's Concepts guide without attending class should be able to learn the topic from it.

## 2. Problem statement and target users

### 2.1 Current problems

- Traditional assignments can now be solved with minimal student engagement by generating a complete script with an agent.
- Introducing agents only at the end creates a divide between introductory programming and actual modern scientific computing practice.
- A repository-centered delivery model makes it harder to discover exercises, navigate concepts, search materials and download independent projects.
- The current material includes separate rendered HTML files, source documents, duplicate datasets and some inconsistent navigation or syllabus descriptions.
- Complex package APIs and project organization traditionally consume teaching time that could be spent on scientific reasoning and validation.
- The instructor needs to update the course incrementally without disrupting existing materials or repeatedly configuring student environments.
- *Added in v1.1.* The first redesigned lessons covered a fraction of the legacy concepts. Most explanations were one paragraph, and the code examples were static. Students had no orientation page explaining how to use the course. Infrastructure and verification work outpaced teaching content because no acceptance criterion measured conceptual coverage.

### 2.2 User personas and jobs to be done

| User | Needs | Successful experience |
|---|---|---|
| Beginner biology student | Clear explanations, syntax practice, immediate feedback, manageable setup | Can start an exercise in the browser, understand the code, then run a small local project |
| More experienced student | Challenging extensions, unfamiliar frameworks, independent projects | Can use agents to implement an ambitious analysis while demonstrating correctness |
| Instructor | Reusable content, simple publication, traceable migration, easy authoring | Can add a lesson, exercise or project without changing site architecture or duplicating data |
| Teaching assistant / reviewer | Clear expectations, reproducible projects, assessment criteria | Can run a submission in a clean environment and assess code comprehension and scientific validity |
| Future course contributor / coding agent | Explicit conventions, bounded tasks, documented build and tests | Can safely update one component without rewriting unrelated material or leaking solutions |

## 3. Goals, non-goals and success criteria

### 3.1 Learning outcomes

By the end of the course, a student SHOULD be able to:

- Independently manipulate vectors, matrices, lists, factors and data frames; use indexing, conditions, loops, functions and vectorized operations.
- Read R documentation, inspect unfamiliar objects, understand common error messages and debug code.
- Import, clean, validate, reshape, join and visualize biological data, including missing values and duplicate identifiers.
- Choose and explain analytical methods with regard to experimental design, statistical assumptions, biological interpretation and limitations.
- Work with specialized R packages and objects (e.g. Bioconductor sequences and genomic ranges), even when their APIs are unfamiliar.
- Collaborate with a coding agent using clear tasks, project context, small changes, independent tests and code review.
- Organize a project with explicit dependencies, relative paths, Git history, documentation, tests and a reproducible report.
- Create a small installable R package with documented functions and tests; build a simple Shiny application that calls reusable analytical functions.
- Defend the correctness of a project, demonstrate a small independent code modification and explain the consequences of changing assumptions.
- Use the terminal, file paths, Git history and project environments confidently. Explain what each does when an agent or a script uses them.
- Explain how a coding agent works (context, tools, the agent loop), its typical failure modes and its security risks. Supervise an agent with a specification, tests and diff review.

### 3.2 Product goals and release measures

| ID | Measure | Proposed target |
|---|---|---|
| G-01 | Course accessibility | Public course pages readable without a GitHub account or local R installation |
| G-02 | First-use friction | First browser exercise completed without installing software; local starter has a documented setup/run path |
| G-03 | Independent practice | Every core lesson includes at least one manual code-reading, writing or debugging activity |
| G-04 | Student project isolation | Every published starter passes a clean extraction and execution/validation check without the course checkout |
| G-05 | Publication | A validated default-branch build deploys automatically to GitHub Pages |
| G-06 | Teaching coverage | 12 core modules are ready for teaching, and extension modules are represented with status; core package and Shiny units are ready for full teaching release |
| G-10 | Conceptual depth | Every W and R concept in the [concept inventory](docs/concept-inventory.md) is explained with a runnable example in its module's Concepts guide; coverage is at least that of the corresponding legacy lecture |
| G-11 | Orientation | A new student can find, from the home page and within two clicks, what to do first, what each week involves, and where to get help |
| G-07 | Scientific validation | Advanced projects include testable invariants, methodological limitations and student-defined checks |
| G-08 | Maintainability | A new lesson or starter can be added using documented templates and one standard build workflow |
| G-09 | Learning evidence | Independent programming competence and agent-assisted project performance measured separately |

Targets are proposed evaluation criteria, not claims about existing student performance. Collect a baseline and compare later cohorts cautiously; differences in students, teaching hours and assessment can confound results.

### 3.3 Non-goals

- Replacing foundational R instruction with prompting or unrestricted vibe coding.
- Rebuilding the legacy repository, moving its files destructively, or copying it wholesale into the new repository.
- Creating a full LMS, authentication service, student database, secure online exam platform, server-side R execution service or AI chat service.
- Requiring all Bioconductor packages or large analyses to work inside a browser.
- Mandating one commercial AI provider, personal paid subscriptions, cloud access or one IDE without a practical pilot.
- Publishing private student data, credentials, confidential research, grades, or summative answer keys on the public website or public Git repository.
- Requiring CRAN submission, production deployment of student applications, or professional-level package architecture in an introductory course.
- Implementing every advanced framework in the MVP.

## 4. Pedagogical design

### 4.1 Three concurrent competency tracks

| Track | Content | Evidence of mastery |
|---|---|---|
| R programming literacy | Syntax, semantics, objects, functions, debugging, code reading and modification | Independent small exercises, output prediction, live edits |
| Computational science | Biological questions, algorithms, experimental units, statistical assumptions, diagnostics, interpretation | Analysis plans, scientific audits, expected answers, reproducible results |
| Research computing and agentic development | Terminal, files and paths, Git, environments and dependencies, reports, packages; how agents work, specifications, context, task decomposition, testing, review, security | Small commits, reviewed diffs, independently justified tests, documented decisions, explanation of what a tool or agent did |

The three tracks MUST appear throughout the curriculum. Agentic development is not an isolated final topic. Modules 06 and 07 give infrastructure and agents a full conceptual treatment. Earlier modules introduce the same topics at a basic level (see the cross-cutting threads in the concept inventory).

### 4.2 Four assistance modes

| Mode | Student responsibilities | Allowed AI assistance |
|---|---|---|
| 0 — Manual | Design, implement, run, debug and explain | None; ordinary documentation allowed when specified |
| 1 — Tutor | Implement and reason independently | Hints, conceptual explanations, questions and error interpretation; no complete solution |
| 2 — Collaborator | Specify and implement core logic, inspect generated changes | Selected functions, tests, alternative implementations and explanation |
| 3 — Agent | Define scientific problem, constraints, tests and acceptance criteria; supervise and validate | Multi-file implementation, execution, refactoring, scaffolding and debugging within explicit scope |

Each exercise or project task MUST declare its intended assistance mode. Modes are teaching rules, not technical guarantees. `AGENTS.md` can guide an agent but cannot enforce exam conditions. Provide equivalent non-AI routes or teacher-provided scaffolds when student access to models is unequal.

Suggested progression (illustrative percentage of practical work, not grading weights):

| Stage | Manual | Tutor | Collaborator | Agent |
|---|---:|---:|---:|---:|
| Sessions 1–3 | 65% | 25% | 10% | 0% |
| Sessions 4–6 | 40% | 20% | 30% | 10% |
| Sessions 7–9 | 25% | 10% | 30% | 35% |
| Sessions 10–12 | 15% | 5% | 20% | 60% |
| Final project | 10% | 5% | 15% | 70% |

Keep short manual practice even in late sessions. Avoid requiring novices to review code vastly beyond their current comprehension; constrain generated changes to manageable sections and ask them to explain the data flow.

### 4.3 Standard practical workflow

1. State the biological question and unit of observation.
2. Specify input schema, expected output, assumptions and edge cases.
3. Calculate a known example or define an independent invariant before implementation.
4. Decompose work into small tasks. Ask an agent for a plan when appropriate; review before execution.
5. Implement manually or with assistance according to the exercise mode.
6. Inspect code and diffs; run small tests, diagnostics and the analysis from a clean session.
7. Interpret results and limitations. Revise the specification or implementation as necessary.
8. Commit verified changes and document how to reproduce the result.

### 4.4 Syntax practice and scientific auditing

Every core lesson MUST contain a combination of worked examples and active practice, rather than only reading material. The exercise collection SHOULD include:

- Predict outputs, fill missing expressions, explain a line, write a small function, fix an error, and translate between base R and idiomatic tidyverse code.
- Trace input and output types, object shapes, vector recycling, missing values and data transformations.
- Review agent-generated code for silent logical errors, not just syntax errors.
- Design a test with an independently calculated expected result before asking an agent to implement the function.
- Distinguish a computational bug from an inappropriate scientific assumption.

Example audit cases: BED versus GFF coordinate conventions; count columns versus metadata rows; many-to-many joins that duplicate observations; technical versus biological replication; GC content denominators with ambiguous bases; missing versus absent mutations; phylogenetic tip identifiers and branch units; multiple testing; normalization; machine-learning leakage; misleading plotting transformations; reliance on an interactive global environment.

### 4.5 Example session format (90 minutes, adjustable)

| Time | Activity |
|---:|---|
| 15 min | Explain a concept and demonstrate its use |
| 20 min | Independent small R exercises |
| 10 min | Code prediction, reading or debugging |
| 30 min | Biological extension with specified assistance mode |
| 15 min | Test, verify, review and discuss scientific interpretation |

This is a proposed template, not a confirmed timetable. Early modules should allocate more time to manual work, later ones to supervised project development.

### 4.6 Competency levels: write, read, aware

Students will delegate more implementation to agents as the course progresses. They must still understand every concept, but they need not write every construct from memory. Each concept in the [concept inventory](docs/concept-inventory.md) has one level.

| Level | Student can… | Taught with | Assessed by |
|---|---|---|---|
| **W** · write | Write the code without assistance, predict its result and debug it | Explanation, runnable example, several manual exercises | Independent no-AI practical |
| **R** · read and explain | Explain what code does and why, predict output and object shapes, spot a wrong assumption, make a small modification | Explanation, annotated runnable example, prediction and code-reading exercises, review of generated code | Code review, debugging, defense |
| **A** · aware | Say what it is for, when it applies and where to learn more; recognise it in code | Short explanation with an example or diagram and a reference | Project decisions and defense questions |

Rules:

- Every level is *explained* in the Concepts guide. The level changes the practice and assessment, never whether a concept is taught.
- Foundations (modules 1–3) are mostly W. Later modules shift toward R, matching the assistance-mode progression in Section 4.2.
- Infrastructure concepts (shell, Git, environments, packages, agents) are taught to at least R level. Students must understand what an agent does with these tools on their behalf.
- Concepts guides label W and R items visibly, for example with a "You will write this" or "Read and explain" callout, so that students know what is expected of them.

## 5. Curriculum and migration plan

### 5.1 Curriculum: core and extension modules

*Revised in v1.1.* The course has 12 taught **core modules** and a set of self-study **extension modules**. Concepts, competency levels and legacy sources for each module are listed in the [concept inventory](docs/concept-inventory.md), which is normative for content coverage. The v1.0 curriculum table is superseded. The current lesson drafts map onto the new modules as shown in the last column.

| # / slug | Part | Core concepts (summary; see inventory) | Practical thread | Legacy source | Current draft |
|---|---|---|---|---|---|
| 01 `r-fundamentals` | Foundations | IDE, console vs script vs terminal, expressions, objects, types, coercion, vectors, `seq`/`rep`, recycling, indexing, logical operators, NA, functions and help, packages, first plot, first commit | Growth threshold | [01_Introduction](https://github.com/kavonrtep/r_intro/tree/main/01_Introduction) | 01 |
| 02 `data-structures` | Foundations | Factors, lists, matrices, data frames, inspection, text formats and import settings, missing data, export and RDS, identifiers, ordering, string basics, paths and working directory | Sample identity through import and export | [02_Data_Import_Export](https://github.com/kavonrtep/r_intro/tree/main/02_Data_Import_Export) | 02 |
| 03 `functions-testing` | Foundations | Conditionals, loops, vectorisation, apply family, functions, scope, validation, debugging tools, tests, `Rscript` | Boundary-safe threshold rule; per-gene statistics | [03_Control_Apply](https://github.com/kavonrtep/r_intro/tree/main/03_Control_Apply) | 03 |
| 04 `data-wrangling` | Data analysis | Tidy data, pipes, dplyr verbs, grouping, `across`, pivots, joins and cardinality, stringr, regular expressions, dates, base R equivalents | Plant visits; expression-probe pipeline | [07_Tidyverse](https://github.com/kavonrtep/r_intro/tree/main/07_Tidyverse) | 04 |
| 05 `visualization` | Data analysis | Base graphics and layouts, grammar of graphics, geoms, scales, facets, coordinates, themes, combining and exporting, heatmaps, honest figures | Observations behind a mean | [04_Base_Graphics](https://github.com/kavonrtep/r_intro/tree/main/04_Base_Graphics), [05_ggplot2](https://github.com/kavonrtep/r_intro/tree/main/05_ggplot2) | 05 |
| 06 `reproducible-projects` | Research computing | Project layout, shell basics, programs and exit codes, Git model and commands, recovery, `.gitignore`, remotes (concept), CLI R scripts, Quarto in depth, library paths, renv and Conda, clean-session runs | Rerun a figure from a clean clone | [08_RMarkdown_CLI](https://github.com/kavonrtep/r_intro/tree/main/08_RMarkdown_CLI), agentic intro | parts of 06, 09 |
| 07 `agentic-development` | Research computing | How agents work, specifications and plans, decomposition, rules files, context limits, tests as contract, diff review, hallucinations, replanning, security and sandboxing, privacy, disclosure | Agent-built mini analysis with a planted error | [Proteome project notes](https://github.com/kavonrtep/r_intro/tree/main/Proteome_analysis_project/notes) | parts of 12 and the review reference |
| 08 `statistics` | Data analysis | Design and replication, descriptive statistics, intervals, common tests, formulas, linear models and diagnostics, correlation, multiple testing, simulation, distances, clustering, PCA and MDS | Paired effect; ordination of traits | [06_DESeq2](https://github.com/kavonrtep/r_intro/tree/main/06_DESeq2) (PCA, MDS, heatmaps) | parts of 06, 09 |
| 09 `sequence-analysis` | Bioinformatics | Bioconductor and installation, S4 classes and methods, Biostrings classes and operations, composition and k-mers, pattern matching, FASTA, alignment, BSgenome and `getSeq` | GC content and denominators; GC profile around TSS | [09_Biostrings](https://github.com/kavonrtep/r_intro/tree/main/09_Biostrings) | 07 |
| 10 `genomic-ranges` | Bioinformatics | Coordinate systems, IRanges and GRanges, accessors, intra- and inter-range operations, overlaps and Hits, nearest features, set operations, GRangesList, rtracklayer import, sequences for ranges | Peak annotation relative to genes | [10_GenomicRanges](https://github.com/kavonrtep/r_intro/tree/main/10_GenomicRanges) | 08 |
| 11 `r-packages` | Research software | Package anatomy, usethis/devtools loop, roxygen2, namespaces and dependencies, testthat, `R CMD check`, data and README, CLI wrapper | assemblyQC package | [Assembly statistics assignment](https://github.com/kavonrtep/r_intro/blob/main/08_RMarkdown_CLI/Assignment_5.md) | 10 |
| 12 `shiny` | Research software | UI/server, inputs and outputs, reactive graph, reactive vs observer vs event, validation, downloads, bslib, analysis/interface separation, testing, deployment options | assemblyQC app | New | 11 |
| `capstone` (project page, not a module) | Project | Specification, provenance, defense, live modification | Student capstone | [Proteome project](https://github.com/kavonrtep/r_intro/tree/main/Proteome_analysis_project), [Example projects](https://github.com/kavonrtep/r_intro/tree/main/Example_projects) | 12, capstones page |

Extension modules are self-study. Students take them after the core modules or as preparation for a capstone. They follow the module contract (Section 6.3) with lighter practice requirements.

| # / slug | Topic | Legacy source |
|---|---|---|
| E1 `rna-seq` | Differential expression with DESeq2 | [06_DESeq2](https://github.com/kavonrtep/r_intro/tree/main/06_DESeq2) |
| E2 `phylogenetics` | Trees with ape, treeio and ggtree | [12_Phylogenetics](https://github.com/kavonrtep/r_intro/tree/main/12_Phylogenetics), SARS-CoV-2 projects |
| E3 `genomic-visualization` | Genome tracks, interaction plots, coverage | [11_Genomic_Visualization](https://github.com/kavonrtep/r_intro/tree/main/11_Genomic_Visualization) |
| E4 `git-collaboration` | GitHub, branches, pull requests, code review, CI | New |
| E5 `workflows` | Pipelines with targets; when to use Snakemake or Nextflow | New |
| E6 `functional-programming` | purrr, list-columns, iteration at scale | [03_Control_Apply](https://github.com/kavonrtep/r_intro/tree/main/03_Control_Apply) |
| E7 `how-r-works` | Environments, copy-on-modify, S3 and S4, lazy and tidy evaluation | New; S4 part of 09_Biostrings |
| E8 `large-data` | Memory, profiling, Arrow, DuckDB, data.table | New |
| E9 `advanced-shiny` | Shiny modules, caching, shinytest2, Shinylive | New |

Sequencing notes:

- Module 06 gathers infrastructure concepts that earlier modules use informally. Modules 01–05 introduce each item at a basic level, as listed in the cross-cutting threads of the inventory.
- Module 07 comes before the bioinformatics modules because the assistance-mode progression (Section 4.2) gives agent work 35% of practical time from session 7 onward. Students need the concepts first.
- Statistics follows the infrastructure modules so that its reports use Quarto and Git routinely.
- Renumbering changes file prefixes but keeps existing lesson slugs where a module continues an existing draft. Add redirects or notes for any URL that changes.
- DESeq2 is an extension. It needs the statistical preparation of module 08, and its count model and design must be taught, not only its API.

### 5.2 Legacy repository inventory and traceability

The original course was reviewed through its repository tree, syllabus, installation instructions and selected assignments/project materials. Not every script was executed. Links below point to the moving `main` branch for discovery; when content is imported, record the actual commit SHA, original path, source attribution and changes. Review licensing and third-party data rights before copying anything into a public new repository. Do not assume a public repository grants redistribution rights for all embedded data or images.

| Legacy reference | Reuse decision / notes |
|---|---|
| [README.md](https://github.com/kavonrtep/r_intro/blob/main/README.md), [detailed_outline.md](https://github.com/kavonrtep/r_intro/blob/main/detailed_outline.md) | Historical syllabus; reconcile outline (edgeR/limma) with actual DESeq2 materials; use new curriculum as authoritative |
| [index.html](https://github.com/kavonrtep/r_intro/blob/main/index.html) | Historical course landing page; replace with Quarto navigation in new repo, not copy its broken/missing links |
| [install_packages.md](https://github.com/kavonrtep/r_intro/blob/main/install_packages.md) | Inventory of R/system/Bioconductor dependencies; re-validate R/Bioconductor release compatibility and pinned versions |
| [01_Introduction/Assignment_1.md](https://github.com/kavonrtep/r_intro/blob/main/01_Introduction/Assignment_1.md), [growth_curves.tsv](https://github.com/kavonrtep/r_intro/blob/main/01_Introduction/data/growth_curves.tsv) | First vertical slice; bacterial dnaA mutant vs wild-type OD600 curves. Retain manual indexing and arithmetic; label dataset provenance; treat OD threshold as an operational proxy, not validated onset of exponential growth |
| [02_Data_Import_Export/Assignment_1.md](https://github.com/kavonrtep/r_intro/blob/main/02_Data_Import_Export/Assignment_1.md) | ChickWeight, DNase, Excel and missing-value exercises; add deliberate type/identifier errors |
| [03_Control_Apply/Assignment_2.md](https://github.com/kavonrtep/r_intro/blob/main/03_Control_Apply/Assignment_2.md), [Assignment_3.md](https://github.com/kavonrtep/r_intro/blob/main/03_Control_Apply/Assignment_3.md) | Gene count filtering, loops, apply, sequence algorithms; check statistical framing, alignment of counts/metadata, zero-length inputs and missing values |
| [05_ggplot2/Assignment_5_ggplot2.md](https://github.com/kavonrtep/r_intro/blob/main/05_ggplot2/Assignment_5_ggplot2.md) | Plotting exercises using epidemiological and biological datasets; avoid inappropriate interpretation of sampling/reporting differences |
| [06_DESeq2/Assignment_7.md](https://github.com/kavonrtep/r_intro/blob/main/06_DESeq2/Assignment_7.md) | Pasilla counts and sample annotation; validate count type, IDs, design and contrasts; update dependencies |
| [07_Tidyverse/Assignment_4.md](https://github.com/kavonrtep/r_intro/blob/main/07_Tidyverse/Assignment_4.md) | ALL/AML data wrangling; consider data leakage when extending toward prediction |
| [08_RMarkdown_CLI/08_RMarkdown.qmd](https://github.com/kavonrtep/r_intro/blob/main/08_RMarkdown_CLI/08_RMarkdown.qmd), [command-line scripts](https://github.com/kavonrtep/r_intro/tree/main/08_RMarkdown_CLI/command_line_scripts), [Assignment_5.md](https://github.com/kavonrtep/r_intro/blob/main/08_RMarkdown_CLI/Assignment_5.md) | Quarto and assembly N50/L50 tools; excellent progression toward unit tests, package and Shiny UI |
| [09_Biostrings examples](https://github.com/kavonrtep/r_intro/tree/main/09_Biostrings) | Sequence composition, alignment examples and genome sequences; separate large reference dependencies from small exercises |
| [10_GenomicRanges/Assignment_8.md](https://github.com/kavonrtep/r_intro/blob/main/10_GenomicRanges/Assignment_8.md) | Zebrafish peaks and genes; emphasize coordinate conventions, strandedness and overlap definitions |
| [11_Genomic_Visualization](https://github.com/kavonrtep/r_intro/tree/main/11_Genomic_Visualization) | ChIP-seq, QIIME and genomic plotting references; retain selected examples |
| [12_Phylogenetics](https://github.com/kavonrtep/r_intro/tree/main/12_Phylogenetics) | Tree formats, reconstruction/visualization and metadata matching; specialized pathway |
| [Proteome project description](https://github.com/kavonrtep/r_intro/blob/main/Proteome_analysis_project/project_description.md), [AGENTS.md](https://github.com/kavonrtep/r_intro/blob/main/Proteome_analysis_project/AGENTS.md), [agentic coding introduction](https://github.com/kavonrtep/r_intro/blob/main/Proteome_analysis_project/notes/agentic_coding_intro.qmd), [security slides](https://github.com/kavonrtep/r_intro/blob/main/Proteome_analysis_project/notes/agentic_coding_security_slides.qmd) | Reuse agentic methods early; retain plan/specification, small diffs, tests, security; update provider-specific instructions |
| [SARS-CoV analysis](https://github.com/kavonrtep/r_intro/tree/main/Example_projects/SARS-CoV_analysis_project), [clade waves](https://github.com/kavonrtep/r_intro/tree/main/Example_projects/SARS-CoV_clade_waves), [geographic projection](https://github.com/kavonrtep/r_intro/tree/main/Example_projects/SARS-CoV_geographic_projection), [mutation heatmap](https://github.com/kavonrtep/r_intro/tree/main/Example_projects/SARS-CoV_mutation_heatmap) | Advanced project options with useful real-world pitfalls; inspect data access terms and refine scientific claims (separated tip blocks are not conclusive independent origins) |
| [data](https://github.com/kavonrtep/r_intro/tree/main/data) | Shared dataset inventory; eliminate unnecessary source duplication; store provenance and redistribution terms |

Migration tracking: maintain `docs/migration.tsv` with columns `legacy_path`, `legacy_commit`, `new_path`, `status`, `license_review`, `validation`, `notes`. Status values: `planned`, `reviewed`, `adapted`, `validated`, `published`, `deferred`. Preserve legacy links in new pages as useful references, not runtime dependencies. Do not copy generated HTML, old notebook bundles, R caches or large duplicated datasets as the default migration method.

### 5.3 Concept inventory and coverage parity

*Added in v1.1.* [`docs/concept-inventory.md`](docs/concept-inventory.md) lists, for every module, each concept with its competency level (Section 4.6), its legacy source and the coverage status of the current draft. It is the content specification for Concepts guides.

- **Coverage parity.** A module's Concepts guide MUST cover every concept that the corresponding legacy lecture taught, unless the inventory moves it to another module or marks it as dropped with a reason. Coverage MAY exceed the legacy lecture, and it SHOULD do so for infrastructure and agent topics.
- **Reuse stance.** "Avoid one-to-one migration" applies to prose, slides, datasets and assignments. It does not apply to topic coverage or depth. Keep the legacy concepts and level, and rewrite the explanations, examples and data for the new format. Legacy notes are the minimum checklist, not a template.
- **Updating the inventory.** Add, move or drop concepts in the inventory before changing a Concepts guide. Record the reason for each drop. Update the status column when a module is rewritten.
- **Review.** Before a module is marked ready, the instructor compares its Concepts guide with the inventory and the legacy lecture (Section 15, teaching-depth review).

## 6. Website product requirements

### 6.1 Information architecture

The new course website MUST be the canonical student-facing entry point. The repository is the source and development interface for maintainers. Use Quarto website navigation, search, listings and HTML outputs rather than a custom web application.

| Navigation | Required content |
|---|---|
| Home | Course purpose, who it is for, how to start, a visual course map of core and extension modules, announcements or current course version. Status text MUST be current. |
| Start here | *Added in v1.1.* How the course works: the weekly rhythm (read Concepts before class, practise, class session, assignment), how a module page is organised, what W/R/A levels and assistance modes mean for the student, the website vs downloaded projects, how assessment relates to practice, and where to get help. Linked first from the home page and the navbar. |
| Lessons | Ordered curriculum; grouped into fundamentals, data analysis, bioinformatics and software development |
| Exercises | Discoverable practice catalogue with topics, prerequisites, assistance mode, difficulty and links to exercises |
| Projects | Catalogue of downloadable, independent projects with summaries, requirements, expected outputs and release downloads |
| Reference | R syntax and data structures, package discovery, debugging, Git, testing, agent workflows, reproducibility, scientific pitfalls |
| Setup | Supported development environments, installation, first-run check, troubleshooting, safe agent configuration. Students install one course environment for core modules 1–8 and 11–12, plus one optional Bioconductor environment for modules 9–10 and extensions. Additional per-task environments are not acceptable for core modules. |
| Glossary | *Added in v1.1.* One page defining course terms (R, statistics, Git, shell, agent terms), linked from first use in Concepts guides |
| Gallery | Optional collection of reproducible examples and approved student work; add only with permission and rights review |
| Assessment | Published learning expectations, assessment policy and rubrics; no private answer keys or student records |

Use stable human-readable slugs rather than date- or week-dependent URLs. A schedule page can map modules to calendar dates without renaming the content. The current module and section must be easy to identify. Include previous/next navigation, a table of contents for longer pages, breadcrumbs or equivalent section context, search, links back to exercises/projects, and a visible source repository link. Mark not-yet-migrated modules clearly; do not make incomplete content appear finished.

### 6.2 Page design and content style

- Use a restrained scientific/educational visual style: readable typography, moderate content width, distinct headings, high-contrast code blocks, consistent callouts, light/dark theme if supported reliably, responsive layout.
- Prioritize content over decorative artwork; figures and diagrams should serve a teaching purpose and include captions/alt text.
- Show copyable syntax-highlighted R code. Avoid excessive collapsed content, especially hiding essential reasoning or assumptions. Hints and formative solutions may be collapsed.
- Show expected outputs near examples; use small tables and compact plots when helpful. Do not depend on executing a large analysis to read a lesson.
- Use English as a provisional content language, consistent with the legacy course. Confirm before mass migration. Maintain one consistent terminology glossary.
- Separate conceptual explanations, worked examples, active practice, biological interpretation and further reading. Explain unfamiliar code in the context in which it is used.
- Provide clear labels for manual, tutor, collaborator and agent tasks. Use text labels in addition to colors/icons.
- Distinguish a generated example or simulated dataset from actual biological observations.
- Support keyboard navigation and readable contrast; no horizontal page overflow on mobile. Desktop is the primary environment for coding, but reading should work on mobile.

### 6.3 Standard module contract

*Revised in v1.1.* Each core module consists of the parts below. Each part is a separate page under one module hub. The hub keeps the module's stable URL.

1. **Overview (hub).** The hub is the module's stable URL and the structured entry point to its parts. Title, stable slug, the biological question, summary, prerequisites, measurable objectives, and a "Before class / In class / After class" box with time estimates that sum to a realistic 90-minute session plus homework. Links to each part, previous and next module.
2. **Concepts guide.** A comprehensive, narrative explanation of every concept in the module's inventory: what it is, why it exists, when to use it, how it fails. It is written for a student learning alone. Requirements:
   - Coverage of all W and R concepts and a mention of all A concepts (Section 5.3).
   - Many small runnable examples, one idea each, with visible output. The examples run in the browser where webR supports the packages (Section 7.1). Otherwise they are evaluated at render time with frozen output.
   - Predict-then-run prompts, common errors with their messages, and "check yourself" questions with collapsible answers.
   - Diagrams for structural concepts (object structure, join cardinality, the Git model, package anatomy, reactive graph, agent loop), with alt text.
   - Visible W/R/A labels and links to the glossary and reference pages.
   - Length follows coverage. For orientation, a core Concepts guide typically has 3,000–7,000 words of prose plus examples. A guide much shorter than its legacy lecture needs a stated reason.
3. **Practice.** Exercises with an explicit assistance mode. Core modules 01–05 need at least 8 browser exercises each, covering predict, fill-in, write, debug and audit types (Section 7.1). Later modules need at least 5 exercises, in the browser or locally. Each W concept has at least one exercise. R concepts are practised by prediction, code reading or review of generated code.
4. **Case study.** A worked biological analysis that applies the module's concepts to a realistic question, data set and audit, ending in a result the student predicts and verifies. The current lesson drafts are the starting point for case studies.
5. **Mental models.** *Added 2026-12-23.* The ideas behind the module's code that hold in any language or tool (for example the shape of each table operation, split–apply–combine, overlaps as joins, the reactive graph), drawn as schematics in the style of the Posit cheatsheets, with one or two lines of text each: 3–5 ideas, a few pen-and-paper tasks with collapsible answers, an optional design note for the assignment, and links back to the modules where each idea returns. About 20 minutes after class, before the assignment. The figures are drawn by scripts in `scripts/figures/`, and the slides reuse them. A reference page collects every module's ideas in one place.
6. **Assignment.** Homework or a project step with inputs, outputs, success criteria, assistance mode and a link to a starter project where relevant.
7. **Summary.** A short cheat sheet of the functions and commands introduced, a self-check list mapped to objectives, further reading, and provenance for adapted legacy material and data.
8. **Slides.** *Added 2026-12-15.* A reveal.js deck of the same topics for classroom discussion, not a copy of the Concepts guide: short statements of each key idea, predict-then-reveal questions, "what goes wrong" examples, discussion questions, the case-study questions and the assignment hand-in. Code is evaluated at render time; outputs are revealed as fragments. Students can use the deck for revision.

**Time budget.** *Added 2026-12-15.* Each core module fits about 3 hours of student work outside class: about 1 hour before class (Concepts guide) and about 2 hours after (remaining practice and the assignment). The case study and part of the practice are done in class. The hub's week plan must add up to these figures. The Mental models page (about 20 minutes) is part of the 2 hours after class.

Extension modules follow the same contract. They need a Concepts guide, at least 3 exercises and an optional assignment. They do not need class time boxes.

Instructor-facing material (review status, pacing notes, links to legacy lectures used during authoring) MUST NOT appear in the student view. Keep it in `docs/` or a clearly separated instructor page.

### 6.4 Functional requirements

| ID | Priority | Requirement | Acceptance criterion |
|---|---|---|---|
| WEB-01 | P0 | Render a static Quarto site with global navigation and search | Home, lessons, exercises, projects, reference and setup index pages render and are accessible under the project-site base path |
| WEB-02 | P0 | Show a complete prototype lesson with readable code, objectives, exercise and project link | A student can navigate from home to lesson, practice, starter and next step without browsing GitHub source |
| WEB-03 | P0 | Support local preview and production render | Documented commands succeed from a clean checkout after setup |
| WEB-04 | P1 | Search/filter exercise and project catalogues using Quarto listings and metadata | New valid content appears without bespoke JS or manual catalogue duplication |
| WEB-05 | P1 | Provide reference pages on key concepts | Topic links resolve and concepts can be accessed independent of teaching week |
| WEB-06 | P1 | Support lecture slides, selected plots and reproducible reports | Slides and examples are linked, readable and share assets where possible |
| WEB-07 | P1 | Make migration status visible | Unpublished modules are marked planned or legacy reference; no dead placeholder download links |
| WEB-08 | P2 | Add a gallery of demos and selected projects | Examples have provenance, accessibility fallback and publication permission |
| WEB-09 | P1 | Student orientation | Start-here page, course map and per-module Before/In/After box exist; a test reader can state what to do first and each week without other help |
| WEB-10 | P1 | Concepts guides with runnable examples | Every core module has a Concepts guide meeting Section 6.3; examples execute in the browser or show frozen render-time output; no hand-typed output comments in Concepts guides |

## 7. Interactive exercise system

### 7.1 Browser runtime

Use the Quarto Live extension with webR as the preferred solution for interactive R code blocks and formative exercises. webR runs R through WebAssembly in the browser, allowing static hosting without a per-student R server. Pin a tested extension/runtime version and validate installation against upstream documentation. Do not assume arbitrary native R/Bioconductor libraries will work in WebAssembly.

Supported exercise types:

| Type | Example | Feedback |
|---|---|---|
| Run and inspect | Evaluate `class(x)`, `length(x)`, `str(x)` | Show console and output |
| Predict output | Predict `x[x > 10]` before running | Explain semantics and expected values |
| Fill a gap | Complete an indexing expression or argument | Check result and show progressive hints |
| Write code | Implement a short function on a small input | Compare outputs including edge cases |
| Debug | Repair an intentionally incorrect function or data join | Explain the error after attempt |
| Investigate | Change parameters and observe a plot | Ask for biological interpretation |
| Scientific audit | Identify off-by-one interval length, replication error or incorrect denominator | Explain the underlying assumption, not just syntax |

*Added in v1.1.* **Runnable examples in Concepts guides.** The webR runtime that powers the exercises also runs the examples in Concepts guides. Use editable, runnable cells for base R, tidyverse, ggplot2 and statistics examples, so that students can change an example and run it again. Make each page readable before anyone runs code, either with cells that run automatically on load or with output rendered next to the cell. Verify which Bioconductor packages (Biostrings, IRanges, GenomicRanges) load in the pinned webR version before choosing a method for modules 09–10. Where they do not load, evaluate the examples at render time with knitr and `freeze`, using the course Bioconductor environment, and show the code as copyable static blocks. Hand-typed output comments are acceptable only in exercises and reference snippets, never as a substitute for executed examples in a Concepts guide. All examples remain covered by the clean-session example check (Section 15.1).

Exercise solutions MUST NOT be judged solely by exact source-code matching if equivalent valid code is possible. Prefer checking values, types, dimensions and behavior. Use deterministic small inputs; where random examples are used, record or control seeds for reproducibility. Avoid multiple exercises accidentally sharing mutable state; use independent environments or explicit reset/setup. Exercise instructions must say which objects are preloaded and what is expected to be returned.

*Added 2026-12-20.* **The same material in Positron.** The browser is for first contact; Positron on the course server is where students work (Section 11.3). Every module's Concepts guide, case study and practice page MUST therefore also exist as a folder of R scripts with their data (`concepts.R`, `case-study.R`, `practice.R` with a local `check()` that runs the page's own checks, `checks.R`, `data/`), generated from the pages by `scripts/build_practice.py` and verified in the build: every hidden solution must pass its generated check. The folders are published as ZIPs under `downloads/practice/` for students' own computers, and are installed on the server in each student's `~/practice` (`classroom/install-practice.sh`, which also installs the student command `course-practice`). Each module page explains how to open them in Positron. An update replaces only files the student has not changed; a changed file is kept and the new version saved next to it.

### 7.2 Example exercise design

**ID:** `r-fundamentals-logical-index-01`  
**Mode:** Manual  
**Objective:** Select vector elements using a logical condition.  
**Starter:**

```r
x <- c(5, 12, 8, 25, 3, 18)
# Select values greater than 10.
x[...]
```

Expected value: `c(12, 25, 18)`. Hints: evaluate `x > 10` on its own, inspect its type, then use it to subset the vector. Feedback should distinguish returning a logical vector from returning selected numeric values. A follow-up asks students to change `>` to `>=` and predict the result when a value equals 10.

For genomic coordinates, use `start <- c(100, 300, 500)` and `end <- c(200, 400, 600)`. Ask students to predict the output of `end - start > 100`, then compare half-open and 1-based inclusive intervals. This links code comprehension to a biological convention.

### 7.3 Exercise metadata and requirements

Suggested metadata fields: stable `exercise_id`, title, lesson/topic, objectives, difficulty, estimated minutes, assistance mode, runtime (`browser`, `local`, `conceptual`), prerequisite packages, hints availability, status and provenance. Use Quarto front matter or one validated manifest as the source of truth; do not introduce a database for static content.

| ID | Priority | Requirement | Acceptance criterion |
|---|---|---|---|
| EX-01 | P0 | Demonstrate a working Quarto Live exercise on the deployed site | Code can be edited/run; correct and incorrect answers yield meaningful feedback; reset works |
| EX-02 | P0 | Support readable fallback | If webR fails to load, instructions and source are accessible and exercise can be run locally in R |
| EX-03 | P1 | Exercise catalogue with metadata | Exercise IDs unique; filters/links reflect published status and assistance modes |
| EX-04 | P1 | Robust checking and progressive feedback | Representative correct alternatives pass; known incorrect answers fail; hints do not immediately reveal the solution |
| EX-05 | P1 | Limit runtime overhead | Load interactive runtime only on pages that use it when practical; ordinary pages remain lightweight |
| EX-06 | P2 | Parameterized/randomized practice | Reproducible randomized variants tested for valid inputs and answer checking |

### 7.4 Boundaries

Browser exercises are public formative learning tools. Students can inspect HTML, JavaScript and embedded solution data. Never use client-side checks as a secure grade mechanism. Do not collect student identities or exercise answers in MVP. Show an alternative local R route if WebAssembly, network policies, package downloads or service-worker behavior prevent execution. Test actual GitHub Pages deployment (subdirectory, HTTPS, resources, browser cache); localhost success alone is insufficient.

## 8. Self-contained student project distribution

### 8.1 Project types and student experience

| Type | Typical scope | Delivery |
|---|---|---|
| Exercise bundle | One script, small dataset, instructions | Small ZIP or individual downloadable files |
| Mini-project | Several scripts/functions, data, tests, report | Versioned ZIP with independent project root |
| Longitudinal project | Multi-session analysis evolving into reusable software | Initial starter plus optional checkpoint bundles; student retains own Git history |
| Capstone | Larger scientific investigation, package/app/report | ZIP or separate GitHub template if independent repository provisioning is valuable |

Student workflow: browse project page → read objectives and setup → download versioned starter → extract into own directory → open that directory in IDE → restore dependencies if needed → run documented smoke check → initialize own Git repository → implement and test in declared assistance mode → submit according to course policy. Students MUST NOT need to clone the teaching source repository, use `../` paths into it, or copy files from unrelated lessons.

For a local starter, use `git init`, `git add .`, and `git commit -m "Initial project"` after confirming `.gitignore` and Git identity. A student can use Git locally without publishing to GitHub. Avoid requiring public repositories for student work. If GitHub templates or classroom repositories are used later, make privacy and permissions explicit.

### 8.2 Starter contract

A complete starter should use the following layout as appropriate for its complexity (not every beginner exercise needs every directory):

```text
bacterial-growth/
  README.md                 # objectives, setup, run commands, submission
  TASKS.md                  # tasks, modes, outputs and acceptance criteria
  AGENTS.md                 # educational behavior for this project
  .gitignore
  renv.lock                 # when external packages are required
  .Rprofile                 # only if generated/needed by renv
  renv/activate.R           # when required for self-contained renv setup
  data/
    growth_curves.tsv
    README.md               # schema, origin, units, license/provenance
  R/
    growth_functions.R      # small functions, TODOs where educationally useful
  scripts/
    01_explore.R
    02_analyse.R
  tests/
    test_growth.R
  report.qmd
```

Use a suitable package-specific structure for package starters. Every starter MUST contain a README, clear task definition, input provenance, setup/run instructions, expected outputs, and an appropriate `.gitignore`. Include `AGENTS.md` for tasks where agents may be used. Keep raw input files immutable by convention. Use project-relative paths; do not hardcode instructor home directories. State R version, system dependencies, OS caveats, optional packages, external network requirements, and approximate download size. A beginner starter can deliberately be base-R-only and avoid a heavy dependency manager.

A starter is intentionally incomplete where learning objectives require it. Its smoke check MUST succeed for setup and supplied scaffolding; learner-targeted TODO tests may fail until completed, and those expected failures MUST be identified. CI MUST distinguish broken infrastructure from intentional exercise failures. Reference implementations and private assessment tests must not be silently included in public archives.

### 8.3 Project metadata

Maintain a validated machine-readable project manifest, or front matter feeding the manifest, with one canonical project ID and version. Suggested schema (illustrative, not final):

```yaml
id: bacterial-growth
version: 0.1.0
title: Bacterial growth analysis
status: published
level: beginner
estimated_minutes: 45
lessons: [r-fundamentals, data-structures]
assistance_modes: [manual, tutor]
packages: []
source_dir: starters/bacterial-growth
archive: bacterial-growth-0.1.0.zip
release_tag: course-v0.1.0
# Build generates archive_bytes and sha256; publish only verified download URLs.
```

Catalogue pages display description, difficulty, duration, objectives, prerequisites, R packages, data provenance, assistance mode, archive size/version, expected outputs and download link. Stable project IDs should be reused across versions. A checkpoint bundle must identify what differs from the original starter and explain whether students should merge selected files or start a separate directory; never overwrite student work automatically.

### 8.4 Build and release behavior

- Implement a small deterministic packaging script (Python standard library preferred) that consumes a manifest and uses an explicit allowlist or reviewed file patterns. No symlinks, path traversal, secrets, temporary files, Git history, caches, installed libraries, or instructor-only solutions in archives.
- Archive paths MUST contain one project root and valid portable filenames. Calculate SHA-256, bytes and version information. Fail on missing required files, invalid manifest or disallowed content. Sort inputs and normalize archive metadata if feasible for reproducible bytes.
- Test by extracting to a new temporary directory outside the source checkout. Run the supplied smoke command; verify data files, paths and declared dependencies. No undeclared network calls. Full completed reference validation can be performed separately in instructor-only storage.
- P0: serve the small first starter from Pages under a stable relative `downloads/` path; prove the complete download journey before introducing release automation.
- P1: publish versioned mini-project and capstone archives via GitHub Releases. Use explicit release tags and asset names; link published pages to verified assets, not mutable latest-release URLs where assignment version matters. Preserve prior released versions.
- GitHub Actions build artifacts are temporary and are not the public student distribution mechanism. For a release, build and validate archives first, publish assets, verify availability/checksums, then publish site links. Do not publish a catalogue entry with nonexistent assets.

| ID | Priority | Requirement | Acceptance criterion |
|---|---|---|---|
| PROJ-01 | P0 | One downloadable self-contained starter | ZIP extracts cleanly outside repo and learner follows README without hidden files or source checkout |
| PROJ-02 | P0 | Explicit tasks and agent context | README/TASKS specify outputs and modes; AGENTS appropriate to learner level |
| PROJ-03 | P0 | Reproducible archive packaging | Script rejects excluded content and emits manifest/checksum; documented setup smoke check passes |
| PROJ-04 | P1 | Versioned Releases distribution | Published download links resolve to intended versions; checksums match; old versions remain accessible |
| PROJ-05 | P1 | Multiple project pathways and checkpoint support | Catalogue contains distinct beginner/intermediate/advanced projects and a longitudinal example |
| PROJ-06 | P1 | Isolated dependency management | External dependencies documented and restorable; CI checks representative fresh environments |

## 9. Project curriculum and deliverables

### 9.1 Longitudinal project A: bacterial growth analysis

Reuse the legacy dnaA mutant vs wild-type example. Start with base R calculations and a plot. Gradually introduce data cleaning, tidy format, handling replicates, functions, unit tests, estimates of growth parameters, model diagnostics, and Quarto reporting. Optionally convert the analysis to a package/app. Treat the independent biological replicate as the unit of observation; time points from the same replicate are not independent. An OD threshold can be a teaching proxy, not a proof of exponential growth onset. Decide whether data are simulated or experimental by inspecting provenance, and label accordingly.

### 9.2 Longitudinal project B: assemblyQC (working package name)

Reuse the existing assembly statistics CLI assignment. This is the recommended primary example for software development because its core metrics can be checked manually and it supports a clear progression from algorithm to function to package to application.

1. Read a small FASTA index or length vector; inspect types and validate positive lengths.
2. Implement total assembly length, N50, L50, number of contigs and length distribution.
3. Design tests before implementation; test unsorted vectors, one contig, ties, exact half-total boundary, invalid or empty input (explicit policy), and large lengths without integer overflow.
4. Process multiple assemblies through a simple CLI or driver script; save machine-readable results and plots.
5. Create a small package with exported, documented functions; run `devtools::document()`, `devtools::test()` and `devtools::check()` (or equivalent R CMD check). Explain any check notes; no unresolved errors/warnings for the teaching reference.
6. Build a Shiny app that uses the package rather than reimplementing metrics; filter by minimum contig length and explicitly label the recalculated total/N50/L50 as applying to retained contigs.
7. Explain limitations: N50 measures contiguity, not genome completeness, correctness, or biological quality; thresholding changes the denominator.

Example independent test: `calculate_n50(c(10, 8, 2))` should return `10`; `calculate_n50(c(2, 8, 10))` also returns `10`; `calculate_n50(c(4,4,4))` returns `4`. Additional tests should verify L50 and boundary behavior, not merely mirror the implementation. Avoid inventing assumptions about invalid inputs; document a clear contract.

Package minimum: 3–5 useful exported functions, `DESCRIPTION`, generated `NAMESPACE`, roxygen2 documentation and examples, tests, README, example data if permitted, install instructions and successful checks. Use `usethis`, `devtools`, `roxygen2`, `testthat`; do not require CRAN publication. Explicit package dependencies belong in `DESCRIPTION`, not only `renv.lock`.

Shiny minimum: a working local app, input controls, validated input, reactive calculation, one meaningful plot/table, downloadable results when useful, readable code and a test or documented manual test plan. Teach `input`, `output`, `reactive()`, render functions, event-based execution and the separation of analysis from interface. Delegate layout refinements to the agent only after students understand the reactive data flow. Use `bslib` for UI as appropriate. For browser deployment, only export a compatible app via Shinylive after verifying dependencies; otherwise provide a local run command and static screenshot/example output.

### 9.3 Advanced project catalogue

| Project | Reuse / proposed scope | Key scientific verification |
|---|---|---|
| Proteome thermal adaptation | TEMPURA metadata, UniProt reference proteomes, amino-acid composition, exploratory statistics, PCA, Quarto, optional targets | One observation per proteome, compositional data constraints, taxonomy confounding, sampling bias, predictive validation; ~30 species limits inference; avoid claiming full phylogenetic control without suitable data/model |
| SARS-CoV-2 phylogenetic explorer | Legacy four project variants; trees, metadata, clade dynamics, mutations, geographical visualization | Unique tip identifiers, correct date/branch units, missing vs absent mutations, uneven sampling, uncertainty of ancestral states; geography of sampling not infection origin |
| RNA-seq explorer | Pasilla dataset; validate counts/metadata, DESeq2 design, PCA, MA/volcano plots, interactive report or app | Raw count assumptions, matched sample order, contrast direction, dispersion/design, multiple testing, experimental replicates |
| Genomic overlap / repeat landscape | Legacy peak/gene and genomic visualization exercises; optionally use small public or cleared repeat annotation datasets | Coordinate conventions, strand, overlapping annotations, denominator choice, genome assembly completeness, non-independent species |
| Microbiome explorer | Legacy QIIME dataset; composition, diversity, sample metadata, ordination | Compositionality, sample metadata keys, filtering, normalization and sampling effort |
| Student research project | Data from own research or an approved public dataset | Access permission, privacy, appropriate statistical design and scope; require an equivalent public/synthetic example if restricted data cannot be shared |

Projects must not depend on unrestricted live APIs for routine student execution. Provide cached, legally redistributable small inputs; for optional retrieval tasks, document API terms, rate limits, retries, provenance, caching and offline fallback. Do not redistribute restricted SARS-CoV-2 data without checking origin and terms.

### 9.4 Capstone standard

Begin around session 6. Each student defines a question, inputs, outputs, constraints, validation plan and milestones. Require a reproducible repository, documented code, data provenance, meaningful tests, report with scientific interpretation and limitations, and a live defense. The package or Shiny deliverable can be a project choice, but all students should experience both in the guided core lessons. Avoid grading UI complexity as a proxy for learning. Keep the project's scope small enough that the student can explain critical code and results.

## 10. Agent-assisted development requirements

### 10.1 Student-facing agent instructions

Publish a general guide and include scoped `AGENTS.md` files in starters. Agent support differs across tools, so explain how to load equivalent instructions manually. Do not require a specific model or trust the agent's self-reported compliance. Use agents inside isolated student project directories; no broad home-directory access, credential access, automatic destructive shell actions or unrestricted package installation.

Suggested common instructions for a student starter:

```markdown
# Educational R project — agent instructions

## Learning mode
Follow the mode specified in TASKS.md for the current task.
In manual mode do not supply assistance; in tutor mode offer questions,
conceptual explanations and hints rather than a complete solution.
In collaborator mode generate only the requested small code sections.
In agent mode propose a plan, then make small reviewable changes.

## Code and scientific correctness
- Prefer readable idiomatic R; explain unfamiliar syntax and object types.
- Do not silently drop observations, impute missing data or change units.
- Check identifiers, dimensions, data types, coordinates and assumptions.
- Verify unfamiliar APIs against installed package help or official docs.
- Do not invent results or choose statistical methods without justification.
- Preserve raw inputs; use relative paths and avoid hidden global state.
- Propose independently checkable expected results before implementation.

## Development workflow
- Read README.md and TASKS.md first; stay within the project scope.
- Review the plan before broad changes; keep diffs small and understandable.
- Ask before adding dependencies, accessing external data or changing files
  outside the stated task; never expose keys or confidential information.
- Run tests and clean-session checks; report failures and limitations.
- Summarize changed files and identify code the learner should understand.
```

### 10.2 Course-authoring Codex instructions

The new repository's root `AGENTS.md` must be distinct from student starter instructions. Its purpose is to guide Codex in implementing and maintaining the course. Do not copy course-authoring rules into starter archives. It SHOULD instruct the agent to read `PRD.md` and `docs/concept-inventory.md`, respect priority and scope, inspect existing files first, preserve legacy sources, use simple conventions, make small commits only when requested, verify builds and tests, avoid fabricated claims, and update migration and decision records. Do not automatically publish or push unless explicitly authorized by the instructor or by configured CI on approved branches.

| ID | Priority | Requirement | Acceptance criterion |
|---|---|---|---|
| AI-01 | P0 | Explain learning modes and safe AI use | Setup/reference page and first starter declare modes and rules |
| AI-02 | P0 | Separate maintainer and student agent context | Root AGENTS.md governs course authoring; starter AGENTS.md governs its tasks; packaging excludes unrelated instructions |
| AI-03 | P1 | Integrate agent review and testing across modules | Each agent-enabled project includes specification, independently checkable tests and code review tasks |
| AI-04 | P1 | Provider-neutral access | A student with a different agent or no agent can complete equivalent learning objectives |
| AI-05 | P1 | Safe workspace practices | Guide covers credentials, data confidentiality, package installation, sandbox/permissions, reviewing commands and diffs |

## 11. Development environment and dependency strategy

### 11.1 IDE decision

Preferred primary IDE candidate: Positron, because of its interactive R console, data/object inspection and general-purpose project development model. Compare with VS Code (flexible agent ecosystem, more R setup) and RStudio (excellent conventional R environment and package development). Codex is the instructor's chosen development agent for the new course repository; this does not automatically make it the required student agent. Posit Assistant or a terminal coding agent is a candidate for demonstrations, subject to availability, student access and privacy policy.

Before standardizing, pilot on actual classroom infrastructure and representative student systems. Verify console, script execution, data explorer, plots, debugging, Git, Quarto render, package checks, Shiny launch, agent interaction and credential behavior. Publish a supported environment matrix and troubleshooting guide. Do not promise every VS Code extension works in Positron.

### 11.2 Recommended stack

| Component | Role | Priority |
|---|---|---|
| R, base R | Primary language and semantic foundation | Core |
| Git | Independent versioned projects, diffs and reproducibility | Core |
| Quarto | Website, reports and slides | Core |
| tidyverse / ggplot2 | Wrangling and visualization | Core |
| testthat / stopifnot | Tests and invariants | Core |
| renv | Reproducible project-level R dependencies | Core for nontrivial projects |
| BiocManager / Biostrings / GenomicRanges / DESeq2 | Specialized biological data structures and analyses | Core or selected pathways |
| usethis / devtools / roxygen2 | Package lifecycle | Core |
| shiny / bslib | Interactive apps | Core |
| targets | Dependency-based reproducible workflows | Recommended extension |
| air or styler / lintr | Code formatting and static checks | Recommended; select one formatting approach |
| ape / ggtree / treeio / phyloseq / Gviz etc. | Specialized projects | Selected pathways |
| DuckDB / Arrow / tidymodels / pkgdown / plumber / ellmer / GitHub Actions | Optional advanced data and software topics | P2 |

Use a lightweight, versioned authoring environment for the website, separate from student project dependencies. A website build should not install every large Bioconductor genome package merely to render static content. Use project-local `renv` for nontrivial local student projects, document compatible R/Bioconductor release versions and OS-level requirements. `renv.lock` does not pin the operating system, external executables or Quarto itself; document those separately. Do not commit installed libraries. Consider a shared instructor-prepared lab environment or container only if the IDE pilot demonstrates a need; avoid requiring Docker from beginners by default.

### 11.3 Classroom server and remote access

Added in v1.1. Students run Positron Desktop on university or home computers and connect with Positron Remote SSH to a Linux classroom server administered by the instructor. R, the two course environments, projects, Git and Quarto run on the server; browser exercises run locally. This replaces the remote-desktop (RDP) access of the earlier course. The server accepts only SSH keys. The instructor issues one passphrase-protected key per student; students keep it on their university home drive and run a setup script once per computer from a Positron terminal. In module 06 they create their own per-device keys. University IT installs Positron on classroom computers; at home students use the user-level installer. A local Conda installation of `r-course` is the documented fallback. The whole class shares one instance on the university OpenStack (planned flavour 32 vCPU, 64 GiB RAM), with per-user resource limits, rather than one virtual machine per student as in the earlier course: one environment for everyone, and assignment repositories on the same machine as the student accounts. OpenStack offers no API access, so the instance is created in its web interface and configured over SSH with the scripts in this repository; backups are regular instance snapshots plus an off-server copy of the assignment repositories. Scripts are in `classroom/`; procedure, sizing, backup and open checks are in `docs/vps-requirements.md`; rationale in `docs/decisions/0002-classroom-server-ssh.md`.

*Added 2026-12-20.* **Effortless set-up.** A student's first contact with the course must be real work, not configuration. Everything that can be prepared on the server is prepared by the instructor's scripts before the student logs in: the R environments, Positron settings (each course folder names its R environment in `.vscode/settings.json`, so the right R starts when the folder opens), terminals that start in the course environment, the Git name and e-mail, the coding-agent configuration, each assignment repository already cloned into the student's home, and the practice folders. Students do only what cannot be done for them (installing Positron, the SSH key, the e-INFRA key in module 7). The instructor can recreate or update every student's prepared material at any time by rerunning the scripts with the student list; reruns never overwrite or delete a student's own work. Each assignment starter contains a ready script template with every task as a comment block, a short hint per task, and a legend of the assistance modes in `TASKS.md`.

### 11.4 Assignment hand-in

*Added 2026-12-15.* For each assignment the instructor creates one bare Git repository per student on the course server (`/srv/r-course/git/<account>/<assignment>.git`), seeded with the starter. It belongs to the student and the staff group; other students cannot read it. The script also clones it into the student's home folder, so that students open it in Positron without any Git set-up (accounts get a Git name and e-mail at creation); they work and commit there, and hand in with `git push`; the instructor marks the last commit before the deadline and returns feedback as a commit, which students `git pull`. This replaces ZIP downloads for assignments (project pages keep their ZIPs for independent use), teaches clone, push and pull from module 01 without external accounts, and keeps student work on university infrastructure. From module 06, and for the capstone, students use GitHub: they create an account before the first class and, after module 06, connect it with their own SSH key; the capstone lives in a private GitHub repository shared with the instructor. Scripts: `classroom/create-assignment-repos.sh` and `classroom/collect-assignment.sh`. Rationale: `docs/decisions/0003-assignment-hand-in.md`.

### 11.5 AI assistant service

*Added 2026-12-15.* The course AI service is **e-INFRA CZ AI as a Service** (CERIT-SC): a chat at chat.ai.e-infra.cz and an OpenAI-compatible API at `https://llm.ai.e-infra.cz/v1/`, with documented configurations for coding agents (Claude Code, Codex, OpenCode and editor extensions). Models run on Czech academic infrastructure; queries are not sent to external providers by default and are not used for training. Students register at the start of the course (MetaCentrum account, or the Masaryk University fast-track), because approval can take days, and run two smoke tests: a chat question, and an API call from the course server with a personal API key stored in `~/.e-infra-key` (mode 600). The student procedure is on the setup page. The module 07 agent is OpenCode, run in a terminal on the course server (`docs/decisions/0005-coding-agent.md`, 17 December 2026); its server configuration and key handling are settled when module 07 is written. This service is the default for tutor, collaborator and agent modes; students do not need a commercial subscription. Record: `docs/decisions/0004-ai-service.md`.

## 12. Technical architecture and repository conventions

### 12.1 Architecture

```text
New course source repository
  |-- PRD, authoring rules, migration log and decision records
  |-- Quarto website source, lesson content and browser exercises
  |-- Student starter sources and approved teaching datasets
  |-- Build, packaging and validation scripts
  |
  +-- CI: validate -> build packages -> render -> test -> deploy
        |-- GitHub Pages: static site, selected small downloads and browser demos
        +-- GitHub Releases: versioned downloadable project archives (P1)

Student browser -> read lessons, search, complete webR practice, download project
Student local IDE -> open independent directory, use Git/R/agent, test, report/app
```

No application backend, custom database or student login in MVP. The site and starter archives are public content unless an explicit access decision changes this. Do not rely on obscurity, unlinked URLs or `.gitignore` for secrets or answer-key protection.

### 12.2 Proposed new repository layout

```text
new-course-repo/
  PRD.md
  README.md
  AGENTS.md                     # course maintainer instructions
  LICENSE                       # instructor to select after rights review
  .gitignore
  .github/
    workflows/
      validate.yml               # PR and local equivalent checks
      pages.yml                  # validated build and deployment
      release-projects.yml       # P1, versioned project assets
  docs/
    architecture.md
    decisions/                   # short architecture decision records
    migration.tsv
    authoring-guide.md
    assessment-policy.md         # public policy only
  website/
    _quarto.yml
    index.qmd
    styles.scss                  # choose one consistent styling method
    _extensions/                 # pinned Quarto Live extension
    _freeze/                     # only approved frozen computations when used
    lessons/
      index.qmd
      01-r-fundamentals.qmd
      02-data-structures.qmd
      ...
    exercises/
      index.qmd
      ...
    projects/
      index.qmd
      bacterial-growth.qmd
      assembly-qc.qmd
    reference/
      index.qmd
      r-syntax.qmd
      git.qmd
      debugging-testing.qmd
      agent-workflow.qmd
    setup/
      index.qmd
      installation.qmd
      troubleshooting.qmd
    gallery/                     # optional demos
    assessment/
      index.qmd
    assets/                      # shared small images and site assets
    downloads/                   # generated small bundles, ignored in Git
    _site/                       # generated output, ignored in Git
  starters/
    bacterial-growth/
    assembly-qc/                 # added in later milestones
  templates/
    lesson.qmd
    exercise.qmd
    project-page.qmd
    starter/                     # minimal starter README/AGENTS templates
  manifests/
    projects.yml                 # canonical published project metadata
  data/                          # approved canonical teaching inputs if shared
    README.md
  scripts/
    build_projects.py
    validate_content.py
    check_site.py
  tests/
    fixtures/
    ...                          # tests for authoring/packaging infrastructure
```

This layout is proposed, not mandatory at the level of every filename. Keep the Quarto project nested in `website/` to avoid accidentally rendering the PRD, templates or starter files. The new repository should not contain a full copy of the old course. Shared datasets should have a single maintained source where practical; the packaging step may copy selected files into isolated archives using an explicit manifest. Do not add a directory full of empty placeholders: create real files as milestones need them. Do not create an empty `LICENSE` that falsely implies rights have been decided.

### 12.3 Quarto configuration baseline

The following is a starting point for Codex to validate against the installed Quarto version. Replace owner/repo URL placeholders with actual values once chosen. Restrict resource copying to intended assets and generated small downloads. Choose `.scss` or `.css` consistently; for SCSS use the documented theme configuration.

```yaml
project:
  type: website
  output-dir: _site
  resources:
    - downloads/**

website:
  title: "R for Biologists"
  search: true
  navbar:
    left:
      - href: index.qmd
        text: Home
      - href: lessons/index.qmd
        text: Lessons
      - href: exercises/index.qmd
        text: Exercises
      - href: projects/index.qmd
        text: Projects
      - href: reference/index.qmd
        text: Reference
      - href: setup/index.qmd
        text: Setup
  sidebar:
    - title: Lessons
      style: docked
      contents:
        - lessons/index.qmd
        - lessons/01-r-fundamentals.qmd

format:
  html:
    theme:
      light: flatly
      dark: darkly
    toc: true
    code-copy: true
    code-fold: false
    code-overflow: wrap
    embed-resources: false

execute:
  freeze: auto
```

Configure the actual `site-url`, `repo-url`, navigation, theme and extension options during implementation. Do not put an unresolved placeholder URL in the deployed site. Add Quarto Live as a tested extension only where needed; follow its version-specific format/cell options rather than assuming ordinary knitr chunks are interactive. Use Quarto source-relative links (`.qmd` references) and test generated paths at `https://<owner>.github.io/<new-repository>/`; root-absolute URLs can break project sites. Define explicit render patterns if necessary.

### 12.4 Build contract

Provide one documented, repeatable sequence for development and CI. Proposed commands to implement (not currently present):

```bash
# From the repository root; install documented tools first.
python3 scripts/validate_content.py
python3 scripts/build_projects.py --target pages
quarto preview website

# Production-style build and verification.
python3 scripts/build_projects.py --target pages
quarto render website
python3 scripts/check_site.py --site website/_site
```

Define a simple interface and `--help` for each script. Add an equivalent one-command wrapper if it improves usability; avoid duplicate logic between local and CI. The build must not modify student raw data. Prefer build scripts that work without external APIs or secrets. Ensure CI and local authoring use the same validated Quarto version. For code-containing lessons, use a lightweight R environment with only required dependencies or selectively frozen, locally refreshed computation outputs. `freeze: auto` does not automatically track changes in every external input file: document explicit refresh triggers and verify provenance/checksums when data or dependencies change.

### 12.5 Publishing workflow

Prefer the official GitHub Pages custom Actions workflow with a Pages deployment artifact, rather than committing `_site/` to the main branch. This is a recommended implementation choice, not a requirement to use a particular action version. Enable Pages with source `GitHub Actions` in repository settings, configure the site base path, install validated tool versions, build and test site, upload only `website/_site/`, and deploy to the `github-pages` environment. Consult current official examples for action versions and least-privilege permissions. Deployment needs `pages: write` and `id-token: write`; ordinary PR validation does not. Restrict deployment to authorized default-branch builds and explicit manual dispatch. Use workflow concurrency to avoid overlapping deployments. Do not execute untrusted PR code with deployment tokens.

Build order:

1. Checkout source and set up tools; validate manifests, links, metadata and source conventions.
2. Package approved small starters; validate extraction and smoke tests.
3. Render Quarto and verify generated HTML, links and resource paths.
4. Check deployment size and accidental publication of excluded files.
5. Upload site artifact, deploy only when authorized; report site URL.
6. Perform a deployed-site smoke check, including webR execution and downloads (automated when reliable; otherwise manual checklist).

PRs should build/test without deploying. Failed validation blocks publication. Preserve the last successful deployment; rollback by reverting the relevant commit or redeploying a known-good version. Release archives have a separate, controlled workflow and explicit version tags. Never silently replace a previously distributed asset with different content under the same version.

## 13. Hosting, storage, licensing and security constraints

### 13.1 GitHub Pages and Releases constraints

GitHub's published limits (checked 2026-12-12; re-check before major infrastructure changes):

| Resource | Documented limit / guidance | Course policy |
|---|---|---|
| Pages source repository | 1 GB recommended | Keep comfortably below; monitor Git storage and large files |
| Published Pages website | 1 GB maximum | Target under 250 MB initially; investigate at 250 MB, fail course build above 800 MB (decimal MB) |
| Pages monthly bandwidth | 100 GB soft limit | Minimize duplicated runtime assets and serve large project downloads elsewhere |
| Pages deployment | 10-minute timeout | Keep deployment lightweight; build expensive computations separately |
| Pages build frequency | Soft limit of 10/hour, not applicable to custom Actions builds | Use custom deployment workflow; do not generate unnecessary builds |
| GitHub Releases | Individual asset below 2 GiB; GitHub documents no total release size or bandwidth limit, subject to service terms and current policy | Use versioned ZIPs for larger student bundles; avoid treating Releases as arbitrary bulk scientific storage |

References: [Pages limits](https://docs.github.com/en/pages/getting-started-with-github-pages/github-pages-limits), [large files on GitHub](https://docs.github.com/en/repositories/working-with-files/managing-large-files/about-large-files-on-github), [about releases](https://docs.github.com/en/repositories/releasing-projects-on-github/about-releases). The Pages deployment artifact's packaging limit is not the same as the published site size limit; use the stricter published-site limit for budget checks. GitHub blocks regular Git files above 100 MiB and warns on files over 50 MiB; use a more conservative course policy for committed teaching files.

The legacy repository was previously reported by GitHub as about 66 MiB (compressed repository size, not the uncompressed site). Existing files include ~17 MB ChIP-seq bedGraph, ~14 MB compressed proteome data, and several 3–11 MB self-contained HTML documents. These are reasons to avoid copying legacy HTML and duplicating data, not evidence that the new site will approach the limit.

### 13.2 Storage policy

| Content | Storage location |
|---|---|
| Quarto source, R code, tests, manifests | Git source repository |
| Small redistributable teaching datasets | Git or generated starter resources, with provenance |
| Rendered HTML, figures, shared JS/CSS | Pages build artifact, not committed to main |
| Approved `_freeze` outputs | Git only when necessary to reproducibly render expensive lessons |
| Small first starter ZIP | Pages in P0; migrate to Releases if needed |
| Versioned project ZIPs and medium datasets | GitHub Releases or appropriate archival repository |
| Large biological datasets | Zenodo, original public repository or institutional storage, as appropriate; provide checksums and retrieval instructions |
| Student submissions, confidential data, keys, secure answers | Approved private systems outside public course repository and artifacts |
| Installed R libraries and caches | Local machine / disposable CI cache, not Git or Pages |

Monitor `du -sh .git`, `git count-objects -vH`, and actual `_site` byte count; also check untracked build artifacts. Default to non-self-contained HTML so Quarto pages can share dependencies. Lazy-load interactive runtimes only where needed where supported, and avoid packaging separate copies of the same large runtime for each demonstration. Measure actual overhead before choosing hosting options. An illustrative 30 students downloading 500 MB each consume 15 GB; Releases and external data sources can reduce Pages bandwidth but do not eliminate classroom network constraints.

### 13.3 Rights, privacy, integrity and safety

- Select a code license and teaching-content license with instructor approval. Preserve upstream attribution and comply with third-party terms; public access alone does not imply redistribution rights. Record dataset provenance, accession/version, license/terms, schema, transformations and checksums as appropriate.
- Treat every page, browser solution, starter ZIP, CI log and public Git commit as public. Do not copy sensitive metadata, GISAID-restricted data, keys, tokens, student names/grades, unpublished research or nonredistributable images.
- Keep secure assessment items/solutions outside the public repository entirely, not merely outside the site render list. Removing a secret from a later commit does not erase it from history; rotate exposed credentials and follow appropriate remediation.
- Never embed AI API keys into webR/Shinylive or student archives. Do not create a shared unauthenticated agent endpoint. Use individual authorized credentials or an approved teaching service when available.
- Pin reviewed extensions/dependencies and action versions; review updates and transitive risks. Treat agent-generated commands, downloaded data/scripts and untrusted prompts as untrusted input. Avoid running arbitrary code from public student submissions in privileged CI.

## 14. Assessment requirements

The assessment model is a proposal pending instructor approval. Separate independent programming competence from AI-assisted scientific productivity. Preserve accessibility accommodations and institutional assessment rules.

| Component | Proposed weight | Assessment method |
|---|---:|---|
| Independent R programming | 30% | Supervised practical without AI, ordinary documentation allowed if approved; independently required pass |
| Code review and debugging | 20% | Explain, identify and correct problems in functional-looking code; justify scientific changes |
| Agent-assisted project | 35% | Reproducible analysis, tests, code, documentation and scientific reasoning |
| Live project defense | 15% | Student explains randomly selected code and makes a small independent modification |

Project rubric (within project component): biological question/specification 15%; scientific correctness 25%; testing/validation 20%; code readability/organization 15%; reproducibility/documentation 15%; usefulness/presentation 10%. An attractive UI must not compensate for incorrect biology. Define pass thresholds and grading policies with the instructor; do not invent official requirements.

Examples of defense tasks: explain which rows a filter returns; add explicit missing-data validation to a function; explain the denominator of GC content; demonstrate N50 on a toy vector; identify where reactive input is processed; show that count metadata align with expression columns. Request a concise AI-use disclosure and selected relevant decisions/diffs rather than full private chat transcripts. Keep the disclosure focused on learning and reproducibility.

Browser exercise feedback is formative. Secure tests, Moodle/other LMS integration and grading automation are explicitly out of MVP. If a separate LMS is already used, link its authenticated course page without attempting to replicate it. Independent assessment results and project results should be compared at cohort level to evaluate whether increased project ambition corresponds to real learning.

## 15. Non-functional requirements and quality gates

| ID | Priority | Requirement | Acceptance criterion |
|---|---|---|---|
| NFR-01 | P0 | Maintainability | Simple standard tools; source structure and local build documented; no bespoke web backend |
| NFR-02 | P0 | Navigation correctness | Internal links/assets resolve, including deployed subpath; no placeholder download links |
| NFR-03 | P0 | Publication reproducibility | Clean checkout builds with documented versions and commands; failures are actionable |
| NFR-04 | P0 | Content isolation | Render artifact and starter archives contain only intended public files; no instructor-only materials or secrets |
| NFR-05 | P0 | Accessibility | Readable desktop/mobile pages, keyboard navigation, labeled controls, contrast, figure alt text; non-browser fallback for live exercises |
| NFR-06 | P0 | Scientific trust | Toy examples verified against independent expected results; assumptions and dataset provenance explicit |
| NFR-07 | P1 | Performance | Site size within budget; no unnecessary embedded duplicates; measure browser runtime cold/warm start and ordinary page loads on representative lab network |
| NFR-08 | P1 | Portability | Representative starters validated on the reference Linux environment and at least one other relevant student platform if supported |
| NFR-09 | P1 | Versioning | Course release, starter version and legacy source commit recorded; previous project versions retrievable |
| NFR-10 | P1 | Robustness | A failed interactive runtime has documented local alternative; failed build does not intentionally deploy partial site |
| NFR-11 | P1 | Teaching depth | Each module passes the teaching-depth review below before it is marked ready; technical checks alone never mark a module ready |

### 15.1 Verification strategy

- **Content validation:** unique IDs and slugs, required metadata, valid topic links, status-aware catalogues, migration provenance, valid assistance modes and real download links.
- **Code validation:** run deterministic base R examples and tests with `Rscript --vanilla` or a documented dependency-enabled equivalent; check exact known values, types and errors. Use a clean R session; do not depend on instructor workspace history.
- **Archive tests:** unpack into a fresh temp directory; check path safety, allowlist, required files, absence of secrets/solutions, checksum, data and setup smoke check; separately test completed reference solutions if available privately.
- **Site build:** render from clean checkout; check internal links, assets, public file allowlist, size; use actual project-site base path; check pages in light and dark if both enabled.
- **Browser smoke:** in Chromium and Firefox or supported equivalents, open first lesson, execute correct and incorrect webR answers, inspect output, reset, navigate, download; test fallback with WebAssembly/network blocked. Use Playwright if useful after the first manual validation; do not claim a browser test was performed unless it actually ran.
- **Shiny:** test local launch, input validation, known expected metrics, reactive updates and downloads. For Shinylive, test separately after export on GitHub Pages with actual package dependencies.
- **Instructor review:** scientific correctness, appropriateness of assistance mode, challenge level, accessibility, rights and data provenance; required before a module is marked ready for teaching.
- **Teaching-depth review** (*added in v1.1*): compare the module with its concept inventory and legacy lecture. Check that every W and R concept is explained with a runnable example, that every W concept has an exercise, that the session plan fits about 90 minutes plus homework, and that the Concepts guide can be followed by a student working alone. Record the result and the updated inventory status in the module's pull request. A coding agent may prepare a coverage table, but only the instructor approves the module.

Definition of done for any content change: relevant requirements satisfied, no broken build, tests/checks reported (including limitations), page readable, sources attributable, documentation updated, and no unrelated refactoring. Definition of done for software: reproducible build, meaningful tests, no unresolved critical issues, clear setup instructions and reviewable diff.

## 16. Delivery roadmap and prioritized implementation backlog

Use small vertical slices, not a full migration in one agent task. Each milestone should be independently useful and reviewable. Do not estimate elapsed time until available teaching hours and implementation capacity are known.

### M0 — Bootstrap the new repository (P0)

- Create minimal README, root AGENTS.md, decision log, .gitignore, and retain this PRD at root.
- Inspect the new checkout and available tooling; identify actual repository URL and Pages eligibility. Do not modify the old repository.
- Document the reference environment and local setup; decide website path, build interface, extension/version strategy and deployment workflow.
- Scaffold Quarto website and navigation, with a coherent visual style and clear content status. Add small authoring templates and the migration inventory.
- Create PR validation and a Pages workflow; use placeholders only in nonpublished documentation and ask for approval before remote setting changes.

**Exit criteria:** local site renders from clean checkout, core navigation works, README explains preview and build, deployment configuration is documented, and no legacy source has been changed. WEB-01, WEB-03, NFR-01, NFR-02.

### M1 — Complete the first vertical slice (P0 / MVP)

- Adapt `01_Introduction/Assignment_1.md` and the small growth dataset after provenance review; create first polished lesson with learning objectives and code examples.
- Include three foundational webR exercises (assignment/variables, vector operations and logical indexing or data-frame subsetting), with hints and value-based checking, plus a deliberately flawed code-reading example.
- Implement the bacterial-growth starter, with base R where possible, clear tasks, minimal safe agent instructions, and a setup smoke check. Introduce Git and AI tutor behavior.
- Implement archive builder, manifest, small Pages download, and clean-extraction test. Build catalogue entry and test download and use as a student.
- Publish the site when authorized and test it on the deployed subpath, including real browser R execution and download.

**Exit criteria:** a new student can open the site, learn a concept, execute browser R, receive correct/incorrect feedback, download one project, run it independently, initialize Git, and understand what to implement; instructor can reproduce and extend the entire flow. EX-01/02, PROJ-01/02/03, AI-01/02, WEB-02. If Pages deployment cannot yet be authorized, explicitly record local-only status and remaining deployment checks; do not claim MVP deployed.

### M2 — Foundational teaching release (P1)

- Migrate and adapt lessons 2–5; keep fundamentals hands-on; move tidyverse earlier and integrate base graphics.
- Expand exercise catalogue and reference pages; use consistent metadata and automatic listings; add code prediction, debugging, joins and missing-value audits.
- Pilot Positron and fallback IDEs with real student environment; validate setup, Git, agent access and permissions.
- Add dependency and assessment guidance, sample no-AI exercises, clean-session checks and introductory Quarto reporting.

**Exit criteria:** first five lessons teaching-ready, all core exercises and starter links checked, setup documented, instructor signs off on scope and pacing.

### M3 — Reproducible scientific computing (P1)

- Develop lessons 6–9: statistics/reporting, Biostrings, GenomicRanges and specialized workflows.
- Reuse Pasilla, sequence, zebrafish intervals and selected phylogeny/genomic visualization material; validate methods and data rights.
- Add assemblyQC starter and project-level dependency management, CLI usage and tests; release versioned archives via GitHub Releases.
- Launch capstone specifications; add advanced project choices based on reviewed legacy projects.

**Exit criteria:** each published module has appropriate manual and agent tasks; reference analyses run reproducibly; release links resolve and checksums match.

### M4 — Research software and capstones (P1)

- Implement package and Shiny core lessons (10–11), using shared functions and tests; add final project and defense guidance (12).
- Provide a complete instructor reference assemblyQC package and a small Shiny application; ensure solutions are published only when intended as teaching examples, never as private assessment answers.
- Validate package documentation, check/test commands, Shiny input and output behavior, and final-project rubric.

**Exit criteria:** all 12 modules represented as ready for teaching or explicitly scoped alternatives; working guided package/app; project assessment and defense process approved.

### M2R — Content depth and orientation (P1, added in v1.1)

The M0–M4 deliverables are technically complete, but their lessons do not meet the v1.1 module contract. M2–M4 teaching readiness is reopened. Infrastructure work (release automation, VPS preparation, archive tooling) is frozen except for fixes until M2R reaches module 05.

1. Approve the concept inventory and the curriculum of Section 5.1 (B20).
2. Build student orientation: start-here page, home page with course map, glossary, consolidated setup, instructor material moved out of student pages (B21).
3. Pilot module 01 in the full contract: hub, Concepts guide with runnable webR examples, at least 8 exercises, case study, assignment, summary (B22). The instructor reviews the pilot. Agree on style, length and the exercise mix before scaling.
4. Apply the agreed pattern to modules 02–05 (B23), then to the new modules 06 and 07 (B24), then to 08–10 (B25) and 11–12 (B26). Each module is one reviewable change and passes the teaching-depth review.
5. Extension modules E1–E3 reuse legacy topics. Write them after the core modules (B27). E4–E9 follow on demand (B28).

**Exit criteria:** all core modules meet Section 6.3 and pass the teaching-depth review; WEB-09 and WEB-10 are met; the inventory status shows no W or R gaps in core modules; setup uses at most two environments.

### M5 — Optional enhancements (P2)

- Shinylive demos compatible with webR, exercise randomization, advanced targets pipeline, additional project templates and optional CI for student projects.
- Gallery of approved student artifacts, more accessibility checks, richer references, package website examples and performance optimization.
- Review course evaluation evidence and revise balance of manual vs agent-assisted tasks.

### 16.1 Initial backlog for Codex

| Ticket | Priority | Deliverable | Depends on |
|---|---|---|---|
| B01 | P0 | Root README, AGENTS.md, decision record, ignore patterns | PRD |
| B02 | P0 | Minimal Quarto website and core navigation | B01 |
| B03 | P0 | Build validation and Pages workflow skeleton | B02 |
| B04 | P0 | Lesson and exercise metadata/authoring conventions | B02 |
| B05 | P0 | Tested Quarto Live integration and first three exercises | B02, B04 |
| B06 | P0 | Legacy growth example review and first lesson adaptation | B04 |
| B07 | P0 | Bacterial-growth starter and student AGENTS | B06 |
| B08 | P0 | Manifest-driven ZIP packaging and isolation tests | B07 |
| B09 | P0 | First project page, download, end-to-end checks | B05, B06, B08 |
| B10 | P0 | Authorized deployment and actual browser validation | B03, B09 |
| B11 | P1 | Catalogue listings, reference pages and authoring guide | B09 |
| B12 | P1 | Lessons 2–5, debugging/audit exercise bank | B11 |
| B13 | P1 | IDE/agent pilot and reproducible setup matrix | B01 |
| B14 | P1 | Versioned Release automation | B08 |
| B15 | P1 | Lessons 6–9 and advanced project specifications | B12, B14 |
| B16 | P1 | assemblyQC package lesson and tests | B15 |
| B17 | P1 | Shiny lesson and application | B16 |
| B18 | P1 | Final project defense and assessment materials | B15, B17 |
| B19 | P2 | Shinylive, advanced workflows, gallery, randomized exercises | M4 |
| B20 | P1 | Concept inventory and curriculum approval (`docs/concept-inventory.md`, Section 5.1) | PRD v1.1 |
| B21 | P1 | Start-here page, home course map, glossary, single setup route, instructor material out of student view | B20 |
| B22 | P1 | Module 01 pilot in the full module contract, including runnable Concepts examples | B20 |
| B23 | P1 | Modules 02–05 to the module contract | B22 approved |
| B24 | P1 | New modules 06 `reproducible-projects` and 07 `agentic-development` | B22 approved |
| B25 | P1 | Modules 08–10 to the module contract; Bioconductor execution strategy verified | B23, B24 |
| B26 | P1 | Modules 11–12 to the module contract; capstone page separated | B25 |
| B27 | P2 | Extension modules E1–E3 | B25 |
| B28 | P2 | Extension modules E4–E9 as prioritised by the instructor | B26 |

Ticket order is flexible where dependencies allow. A milestone is complete only when its acceptance criteria are met, not simply when files exist.

## 17. Risks and mitigation

| Risk | Impact | Mitigation |
|---|---|---|
| Students outsource all reasoning to agents | Weak independent R competence | Explicit modes, frequent manual tasks, supervised assessment and live code defense |
| Generated analysis is scientifically wrong but runs | Misleading biological conclusions | Independent toy tests, audit exercises, explicit assumptions, reference checks and instructor review |
| Unequal AI access, quotas or account requirements | Unequal learning opportunities | Pilot access; provider-neutral tasks; no-AI path; approved teaching environment where possible |
| Curriculum too ambitious for introductory course | Cognitive overload | Prioritize fundamentals, use one longitudinal package/app example, optional advanced frameworks, measure workload |
| webR package or browser incompatibility | Interactive tasks fail | Small base R exercises first; pin runtime; real deployment tests; local fallback |
| Heavy Quarto/Bioconductor builds | Slow or unreliable deployment | Lightweight site dependencies, selective freeze, pinned environment, precomputed data and checks |
| Site or repository growth | Hosting limits and slow checkout | Size budgets, shared assets, Releases/external data, provenance manifests, no generated HTML in main |
| Starter relies on source repository or instructor machine | Students cannot run independently | Fresh extraction smoke tests; relative paths; setup and data manifest |
| Public publication of private data or solutions | Privacy, academic integrity, legal risk | Public-content allowlist, separate private assessment storage, rights review, secret scanning |
| Agent changes unrelated files or invents results | Maintenance and trust problems | Root AGENTS, small scoped tickets, verification logs, reviewable diffs |
| Legacy content duplicated or stale | Conflicting teaching instructions | Selective migration, commit-based provenance and single canonical source; link rather than copy unchanged large outputs |
| Shiny app becomes a second analytical implementation | Divergent results and poor testing | Reuse package functions, keep UI and analysis separate, test input/output and calculations |
| Content thinner than the legacy course (observed in v1.0) | Students cannot learn concepts from the site; class time is spent on explanations the site should give | Concept inventory, coverage parity (Section 5.3), module contract (Section 6.3), teaching-depth review gate (Section 15) |
| Agent-written lessons drift toward terse or abstract prose | Pages pass checks but do not teach | Instructor-approved pilot module as a style reference; review of each module against the inventory |

## 18. Open decisions and implementation assumptions

The following reflect choices made in this proposal, not confirmed institutional policy. Resolve blocking decisions before relevant implementation; proceed with safe defaults for M0/M1 rather than waiting on all later choices.

| Decision | Proposed default | When to resolve |
|---|---|---|
| New repository name/owner and canonical site URL | New independent GitHub repo, project Pages site | M0 before deployment |
| Public access and licensing | Public course pages; code/content license chosen by instructor; check data rights | M0/M1 before publication |
| Exact course title, language and branding | Working English title in this PRD; English confirmed (v1.1); restrained visual design | Title: M2R |
| Number/duration of sessions and prerequisites | 12 core modules of about 90 minutes plus homework, then extension modules; novice R learners with uneven experience (confirmed v1.1) | Resolved |
| GitHub Pages deployment mechanism | Custom Actions artifact deployment, authorized main branch | M0 |
| Browser execution | Quarto Live/webR, small tested examples, static fallback | M1 |
| Primary IDE | Positron candidate, VS Code/RStudio fallback; pilot before mandating | M2 |
| Student AI tools/quotas/privacy | Provider-neutral, one approved demo agent, equivalent fallback | M1/M2 |
| R/Bioconductor/Quarto and extension versions | Select and pin tested compatible versions; do not inherit old pins blindly | M0/M1, review before teaching release |
| Starter distribution | Pages for one small MVP ZIP, Releases for versioned larger projects | M1/M3 |
| Project approach | Growth analysis and assemblyQC as longitudinal examples, advanced project choices later | M1/M3 |
| Assessment weights and separate pass threshold | Section 14 proposal; threshold not specified | Before course assessment starts |
| Student project submission system and privacy | Assignments: one private Git repository per student and assignment on the course server, created from the starter; students clone it and hand in with `git push`; feedback is a commit. Capstone: a private GitHub repository shared with the instructor. Students create a GitHub account before the first class. GitHub Classroom is not used (retired by GitHub in August 2026). See Section 11.4 (approved 2026-12-15) | Resolved |
| Dataset redistribution / attribution | Review each input and record provenance; replace restricted files with cleared/synthetic data | Before each migration |
| Website code execution strategy | Lightweight site environment, selective frozen expensive outputs | M0/M1 |
| Gallery / student work | Opt-in only, rights and privacy review | P2 |
| Curriculum order (v1.1) | Core modules as in Section 5.1, with agentic development as module 07 and statistics as 08 (approved 2026-12-14) | Resolved |
| Capstone defense session | Project page plus a separate defense session outside the 12 core modules (approved 2026-12-14) | Resolved |
| Module page layout (v1.1) | Structured hub page with separate Concepts, Practice, Case study, Assignment, Summary and Slides pages (approved 2026-12-14; slides added 2026-12-15) | Resolved |
| AI assistant service | e-INFRA CZ AI as a Service (CERIT-SC) chat and API; students register and run smoke tests at the start of the course; agent tool chosen with module 07 (Section 11.5, 2026-12-15) | Resolved |
| Student time budget | 12–13 classes of 90 minutes; about 3 hours of self-study per week (40 hours in total); about 20 hours for the capstone project and presentation instead of exam preparation (confirmed 2026-12-15) | Resolved |
| Bioconductor examples in the browser | Use webR if the pinned version loads Biostrings and GenomicRanges; otherwise knitr with freeze | B25 |
| Extension module priority | E1 RNA-seq, E2 phylogenetics and E4 Git collaboration first (approved 2026-12-14) | Resolved |

## 19. Reference documentation

### Legacy source of truth

- Original repository: <https://github.com/kavonrtep/r_intro>
- Original syllabus and package instructions: [README](https://github.com/kavonrtep/r_intro/blob/main/README.md), [detailed outline](https://github.com/kavonrtep/r_intro/blob/main/detailed_outline.md), [package installation](https://github.com/kavonrtep/r_intro/blob/main/install_packages.md).
- Full module-to-source migration mapping: Section 5.2. Record immutable commit links at migration time.

### Publishing and technical references

- Quarto websites: <https://quarto.org/docs/websites/>
- Quarto website options: <https://quarto.org/docs/reference/projects/websites.html>
- Quarto publishing to GitHub Pages, including freeze: <https://quarto.org/docs/publishing/github-pages.html>
- Quarto Live: <https://r-wasm.github.io/quarto-live/>
- webR: <https://docs.r-wasm.org/webr/latest/>
- R Shinylive: <https://posit-dev.github.io/r-shinylive/>
- GitHub Pages custom workflows: <https://docs.github.com/en/pages/getting-started-with-github-pages/using-custom-workflows-with-github-pages>
- GitHub Pages limits: <https://docs.github.com/en/pages/getting-started-with-github-pages/github-pages-limits>
- GitHub Releases: <https://docs.github.com/en/repositories/releasing-projects-on-github/about-releases>
- Positron: <https://positron.posit.co/>
- Posit Assistant: <https://assistant.posit.co/docs/>
- VS Code R setup: <https://code.visualstudio.com/docs/languages/r>
- renv: <https://rstudio.github.io/renv/>

### R teaching and scientific software resources

- R for Data Science (2e): <https://r4ds.hadley.nz/>
- Advanced R: <https://adv-r.hadley.nz/>
- R Packages: <https://r-pkgs.org/>
- Mastering Shiny: <https://mastering-shiny.org/>
- testthat: <https://testthat.r-lib.org/>
- targets manual: <https://books.ropensci.org/targets/>
- Bioconductor course materials: <https://www.bioconductor.org/help/course-materials/>
- Quarto guide: <https://quarto.org/docs/guide/>

Technical links are documentation, not evidence that these exact configurations have already been implemented or tested. The core Pages, Quarto Live, Quarto publishing and Shinylive capabilities were checked against their official documentation during PRD preparation. Re-verify specific APIs, action versions and package compatibility at implementation time.

## 20. Instructions to coding agents

### 20.1 Current instruction (v1.1, content-depth phase)

> Read PRD.md sections 1.1, 4.6, 5.1, 5.3, 6.3, 7.1 and 16 (M2R), and `docs/concept-inventory.md`. The course infrastructure is complete; the task now is teaching content. Work on one ticket from B20–B28 at a time. For a module, first open the legacy lecture notes and assignments listed in the inventory in the local legacy checkout (read-only), then write the Concepts guide so that it covers every W and R concept with an explanation and a runnable example, and mentions every A concept. Write for a biology student learning alone: explain what, why, when and how it fails, using small biological examples. Do not compress explanations into audit vignettes; keep audit and scientific-validation material for the case study and exercises. Reuse the existing lesson draft as the case study. Update the inventory status column. Report a coverage table (concept, level, where covered) and the checks run. Do not change build, release or packaging infrastructure unless the ticket requires it.

### 20.2 Original instruction (v1.0, kept for history)

Place this file at the root of the new project directory as `PRD.md`. Start Codex with the following task (copy as a prompt):

> Read PRD.md completely. This is a new independent GitHub repository for an R programming and scientific computing course for biologists. The previous course at https://github.com/kavonrtep/r_intro is a read-only reference, not the target of edits. Inspect the current checkout and available tools, then propose a concise implementation plan for milestone M0 only, mapping tasks to the PRD requirements. Identify blocking decisions, distinguish assumptions from requirements, and record decisions in docs/decisions/. Implement the minimal Quarto site foundation with consistent navigation, root README and AGENTS.md, local build/preview instructions, migration tracking, and a GitHub Pages deployment workflow appropriate for the actual repository. Keep the site simple and do not migrate all lessons or add unnecessary frameworks. Use a few small reviewable changes and validate the local render and links. Do not push, publish, change remote settings, modify the legacy repo, or claim successful tests unless actually authorized and verified. Report changed files, commands run, results, blockers, and the next step toward M1. If tooling is missing, document the gap and complete what can be verified without silently substituting a different architecture.

After reviewing M0, the next task should be M1: implement the first complete lesson, three small browser-based R exercises, one downloadable bacterial-growth starter, and the complete validated student journey. Only then scale the course content and advanced features.

---

**Document boundary:** this PRD defines requirements and a proposed implementation approach. It does not create or alter any GitHub repository, deploy a website, install extensions, or validate the actual R teaching environment. The original course materials were inspected selectively; scientific, licensing and reproducibility review remains part of migration. All implementation choices and open decisions should be reviewed by the instructor before being treated as final policy.
