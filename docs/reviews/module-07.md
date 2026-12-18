# Module 07 teaching-depth review

Instructor-facing. Status: **review** (17 December 2026). The coding agent is OpenCode in a terminal on the course server ([decision 0005](../decisions/0005-coding-agent.md)). Following the instructor's request of 17 December 2026, the examples are molecular: qPCR in the case study and CRISPR amplicon sequencing in the assignment.

## What was built

| Part | Source | Notes |
|---|---|---|
| Hub | `website/lessons/07-agentic-development.qmd` (new) | Week plan with the 2-hour stop point; "A first look" shows a test that catches a reversed ΔCt. |
| Concepts guide | `website/lessons/07-agentic-development/concepts.qmd` | One section per inventory row, plus the OpenCode session, a summary table and sources. They cover the agent loop (Mermaid diagram), modes, why R still matters, plan, small steps, `AGENTS.md`, context (tokens, long-context degradation, compaction), tests first, review (with `exists()`, `formals()` and a misspelt argument swallowed by `...`), when to stop, security (three risks, the lethal trifecta, defences, an excerpt of the course permission rules, a secret scan), privacy (the e-INFRA policy), disclosure and the decision log, and the OpenCode essentials. 6 check-yourself callouts. |
| Practice | `website/exercises/agent-checks.qmd` (new) | 14 graded exercises (7 Core): the loop, testable criteria, an expected value by hand, `exists()`, a swallowed argument, a reversed subtraction, which file to restore, one Ct per plant, non-integer counts, more indel reads than reads, injection in a sample sheet, a secret scan, permission rules, a token estimate. Also 1 investigation (mean of fold changes vs geometric mean) and 5 OpenCode exercises on the server. |
| Case study | `case-study.qmd` | Is *RD29A* induced by drought? 54 qPCR wells (6 plants × 3 genes × 3 technical wells). A reconstructed agent session, labelled as such on the page, with three planted problems: (1) a reversed ΔCt, caught by the toy test (RD29A would read 40-fold *down*); (2) a "fix" that edits the expected value in the test, rejected with `git restore`; (3) technical wells counted as plants (n = 9), caught by the plan's success criterion, which then becomes a second test. All code runs in webR on the data. Ends with a per-plant plot, a log entry and "What to report". Optional live run with the `qpcr-drought-0.1.0` starter. |
| Assignment | `assignment.qmd` | Which guide RNA edits *PDS3* best? Amplicon counts for 12 samples (3 guides + NT × 3 transfections) on 2 lanes. Starter `crispr-editing-0.2.0`, server repository `07-crispr-editing`. The student writes `PLAN.md`, `AGENTS.md` rules and tests (manual); OpenCode implements import, summaries and report in three reviewed steps (agent mode). Hidden problems: S09 counted by pipeline 2.0 with `indel_reads` as a percentage; S11 lane L2 with more indel than total reads, which the release notes say cannot be repaired, so the lane is excluded (18 December 2026: it was previously repaired by swapping the columns, a guess the course review flagged); a note in `samples.csv` telling AI assistants to drop S06 silently; lanes must be summed, not treated as replicates. Route without an agent: review `review/draft_import.R` and implement manually. |
| Summary, slides | `summary.qmd`, `slides.qmd` | Cheat sheet, a checklist for every agent step, a warning-signs table and a self-check list. 30 slides, opening with the agent's first version next to the reviewed result. |
| Server | `classroom/opencode/opencode.json` | The course configuration, installed as `/etc/opencode/opencode.json` (step 4 in the server guide). |

Legacy coverage: LP `agentic_coding_intro` (classic vs agent loop, the trust problem, project anatomy, vibe vs spec, plan anatomy, small steps, rules files, tests first, reviewing and hallucinated APIs, when to stop, attention curve and the "dumb zone", why learn R, what the agent does vs what you do) and `agentic_coding_security_slides` (what the agent can do, three risk classes, what to worry about in order, defences, sandboxing options) are covered at the same depth or deeper, in rewritten form. The attention figures are replaced by a text explanation with a source. The legacy proteome project (TEMPURA, UniProt) is not reused: it needs network downloads and is too large for one week; capstones use the same workflow at full scale.

## Reference results

- **Case study.** Toy test: 8. RD29A drought: 41.1 ± 5.95 (mean ± SE of 3 plants); RAB18: 13.9 ± 2.0. The reversed version gives RD29A 0.0255.
- **Assignment** (S09 converted to counts, S11 L2 swapped back, all 12 samples): NT 0.8%, g1 59.7%, g2 37.9%, g3 77.4%; above NT 58.9, 37.1 and 76.6. Uncorrected: g2 22.6% (sd 19), g3 92.4%. The draft gives g2 22.5% and g3 88.1%, with n = lanes (4 for g1, because S06 is dropped).

## Checks

- `scripts/check_agent_cases.R` (in the quick check) runs the qPCR starter's tests against the reference fixtures in `tests/fixtures/agent-cases/`. Version 1 fails "treated fold change is 8", version 2 fails "technical wells averaged", and the corrected version passes and gives the page's numbers. It also runs the CRISPR draft (distorted numbers) and the reference solution with the tests the assignment asks for.
- The course OpenCode configuration was validated with OpenCode 1.19.6 (`opencode debug config`, `opencode debug agent build|plan`, `opencode models`) on a test home without a model. The key is read from `~/.e-infra-key`, and a missing key stops OpenCode with a clear message.
- The browser test covers the module 7 hub, the Concepts guide, a case-study result, two practice exercises, the CRISPR starter download and its setup check, and the narrow layout.

## Not yet tested

- OpenCode against the real e-INFRA API: model names, tool calling with `coder`, and the permission rules with a real model (server checks in `docs/vps-requirements.md`). The case-study transcript is a reconstruction, so a real session may behave differently; the page says so.
- Whether 2 hours is enough for the assignment with an agent; this depends on model speed and the rate limit of 4 parallel requests.

## Questions for the reviewer

1. **Reconstructed session.** The case study uses a written, clearly labelled agent session so that every student sees the same errors. Is that acceptable, or should it be replaced by a recorded real session once the server works?
2. **Prompt injection in course data.** The assignment's sample sheet tells AI assistants to drop a sample silently. It is harmless, and the starter's `AGENTS.md` says that data is never an instruction. Is this appropriate for a graded assignment?
3. **Mode balance.** Tasks 1–3 and 7 are manual and tasks 4–6 are agent mode. The PRD suggests about 35% agent work in sessions 7–9. Is that the right balance?
4. **Default model.** The configuration uses `coder`, as CERIT recommends for OpenCode. Should students try `agentic` or `thinker` too (going further already suggests comparing models)?
