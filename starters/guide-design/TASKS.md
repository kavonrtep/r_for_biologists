# Tasks

Tasks 1, 2, 4, 6 and 8 are **manual** (no assistant writes them; the course pages and R help are allowed). Task 3 is **agent** mode: OpenCode implements, and you review, test and commit. Task 5 is **collaborator** mode: an assistant may write the comparison code; you decide what counts as an answer and explain it. Task 7 is **tutor** mode: an assistant may explain Quarto syntax with its own examples; you write the report. Work in a terminal on the course server, in this folder, with the Bioconductor environment active (`conda activate r-course-bioc`). Commit after each task. Keep a log in `notes.md` (create it in task 1).

Each task names its **assistance mode**, what an AI assistant may do (R help and the course pages are always allowed):

- **Manual**: you do everything; an assistant may only explain an error message.
- **Tutor**: you write the code; an assistant may explain concepts and errors and give hints, but not write the solution.
- **Collaborator**: you specify and check; an assistant may write functions or tests you asked for.
- **Agent**: a coding agent changes the project under your supervision (module 7).

The script you hand in is `scripts/find_guides.R`. It is ready for you: it reads the sequences and has a section for each task, with space for the code and a hint. `R/find_guides.R` is ready too, with the contract of `pam_sites()` that you fill in in task 2.

1. **Look at the sequence.** Run `Rscript --vanilla scripts/check_setup.R` and read `data/README.md`. In R, read the locus, extract the coding sequence with `subseq()` and translate it. How many amino acids does it code for? Check that the protein begins with M and that the only stop is the last codon. Compute the GC content of the locus and of the coding sequence separately. Write the four numbers in `notes.md`.

2. **Find the sites by hand first.** Cas9 needs a 20-base protospacer followed by a PAM, `NGG`, on the same strand. Take the first 120 bases of the coding sequence, write them out, and find by eye every `NGG` on the plus strand and every `CCN` on the plus strand (a PAM on the minus strand). For one site of each strand, write in `notes.md`: the protospacer 5' to 3', the PAM, and the position of the cut, which falls between the 17th and 18th base of the protospacer. Then fill in `pam_sites(dna, strand)` in `R/find_guides.R`, which returns a data frame of every site on that strand, and write `tests/test_guides.R` to check it against your two hand-worked sites and against a short sequence you invent with a known number of sites.

3. **Agent: the candidate table.** Start `opencode`. Work through the first section of `scripts/find_guides.R`, asking for one step at a time: every site on both strands whose protospacer lies entirely inside the coding sequence; the protospacer and PAM written on the guide's own strand (the minus-strand ones reverse-complemented); the position of the cut in locus coordinates; GC content; whether the protospacer contains `TTTT`, which ends transcription of the guide early. It writes `results/candidate_guides.csv`. Run your tests. Review every diff: are minus-strand protospacers reverse-complemented? Are sites that run off the end of the coding sequence excluded? Is each protospacer counted once? You should find **160 sites**, 77 on the plus strand and 83 on the minus strand. Log your requests, what you checked and what you rejected.

4. **Filter the candidates.** Keep the guides with GC between 40% and 60% and without `TTTT`. How many of the 160 remain? Then search `background_genome.fa` for near-matches of each remaining protospacer, on both strands, with `vcountPattern()` and `max.mismatch =` 0, 1 and 3. How many guides have a match with at most one mismatch? Add the counts to `results/candidate_guides.csv` and explain in `notes.md` why a guide with such a match is a poor choice, and why searching only one strand would be wrong.

5. **Collaborator: does the cut break the protein?** A repair after the cut often deletes a few bases. For each remaining guide, delete 1 base and then 3 bases at the cut site, translate the coding sequence again, and record the position of the first stop codon. Which deletion truncates the protein, and which leaves it nearly intact? Why? Then add the last rule: a cut in the **first third** of the coding sequence is preferred. How many guides pass every rule? Write the answers in `notes.md` and choose your three best guides, with your reasons.

6. **Why did g2 do badly?** Read `guides_tested.csv`. Are all three guides among your 160 sites? For each, compute the GC content and the off-target counts, and decide whether your rules would have accepted it. Does the order of your rules' verdicts match the editing measured in module 7? Write in `notes.md` what this does and does not show: how many guides are in the comparison, and what else could explain the difference.

7. **Report (tutor).** Write `report.qmd`: the question, the data and the warning that it is simulated, how a guide is defined, a table of your three chosen guides, the figure you find most useful (for example GC content against cut position, with the three tested guides marked), and a paragraph whose numbers come from inline code (sites found, guides left after each filter, the three guides chosen). Render it with `quarto render report.qmd`.

8. **Wrap up.** In `README.md`, add the commands that rebuild everything, in order, with the numbers to expect, and an **AI-use statement**: which tool and model you used, for which tasks, and how you checked the results. Commit and push everything.

## Without an agent

If you cannot use an agent, do task 3 yourself in manual mode, with the [Concepts guide](https://kavonrtep.github.io/r_for_biologists/lessons/09-sequence-analysis/concepts.html) and R help.

## Going further

- Allow `NAG` as a weak PAM as well. How many more sites are there, and how would you rank them?
- A guide's position in the gene matters: plot the number of acceptable guides along the coding sequence in 100-base bins. Are there regions with none?
- Count how many of the 160 protospacers would be cut by a second enzyme with a `TTTV` PAM at the 5' end (Cas12a). Does it reach places Cas9 cannot?
