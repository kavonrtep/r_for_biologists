# Tasks

This assignment is optional. Work in **collaborator** mode: an assistant may explain Git messages and write R code you have specified, but every Git command, review decision and conflict resolution is yours (see `AGENTS.md`). Write your answers in `notes.md` and commit it with your work. Allow about 2 hours; if you reach the limit, stop and write in `notes.md` where you stopped.

You play every role: the person who sets up the repository, the author of each fix and the reviewer of each pull request. If a classmate can join you, let them review instead (see the last section).

1. **The repository on GitHub.** Run `Rscript --vanilla scripts/check_setup.R` and `bash scripts/make_history.sh`. Look at the history with `git log --oneline --graph --all`. Create an empty **private** repository called `primer-check` on GitHub (no README, no licence), add it as `origin` with its SSH address, and push all three branches (`git push -u origin --all`). In `notes.md`: who made each branch, and from which commit did each start?

2. **Tests on GitHub Actions.** On `main`, add `.github/workflows/tests.yml` that installs testthat and runs `testthat::test_dir("tests/testthat", stop_on_failure = TRUE)` on pushes to `main` and on every pull request (start from the Concepts guide). Commit and push. Open the **Actions** tab: the run fails. Read its log. In `notes.md`: which test fails, and why does it pass nowhere? Look at `data/primers.csv` and run the primer report: which primers get a wrong melting temperature, and what value?

3. **An issue and a fix.** Open an issue that describes the bug as a reprex: the call, what it returns, what you expected. Fix it on a new branch `fix-letter-case`, push the branch, and open a pull request whose description closes the issue. Wait for the check, merge the pull request on GitHub, and pull `main`. In `notes.md`: the issue number, and the melting temperatures of the primers from task 2 before and after.

4. **Review Ana's branch.** Open a pull request from `salt-correction` into `main`. The check passes. Review the change as a reviewer would: read **Files changed**, then compute `tm_salt()` for `DREB2A_F` yourself, in R, from the formula in Ana's comment. Is the value possible for a 20-base primer? Write a review comment on the line that is wrong, saying what is wrong and how to fix it. Then, as Ana, fix it on the branch, and replace her test with one that compares `tm_salt()` with a value you calculated by hand (write the calculation in a comment). Push, wait for the check, merge. In `notes.md`: `tm_salt("CAGACGGAGTCACTGGATGA")` before and after the fix, and why her test did not catch the error.

5. **Ben's branch and a conflict.** Open a pull request from `gc-clamp`. GitHub says that it has conflicts. Resolve them locally: `git fetch` (your local `main` does not yet have the merges you made on GitHub), `git switch gc-clamp`, then `git merge origin/main`. Two files conflict. Combine both sides so that the report has both new columns and both new tests are kept, each complete; read the result before saving (**Accept Both** in an editor is not enough in one of the files). Run the tests, check the merge with `git diff HEAD^1 HEAD`, commit, push, and merge the pull request after the check. In `notes.md`: what did Accept Both do to the test file, and how did you notice?

6. **Protect main and wrap up.** In the repository's settings, add a branch rule (or ruleset) for `main` that requires a pull request and the passing `test` check before merging. Tag the result: `git tag -a v1.0 -m "Reviewed primer checks"` and `git push origin v1.0`. Put the primer report for all eight primers in `notes.md`. Write in `README.md` how to run the tests and the report, and add an **AI-use statement**: which tools you used, for which tasks, and how you checked the results.

## Without an assistant

Do every task yourself with the Concepts guide, the case study and `git help COMMAND`. Write in your AI-use statement that you worked without assistance.

## With a classmate

Add the classmate as a collaborator on GitHub (repository **Settings → Collaborators**) and give them the reviews of tasks 4 and 5, and do the same for them. A review from someone else can be required by the branch rule of task 6.
