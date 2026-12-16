# Flowering time in four Arabidopsis lines

Module 5 assignment of R for Biologists. Allow about 2 hours.

When an *Arabidopsis* plant flowers depends on a few genes. Most laboratory accessions, such as Col-0, flower early because they carry a non-functional *FRIGIDA* (*FRI*) gene. With an active *FRI*, the floral repressor *FLC* stays on and the plants flower months later unless they have been through a winter; knocking out *FLC* (*FRI flc-3*) brings flowering back to early. The *ft-10* mutant lacks the florigen FT and flowers late whatever the season.

You receive the records of a greenhouse experiment with 96 plants of these four lines, sown on 15 March and followed until 15 July, together with the daily temperatures in the greenhouse. Your task is to show, in figures, when each line flowered, how many leaves it had made by then, and how many plants had not flowered when the experiment ended, and to put them together into one figure at journal size.

Check that the project is complete from a terminal in this folder:

```sh
Rscript --vanilla scripts/check_setup.R
```

It prints "The data are present: 96 plants and 123 days of temperatures." Then read `TASKS.md` and `data/README.md`. Write your code in `scripts/flowering.R` and your notes in `notes.md`. Never edit the files in `data/raw/`. Commit as you go and hand in with `git push`.

The data are simulated for teaching.
