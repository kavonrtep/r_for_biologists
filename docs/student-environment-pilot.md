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

## Foundational lesson walkthrough

The technical walkthrough used clean R 4.5.3 sessions from the local Positron environment. Use the following time boxes for the first learner run. They are planning estimates. Record actual elapsed time and the first point where the learner needs help.

| Lesson | Proposed time box | Evidence to collect before moving on |
|---|---|---|
| 1. Growth curve | 15 min worked example, 10 min debugging, 10 min exercises | The learner returns 60 and 90 minutes and explains why 60 is the first **observed** crossing. Schedule the 35-minute downloadable project separately. |
| 2. Sample identities | 10 min import, 10 min exercises, 10 min CSV round trip | The learner preserves “001” through export and reimport, identifies the missing reading for “002”, and explains the denominators behind 0.21 and 0.14. |
| 3. Functions and tests | 10 min function, 10 min exercises, 10 min script checks | The learner predicts the empty and exact-threshold results, then shows a test that fails after changing the comparison. Leave the loop rewrite as an extension. |
| 4. Joining tables | 10 min valid join, 10 min duplicate audit, 10 min summary export | The learner finds the fourth joined row and explains how counting B twice moves the light-group mean from 0.35 to one third. |
| 5. Visualization | 10 min plot, 10 min interpretation, 10 min export and caption | The learner reopens the figure, identifies three observations per group, and explains how the caption would change for repeated measurements of one plant. |

The five core time boxes total 155 minutes. The local walkthrough reproduced the threshold selections, CSV round trip, boundary tests, duplicate-join effect, and PNG export with base R. It also checked the nine exercise graders in R using a correct and an incorrect result for each. The next pacing evidence is a learner completing these tasks in Positron.
