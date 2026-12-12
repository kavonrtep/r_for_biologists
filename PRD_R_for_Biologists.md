# Product Requirements Document
## R Programming and Scientific Computing for Biologists
### An agent-assisted, project-based course hosted on GitHub Pages

| Field | Value |
|---|---|
| Document status | v1.0 — proposed implementation baseline |
| Date | 2026-12-12 |
| Product owner / instructor | Petr Novak |
| Working course name | R Programming and Scientific Computing for Biologists |
| Working subtitle | From R fundamentals to AI-assisted research software development |
| Legacy course | [kavonrtep/r_intro](https://github.com/kavonrtep/r_intro) |
| New repository | To be selected by the instructor; independent of the legacy repository |
| Intended implementation workflow | Local development with Codex, Git, and small reviewable commits |
| Publication target | GitHub Pages (static Quarto website) |
| Intended audience | Biology and bioinformatics students with little or uneven programming experience |
| Planning assumption | Approximately 12 sessions; duration, assessment rules and language to be confirmed |

**Purpose of this document.** Define the educational product, technical architecture, content migration, implementation priorities, and testable acceptance criteria for a new course repository. This document is intended to be placed at the root of that repository as `PRD.md` and used as a long-lived specification for coding agents and the instructor.

**Requirement terminology:** MUST = required for the specified release; SHOULD = preferred unless a documented reason prevents it; MAY = optional. P0 = foundation/MVP; P1 = first redesigned teaching release; P2 = subsequent enrichment. A proposed default is not an instructor-approved policy. Decisions still requiring approval are listed in Section 18.

---

## 1. Executive summary

The existing introductory R course teaches fundamental programming, data analysis, visualization, reproducible reporting and bioinformatics. In its final sessions it already introduces coding agents through substantial projects on proteome adaptation and SARS-CoV-2 analysis. The rapid adoption of agentic development changes the level of complexity that students can address, but it does not eliminate the need for programming literacy or scientific judgment.

The redesigned course will teach students to progress from a biological question to a tested, reproducible and reusable computational solution. Students will learn R syntax and data structures directly while progressively using AI agents to assist with larger implementations, unfamiliar packages, scientific workflows, R package development and Shiny applications.

The course will be presented as a searchable, readable, interactive website rather than as a collection of directories that students must clone. GitHub Pages is the primary delivery mechanism; Quarto is the recommended publishing framework. Browser-based R exercises provide immediate low-friction practice. Larger assignments are distributed as self-contained downloadable projects that students open in their own IDE and version-control independently.

The new repository is developed independently. The previous repository remains a reference and source of selected teaching material; it is not the target of an in-place migration. Existing materials will be reused selectively and progressively, preserving valuable biological examples while updating pedagogy, code and publication structure.

### 1.1 Product principles

1. **R literacy is non-negotiable.** Students must be able to read, write, predict and modify basic R code without a coding agent.
2. **Scientific correctness precedes software polish.** An executable script or attractive figure is not proof of a valid analysis.
3. **Agents amplify knowledge rather than replace it.** Delegate implementation detail gradually; retain student responsibility for assumptions, specifications, tests and interpretation.
4. **The website is the learning interface.** Repository navigation, cloning and build tools are not prerequisites for reading a lesson.
5. **Projects are portable.** A student receives only the data, code and instructions needed for the task, with no hidden dependence on the course source repository.
6. **Reproducibility is routine.** Start using scripts, Git, documentation and validation early rather than introducing them only at the end.
7. **Build incrementally.** Demonstrate one complete teaching unit before redesigning the entire course. Avoid unnecessary infrastructure or frameworks.
8. **Technology choices are reversible.** Content should remain useful across IDEs, coding agents and model providers.

## 2. Problem statement and target users

### 2.1 Current problems

- Traditional assignments can now be solved with minimal student engagement by generating a complete script with an agent.
- Introducing agents only at the end creates a divide between introductory programming and actual modern scientific computing practice.
- A repository-centered delivery model makes it harder to discover exercises, navigate concepts, search materials and download independent projects.
- The current material includes separate rendered HTML files, source documents, duplicate datasets and some inconsistent navigation or syllabus descriptions.
- Complex package APIs and project organization traditionally consume teaching time that could be spent on scientific reasoning and validation.
- The instructor needs to update the course incrementally without disrupting existing materials or repeatedly configuring student environments.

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

### 3.2 Product goals and release measures

| ID | Measure | Proposed target |
|---|---|---|
| G-01 | Course accessibility | Public course pages readable without a GitHub account or local R installation |
| G-02 | First-use friction | First browser exercise completed without installing software; local starter has a documented setup/run path |
| G-03 | Independent practice | Every core lesson includes at least one manual code-reading, writing or debugging activity |
| G-04 | Student project isolation | Every published starter passes a clean extraction and execution/validation check without the course checkout |
| G-05 | Publication | A validated default-branch build deploys automatically to GitHub Pages |
| G-06 | Teaching coverage | 12 planned modules are represented by a status-aware curriculum; core package and Shiny units are ready for full teaching release |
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
| Agentic development | Specifications, context, task decomposition, testing, Git, dependency management, review | Small commits, reviewed diffs, independently justified tests, documented decisions |

The three tracks MUST appear throughout the curriculum. Agentic development is not an isolated final topic.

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

## 5. Curriculum and migration plan

### 5.1 Proposed 12-session curriculum

| # / slug | Core content and manual competency | Agent-assisted extension / deliverable | Legacy source |
|---|---|---|---|
| 01 `r-fundamentals` | R console vs script, assignment, vectors, indexing, operators, help, first Git commit | Tutor explains alternatives; first growth analysis; introduce project layout and Quarto | [01_Introduction](https://github.com/kavonrtep/r_intro/tree/main/01_Introduction) |
| 02 `data-structures` | Types, matrices, lists, factors, data frames, import/export, NA, dimensions, identifier validation | Clean and validate biological datasets; document schema and decisions | [02_Data_Import_Export](https://github.com/kavonrtep/r_intro/tree/main/02_Data_Import_Export) |
| 03 `functions-testing` | Functions, arguments, scope, return values, if/else, loops, apply, vectorization, debugging | Compare implementations, write tests, handle edge cases | [03_Control_Apply](https://github.com/kavonrtep/r_intro/tree/main/03_Control_Apply) |
| 04 `data-wrangling` | Native pipe, dplyr, tidyr, stringr, grouping, pivots, join cardinality | Integrate annotation and experimental data; check row counts and keys | [07_Tidyverse](https://github.com/kavonrtep/r_intro/tree/main/07_Tidyverse) |
| 05 `visualization` | Basic base graphics, ggplot aesthetics, layers, scales, facets, variability and uncertainty | Multi-panel scientific figures and styling with review | [04_Base_Graphics](https://github.com/kavonrtep/r_intro/tree/main/04_Base_Graphics), [05_ggplot2](https://github.com/kavonrtep/r_intro/tree/main/05_ggplot2) |
| 06 `statistics-reporting` | Experimental design, effect sizes, model assumptions, multiple testing, PCA, Quarto | Reproducible report; introduce renv and clean execution; launch final project | [06_DESeq2](https://github.com/kavonrtep/r_intro/tree/main/06_DESeq2), [08_RMarkdown_CLI](https://github.com/kavonrtep/r_intro/tree/main/08_RMarkdown_CLI) |
| 07 `sequence-analysis` | FASTA, DNAStringSet/AAStringSet, composition, matching, reverse complement | Compare manual and Biostrings algorithms; build validated sequence functions | [09_Biostrings](https://github.com/kavonrtep/r_intro/tree/main/09_Biostrings) |
| 08 `genomic-ranges` | S3/S4 concepts, accessors, coordinate systems, strand, overlap, BED/GFF | Analyze gene/peak overlap with independently verified examples | [10_GenomicRanges](https://github.com/kavonrtep/r_intro/tree/main/10_GenomicRanges) |
| 09 `complex-analysis` | Package discovery, vignettes, object inspection, data integration, domain-specific assumptions | Multi-package project: transcriptomics, phylogenetics, genomic visualization or microbiome; optional targets | [11_Genomic_Visualization](https://github.com/kavonrtep/r_intro/tree/main/11_Genomic_Visualization), [12_Phylogenetics](https://github.com/kavonrtep/r_intro/tree/main/12_Phylogenetics), example projects |
| 10 `r-packages` | Function interfaces, package structure, dependencies, docs and tests | Create an installable assemblyQC or growth-analysis package | [assembly statistics assignment](https://github.com/kavonrtep/r_intro/blob/main/08_RMarkdown_CLI/Assignment_5.md); new content |
| 11 `shiny` | UI/server, input/output, reactive expressions, event-driven execution, validation | Build a Shiny interface to the package from session 10 | New content; legacy interactive plots in [08_RMarkdown_CLI](https://github.com/kavonrtep/r_intro/tree/main/08_RMarkdown_CLI) |
| 12 `agentic-projects` | Code review, reproducibility, scientific defense, limitations | Present and defend a complete computational solution | [Proteome_analysis_project](https://github.com/kavonrtep/r_intro/tree/main/Proteome_analysis_project), [Example_projects](https://github.com/kavonrtep/r_intro/tree/main/Example_projects) |

The numbered modules are a proposed sequencing, not a requirement that every topic fit exactly into one meeting. Specialized methods may be provided as independent references or project pathways. The existing base graphics and apply material is retained as a reference even where classroom time is reduced. DESeq2 requires sufficient statistical preparation; teach the appropriate count model and experimental design, not just its API. CLI scripts and command-line execution remain important and should appear in sessions 3, 6, 9 and the package project.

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

## 6. Website product requirements

### 6.1 Information architecture

The new course website MUST be the canonical student-facing entry point. The repository is the source and development interface for maintainers. Use Quarto website navigation, search, listings and HTML outputs rather than a custom web application.

| Navigation | Required content |
|---|---|
| Home | Course purpose, who it is for, how to start, learning path, announcements or current course version |
| Lessons | Ordered curriculum; grouped into fundamentals, data analysis, bioinformatics and software development |
| Exercises | Discoverable practice catalogue with topics, prerequisites, assistance mode, difficulty and links to exercises |
| Projects | Catalogue of downloadable, independent projects with summaries, requirements, expected outputs and release downloads |
| Reference | R syntax and data structures, package discovery, debugging, Git, testing, agent workflows, reproducibility, scientific pitfalls |
| Setup | Supported development environments, installation, first-run check, troubleshooting, safe agent configuration |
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

### 6.3 Standard lesson contract

Each published core lesson MUST have:

1. Title, stable slug, short summary, estimated time, prerequisites and measurable objectives.
2. A conceptual explanation (what, why, when to use it).
3. Short, readable executable R examples and expected outputs.
4. Independent syntax practice with explicit assistance mode; at least one active task.
5. A code-reading/debugging or scientific-validation example.
6. A meaningful biological exercise or link to a starter project, including inputs, outputs and success criteria.
7. Optional extension tasks differentiated by difficulty and assistance mode.
8. Summary, references, related topics and next step.
9. Provenance for adapted legacy materials and data, including important methodological caveats.

For foundational lessons 1–3, target at least three interactive browser exercises per lesson in P1, plus at least one manual local task. For specialized lessons, browser execution is optional where packages are unavailable; provide equivalent runnable local examples.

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

Exercise solutions MUST NOT be judged solely by exact source-code matching if equivalent valid code is possible. Prefer checking values, types, dimensions and behavior. Use deterministic small inputs; where random examples are used, record or control seeds for reproducibility. Avoid multiple exercises accidentally sharing mutable state; use independent environments or explicit reset/setup. Exercise instructions must say which objects are preloaded and what is expected to be returned.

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

The new repository's root `AGENTS.md` must be distinct from student starter instructions. Its purpose is to guide Codex in implementing and maintaining the course. Do not copy course-authoring rules into starter archives. It SHOULD instruct the agent to read `PRD.md`, respect priority and scope, inspect existing files first, preserve legacy sources, use simple conventions, make small commits only when requested, verify builds and tests, avoid fabricated claims, and update migration and decision records. Do not automatically publish or push unless explicitly authorized by the instructor or by configured CI on approved branches.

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

### 15.1 Verification strategy

- **Content validation:** unique IDs and slugs, required metadata, valid topic links, status-aware catalogues, migration provenance, valid assistance modes and real download links.
- **Code validation:** run deterministic base R examples and tests with `Rscript --vanilla` or a documented dependency-enabled equivalent; check exact known values, types and errors. Use a clean R session; do not depend on instructor workspace history.
- **Archive tests:** unpack into a fresh temp directory; check path safety, allowlist, required files, absence of secrets/solutions, checksum, data and setup smoke check; separately test completed reference solutions if available privately.
- **Site build:** render from clean checkout; check internal links, assets, public file allowlist, size; use actual project-site base path; check pages in light and dark if both enabled.
- **Browser smoke:** in Chromium and Firefox or supported equivalents, open first lesson, execute correct and incorrect webR answers, inspect output, reset, navigate, download; test fallback with WebAssembly/network blocked. Use Playwright if useful after the first manual validation; do not claim a browser test was performed unless it actually ran.
- **Shiny:** test local launch, input validation, known expected metrics, reactive updates and downloads. For Shinylive, test separately after export on GitHub Pages with actual package dependencies.
- **Instructor review:** scientific correctness, appropriateness of assistance mode, challenge level, accessibility, rights and data provenance; required before a module is marked ready for teaching.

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

## 18. Open decisions and implementation assumptions

The following reflect choices made in this proposal, not confirmed institutional policy. Resolve blocking decisions before relevant implementation; proceed with safe defaults for M0/M1 rather than waiting on all later choices.

| Decision | Proposed default | When to resolve |
|---|---|---|
| New repository name/owner and canonical site URL | New independent GitHub repo, project Pages site | M0 before deployment |
| Public access and licensing | Public course pages; code/content license chosen by instructor; check data rights | M0/M1 before publication |
| Exact course title, language and branding | Working English title in this PRD; restrained visual design | M0/M1 |
| Number/duration of sessions and prerequisites | 12 modules, 90-minute example; novice R learners with uneven experience | Before M2 planning |
| GitHub Pages deployment mechanism | Custom Actions artifact deployment, authorized main branch | M0 |
| Browser execution | Quarto Live/webR, small tested examples, static fallback | M1 |
| Primary IDE | Positron candidate, VS Code/RStudio fallback; pilot before mandating | M2 |
| Student AI tools/quotas/privacy | Provider-neutral, one approved demo agent, equivalent fallback | M1/M2 |
| R/Bioconductor/Quarto and extension versions | Select and pin tested compatible versions; do not inherit old pins blindly | M0/M1, review before teaching release |
| Starter distribution | Pages for one small MVP ZIP, Releases for versioned larger projects | M1/M3 |
| Project approach | Growth analysis and assemblyQC as longitudinal examples, advanced project choices later | M1/M3 |
| Assessment weights and separate pass threshold | Section 14 proposal; threshold not specified | Before course assessment starts |
| Student project submission system and privacy | Existing institutional process or approved private repository submission | Before M2/M3 |
| Dataset redistribution / attribution | Review each input and record provenance; replace restricted files with cleared/synthetic data | Before each migration |
| Website code execution strategy | Lightweight site environment, selective frozen expensive outputs | M0/M1 |
| Gallery / student work | Opt-in only, rights and privacy review | P2 |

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

## 20. First instruction to Codex

Place this file at the root of the new project directory as `PRD.md`. Start Codex with the following task (copy as a prompt):

> Read PRD.md completely. This is a new independent GitHub repository for an R programming and scientific computing course for biologists. The previous course at https://github.com/kavonrtep/r_intro is a read-only reference, not the target of edits. Inspect the current checkout and available tools, then propose a concise implementation plan for milestone M0 only, mapping tasks to the PRD requirements. Identify blocking decisions, distinguish assumptions from requirements, and record decisions in docs/decisions/. Implement the minimal Quarto site foundation with consistent navigation, root README and AGENTS.md, local build/preview instructions, migration tracking, and a GitHub Pages deployment workflow appropriate for the actual repository. Keep the site simple and do not migrate all lessons or add unnecessary frameworks. Use a few small reviewable changes and validate the local render and links. Do not push, publish, change remote settings, modify the legacy repo, or claim successful tests unless actually authorized and verified. Report changed files, commands run, results, blockers, and the next step toward M1. If tooling is missing, document the gap and complete what can be verified without silently substituting a different architecture.

After reviewing M0, the next task should be M1: implement the first complete lesson, three small browser-based R exercises, one downloadable bacterial-growth starter, and the complete validated student journey. Only then scale the course content and advanced features.

---

**Document boundary:** this PRD defines requirements and a proposed implementation approach. It does not create or alter any GitHub repository, deploy a website, install extensions, or validate the actual R teaching environment. The original course materials were inspected selectively; scientific, licensing and reproducibility review remains part of migration. All implementation choices and open decisions should be reviewed by the instructor before being treated as final policy.
