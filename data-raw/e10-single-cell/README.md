# Mutant and wild-type root cells for extension E10

Real single-cell RNA-seq data for the E10 case study (*shr-2* against the wild type) and the `root-mutants` starter (*scr-4* against the wild type). The Concepts guide uses the module 8 root-tip subset instead (`data-raw/root-atlas/`).

## Source

- **Paper:** Shahan R, Hsu C-W, Nolan TM, et al. (2022) A single-cell *Arabidopsis* root atlas reveals developmental trajectories in wild-type and cell identity mutants. *Developmental Cell* 57: 543–560, [doi:10.1016/j.devcel.2022.01.008](https://doi.org/10.1016/j.devcel.2022.01.008).
- **Data:** GEO series [GSE152766](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE152766). NCBI places no restrictions on the use or distribution of GEO data; the submitters claim none.
- **Files used:** the per-sample archives `GSM*_mtx.tar.gz` (65–120 MB each), folder `spliced_counts_filtered/` (matrix.mtx, genes.tsv, barcodes.tsv): spliced UMI counts of the barcodes the authors called as cells.

| Sample | GEO | Genotype | Barcodes |
|---|---|---|---|
| sc_30 | GSM4626001 | wild type | 11,118 |
| sc_31 | GSM4626002 | wild type | 9,443 |
| sc_51 | GSM4626006 | wild type | 6,736 |
| sc_37 | GSM4626004 | wild type | 6,156 |
| sc_40 | GSM4626005 | wild type | 7,733 |
| sc_52 | GSM4626007 | *shr-2* | 6,566 |
| sc_53 | GSM4626008 | *shr-2* | 8,975 |
| sc_25 | GSM4626000 | *scr-4* | 8,246 |
| sc_36 | GSM4626003 | *scr-4* | 6,306 |

The atlas objects of the same series (3–45 GB) were not used: they do not fit in the memory of an ordinary computer. The authors' cell annotations are in those objects only, so the course labels the cells itself.

## What the build makes

[`build_data.R`](build_data.R) writes six files to `website/lessons/e10-single-cell/data/`, which are copied unchanged into `starters/root-mutants/data/`. Their columns are described in [`starters/root-mutants/data/README.md`](../../starters/root-mutants/data/README.md).

- **Quality metrics** on all 22,915 genes present in all nine samples.
- **Reference labels:** Spearman correlation of each cell's log-normalised expression with the mean profile of each lineage in the module 8 root-tip subset (Oliva and Lister 2025), over the 1,492 variable and marker genes both share; the best lineage and its correlation.
- **Pseudobulk counts:** for each sample and label, the summed counts of all cells with at least 500 detected genes and under 5% mitochondrial UMIs (69,777 of 71,279), for the 22,797 genes with at least 20 counts.
- **Cell-level subset:** 400 barcodes drawn at random from each sample before filtering (3,600), with the 2,000 most variable genes (scran `modelGeneVar` blocked by sample, on up to 1,500 passing cells per sample), 23 known markers and all mitochondrial and plastid genes (2,181).

## Rebuilding

The build needs Matrix, SingleCellExperiment, scuttle, scran, edgeR and org.At.tair.db, and about 12 GB of memory. The course environment lacks org.At.tair.db; use the environment described in `data-raw/root-atlas/README.md`. Run from the repository root:

```bash
mkdir geo && cd geo
for s in GSM4626001_sc_30 GSM4626002_sc_31 GSM4626006_sc_51 GSM4626004_sc_37 GSM4626005_sc_40 \
         GSM4626007_sc_52 GSM4626008_sc_53 GSM4626000_sc_25 GSM4626003_sc_36; do
  id=${s%%_*}
  curl -sO "https://ftp.ncbi.nlm.nih.gov/geo/samples/${id:0:7}nnn/$id/suppl/${s}_mtx.tar.gz"
  tar xzf "${s}_mtx.tar.gz" --wildcards '*/spliced_counts_filtered/*'
done
cd ..
Rscript data-raw/e10-single-cell/build_data.R geo website/lessons/e10-single-cell/data
cp website/lessons/e10-single-cell/data/{root_mutant_*,pseudobulk_*} starters/root-mutants/data/
```

Sampling uses `set.seed(2026)`. Built on 20 December 2026 with scran 1.38.1 and R 4.5.3.

## Checks on the data

These results come from the built files and are what the pages rely on:

- The endodermis is 11.0–14.1% of cells in the five wild-type samples, 0.0–0.1% in *shr-2* (8 and 1 cells) and 2.1–2.2% in *scr-4*.
- Whole-sample pseudobulk of *shr-2* against the wild type (edgeR): 3,069 genes at FDR < 0.05; CASP1 log2 fold change −9.1.
- Wild type split 2 against 3 samples, cortex: 0 genes by pseudobulk, 34 by a cell-level Wilcoxon test on the subset (7,117 on all cells).
- Cortex pseudobulk, *shr-2* against the wild type: 4,681 genes; 63 genes are significant in all five large cell types. *scr-4*: 2,676 genes in the cortex (MYB36 up 3.9 log2 units), 31 in all five.
- The two *shr-2* samples correlate 0.99 with each other and at most 0.91 with any wild-type sample; AT2G15555 has 34–38 CPM in *shr-2* and under 0.2 everywhere else. The wild-type samples form two groups (sc_30, sc_31, sc_51 and sc_37, sc_40).
