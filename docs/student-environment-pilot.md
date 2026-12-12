# Classroom setup pilot

Record the OS, IDE and version, R version, Quarto version, and available agent for each environment actually tested. Positron is the primary candidate. RStudio and VS Code with R support are alternatives. Student sign-off is pending.

1. Extract the growth starter into a directory containing a space. Open that directory as the IDE project and run its setup check in a clean terminal.
2. Run the exploration script in the console, inspect the table, create a plot, and locate its output. Restart R and reproduce it.
3. Initialize Git, make a commit and inspect a diff. Render a small Quarto document with an R block.
4. Ask a tutor for a hint on a deliberately mistyped object name. Repeat using R help and the printed hint. Record sign-in, accessibility, quota, and privacy obstacles without collecting credentials.
5. For advanced modules, install the software environment and run the package tests and Shiny example. Record pass, failure, or untested per step, with the exact command and error.

Use the pilot to select supported environments and revise time estimates before assigning work.

## Reference-machine results

Tested on Ubuntu 26.04.1 LTS with Conda R 4.5.3, Git 2.53.0, and Quarto 1.11.9 from Positron. This run used the terminal and the 0.1.1 growth ZIP.

| Check | Result |
|---|---|
| Extract into a directory containing spaces and run both supplied R scripts | Passed in a clean session. The setup check found eight observations and the first row matched the documented reading. |
| Create a Git project and inspect a change | Made an initial commit, staged a new report, and inspected the staged diff. |
| Render an R figure from the starter in a Quarto report | Plotted the four culture A readings against time. Two independent renders produced an HTML report and identical PNG checksums. |

The student pilot still needs a classroom machine and a learner. Record which IDE was used, whether the learner could find the extracted folder and plot, and any access or accessibility issues. Time the first five lessons before approving their pacing.
