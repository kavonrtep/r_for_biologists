# Compare the curves

`scripts/explore.R` is the scratch file: it loads the data so you can try things out. The finished, rerunnable analysis goes in a new file, `scripts/curves.R`, and that is the script you hand in. Keep `explore.R` or delete it; it is not marked.

1. **Manual.** Open scripts/explore.R, select culture A, and print its readings in time order. Predict its first time strictly above 0.20. Check by indexing the time vector.
2. **Manual.** Repeat for B. Write the steps you settle on into `scripts/curves.R`. Plot both curves against time with units, a legend, and distinguishable lines. Save growth.png. Check that the plot contains four observations per curve.
3. **Tutor.** Write interpretation.md with the first observed crossing for each culture, the preceding observation time, and one limitation of the sampling interval. A tutor may ask questions about the threshold or explain errors.
4. Save `scripts/curves.R`, the figure, and the interpretation in Git. From a new R session, rerun the script and confirm that it recreates the figure. Explain why eight measurements do not represent eight independent cultures.
