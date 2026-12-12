# Build an assembly summary

**Manual.** Sort the three contigs by length on paper. Record the total, the length where cumulative length first reaches half the total, and the number of contigs needed.

**Collaborator.** Write a script accepting the input TSV as its first command-line argument. Output total_bp, n50_bp, and l50. Reject missing, nonpositive, or fractional lengths. Write tests for unsorted values, ties, a single contig, and exactly half. Check the worked case against your paper calculation.

**Agent extension.** After choosing tests, ask an agent to propose a package interface. Review one diff at a time. Explain how a minimum length changes the denominator and why contiguity alone cannot establish completeness.
