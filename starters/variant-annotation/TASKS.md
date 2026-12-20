# Tasks

The full wording, with what each step is for and how much help to use, is on the course website: *Module 10 · Assignment*. This is the short version.

The files you hand in are ready for you: `scripts/annotate.R` (the script that rebuilds `results/`), `R/annotate.R` (the functions of tasks 3 and 5), `tests/test-annotate.R` and `notes.md`. Each has a section for every task that uses it, with the task, space for your work and, for the manual tasks, a hint; the agent sections say what to ask for and what to check.

Each task names its **assistance mode**, what an AI assistant may do (R help and the course pages are always allowed):

- **Manual**: you do everything; an assistant may only explain an error message.
- **Tutor**: you write the code; an assistant may explain concepts and errors and give hints, but not write the solution.
- **Collaborator**: you specify and check; an assistant may write functions or tests you asked for.
- **Agent**: a coding agent changes the project under your supervision (module 7).

1. **Look at the files first.** Count the genes, the exons and the calls. Check that every call's reference base matches the assembly, and that the coding sequence of at least five genes, one on each strand, starts with ATG, ends with a stop, divides by three and has no stop in the middle. Write down what you found. **Manual.**
2. **Place one variant by hand.** Take the first coding variant in `m01`, find its gene and exons in `annotation.gff3` with a text editor, and work out the codon and the amino-acid change on paper. Keep the working: it is the test for task 3. **Manual.**
3. **Build the annotation.** With an assistant, fill in `R/annotate.R` (ready, with what to ask for) with a function that takes the calls and the annotation and returns, for each variant, its gene, its region (coding, UTR, intron, promoter, intergenic) and its distance to the nearest gene. Add your own rules to `AGENTS.md` first. **Agent-assisted.**
4. **Test it against your hand-worked case.** Write the tests in `tests/test-annotate.R` (ready to fill in) with `stopifnot()`, including the variant from task 2 and at least one minus-strand gene. **Manual.**
5. **Work out the protein consequence** of every coding variant: codon number, reference and alternative amino acid, and whether the change is synonymous, missense or a gained stop. **Agent-assisted, with your test from task 4 extended first.**
6. **Optional: check the EMS signature.** Count how many calls are `G>A` or `C>T`, by sample. Explain what the exceptions are. **Manual.** Skip it if you are short of time; the verdicts in task 7 do not depend on it.
7. **Give a verdict on the three candidate genes** in `data/raw/candidates.csv`: what the variant does, how confident you are, and what you would do next for each. **Manual.**
8. **Write `report.qmd`** with the counts, one figure and the verdicts (and the EMS signature if you did task 6), and make the README's commands rebuild everything from `data/raw/`. **Tutor-assisted.**
9. **Wrap up.** Commit, push to the course server, and note in the README anything you would do differently. **Manual.**
