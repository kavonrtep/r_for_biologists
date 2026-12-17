# Which DNA extraction gives the best nanopore libraries?

Module 5 assignment of R for Biologists. Allow about 2 hours.

Long-read sequencing needs long, clean DNA. Leaf DNA of *Arabidopsis* was extracted with four methods, 24 extractions each. Every extract became one barcoded library, and the 96 libraries were pooled and sequenced together on one nanopore flow cell for 72 hours. The run software logged when each barcode reached 10× coverage of the genome, and how many pores were active over the run.

Your task is to show, in figures, how quickly the libraries of each method reached 10×, how that relates to their read length, how many never reached it before the run ended, and how the flow cell behaved, and to put them together into one figure at journal size.

Check that the project is complete from a terminal in this folder:

```sh
Rscript --vanilla scripts/check_setup.R
```

It prints "The data are present: 96 barcodes and 73 hours of pore counts." Then read `TASKS.md` and `data/README.md`. Write your code in `scripts/nanopore.R` and your notes in `notes.md`. Never edit the files in `data/raw/`. Commit as you go and hand in with `git push`.

The data are simulated for teaching.
