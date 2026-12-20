# Extension E4 teaching-depth review

Instructor-facing. Status: **review** (20 December 2026, ticket B28). Collaborating with Git and GitHub, a new module with no legacy source. It continues module 6 (Git alone) with the collaborative half: remotes, branches, conflicts, pull requests, review, issues and GitHub Actions. The emphasis is on errors that pass silently: a conflict resolved by choosing one side, a review of the description only, a green check that tested nothing.

## What was built

| Part | Source | Notes |
|---|---|---|
| Hub | `website/lessons/e4-git-collaboration.qmd` | Self-study table as in E1–E3. "A first look": one default argument (ACT2 or UBQ10) gives 3.7- or 7.0-fold. |
| Concepts guide | `website/lessons/e4-git-collaboration/concepts.qmd` | One section per inventory row. The Git examples are render-time bash chunks in two clones (`you`, `sam`) of a bare repository addressed as `git@github.com:root-lab/qpcr-primers.git`: clone, diverge, rejected push, pull, branch, fast-forward, a real conflict on a primer efficiency, resolution, `diff HEAD^1 HEAD`, `log -S`, `blame`. One render-time R chunk shows R's yaml reading `on` as `TRUE`. |
| Practice | `website/exercises/collab-checks.qmd` | 10 graded exercises (6 Core): ahead/behind after a pull, fast-forward or not, a conflict-marker detector, resolving a table conflict, combining both sides of a function header (checked through `formals()`), checking a "no change" pull request, adding `pull_request:` to a workflow (parsed with yaml), searching a log, files never to push, `Fixes #14`. One investigation (YAML `NO` and `off`) and local tasks. |
| Case study | `case-study.qmd` | The root lab's DREB2A qPCR repository. Ana's pull request #2 replaces ACT2 (which responds to drought) by UBQ10 and PP2A; Ben's #3 adds an outlier filter. Ben resolved the header conflict with Accept Current, so `main` has Ana's comment above code that uses ACT2: 4.08-fold instead of 7.33. Students read the graph, run the analysis, check ACT2 in the browser (its Ct falls 0.93 cycles), find the removal with `log -S --diff-merges=first-parent`, read the merge's first-parent and combined diffs, see why the tests were green (workflow on push only; no value tests), and fix code, tests and workflow on a branch, with a check that the new test fails on `main`'s version. |
| Assignment | `assignment.qmd` | Optional, not handed in. Starter `primer-ci-0.1.0`: a primer table with GC and Tm functions and tests; `scripts/make_history.sh` makes the repository with Kim's `main` and two branches. Students push to a private GitHub repository, add a workflow (the letter-case test fails), fix it through an issue and a pull request, review Ana's `tm_salt()` (mmol/L used as mol/L: 98.5 °C), resolve Ben's conflict in two files (Accept Both leaves one `})` for two tests), protect `main` and tag `v1.0`. |
| Summary | `summary.qmd` | Cheat sheets, the five steps of resolving a conflict, messages and symptoms, a self-check list. |
| Data | `data-raw/e4-git-collaboration/make_data.R` | 72 simulated qPCR wells (seed 4021); ACT2 shifts by −1 cycle under drought, one DREB2A well of D2 is +1.9 cycles. |

**No slides**, as in E1–E3.

**Infrastructure.** The pages need Git when the site is rendered (present on the runner and locally). `website/lessons/e4-git-collaboration/_git_env.sh` is sourced by every bash chunk through `BASH_ENV`: it ignores personal Git settings, fixes the dates, and reaches the bare repositories through `/tmp/r4b-e4-github`, so that merge messages, and therefore the hashes, are the same on every machine; a wrapper prints that path as `github.com`. The demo repositories (`_demo/`, `_lab/`) are generated at render time and ignored by Git. `make_lab_repo.sh` and the CSV are page resources, so students can rebuild the case-study repository on the server with the same hashes.

## Coverage

Every row of the PRD's E4 list (GitHub, SSH keys, remotes, branches, merge conflicts, pull requests, code review, issues, GitHub Actions for tests) is taught at Write or Read. Added: checking merges with first-parent diffs, what a green check proves, branch protection, secrets, history search and revert, rebase, forks and releases at Aware.

## Reference results

- **Case study:** DREB2A drought fold change 4.08 on `main` (ACT2, with Ben's filter) and 7.33 with UBQ10 and PP2A; 3.53 and 6.33 without the filter. ACT2's mean Ct falls 0.93 cycles under drought, UBQ10 +0.01, PP2A −0.18. The D2 outlier well is 26.34 against 24.44 and 24.42. Hashes: e5411db (merge of #3), 287b9dd (Ben's merge of main), 7acda10 (merge of #2), c457f24 (Ana's commit).
- **Assignment** (`tests/fixtures/assignments/primer_ci.R`, in `scripts/check_assignment_refs.R`): the failing test on `main` is the letter-case test; RD29A_R and PP2A_R have Tm 31.3 °C before the fix and 51.8 and 53.8 °C after; `tm_salt("CAGACGGAGTCACTGGATGA")` is 98.5 °C on Ana's branch and 48.7 °C fixed; the merge of `gc-clamp` conflicts in `R/primers.R` and the tests, and keeping both blocks of the test file does not parse; six tests pass at the end.

## Open questions for the instructor

1. **GitHub in the assignment.** Students need their GitHub account (registered before module 1) and push a private repository. It is optional, so there is no hand-in; should it be handed in by sharing the repository with the instructor, like the capstone?
2. **Review by a classmate.** The tasks let one student play every role and suggest swapping reviews with a classmate. Make the swap a requirement?
3. **Order.** The capstone shares a repository with a reviewer; recommend E4 before week 9 of the capstone?
4. No slides (as in E1–E3).

## Checks

- `scripts/check_all.sh`: lint, metadata, the 10 exercise solutions, every browser cell of the case study, the hub example, and the assignment reference (which runs `make_history.sh`, every merge and both conflicts).
- The rendered Git output was read in full for both pages: no local paths, the conflict and the resolution as described, hashes stable between builds.
