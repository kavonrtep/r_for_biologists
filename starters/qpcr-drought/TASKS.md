# Tasks

This is the hands-on version of the module 7 case study. The case study page walks through a recorded session; here you run your own. Assistance mode: **agent** for the implementation, **manual** for the review. Allow 30–45 minutes.

1. **Record the starting point.** `git init`, `git add .`, `git commit -m "Add the qpcr-drought project as received"`. Run `Rscript --vanilla scripts/check_setup.R` and `Rscript --vanilla tests/test_fold_change.R`: the test fails because `R/fold_change.R` does not exist yet.
2. **Read before you delegate.** Read `PLAN.md`, `AGENTS.md` and `tests/test_fold_change.R`. Check the hand calculation in the plan yourself.
3. **Delegate one step.** Start `opencode` in this folder and ask for the function only, for example: *"Read PLAN.md and AGENTS.md. Implement `fold_change()` in `R/fold_change.R` as specified in the Outputs section. Do not write the summary script yet. Then run `Rscript --vanilla tests/test_fold_change.R` and report the result."*
4. **Review.** Read `git diff` and `git status`: which files changed? Does the code follow the four method steps of the plan, in that order? Did the agent touch `tests/`? Run the test yourself.
5. **Commit** only what you have checked, with a message that says what it does.
6. **Second step.** Ask for `scripts/summarise.R`. Check the summary against the success criteria: n = 3 in every row, controls near 1, *RD29A* up.
7. **Log.** In `notes.md`, record for each step: your request, what the agent did, what you checked, and what you accepted or rejected.

If you have no access to an agent, write `fold_change()` yourself from the plan; the test is the same.
