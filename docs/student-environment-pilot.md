# Classroom setup pilot

Record the OS, IDE and version, R version, Quarto version, and available agent for each environment actually tested. Positron is the selected course IDE. Use this Ubuntu installation for current development, testing, and lesson walkthroughs. The proposed student environment uses Positron Desktop with Remote SSH to a Debian VPS. See the [VPS requirements and acceptance checks](vps-requirements.md). Student sign-off is pending.

1. Extract the growth starter into a directory containing a space. Open that directory as the IDE project and run its setup check in a clean terminal.
2. Run the exploration script in the console, inspect the table, create a plot, and locate its output. Restart R and reproduce it.
3. Initialize Git, make a commit and inspect a diff. Render a small Quarto document with an R block.
4. Ask a tutor for a hint on a deliberately mistyped object name. Repeat using R help and the printed hint. Record sign-in, accessibility, quota, and privacy obstacles without collecting credentials.
5. For advanced modules, install the software environment and run the package tests and Shiny example. Record pass, failure, or untested per step, with the exact command and error.

Record local walkthrough results now. Repeat the access and environment checks on the student VPS after provisioning.

## Reference-machine results

Tested on Ubuntu 26.04.1 LTS with Conda R 4.5.3, Git 2.53.0, and Quarto 1.11.9 from Positron. This run used the terminal and the 0.1.1 growth ZIP.

| Check | Result |
|---|---|
| Extract into a directory containing spaces and run both supplied R scripts | Passed in a clean session. The setup check found eight observations and the first row matched the documented reading. |
| Create a Git project and inspect a change | Made an initial commit, staged a new report, and inspected the staged diff. |
| Render an R figure from the starter in a Quarto report | Plotted the four culture A readings against time. Two independent renders produced an HTML report and identical PNG checksums. |

Use the local installation for the first learner walkthrough. Record which IDE was used, whether the learner could find the extracted folder and plot, and any access or accessibility issues. Time the first five lessons before approving their pacing.

## Open the prepared project on the reference host

From the repository root, run `positron .pilot/bacterial-growth`. This local workspace contains a fresh 0.1.1 starter, an independent Git repository, and [pilot-report.qmd](pilot-report.qmd). Its folder settings point the R interpreter and integrated terminal at the course Conda environment. Positron Desktop 2026.11.1 is installed. The setup script, exploration script, and report render passed from the terminal.

To repeat the desktop check, open `scripts/explore.R`, run it in the Positron console, and inspect `growth` in the Variables pane. Run `plot(od600 ~ minutes, subset(growth, replicate == "A"))` and inspect the Plots pane. Compare `R.home()` with the course Conda prefix, restart R, and render the report again. The instructor confirmed that Positron setup and report rendering work on this host. Schedule Remote SSH verification when a student VPS becomes available.
