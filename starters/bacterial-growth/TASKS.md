# Compare the curves

`scripts/explore.R` is the scratch file: it loads the data so you can try things out. The finished, rerunnable analysis goes in `scripts/curves.R`, and that is the script you hand in. It is ready for you: it loads the data and has a section for each task below, with the task, space for your code and a hint. Keep `explore.R` or delete it; it is not marked.

Each task names its **assistance mode**, what an AI assistant may do (R help and the course pages are always allowed):

- **Manual**: you do everything; an assistant may only explain an error message.
- **Tutor**: you write the code; an assistant may explain concepts and errors and give hints, but not write the solution.
- **Collaborator**: you specify and check; an assistant may write functions or tests you asked for.
- **Agent**: a coding agent changes the project under your supervision (module 7).

1. **Manual.** Open scripts/explore.R, select culture A, and print its readings in time order. Predict its first time strictly above 0.20. Check by indexing the time vector.
2. **Manual.** Repeat for B. Write the steps you settle on into `scripts/curves.R`. Plot both curves against time with units, a legend, and distinguishable lines. Save growth.png. Check that the plot contains four observations per curve.
3. **Tutor.** Write interpretation.md with the first observed crossing for each culture, the preceding observation time, and one limitation of the sampling interval. A tutor may ask questions about the threshold or explain errors.
4. Save `scripts/curves.R`, the figure, and the interpretation in Git. From a new R session, rerun the script and confirm that it recreates the figure. Explain why eight measurements do not represent eight independent cultures.
