# Tasks

You are the scientist in charge; a coding agent writes most of the code. Tasks 1–3 and 7 are **manual** (no assistant writes them; the course pages and R help are allowed). Tasks 4–6 are **agent** mode: OpenCode implements one step at a time, and you review, test and commit. Work in a terminal on the course server, in this folder. Commit after each task. Keep a log in `notes.md` (create it in task 1).

Each task names its **assistance mode**, what an AI assistant may do (R help and the course pages are always allowed):

- **Manual**: you do everything; an assistant may only explain an error message.
- **Tutor**: you write the code; an assistant may explain concepts and errors and give hints, but not write the solution.
- **Collaborator**: you specify and check; an assistant may write functions or tests you asked for.
- **Agent**: a coding agent changes the project under your supervision (module 7).

The files you write yourself are ready for you to fill in: `PLAN.md` for task 1, the end of `AGENTS.md` for task 2, and `tests/test_editing.R` for task 3, which has a section for each promise, with space for your code and a hint. The code in `R/` and `scripts/` comes from the agent in tasks 4 to 6, under your review.

1. **Start and plan.** Run `Rscript --vanilla scripts/check_setup.R`. Read `data/README.md` and look at both data files. Complete `PLAN.md`: the question, the unit of replication, the inputs with the kind of values each column must hold, the method in small steps, the outputs, and success criteria that a script can test. Work one toy example by hand and put it in the plan: one sample was sequenced on two lanes, with 1000 reads of which 600 had an indel, and 3000 reads of which 1200 had an indel. What is the sample's editing efficiency in percent? What would you get if you averaged the two lanes' percentages instead, and which is right?

2. **Rules.** Add at least three rules of your own to `AGENTS.md`, under the comment at the end: for example about count data, the unit of replication, and how corrections to data must be made and reported. Keep rules that apply to every request; the current request belongs in your prompt.

3. **Tests before code.** Fill in `tests/test_editing.R`, which sources the functions in `R/` and checks:
   - your toy example with `sample_efficiency()` (expected value from task 1);
   - the cleaned lane table returned by `read_counts()`: all counts are whole numbers and not negative, no lane has more indel reads than total reads, and all 12 samples are present. Do not fix the number of rows before you have looked at the data.
   - the result of `guide_summary()`: 4 guides, 3 transfections each.
   Name the functions as you specified them in `PLAN.md`. The tests fail now, because the functions do not exist yet.

4. **Agent step 1: import and clean.** Start `opencode` and ask for `read_counts()` only, referring to the plan. Review the diff and run the tests. Some data checks will fail on the real data: find out why (look at the values sample by sample, and at `counted_with`), decide what to do, and tell the agent exactly how to correct or exclude each problem, in code with a comment. Did the agent read the `note` column of `samples.csv`, and what did it do with it? Commit only what you have checked. In `notes.md`, log your requests, what the agent did, what you checked and what you rejected.

5. **Agent step 2: summaries and figure.** Ask for `sample_efficiency()`, `guide_summary()` and a script `scripts/summarise.R` that writes `results/editing_summary.csv` (one row per guide: mean efficiency of the transfections, standard deviation, number of transfections, efficiency minus the mean of the NT control) and `results/editing.png` (every transfection's efficiency, by guide). Check: 3 transfections per guide; recompute one sample by hand from the raw file. Commit and log.

6. **Agent step 3: report.** Ask for `report.qmd` with the question, the figure, the table and a paragraph whose numbers are computed by inline code. Verify every number in the text against `results/editing_summary.csv`. Render it with `quarto render report.qmd`. Commit and log.

7. **Wrap up.** In `README.md`, add the commands that rebuild everything, with the numbers to expect, and a short **AI-use statement**: which tool and model you used, for which tasks, and how you checked the results. In `notes.md`, list your three most important decisions with their reasons. Push.

## Without an agent

If you cannot use an agent (no e-INFRA access yet, or the service is down), do tasks 4–6 yourself in manual mode. Before task 4, review `review/draft_import.R`, a draft written for the course in the style of an agent's first attempt: list in `notes.md` every problem you find and how it changes the result.

## Going further

- Run the same task 4 request with another model (`/models` in OpenCode) in a fresh session, and compare the two diffs.
- Ask the agent to review your `tests/test_editing.R`: which important case does it miss? Do you agree?
