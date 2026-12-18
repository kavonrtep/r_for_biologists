# Design guide RNAs for PDS3

Module 9 assignment of R for Biologists. In module 7 you measured how well three guide RNAs edited *PDS3*: g3 worked best, g2 worst. This time you design the guides yourself, from the sequence, and then ask why the three tested guides performed as they did.

The folder holds a simulated *PDS3* locus with its coding sequence, a simulated background genome for off-target searching, and the three guides from module 7. The tasks are in `TASKS.md` and on the course website.

Start in a terminal, in this folder:

```sh
Rscript --vanilla scripts/check_setup.R
```

It should print: `The data are present: PDS3_sim 3000 bp, CDS 801-2000, background 120000 bp.`

By the end of the assignment, this README describes the commands that rebuild every result (task 7).

The sequences are simulated, not real *PDS3*. See `data/README.md`.
