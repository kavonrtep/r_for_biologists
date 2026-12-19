# CpG islands in a genomic contig

Module 3 assignment of R for Biologists. Allow about 2 hours.

In most of a mammalian genome, CpG dinucleotides (a C followed by a G) are rare, because methylated cytosines in CpG sites mutate to thymine over time. **CpG islands** are stretches of a few hundred to a few thousand bases, often at gene promoters, where CpG sites keep their expected frequency. Your task is to write two small, tested functions, scan a 10,000-base contig with a sliding window, and report where its CpG islands are. You write the scan as a tested loop; if you have time, you write it again with `sapply()` and compare the two (optional).

Check that the project is complete from a terminal in this folder:

```sh
Rscript --vanilla scripts/check_setup.R
```

It prints "The sequence file is present: 167 sequence lines." Then read `TASKS.md` and `data/README.md`. Write your code in `scripts/cpg.R` and your notes in `notes.md`. Never edit the files in `data/raw/`. Commit as you go and hand in with `git push`.

The sequence is simulated for teaching.
