# One student's work in the load test, run in that student's own SSH session by
# load-test.sh (bash -s). It renders a report, runs the module 8 analysis in base R and a
# single-cell analysis with Bioconductor, then prints the peak memory of the student's
# whole session (their systemd user slice) and the time taken.
set -e
COURSE=/srv/r-course/course
. /opt/miniforge/etc/profile.d/conda.sh
conda activate r-course
W=$(mktemp -d "$HOME/load-test.XXXX")
trap 'rm -rf "$W"' EXIT
cp -r "$COURSE/starters/bacterial-growth" "$COURSE/starters/root-cells" "$W/"
t0=$SECONDS
cd "$W/bacterial-growth"
cp "$COURSE/docs/pilot-report.qmd" .
quarto render pilot-report.qmd --quiet
t_render=$((SECONDS - t0))
cd "$W/root-cells"
Rscript "$COURSE/tests/fixtures/assignments/root_cells.R" >/dev/null
t_base=$((SECONDS - t0))
conda activate r-course-bioc
Rscript - >/dev/null <<'R'
suppressMessages({library(SingleCellExperiment); library(scuttle); library(scran); library(scater); library(bluster)})
sce <- SingleCellExperiment(list(counts = readRDS("data/root_counts.rds")))
sce <- logNormCounts(sce)
hvg <- getTopHVGs(modelGeneVar(sce), n = 1000)
sce <- runPCA(sce, subset_row = hvg, ncomponents = 20)
cl <- clusterCells(sce, use.dimred = "PCA", BLUSPARAM = NNGraphParam(k = 20))
markers <- findMarkers(sce, cl)
stopifnot(length(unique(cl)) > 1)
R
t_all=$((SECONDS - t0))
peak=$(cat "/sys/fs/cgroup/user.slice/user-$(id -u).slice/memory.peak" 2>/dev/null || echo 0)
echo "RESULT $USER threads=${OPENBLAS_NUM_THREADS:-unset} peak_MiB=$((peak / 1048576)) render_s=$t_render base_s=$t_base total_s=$t_all"
